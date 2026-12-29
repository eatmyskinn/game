import bpy,math,sys,os,random
from math import sin,cos,pi
from mathutils import Vector
random.seed(3)
out=os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.read_factory_settings(use_empty=True)
mats={}
for k,h in dict(mist='97b5d5',lacquer='16233e',silkred='96243c',gold='ffd481',seam='495a77',crease='925957',lidshadow='b4a1ad',rose='9d203f',apricot='ebac90',line='25182d',blush='e69a81',rim='6378ac',irisLow='ff8145',steel='d1e6f4',pupil='2a1427',glint='ffffff',lash='392237',shade='cb8977',iris='52dbdb',lustre='65416a',ink='15172e',cloth='304064',accent='ef4338',brass='f6b446',skin='f2b684',ivory='fff1cc',hair='231e36',blade='94dce1',wood='804035',bronze='be6234',light='34ffd4',band='283654',trim='e4d9ba').items():
 m=bpy.data.materials.new(k)
 m.diffuse_color=tuple((int(h[i:i+2],16)/255)**2.2 for i in [0,2,4])+(1,)
 mats[k]=m
def joint(parent,name,p=(0,0,0)):
 o=bpy.data.objects.new(name,None); bpy.context.collection.objects.link(o);o.parent=parent;o.location=p;return o
templates={}
def part(parent,c,p,s,kind='box',rot=(0,0,0),name='Part'):
 if kind not in templates:
  if kind=='box':bpy.ops.mesh.primitive_cube_add(size=2)
  elif kind=='orb':bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=1)
  else:bpy.ops.mesh.primitive_cone_add(vertices=10,radius1=1,radius2=float(kind),depth=2)
  o=bpy.context.object
  templates[kind]=o.data.copy()
 else:
  o=bpy.data.objects.new(name,templates[kind].copy())
  bpy.context.collection.objects.link(o)
 o.name=name;o.parent=parent;o.location=p;o.scale=s;o.rotation_euler=rot;o.data.materials.append(mats[c])
 return o
def rod(parent,c,a,b,r,t=1):
 a,b=Vector(a),Vector(b);return part(parent,c,(a+b)/2,(r,r,(a-b).length/2),t,(b-a).to_track_quat('Z','Y').to_euler())
def save(name):
 bpy.context.preferences.filepaths.save_version=0; bpy.ops.wm.save_as_mainfile(filepath=out+'/'+name+'.blend')
 bpy.ops.export_scene.gltf(filepath=out+'/Project/'+name+'.glb',export_format='GLB',export_animations=False)
 bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete()
def mesh(par,c,verts,faces,name="Part"):
 data=bpy.data.meshes.new(name)
 data.from_pydata(verts,[],faces);data.update()
 o=bpy.data.objects.new(name,data);bpy.context.collection.objects.link(o);o.parent=par
 o.data.materials.append(mats[c])
 return o
def form(par,c,rings,n=16,name='Part',fold=0):
 v=[];f=[]
 for j,row in enumerate(rings):
  z,x,y,rx,ry=row
  for i in range(n):
   a=2*pi*i/n; b=1+fold*sin(6*a+.5*j)
   v.append((x+rx*cos(a)*b,y+ry*sin(a)*b,z))
   k=j*n+i;adj=j*n+(i+1)%n
   if j:f.append((k-n,adj-n,adj,k))
 f.append(tuple(range(n-1,-1,-1)));f.append(tuple(range(len(v)-n,len(v))))
 return mesh(par,c,v,f,name)
def ring(p,c,z,rx,ry,h,y=0,name='Part'):
 return form(p,c,[(z-h/2,0,y,rx,ry),(z+h/2,0,y,rx,ry)],20,name)
def curve(pts,steps=4):
 a=[Vector(q) for q in pts]; v=[]
 for i in range(len(a)-1):
  p0,p1,p2,p3=a[max(0,i-1)],a[i],a[i+1],a[min(len(a)-1,i+2)]
  for j in range(steps):
   t=j/steps
   v.append((p1*2+(p2-p0)*t+(2*p0-5*p1+4*p2-p3)*t*t+(3*(p1-p2)+p3-p0)*t**3)*.5)
 return v+[a[-1]]
def streak(p,c,pts,widths,name='Part'):
 vs=[];fs=[];n=9
 path=curve([(*a,w) for a,w in zip(pts,widths)],4)
 side=Vector((1,0,0))
 for j,item in enumerate(path):
  a=item.xyz
  v=(path[min(len(path)-1,j+1)].xyz-path[max(0,j-1)].xyz).normalized()
  if abs(v.dot(side))>.996:side=Vector((0,1,0))
  perp=v.cross(side).normalized()
  side=perp.cross(v).normalized()
  w=max(.0001,item.w)
  for k in range(n):
   u=2*pi*k/n
   vs.append(a+(side*cos(u)+perp*.64*sin(u))*w)
   a1=j*n+k;b1=j*n+(k+1)%n
   if j:fs.append((a1-n,b1-n,b1,a1))
 fs.append(tuple(reversed(range(n))))
 return mesh(p,c,vs,fs,name)
def fabric(p,c,coords):
 return mesh(p,c,coords,[tuple(range(len(coords)))],'Sheet')
def chain(p,c,pts,w):
 for a,b in zip(pts,pts[1:]):rod(p,c,a,b,w)
root=joint(None,'Rig')
body=joint(root,'Spine',(0,0,.89))
form(body,'cloth',[(-.095,0,-.013,.187,.134),(.036,0,0,.163,.114),(.141,0,0,.137,.094),(.224,0,.007,.16,.099),(.34,0,.012,.191,.124),(.417,0,.003,.205,.112),(.472,0,0,.151,.093),(.509,0,0,.069,.061)],24,fold=.025)
ring(body,'skin',.525,.056,.055,.14)
form(body,'ink',[(-.075,0,-.022,.192,.125),(.054,0,0,.165,.108),(.124,0,0,.147,.102)])
for i in [-1,1]:
 # Inset fabric panels follow the chest, with swept bound edges.
 rows=[
 (.114,.162,.126,.024,.91),(.208,.169,.119,.024,.87),(.321,.195,.145,.032,.87),(.388,.208,.136,.044,.88),(.438,.2,.125,.061,.87),(.467,.171,.111,.063,.76)]
 vs=[];fs=[];seam=[]
 for j,(z,w,d,x,angle) in enumerate(rows):
  seam.append((i*x,d+.014,z))
  for k in range(11):
   t=angle*k/10
   vs.append((i*(x+w*.76*sin(t)),d*cos(t)+.01,z-.022*t*t))
   idx=len(vs)-1
   if k*j:fs.append((idx-12,idx-11,idx,idx-1) if i<0 else (idx-1,idx,idx-11,idx-12))
 mesh(body,'band',vs,fs,'Panel')
 streak(body,'trim',seam,[.005]*len(seam))
 for j,(z,d) in enumerate([(.204,.137),(.273,.152),(.342,.161)]):
  rod(body,'lacquer',(0,d,z),(i*.055,d-.005,z),.007).name='FrogLoop'
  part(body,'gold',(i*.049,d+.002,z),(.009,.005,.009),'orb',name='FrogStud')
  rod(body,'brass',(i*.007,d+.007,z),(i*.036,d+.005,z),.0025).name='FrogLoop'
 for j in range(2):
  band=[]
  for z,w,d,x,angle in rows:
   t=.56+.065*j
   band.append((i*(x+w*.76*sin(t)),d*cos(t)+.013,z-.022*t*t))
  streak(body,'seam' if not j else 'brass',band,[.0001,.003,.003,.003,.002,.0001] if not j else [.0001,.0013,.0013,.0013,.0013,.0001],'Lapels')
 # Soft leather side pouches, rolled lid, brass clasp.
 form(body,'wood',[(-.012,i*.18,-.014,.025,.038),(.0,i*.18,-.014,.039,.061),(.085,i*.18,-.014,.042,.063),(.102,i*.18,-.014,.035,.057)],12,'Satchel')
 form(body,'lacquer',[(.06,i*.18,-.014,.045,.066),(.102,i*.18,-.014,.045,.066),(.115,i*.18,-.014,.028,.05)],12,'Satchel')
 for t in [-1,1]:
  part(body,'brass',(i*.178,-.014+t*.067,.057),(.011,.005,.011),'orb',name='Satchel')
# Layers of the obi wind in opposite directions.
def wrap(c,z,h,rx,ry,slant=0,phase=0,name='Obi'):
 vs=[];fs=[]
 for j in range(49):
  a=j*pi/24
  for u in (-1,1):
   vs.append((rx*sin(a),ry*cos(a),z+u*h/2+slant*sin(2*a+phase)))
  if j:fs.append((2*j-2,2*j,2*j+1,2*j-1))
 mesh(body,c,vs,fs,name)
form(body,'lacquer',[(.043,0,0,.191,.15),(.152,0,0,.179,.146)],40,'Obi')
wrap('silkred',.097,.088,.192,.153)
wrap('accent',.12,.032,.195,.155,.01)
wrap('accent',.081,.031,.196,.156,-.009)
for z in [.051,.146]:wrap('gold',z,.004,.195,.154)
for t in [-1,1]:
 wrap('band',.098,.009,.199,.158,t*.007,.6)
 for x in [.081,.123]:
  y=.16*math.sqrt(1-(x/.2)**2)
  part(body,'lacquer',(t*x,y,.1),(.009,.007,.044),'box',(0,0,-t*.54),'BeltLoop')
  for z in [.072,.128]:part(body,'gold',(t*x,y+.008,z),(.004,.003,.004),'orb',name='BeltLoop')
for y,w,h,c in [(.161,.053,.041,'brass'),(.166,.046,.035,'lacquer'),(.17,.032,.027,'gold'),(.174,.026,.022,'silkred')]:
 vs=[(w*x,y,.098+h*z) for x,z in [(-1,-.62),(-.74,-1),(.74,-1),(1,-.62),(1,.62),(.74,1),(-.74,1),(-1,.62)]]
 mesh(body,c,vs,[tuple(range(8))],'ObiClasp')
part(body,'gold',(0,.176,.098),(.013,.004,.013),'box',(0,.785,0),'ObiClasp')
for j in range(3):
 form(body,'accent',[(.418+j*.033,0,.007,.142-j*.006,.145-j*.012),(.46+j*.034,0,.006,.14-j*.006,.122-j*.007)],24,'Scarf',fold=.057)
for i in [-1,1]:
 tail=joint(body,'Ribbon'+str(i+1),(i*.045,-.104,.5))
 pts=[]
 for j in range(10):
  x=i*(.013*j+.018*sin(j));z=sin(j*.82)*.031
  pts.extend([(x-.043,-.091*j,z),(x+.043,-.091*j,z+.023)])
 for j in range(9):fabric(tail,'accent' if j!=7 else 'brass',[pts[j*2],pts[j*2+1],pts[j*2+3],pts[j*2+2]])
weapon_mark=set(bpy.data.objects)
rod(body,'ink',(-.34,-.151,-.23),(.25,-.151,.502),.026).name='Scabbard'
for j in range(3):
 x=-.31+.048*j
 z=-.192+.059*j
 rod(body,'brass',(x,-.151,z),(x+.009,-.151,z+.011),.029).name='Ferrule'
rod(body,'brass',(.25,-.151,.502),(.26,-.151,.515),.073)
rod(body,'ink',(.26,-.151,.515),(.406,-.151,.694),.02)
for j in range(5):rod(body,'brass',(.277+.028*j,-.151,.537+.034*j),(.284+.028*j,-.151,.545+.034*j),.021)
for z in set(bpy.data.objects)-weapon_mark:
 if not z.name.startswith('Scabbard'):z.name="SwordGrip"
head=joint(body,'Head',(0,0,.55))
lid=joint(head,'Lids',(0,0,.098))
def silk(par,c,rows,segments=40,name="Part"):
 rings=curve([(z,y,rx,ry) for z,y,rx,ry in rows],4)
 form(par,c,[(z,0,y,rx,ry) for z,y,rx,ry in rings],segments,name)
jaw_profile=[(-.033,.091,.005,.012),(-.029,.079,.021,.029),(-.012,.055,.049,.061),(.013,.032,.076,.087),(.048,.011,.1,.112),(.088,.001,.114,.125),(.123,0,.123,.127),(.166,-.002,.125,.126),(.22,-.007,.115,.114),(.27,-.01,.075,.078),(.285,-.011,.023,.024)]
silk(head,'skin',jaw_profile,56,'Jaw')
jaw_rows=curve(jaw_profile,4)
def cheek(x,z):
 for (a,y,w,h),(b,Y,W,H) in zip(jaw_rows,jaw_rows[1:]):
  if a<=z<=b:
   v=(z-a)/(b-a)
   return y+(Y-y)*v+(h+(H-h)*v)*math.sqrt(max(.01,1-(x/(w+(W-w)*v))**2))
 return .12

for j,(width,depth,tip) in enumerate([(.013,.018,.056),(.01,.014,.061),(.015,.021,.053)]):
 silk(head,'skin',[(tip-.006,.124,.002,.001),(tip-.002,.125,width,.004),(tip+.004,.124,width*.88,depth),(tip+.012,.124,width*.62,depth*.84),(.091,.123,.006,.003)],24,'Nose'+str(j))
 streak(head,'shade',[(-width,.13,tip+.003),(-width*.65,.134,tip-.001),(0,.135,tip-.004),(width,.13,tip+.001)],[.0001,.00062,.00089,.0001],'NoseShade'+str(j))
for j,path in enumerate([[(-.025,.121,.029),(0,.124,.027),(.021,.121,.031)],[(-.028,.121,.031),(-.012,.124,.027),(.009,.124,.026),(.029,.121,.036)],[(-.034,.116,.024),(-.012,.122,.026),(.012,.122,.026),(.031,.118,.023)]]):
 streak(head,'line',[(x,.1235-6.5*x*x,z-.001) for x,y,z in path],[.00013]+[.00083]*(len(path)-2)+[.00018],'Mouth'+str(j))
streak(head,'shade',[(-.014,.12,.016),(0,.122,.014),(.012,.12,.016)],[.0001,.001,.0001])
for i in [-1,1]:
 part(head,'skin',(i*.123,-.004,.086),(.022,.018,.041),'orb',(0,i*.26,0))
 rod(head,'brass',(i*.129,.001,.064),(i*.129,.001,.028),.004)
 def eye(x,z,off=.0):
  u=min(1,max(0,(x-.042)/.036))
  y=(.1276-x*x*4.37)*(1-u)+(cheek(x,z)+.00085)*u
  return (i*x,y+off*(.45-.17*u),z)
 def stroke(c,points,widths,off=.012):
  vs=[];fs=[]
  for j,(x,z,w) in enumerate(curve([(x,z,w) for (x,z),w in zip(points,widths)],5)):
   vs.extend([eye(x,z-w,off),eye(x,z+w,off)])
   if j:fs.append((2*j-2,2*j,2*j+1,2*j-1) if i<0 else (2*j-1,2*j+1,2*j,2*j-2))
  mesh(head,c,vs,fs)
 # Thin cast shadow beneath the cloth band.
 stroke('apricot',[(0,.141),(.032,.14),(.065,.14),(.094,.14),(.111,.14)],[.006,.005,.004,.006,.009],.0025)
 # Curved ink accents along the lower lid and bridge.
 stroke('apricot',[(.007,.106),(.017,.106),(.038,.117),(.062,.127),(.092,.134)],[.0001,.0055,.0048,.0029,.0001],.004)
 stroke('crease',[(.013,.096),(.011,.092),(.016,.086),(.02,.081)],[.0001,.00059,.00049,.00005],.006)
 stroke('blush',[(.055,.075),(.065,.074),(.076,.078)],[.0001,.00083,.0001],.0035)
 for q in range(3):
  x=.063+q*.005
  stroke('blush',[(x,.066),(x+.002,.069),(x+.0038,.072)],[.0001,.00052,.0001],.004)
 eye_mark=set(bpy.data.objects)
 # Top edge, lower edge, thickness of the upper lash.
 arc=curve([(.012,.093,.093,.0001),(.021,.101,.087,.0012),(.034,.107,.082,.0021),(.047,.111,.080,.0031),(.061,.114,.082,.0035),(.075,.117,.091,.0039),(.083,.119,.104,.0038),(.089,.121,.121,.0027)],5)
 def ribbon(c,edges,depth):
  vs=[];fs=[]
  for j,(x,b,t) in enumerate(edges):
   vs.extend([eye(x,b,depth),eye(x,t,depth)])
   if j:fs.append((2*j-2,2*j,2*j+1,2*j-1) if i<0 else (2*j-1,2*j+1,2*j,2*j-2))
  mesh(head,c,vs,fs)
 ribbon('ivory',[(x,b,t) for x,t,b,w in arc],.002)
 ribbon('lidshadow',[(x,max(b,t-w*2.35),t) for x,t,b,w in arc],.0036)
 def disc(c,x,z,w,h,off,name='Part'):
  vs=[eye(x,z,off)]+[eye(x+w*cos(q*pi/24),min(z+h*sin(q*pi/24),.11+.17*(x+w*cos(q*pi/24)-.047)),off) for q in range(48)]
  mesh(head,c,vs,[(0,t+1,1+(t+1)%48) if i<0 else (0,1+(t+1)%48,t+1) for t in range(48)],name)
 disc('line',.047,.098,.0178,.01645,.005)
 disc('iris',.047,.098,.01565,.01455,.007)
 disc('pupil',.047,.098,.0051,.0055,.009)
 disc('glint',.047-i*.0064,.103,.003,.00275,.011)
 stroke('irisLow',[(.038,.088),(.044,.0855),(.05,.0855),(.056,.088)],[.0001,.0019,.0019,.0001],.008)
 disc('glint',.054,.091,.00155,.00155,.011)
 for j in range(3):
  a=j*2*pi/3+.5
  def tip(t,r):return (.047+r*cos(t),.098+r*sin(t))
  disc('lash',*tip(a,.0109),.00193,.00194,.009,'IrisDot'+str(j))
  streak(head,'lash',[eye(*tip(a+v,r),.009) for v,r in [(0,.011),(.27,.0117),(.64,.015)]],[.0016,.001,.0001],'IrisDot'+str(j))
 ribbon('line',[(x,t-w,t+w) for x,t,b,w in arc]+[(.093,.122,.127),(.098,.131,.1311)],.014)
 ribbon('lash',[(x,b-.0012*min(1,j/12),b+.00065) for j,(x,t,b,w) in enumerate(arc)],.012)
 stroke('line',[(.066,.085),(.078,.095),(.086,.109),(.09,.118),(.096,.124)],[.0001,.0016,.0023,.0036,.0001],.0145)
 for z in set(bpy.data.objects)-eye_mark:
  z.parent=lid;z.location.z-=.098
  if not z.name.startswith("IrisDot"):z.name="LidSurface"
 streak(head,'lash',[eye(.011,.096,.008),eye(.034,.091,.012),eye(.061,.093,.014),eye(.081,.1,.014),eye(.092,.108,.012)],[.00025,.0013,.0017,.0019,.0002],"LidShut")
 stroke('line',[(.009,.103),(.019,.108),(.047,.122),(.073,.13),(.093,.134)],[.0002,.0023,.0028,.00165,.0001])
 stroke('wood',[(.018,.104),(.034,.112),(.055,.118)],[.0001,.00065,.0001])
 stroke('wood',[(.069,.078),(.077,.082),(.081,.086)],[.0001,.00055,.0001])
 streak(head,'shade',[(.122*i,.014,.066),(.135*i,.016,.083),(.136*i,.012,.102),(.132*i,.01,.111),(.124*i,.014,.107)],[.0002,.0014,.0012,.0015,.0001])
 streak(head,'wood',[(.12*i,.017,.09),(.128*i,.016,.08),(.127*i,.015,.071)],[.001,.0007,.0001])
silk(head,'hair',[(.033,-.074,.095,.074),(.099,-.059,.126,.104),(.169,-.027,.142,.135),(.223,-.011,.145,.146),(.277,-.016,.126,.13),(.31,-.023,.085,.089),(.323,-.025,.028,.032)],40)
hachimaki=joint(head,'Hachimaki',(0,0,.173))
wrap_mark=set(bpy.data.objects)
silk(head,'band',[(.142,-.008,.136,.143),(.149,-.008,.141,.15),(.18,-.008,.141,.149),(.207,-.008,.136,.144)],44)
# A curved, radiused plate with a dark bevel, engraved crest and inset rivets.
for c,off,w,h in [('ink',0,.082,.031),('steel',.001,.080,.029)]:
 vs=[];fs=[]
 for j in range(65):
  x=(j/32-1)*w
  u=max(abs(x)-w+.011,0)
  r=h-.011+math.sqrt(max(0,.011**2-u**2))
  for z in [-r,r]:vs.append((x,.146+off-3.68*x*x,.175+z+.58*x*x))
  if j:fs.append((2*j-2,2*j-1,2*j+1,2*j))
 mesh(head,c,vs,fs,'Plate')
for sign,mat in [(1,'ivory'),(-1,'band')]:
 vs=[];fs=[]
 for j in range(41):
  x=(j/20-1)*.076
  for t in (0,.0022*sin(pi*j/40)):
   vs.append((x,.1479-3.68*x*x,.175+sign*(.028-t)+.58*x*x))
  if j:fs.append((2*j-2,2*j-1,2*j+1,2*j))
 mesh(head,mat,vs,fs,'PlateTrim')
for i in [-1,1]:
 for j in range(3):
  for c,f in [('band',0),('steel',.0009)]:
   part(head,c,(i*.069,.13+f,.164+j*.014),(.0032-f,.0018,.0032-f),'orb')
 streak(head,'band',[(i*.0001,.15,.194),(i*.018,.149,.174),(i*.012,.15,.163),(0,.15,.156)],[.001,.002,.002,.0015])
part(head,'brass',(0,.15,.174),(.007,.003,.007),'orb')
for z in set(bpy.data.objects)-wrap_mark:
 z.parent=hachimaki
 z.location.z-=.173
 z.name="Wrap"
# Side swept crown, short temple locks, alternating tufts at the nape.
for side in [-1,1]:
 for j in range(4):
  streak(head,'hair',[(side*.039,-.04,.245),(side*.11,-.086,.226-j*.019),(side*.15,-.11,.196-j*.025),(side*(.196-j*.006),-.156,.161-j*.033)],[.042,.044,.027,.0001],'Kite')
for side in [-1,1]:
 for j in range(3):
  streak(head,'hair',[(side*.017,-.022,.302),(side*(.057+.026*j),-.014,.311-j*.011),(side*(.082+.039*j),.004,.321-j*.018),(side*(.111+.048*j),.001,.354-j*.029+.008*side)],[.025,.041,.023,.0001],'KiteCrown')
for j in range(16):
 a=j*2.399
 x,y=cos(a),sin(a)
 z=.251+.058*sin(j*4.3)
 streak(head,'hair',[(x*.045,y*.046,.273),(x*.112,y*.106-.005,.269),(x*.144,y*.115-.026,.257),(x*(.181+.016*cos(j)),y*.175-.07,z)],[.05,.05,.024,.00015],'Kite')
for i in [-1,1]:
 for j in range(5):
  x=.069+j*.014
  streak(head,'hair',[(i*x*.44,.064,.281),(i*x,.121-j*.014,.244),(i*(x+.007),.136-j*.015,.202),(i*(x+.014),.125-j*.016,.166+.026*sin(j*3.4+i))],[.038,.029,.012,.0001],'Kite')
 for j in range(5):
  streak(head,'hair',[(.103*i,-j*.026,.167),(.122*i,.003-j*.026,.107),((.105+j*.006)*i,.043-j*.046,.047-j*.016)],[.025,.014,.0001],'Kite')
def locks(*args):return streak(*args,name="OldLocks")
for j in range(23):
 a=j*2.4
 x,y=cos(a),sin(a);v=.04*sin(j*.91)
 locks(head,'hair',[(x*.05,y*.055-.024,.249),(x*.116,y*.121-.022,.269+v),(x*.15,y*.145-.039,.251+v),(x*(.2+v)+.05,y*.174-.07,.165+v*2)], [.052,.052,.034,.001])
for i in [-1,1]:
 for j in range(4):
  locks(head,'hair',[(i*.1,-.03-j*.028,.17),(i*.128,-.05-j*.028,.106),(i*(.143+j*.012),-.101-j*.02,.028-j*.017)],[.034,.046,.001])
 locks(head,'hair',[(i*.086,.094,.245),(i*.108,.098,.157),(i*.104,.091,.033)],[.042,.025,.001])
for j in range(7):
 x=-.133+j*.043
 locks(head,'hair',[(x*.45,.072,.272),(x*.86,.126,.251),(x,.145,.218),(x-.027,.158,.18+.037*cos(j*2.1))],[.037,.044,.02,.0001])
part(head,'hair',(0,-.156,.267),(.079,.074,.076),'orb',name='Bun')
for i in [-1,1]:
 streak(head,'hair',[(0,-.145,.27),(i*.067,-.209,.223),(i*.104,-.252,-.049)],[.046,.058,.001],'BunTail')
form(head,'ink',[(.001,0,.046,.078,.084),(.039,0,.034,.115,.105),(.069,0,.025,.12,.114)],24,'Mask')
for i,n in [(-1,'L'),(1,'R')]:
 a=joint(body,'Arm'+n,(i*.202,0,.404))
 form(a,'cloth',[(-.201,0,0,.068,.083),(-.13,0,0,.071,.091),(-.066,0,0,.08,.095),(.015,0,0,.066,.081),(.051,-i*.018,0,.052,.054),(.068,-i*.029,0,.028,.03)],18,fold=.04)
 ring(a,'accent',-.14,.077,.094,.027)
 ring(a,'ink',-.196,.073,.088,.023)
 part(a,'brass',(i*.075,0,-.069),(.011,.04,.04),'orb')
 form(a,'skin',[(-.316,0,0,.047,.048),(-.245,0,0,.048,.053),(-.16,0,0,.063,.064)])
 f=joint(a,'Hand'+n,(0,0,-.29))
 form(f,'ink',[(-.278,0,.004,.035,.038),(-.19,0,0,.042,.049),(-.072,0,0,.063,.069),(-.009,0,0,.052,.055),(.016,0,0,.045,.045)])
 for j in range(6):ring(f,'trim',-.069-j*.026,.069-.0036*j,.075-.0039*j,.022)
 part(f,'band',(i*.055,0,-.125),(.016,.039,.096),'orb')
 ring(f,'brass',-.237,.043,.045,.015)
 part(f,'ink',(0,.008,-.301),(.041,.052,.063),'orb')
 for j in range(4):
  rod(f,'skin',(0,-.023+j*.021,-.327),(-i*.012,.001+j*.018,-.376+.009*abs(j-2)),.012,.85)
 rod(f,'skin',(-i*.018,.047,-.297),(-i*.035,.046,-.332),.016)
 leg=joint(root,'Leg'+n,(i*.091,0,.879))
 form(leg,'cloth',[(-.438,0,0,.065,.074),(-.35,0,0,.091,.102),(-.278,0,0,.085,.097),(-.157,0,0,.109,.106),(0,0,0,.089,.098),(.067,0,0,.066,.071)],20,name="Trouser",fold=.048)
 if i==1:
  for j in range(3):ring(leg,'trim',-.212-j*.027,.109,.114,.023,0,'ClassicWrap')
  part(leg,'wood',(.089,0,-.239),(.021,.046,.057),name='ClassicWrap')
 # Independently selectable trouser cuts. All four use the same leg joints.
 for tag,profile,fold in [
  ('Slim',[(-.433,.062,.074),(-.357,.068,.074),(-.279,.073,.078),(-.153,.086,.093),(-.048,.09,.099),(.064,.074,.081)],.016),
  ('Wide',[(-.432,.064,.071),(-.388,.068,.074),(-.359,.103,.119),(-.32,.111,.123),(-.232,.119,.122),(-.114,.112,.12),(.064,.084,.085)],.064),
  ('Field',[(-.434,.063,.071),(-.36,.083,.086),(-.318,.086,.091),(-.215,.091,.099),(-.098,.097,.106),(.063,.072,.077)],.027)]:
  form(leg,'cloth',[(z,i*max(0,w-.091)*.46,0,w,d) for z,w,d in profile],24,'Trouser'+tag,fold)
 for z in (-.386,-.407):
  ring(leg,'band',z,.074,.084,.016,0,'WideTie')
 for z in (-.306,-.278):ring(leg,'accent',z,.078,.084,.011,0,'SlimTape')
 streak(leg,'trim',[(i*.078,.045,-.06),(i*.078,.038,-.18),(i*.067,.034,-.32),(i*.061,.031,-.387)],[.001,.0035,.003,.0001],'SlimTape')
 for z in (-.197,-.268):ring(leg,'lacquer',z,.099,.107,.023,0,'FieldBelt')
 form(leg,'band',[(z,i*.089,.024,w,d) for z,w,d in [(-.284,.021,.034),(-.27,.032,.049),(-.171,.031,.048),(-.157,.022,.035)]],12,'FieldBag')
 part(leg,'brass',(i*.119,.024,-.194),(.004,.012,.012),'orb',name='FieldBag')
 # Hooded jacket and cross-front training top.
 arm=bpy.data.objects['Arm'+n]
 form(arm,'cloth',[(-.302,0,0,.059,.067),(-.276,0,0,.08,.087),(-.241,0,0,.076,.085),(-.183,0,0,.088,.103),(-.107,0,0,.091,.108),(-.023,0,0,.092,.107),(.046,-i*.013,0,.075,.078),(.073,-i*.023,0,.04,.043)],28,'HoodSleeve',.036)
 ring(arm,'band',-.296,.072,.079,.031,0,'HoodCuff')
 ring(arm,'accent',-.283,.075,.082,.009,0,'HoodCuff')
 streak(body,'trim',[(i*.068,.128,.466),(i*.066,.147,.427),(i*.08,.16,.36),(i*.079,.166,.305+.032*i)],[.004,.003,.003,.004],'HoodDraw')
 part(body,'brass',(i*.079,.166,.305+.032*i),(.006,.006,.013),'orb',name='HoodDraw')
 for j in range(2):
  pts=[(i*.106,.093,.466),(i*.082,.135,.412),(i*.035,.163,.353),(-i*.043,.166,.284),(-i*.116,.113,.179)]
  streak(body,'lacquer' if j==0 else 'trim',[(x+i*j*.013,y+.01*i+.014*j,z) for x,y,z in pts],[.021 if not j else .003]*5,'WrapShirt')

 shin=joint(leg,'Shin'+n,(0,0,-.421))
 form(shin,'ink',[(-.408,0,0,.046,.061),(-.287,0,0,.042,.049),(-.162,0,-.005,.064,.071),(-.084,0,0,.067,.078),(.02,0,0,.066,.075)])
 for j in range(6):ring(shin,'trim',-.102-j*.027,.07-j*.003,.082-j*.003,.024)
 ring(shin,'accent',-.282,.051,.056,.019)
 ring(shin,'wood',-.341,.059,.069,.027)
form(body,'cloth',[(.308,0,-.094,.109,.065),(.331,0,-.106,.151,.078),(.404,0,-.102,.184,.102),(.48,0,-.069,.186,.127),(.509,0,-.069,.151,.105)],32,'HoodBack',.05)
form(body,'cloth',[(.415,0,.0,.163,.157),(.449,0,.008,.176,.16),(.489,0,.006,.151,.147),(.503,0,.001,.114,.116)],32,'HoodNeck',.033)
ring(body,'accent',.461,.174,.168,.011,0,'HoodTrim')
# Alternative silhouettes: choose one in the character editor
for j in range(9):
 x=-.13+.032*j
 streak(head,'hair',[(x*.48,.011,.259),(x,.034,.33+.028*cos(j)),(x*1.46+.054,-.032,.384+.046*sin(j*.92))],[.046,.036,.0003],"Raven")
 streak(head,'lustre',[(x*.74,.105,.264),(x*.95,.122,.28),(x*1.22+.023,.083,.32)],[.001,.009,.0001],"RavenLight")
for j in range(7):
 x=-.1+.033*j
 streak(head,'hair',[(x*.26,-.103,.23),(x*.61,-.19,.202),(x*1.14,-.207,.034),(x*.86,-.228,-.113),(x+.043,-.195,-.201+.051*sin(j))],[.051,.045,.045,.035,.001],"Maple")
for i in [-1,1]:
 streak(head,'hair',[(i*.102,.079,.226),(i*.136,.074,.09),(i*.145,.047,-.075),(i*.163,-.02,-.124)],[.031,.035,.025,.001],"Maple")
 part(head,'brass',(i*.13,.066,.087),(.029,.031,.009),'orb',name="MapleBand")
 for j in range(2):
  x=.068+j*.014
  rod(head,'bronze',(i*x,.138-x*x*4.06,.07),(i*(x-.017),.136-(x-.017)**2*4.06,.041),.0025).name='Cheek'
 part(head,'accent',(i*.126,.014,.026),(.008,.009,.023),'orb',name="Pearl")
 part(body,'band',(i*.115,.105,.245),(.047,.031,.062),'box',(0,-i*.05,-i*.33),"TrailPouch")
 part(body,'brass',(i*.124,.14,.245),(.009,.009,.009),'orb',name="TrailClasp")
 part(body,'ink',(i*.098,-.091,.267),(.05,.037,.134),'box',(0,i*.16,0),"TrailCase")
 for j in range(3):
  part(body,'brass',(i*.112,-.124,.197+j*.068),(.049,.009,.007),'box',(0,i*.16,0),"TrailCaseBand")
 form(body,'cloth',[(-.267,i*.131,-.098,.091,.038),(-.132,i*.124,-.082,.103,.057),(.063,i*.112,-.069,.061,.047)],16,'FrostTail')
 fabric(body,'accent',[(i*.142,.093,.438),(i*.18,.067,.41),(i*.135,.103,.355)]).name="FrostTrim"
 arm=bpy.data.objects['Arm'+('L' if i<0 else 'R')]
 for j in range(3):
  form(arm,'band',[(-.058-j*.042,i*.005,0,.104-j*.004,.113),(-.016-j*.042,0,0,.098-j*.005,.108),(.007-j*.042,0,0,.078,.096)],16,'FrostPauldron')
  ring(arm,'brass',-.055-j*.042,.109-j*.004,.118,.008,0,'FrostRim')
 rod(arm,'brass',(i*.086,.001,-.043),(i*.086,.026,-.074),.005)
 rod(arm,'brass',(i*.086,.026,-.074),(i*.086,0,-.099),.005)
for i in range(8):
 t=pi*i/4
 a=(.049*cos(t),-.13,.273+.049*sin(t))
 b=(.049*cos(t+.78),-.13,.273+.049*sin(t+.78))
 rod(body,'trim',a,b,.005)
part(body,'accent',(0,-.132,.272),(.021,.004,.021),'box',(0,.79,0))
for i in range(5):
 part(head,'hair',(.012*i-.02,-.225,.25+.012*i),(.036,.054,.072),'orb',name='BunKnot')
# Two additional hairstyles and high collars
for j in range(20):
 a=j*2.399
 x,y=cos(a),sin(a)
 z=.318+.077*sin(j*4.3)
 streak(head,'hair',[(x*.039,y*.033,.252),(x*.101,y*.096-.01,.262),(x*.143,y*.119-.03,.275),(x*.203+.018,y*.176-.075,z)],[.061,.058,.039,.0002],'SunLocks')
for i in [-1,1]:
 for j in range(3):
  x=.091+.017*j
  streak(head,'hair',[(i*x*.56,.051,.252),(i*x,.095-j*.016,.225),(i*(x+.021),.082-j*.023,.149),(i*(x+.022),.05-j*.028,.048+.02*j)],[.029,.026,.015,.0001],'SunSide')
 for j in range(4):
  x=.071+.016*j
  streak(head,'hair',[(i*.01,.011,.293),(i*(x-.028),.077,.292),(i*x,.126-j*.019,.212),(i*(x+.021),.115-j*.022,.103),(i*(x+.033),.098-j*.014,-.023-.015*j),(i*(x+.026),.089-j*.018,-.13-.044*j)],[.051,.045,.024,.014,.011,.0003],'NightSide')
 for j in range(6):
  x=j*.024
  streak(head,'hair',[(0,0,.258),(x*i,-.107,.203),(x*i,-.132,.093),(x*.72*i,-.198,-.178),(x*.87*i,-.249,-.351+j*.029)],[.061,.049,.043,.039,.001],'NightBack')
 for j in range(2):
  a=.018+j*.003
  if j==0:streak(head,'crease',[eye(.017,.09,.009),eye(.027,.078,.007),eye(.055,.044,.003)],[.0001,.00075,.00008],'NightMark')
 for j in range(40):
  def cuff(v,h):
   a=.29+v*2.85159+.10*sin(h*3.14)
   return (i*sin(a)*(.143+h*.031+.008*sin(v*6)),cos(a)*(.129+.04*h),.434+h*(.086+.079*sin(v*1.9)))
  a,b=j/40,(j+1)/40
  fabric(body,'cloth',[cuff(a,0),cuff(b,0),cuff(b,1),cuff(a,1)]).name="PeakCollar"
  def edge(u,h):
   x,y,z=cuff(u,h)
   return (x*1.022,y*1.022,z)
  for lo,hi,c in [(.82,1,'lacquer'),(.77,.8,'brass'),(.18,.21,'mist')]:
   fabric(body,c,[edge(a,lo),edge(b,lo),edge(b,hi),edge(a,hi)]).name='PeakBorder'
  rod(body,'band',cuff(a,1),cuff(b,1),.0025).name='PeakLine'
  if j==0:rod(body,'trim',cuff(a,0),cuff(a,1),.006).name='PeakZip'
  if j==1:
   for q in range(6):rod(body,'ink',cuff(.0,q*.158),cuff(.04,q*.158),.0025).name='PeakZipTooth'
# Split indigo riding coat, embroidered piping and wing crest
for side in [-1,1]:
 for j in range(40):
  def coat(u,row):
   start=[.16,.22,.38,.54][row]
   angle=start+(pi-start)*u
   z,rx,ry,back=[(.061,.191,.144,0),(-.084,.239,.185,.009),(-.318,.3,.232,.054),(-.51,.333,.274,.093)][row]
   fold=(.003+.005*row)*sin(11*pi*u+.35*row)*sin(pi*u)
   return (side*((.009+.007*row)*(1-u)+(rx+fold)*sin(angle)),(ry+fold)*cos(angle)-back,z+.18*(1-u)**3-.048*sin(u*3.14)-.035*u**4 if row==3 else z)
  for row in range(3):
   a,b=coat(j/40,row),coat((j+1)/40,row)
   c,d=coat((j+1)/40,row+1),coat(j/40,row+1)
   fabric(body,'cloth',[a,b,c,d]).name='ReedCoat'
   if j==0:rod(body,'brass',a,d,.003).name='ReedEdge'
   if j in (0,1,37,38,39):
    normal=Vector((side*sin(.16+(pi-.16)*(j+.5)/40),cos(.16+(pi-.16)*(j+.5)/40),0))
    def outwards(k):
     x,y,z=k
     return Vector((x*1.012,y*1.016,z))
    vs=[outwards(k) for k in (a,b,c,d)]
    fabric(body,'lacquer' if j in (0,39,38) else 'mist',vs).name='ReedSpine'
    if j in (0,38):
     p,q,r,s=vs
     fabric(body,'brass',[p.lerp(q,v)+normal*.002 for v in (.23,.32)]+[s.lerp(r,v)+normal*.002 for v in (.32,.23)]).name='ReedSpine'
   if row==2:
    def strip(t,k):
     e=Vector(c).lerp(Vector(b),t)
     f=Vector(d).lerp(Vector(a),t)
     normal=Vector((side*sin(.16+(pi-.16)*(j+.5)/40),cos(.16+(pi-.16)*(j+.5)/40),0))
     return (e+normal*k,f+normal*k)
    for lo,hi,col in [(0,.33,'lacquer'),(.004,.038,'brass'),(.075,.092,'accent'),(.292,.305,'gold'),(.34,.36,'seam')]:
     e,f=strip(lo,.003);g,h=strip(hi,.003)
     fabric(body,col,[e,f,h,g]).name='ReedBrocade'
    # Twin lines of waves hand laid over each pleat.
    for q in range(2):
     verts=[];faces=[]
     for s in range(5):
      u=s/4
      t=(j+1-u)/40
      v=.415+.31*t+.059*sin(t*7*pi)+.052*q
      for dy in [0,.013 if q else .028]:
       e0,f0=strip(v+dy,.004)
       verts.append(e0.lerp(f0,u))
      if s:faces.append((s*2-2,s*2,s*2+1,s*2-1))
     mesh(body,'mist' if not q else 'brass',verts,faces,'ReedTide')
    e,f=strip(.18,.005)
    g,h=strip(.29,.005)
    q,r=strip(.085,.005)
    fabric(body,'gold' if j%4==0 else 'accent',[f,g.lerp(h,.5),e,q.lerp(r,.5)]).name='ReedInlay'
 arm=bpy.data.objects['Arm'+('L' if side<0 else 'R')]
 form(arm,'cloth',[(-.246,0,0,.103,.109),(-.196,0,0,.104,.108),(-.165,0,0,.097,.097),(-.143,0,0,.101,.104),(-.076,0,0,.092,.11),(.008,-side*.006,0,.093,.092),(.046,-side*.014,0,.075,.074),(.067,-side*.022,0,.049,.048),(.076,-side*.032,0,.023,.024)],24,'ReedSleeve',.042)
 for z,c in [(-.247,'trim'),(-.215,'brass')]:ring(arm,c,z,.108,.113,.012,0,'ReedCuff')
 for j in range(3):
  x=.063+.029*j
  fabric(body,'trim',[(side*.025,-.155,.24-j*.028),(side*x,-.155,.301-j*.031),(side*(x+.022),-.155,.37-j*.039)]).name='ReedFeathers'
 for j in range(6):
  x=.012+.019*j
  streak(head,'hair',[(side*x*.41,0,.257),(side*x,.127-.005*j,.275-j*.003),(side*(x+.045),.113-.006*j,.214-.015*j),(side*(x+.081),.06-.009*j,.161-.031*j)],[.035,.037,.023,.0003],"SwiftLock")
 for j in range(5):
  y=-.13-.019*j
  streak(head,'hair',[(side*.03,-.01,.26),(side*.071,y,.318),(side*(.091+.017*j),y-.07,.337-j*.029),(side*(.15+.016*j),y-.11,.28-j*.04)],[.037,.04,.025,.001],'SwiftCrest')
 for j in range(2):
  x=.078+.008*j
  rod(head,'accent',(side*x,.138-x*x*4.06,.07),(side*(x-.027),.139-(x-.027)**2*4.06,.059-j*.009),.002).name='SwiftPaint'
# Changeable gear and face details. Blender Z is up and +Y is the front of the rig.
# Keep draw calls low by grouping all geometry by joint, garment and palette.
def spanner(parent,c,a,b,r,label,t=1):
 obj=rod(parent,c,a,b,r,t);obj.name=label;return obj
def bead(parent,c,p,r,label):
 return part(parent,c,p,(r,r,r),'orb',name=label)
def loops(parent,c,p,w,dy,dz,r,label):
 pts=[(p[0]+w*cos(j*pi/10),p[1]+dy*sin(j*pi/10),p[2]+dz*sin(j*pi/10)) for j in range(21)]
 for a,b in zip(pts,pts[1:]):spanner(parent,c,a,b,r,label)
# Optional full beard sculpted along the jaw. Fine tufts keep the sideburn tips feathered.
for i in [-1,1]:
 for j in range(13):
  u=j/12.
  x=.097*(u**.84)
  y=.105-.085*u**1.88
  z=-.016+.065*u**1.56
  streak(head,'hair',[(i*x,y-.004,z+.023),(i*x,y+.009,z+.009),(i*x*.92,y+.011,z-.009),(i*x*.87,y+.002,z-.024-.005*cos(3*j))],[.008,.013,.008,.0003],"BeardLine")
 for k in range(4):
  x=.006*k+.002
  streak(head,'hair',[(i*x,.12,.011),(i*x,.114,-.006),(i*x*.5,.109,-.026),(i*x*.32,.103,-.057+.008*k)],[.006,.009,.007,.0002],"BeardPoint")
 streak(head,'hair',[(.001*i,.127,.047),(.016*i,.126,.043),(.029*i,.123,.039),(.04*i,.117,.03),(.046*i,.114,.021)],[.001,.005,.0046,.0023,.0001],"Whisker")
 # Practical arm-mounted insignia, separate from the forehead wrap
 ar=bpy.data.objects['ArmL']
 if i<0:
  ring(ar,'band',-.099,.087,.102,.069,0,'SleeveBand')
  for col,dx in [('ink',0),('steel',.0016)]:
   vs=[];fs=[]
   for n in range(19):
    a=n/18*1.35-.675
    h=.027-dx-.007*(abs(n-9)/9)**10
    for z in (-h,h):vs.append((-(.091+dx)*cos(a),.106*sin(a),-.097+z))
    if n:fs.append((2*n-2,2*n-1,2*n+1,2*n))
   mesh(ar,col,vs,fs,'SleeveBand')
  for a in [-1,1]:
   for b in [-1,1]:bead(ar,'brass',(-.082,.054*a,-.097+.018*b),.003,'SleeveBand')
  spanner(ar,'ink',(-.094,-.01,-.097),(-.094,0,-.08),.003,'SleeveBand')
  spanner(ar,'ink',(-.094,.01,-.097),(-.094,0,-.08),.003,'SleeveBand')
 # Side-swept cloth ties with gold tips
 stream=joint(head,'Knot'+('L' if i<0 else 'R'),(i*.042,-.13,.168))
 for j in range(15):
  def side(t,l):
   return (i*(.061*t+.028*sin(2.6*t))+l*.021*(1.-t*.31),-t*(.548+i*.073),.074*sin(4*t+i*.51)-.115*t-.006*l)
  a=j/15;b=(j+1)/15
  fabric(stream,'band' if j not in (12,13) else ('trim' if j==12 else 'brass'),[side(a,-1),side(a,1),side(b,1),side(b,-1)]).name="Vow"
# A large sealed roll on a woven harness across the back
roll=joint(body,'TravelRoll',(0,-.218,.228))
roll.rotation_euler[1]=-.72
for z1,z2,c,r in [(-.325,.325,'trim',.086),(-.353,-.307,'ink',.093),(.307,.353,'ink',.093),(-.337,-.321,'brass',.096),(.321,.337,'brass',.096),(-.07,.07,'accent',.09),(-.064,-.057,'brass',.091),(.057,.064,'brass',.091)]:
 spanner(roll,c,(0,0,z1),(0,0,z2),r,"RoadScroll")
for i in [-1,1]:
 for r,height,c in [(.068,.367,'wood'),(.059,.369,'trim'),(.041,.37,'brass'),(.024,.394,'ink')]:
  spanner(roll,c,(0,0,.353*i),(0,0,height*i),r,'RoadScroll')
 ring(roll,'band',i*.187,.094,.094,.042,0,'RoadScroll')
for j in range(4):
 a=j*pi*.5
 b=a+pi*.5
 spanner(roll,'brass',(.04*cos(a),-.091,.04*sin(a)),(.04*cos(b),-.091,.04*sin(b)),.004,'RoadScroll')
# Prayer beads with a carved pendant and free tassel.
for j in range(33):
 a=2*pi*j/33
 front=max(0,cos(a))
 p=(.167*sin(a),.007+.143*cos(a)+.025*front,.491-.169*front**2)
 bead(body,'brass' if j%5==0 else 'wood',p,.015 if j%5==0 else .018,'Mala')
loops(body,'brass',(0,.183,.284),.031,0,.034,.006,'Mala')
bead(body,'accent',(0,.183,.284),.019,'Mala')
for j in range(6):
 x=(j-2.5)*.0046
 streak(body,'accent',[(0,.184,.259),(x,.177,.227),(x*1.62,.175,.193+.004*cos(j))],[.005,.004,.002],'Mala')
# A shorter curved twin set and a long moon-bladed spear. The rig carries them as a unit.
for i in [-1,1]:
 def diag(z):return (i*.81*z,-.19+.037*i,z+.21)
 spanner(body,'band',diag(-.356),diag(.25),.027,'Crossed')
 spanner(body,'brass',diag(.25),diag(.27),.059,'Crossed')
 spanner(body,'ink',diag(.27),diag(.425),.019,'Crossed')
 for j in range(6):spanner(body,'trim',diag(.271+j*.027),diag(.279+j*.027),.021,'Crossed')
 for a in [-.356,-.302,.02,.22,.426]:spanner(body,'brass',diag(a),diag(a+.012),.029,'Crossed')
pole=joint(body,"PoleRack",(0,-.174,.159))
pole.rotation_euler[1]=.476
spanner(pole,'wood',(0,0,-.988),(0,0,.72),.019,'Glaive')
for j in range(7):
 ring(pole,'trim',.505+j*.025,.023,.023,.014,0,'Glaive')
for i in [-1,1]:
 ring(pole,'brass',.69*i,.031,.031,.071,0,'Glaive')
 ring(pole,'brass',.727*i,.038,.038,.018,0,'Glaive')
spanner(pole,'brass',(0,0,-.994),(0,0,-1.051),.028,'Glaive',.04)
form(pole,'blade',[(.713,0,0,.014,.014),(.79,0,0,.067,.018),(.865,.03,0,.056,.014),(.982,.054,0,.026,.008),(1.095,.019,0,.0001,.0001)],8,'Glaive')
streak(pole,'ink',[(0,-.019,.72),(.018,-.019,.829),(.05,-.008,.937),(.019,-.001,1.08)],[.006,.008,.004,.0001],"Glaive")
for j in range(4):
 x=.026*j
 streak(pole,'accent',[(0,0,.718),(-.068,.011,.685),(-.204+x,.019,.585),(-.214+x,.019,.427+.014*j)],[.008,.026,.016,.001],'Glaive')
# Feet with an instep, heel, two straps and toe box, or high stitched shin guards.
for i,side in [(-1,'L'),(1,'R')]:
 shin=bpy.data.objects['Shin'+side]
 feet=[(-.456,0,.054,.064,.135),(-.447,0,.056,.071,.142),(-.43,0,.055,.072,.143),(-.414,0,.052,.066,.136),(-.394,0,.039,.061,.118),(-.38,0,.017,.056,.091),(-.356,0,0,.051,.068),(-.326,0,0,.049,.062)]
 form(shin,'band',feet,32,'ShoeBase')
 form(shin,'ink',[(-.464,0,.051,.062,.133),(-.456,0,.054,.069,.14),(-.439,0,.055,.072,.143),(-.432,0,.055,.071,.143)],32,'ShoeSole')
 form(shin,'skin',[(-.434,0,.046,.054,.106),(-.414,0,.051,.056,.116),(-.394,0,.021,.051,.086),(-.366,0,0,.047,.061)],26,'Sandal')
 for j in range(5):
  x=i*(j*.0225-.043)
  part(shin,'skin',(x,.16-j*.004,-.415),(.014-j*.0007,.036,.018-j*.0011),'orb',name='Sandal')
 for j in range(2):
  vs=[];fs=[]
  for k in range(21):
   a=pi*k/20
   for z in (0,1):vs.append((.069*cos(a),.108-.082*j+.049*z,-.437+.057*sin(a)+.027*j))
   if k:fs.append((2*k-2,2*k-1,2*k+1,2*k))
  mesh(shin,'band',vs,fs,'Sandal')
 ring(shin,'band',-.344,.056,.073,.053,0,'Sandal')
 form(shin,'band',[(-.37,0,0,.054,.073),(-.286,0,0,.053,.066),(-.172,0,0,.069,.083),(-.126,0,0,.078,.091)],24,'Greave')
 for z,r,depth in [(-.132,.081,.094),(-.304,.058,.071),(-.331,.058,.071)]:
  ring(shin,'brass',z,r,depth,.012,0,'Greave')
 for j in range(5):
  z=-.157-j*.029
  y=.092-j*.005
  width=.044-.005*j*.5
  for k in [-1,1]:
   spanner(shin,'trim',(width*k,y-.013,z),(0,y,z-.017),.004,'Greave')
 for j in range(3):
  z=-.357-j*.015
  y=[.079,.112,.154][j]
  streak(shin,'trim',[(-.047,y-.012,z-.02),(0,y,z-.007),(.047,y-.012,z-.02)],[.005,.004,.005],'Laces')


 for z,w,d,c in [(-.351,.057,.075,'lacquer'),(-.346,.058,.076,'brass')]:
  ring(shin,c,z,w,d,.019 if c=='lacquer' else .004,0,'ShoeBase')
 ring(shin,'seam',-.433,.073,.144,.006,.055,'ShoeSole')
for side in [-1,1]:
 arm=bpy.data.objects['Arm'+('L' if side<0 else 'R')]
 for row in range(2):
  z=-.158+.047*row
  form(arm,'band',[(z,0,0,.088,.103),(z+.026,0,0,.084,.101),(z+.053,0,0,.081,.099)],24,'FlapSleeve')
  ring(arm,'gold' if row else 'accent',z,.089,.104,.007,0,'FlapBorder')
  for j in range(5):
   a=j*pi/4
   part(arm,'gold',(side*.086*sin(a),.101*cos(a),z+.02),(.004,.004,.004),'orb',name='FlapStud')
 for j in range(2):
  pts=[(0,.154-j*.006,.428+j*.037),(side*.075,.138-j*.006,.443+j*.029),(side*.124,.093,.448+j*.028),(side*.15,.008,.454+j*.026),(side*.108,-.103,.46+j*.024)]
  streak(body,'silkred' if j else 'gold',pts,[.002,.003,.003,.003,.001],'ScarfEdge')
 for j in range(3):
  z=.178+j*.077
  streak(body,'seam',[(side*.061,.133+j*.01,z),(side*.107,.115+j*.006,z+.016),(side*.134,.091,z+.048)],[.0001,.004,.0002],'FlapDart')
for y,w,c in [(.161,.031,'lacquer'),(.165,.024,'brass'),(.168,.018,'band')]:
 part(body,c,(0,y,.443),(w,.004,w),'box',(0,.785,0),'ScarfPin')
part(body,'gold',(0,.173,.443),(.008,.003,.008),'orb',name='ScarfPin')
# Split blade-like locks with a raised ridge and a small painted highlight.
def lock(name,path,width,shine=True):
 rows=curve([(*p,r) for p,r in zip(path,width)],3)
 verts=[];faces=[]
 for j,row in enumerate(rows):
  p=row.xyz
  tang=(rows[min(j+1,len(rows)-1)].xyz-rows[max(0,j-1)].xyz).normalized()
  across=Vector((tang.z,0,-tang.x)).normalized()
  w=max(.00008,row.w)
  verts.extend([p-w*across,p+Vector((0,w*.55,0))+across*w*.12,p+w*across,p-Vector((0,w*.49,0))])
  if j:
   for q in range(4):
    a=j*4+q;b=j*4+(q+1)%4
    faces.append((a-4,b-4,b,a))
 mesh(head,'hair',verts,faces,name)
 if shine:
  idx=len(rows)//2
  def ridge(a,v):
   return verts[4*a+1].lerp(verts[4*a+2],v)+Vector((0,.0011,0))
  v=[];f=[]
  for j,(a,b) in enumerate([(0,.01),(.01,.27),(.02,.52),(.08,.31),(.13,.21),(.18,.19)]):
   v.extend([ridge(idx-3+j,a),ridge(idx-3+j,b)])
   if j:f.append((2*j-2,2*j-1,2*j+1,2*j))
  mesh(head,'rim',v,f,name+'Edge')
for side in [-1,1]:
 for j in range(3):
  x=side*(.092+.021*j)
  lock('KiteFringe',[(x*.12,.071,.305),(x*.72,.126-j*.013,.267),(x,.15-j*.018,.21),(x+side*.013,.123-j*.022,.121-.027*j)],[.021,.034,.017,.0001])
  lock('SunFringe',[(x*.18,.074,.259),(x*.6,.104,.305),(x,.103,.33),(x*1.41,.054,.358-.026*j)],[.014,.042,.024,.0001])
  lock('NightFringe',[(side*.017,.092,.271),(x*.68,.131-j*.013,.234),(x,.126-j*.013,.141),(x*1.17,.111-j*.014,.041),(x*1.04,.105-j*.011,-.078-j*.045)],[.02,.024,.014,.011,.0001])
 for j in range(3):
  lock('KiteWing',[(side*.044,-.056,.269),(side*.117,-.049,.239-.027*j),(side*.152,-.048,.221-.041*j),(side*(.22-.011*j),-.091,.232-.055*j)],[.035,.037,.021,.0001],False)
 lock('OldLocksFringe',[(side*.04,.087,.294),(side*.095,.131,.236),(side*.118,.109,.149),(side*.103,.098,.035)],[.025,.026,.015,.0001])
 lock('KiteSilk',[(side*.01,.102,.299),(side*.037,.148,.255),(side*.057,.161,.217),(side*.069,.15,.167+side*.017)],[.009,.019,.012,.00008])
 lock('KiteSilkSide',[(side*.055,.12,.267),(side*.102,.148,.213),(side*.113,.129,.15),(side*.103,.105,.067+side*.014)],[.014,.02,.012,.0001])
 lock('SunRay',[(side*.018,.084,.307),(side*.052,.139,.264),(side*.081,.153,.224),(side*.089,.144,.139+side*.015)],[.008,.026,.014,.0001])
 lock('NightStrand',[(side*.006,.105,.282),(side*.04,.153,.236),(side*.071,.155,.188),(side*.097,.132,.122),(side*.106,.125,.02+side*.034)],[.009,.016,.012,.008,.0001])
 lock('OldLocksSilk',[(side*.063,.118,.279),(side*.082,.153,.224),(side*.104,.136,.165),(side*.098,.115,.09+side*.015)],[.012,.02,.009,.0001])
 lock('KitePoint',[(side*.008,.088,.305),(side*.042,.139,.264),(side*.057,.153,.227),(side*.064,.14,.18+.013*side)],[.02,.024,.014,.0001])
 lock('KiteBlade',[(side*.04,.088,.29),(side*.079,.132,.247),(side*.083,.138,.202),(side*.094,.118,.147+.008*side)],[.019,.021,.011,.0001],False)
 lock('NightBlade',[(side*.01,.102,.282),(side*.052,.144,.226),(side*.074,.133,.167),(side*.081,.115,.107+side*.012)],[.018,.017,.007,.0001])
 lock('OldLocksTip',[(side*.006,.09,.305),(side*.033,.139,.247),(side*.048,.152,.205),(side*.055,.146,.155+.018*side)],[.018,.023,.011,.0001])
 lock('SunEdge',[(side*.018,.082,.303),(side*.065,.093,.347),(side*.108,.094,.36),(side*.149,.069,.389)],[.021,.028,.021,.0001])
 # Sleeve insignia, split shoulder mantle and bound cuffs.
 arm=bpy.data.objects['Arm'+('L' if side<0 else 'R')]
 for z,c,w in [(-.229,'lacquer',.027),(-.205,'gold',.005),(-.193,'seam',.005)]:
  ring(arm,c,z,.112,.117,w,0,'ReedBinding')
 for j in range(2):
  z=-.121+j*.041
  form(arm,'band' if j else 'lacquer',[(z,0,0,.11,.122),(z+.026,0,0,.103,.119),(z+.065,-side*.006,0,.1,.111)],28,'ReedGuard')
  ring(arm,'brass',z,.111,.123,.006,0,'ReedGuard')
 form(arm,'lacquer',[(-.044,0,0,.109,.123),(.008,-side*.002,0,.104,.113),(.052,-side*.014,0,.086,.093),(.078,-side*.024,0,.058,.056),(.084,-side*.03,0,.025,.027)],32,'ReedGuard')
 for z in [-.04,-.026]:ring(arm,'accent' if z<-.035 else 'gold',z,.111,.124,.006,0,'ReedGuard')
 for q in range(8):
  a=q*pi/4
  part(arm,'brass',(.111*sin(a),.124*cos(a),-.068),(.006,.006,.006),'orb',name='ReedRivet')
 for x,r,c in [(.107,.036,'brass'),(.109,.031,'band'),(.111,.022,'accent')]:
  vs=[(side*x,r*cos(a*pi/12),-.008+r*sin(a*pi/12)) for a in range(24)]
  mesh(arm,c,vs,[tuple(range(24))],'ReedSeal')
  if c=='brass':
   vs.extend([(side*.084,v[1],v[2]) for v in vs[:24]])
   mesh(arm,'band',vs,[(j,(j+1)%24,(j+1)%24+24,j+24) for j in range(24)],'ReedSeal')
 mesh(arm,'gold',[(side*.113,x,z-.008) for x,z in [(0,.026),(.012,0),(0,-.026),(-.012,0)]],[(0,1,2,3)],'ReedSeal')
 # Seen from the third-person camera: tied shoulder cord and enamel crest.
 for q in range(3):
  pts=[(side*.034,-.138,.393-q*.009),(side*.111,-.145,.386-q*.011),(side*.186,-.089,.413-q*.013)]
  streak(body,'brass' if q==1 else 'accent',pts,[.004,.005,.004],'ReedBraid')
for j,(rad,c) in enumerate([(.078,'band'),(.066,'brass'),(.055,'ink'),(.032,'accent')]):
 pts=[(rad*cos(i*pi/2),-.153-.001*j,.31+rad*sin(i*pi/2)) for i in range(4)]
 mesh(body,c,pts,[(0,1,2,3)],'ReedMedal')
# Guards on both wrists. The cords and clasp move with the forearm.
for i,n in [(-1,'L'),(1,'R')]:
 fore=bpy.data.objects['Hand'+n]
 for z,r,d in [(-.054,.071,.078),(-.212,.055,.061)]:
  ring(fore,'lacquer',z,r,d,.026,0,'Bracer')
  ring(fore,'gold',z-.008,r+.001,d+.001,.004,0,'Bracer')
 for j in range(3):
  z=-.102-j*.038
  streak(fore,'brass',[(i*.062,-.031,z+.015),(i*.073,.002,z),(i*.062,.03,z+.015)],[.0004,.003,.0004],'Bracer')
  ring(fore,'band',z,.068-j*.005,.074-j*.005,.008,0,'BracerBand')
 for j in range(2):
  ring(bpy.data.objects['Shin'+n],'lacquer',-.093-.164*j,.075-.013*j,.088-.018*j,.027,0,'LegBind')
  ring(bpy.data.objects['Shin'+n],'gold',-.098-.164*j,.076-.013*j,.089-.018*j,.005,0,'LegBind')
 # Layered short haori with diagonal lining on the travelling outfits.
 for j in range(4):
  u=j*.25;v=u+.25
  def tab(t,h):
   return (i*(.046+.119*t+.074*h),.149-.055*t+.058*h-.035*t*h,.064-h*(.329-.066*t))
  fabric(body,'band',[tab(u,0),tab(v,0),tab(v,1),tab(u,1)]).name='FlapOuter'
  for lo,hi,c in [(.74,.78,'brass'),(.84,.966,'accent')]:
   fabric(body,c,[Vector(tab(t,h))+Vector((0,.002,0)) for t,h in [(u,lo),(v,lo),(v,hi),(u,hi)]]).name='FlapOuter'
for obj in list(bpy.data.objects):
 if obj.type=='MESH':
  for polygon in obj.data.polygons:polygon.use_smooth=True
# Weld static accessories by joint and material; preserve editable articulation
bpy.context.view_layer.update()
for ob in [a for a in bpy.data.objects if a.type=='EMPTY']:
 if ob.type!='EMPTY':continue
 sets={}
 for obj in list(ob.children):
  if obj.type!='MESH':continue
  prefix=obj.name.split('.')[0]
  sets.setdefault((prefix,obj.data.materials[0].name),[]).append(obj)
 for (prefix,mat),obs in sets.items():
  if len(obs)<2:continue
  vs=[];fs=[]
  for obj in obs:
   start=len(vs)
   vs.extend([obj.matrix_local @ v.co for v in obj.data.vertices])
   fs.extend([tuple(start+i for i in f.vertices) for f in obj.data.polygons])
   bpy.data.objects.remove(obj,do_unlink=True)
  result=mesh(ob,mat,vs,fs,prefix)
  for face in result.data.polygons:face.use_smooth=True
# Shape keys are baked as alternate lid pieces for the character selector.
for ob in list(lid.children):
 if not ob.name.startswith(('LidSurface','IrisDot')):continue
 for tag,amount,slant in [('Quiet',.756,.041),('Flare',1.115,-.058)]:
  alt=ob.copy();alt.data=ob.data.copy()
  bpy.context.collection.objects.link(alt)
  alt.name=ob.name.split('.')[0]+tag
  for v in alt.data.vertices:
   z=v.co.z+alt.location.z
   x=abs(v.co.x)
   change=z*(amount-1)+slant*(x-.047)
   if tag=='Quiet' and (alt.data.materials[0].name in ('glint','pupil','irisLow') or alt.name.startswith('IrisDot')):
    change=z*(-.085)+slant*(x-.047)
   v.co.z+=change
   v.co.y+=min(1,max(0,(x-.042)/.036))*(cheek(x,z+.098+change)-cheek(x,z+.098))
  alt.data.update()
# Export the neutral rig. The editable Blender file keeps all alternate meshes and the performance timeline.
bpy.ops.export_scene.gltf(filepath=out+'/Project/Shinobi.glb',export_format='GLB',export_animations=False)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=out+'/Neutral.blend')
