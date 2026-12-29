import bpy,bmesh,math,sys
from pathlib import Path
from mathutils import Vector,Matrix
from collections import defaultdict
root=Path(__file__).parent
sys.path.insert(0,str(root/'Roblox'))
import types
fake=types.ModuleType('import_data')
fake.write=lambda *a:None
fake.lua=str
sys.modules['import_data']=fake
import scenery
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
prims={}
for i in range(3):
 bm=bmesh.new()
 if i==0:bmesh.ops.create_icosphere(bm,subdivisions=2,radius=.5)
 if i==1:bmesh.ops.create_cube(bm,size=1)
 if i==2:
  bmesh.ops.create_cone(bm,cap_ends=True,segments=16,radius1=.5,radius2=.5,depth=1)
  bm.transform(Matrix.Rotation(math.pi/2,4,'Y'))
 bm.verts.index_update()
 prims[i]=([v.co.copy() for v in bm.verts],[[v.index for v in f.verts] for f in bm.faces])
 bm.free()
data=defaultdict(lambda:([],[]))
def part(folder,name,pos,size,col,material=272,yaw=0.,pitch=0.,roll=0.,shape=1,opacity=1,**kw):
 if not str(folder).startswith('10 •') or material!=896:return
 global section
 if name=='Материнская порода':section+=1
 if name=='Основание станции':section=0
 if name=='Слой':
  size=(size[0]*1.36,size[1]*.83,size[2]*.74)
 if name=='Переносица':size=(1.68,5.55,2.38)
 if name=='Скула':size=(5.4,4.7,1.71)
 if name=='Глазница':return
 if name=='Веко':size=(3.47,.38,.53)
 if name=='Надбровье':size=(5.7,1.42,1.82)
 col,k=section,0
 v,f=data[section,0]
 pts,faces=prims[shape]
 off=len(v)
 m=Matrix.Translation(Vector(pos))@Matrix.Rotation(yaw,4,'Y')@Matrix.Rotation(pitch,4,'X')@Matrix.Rotation(roll,4,'Z')@Matrix.Diagonal(Vector((*size,1)))
 for p in pts:
  x,y,z=m@p
  v.append((x,-z,y))
 f.extend([tuple(off+j for j in face) for face in faces])
section=0
scenery.make(None,part,lambda *a:a[-1])
import struct
from mathutils import noise
noise.seed_set(93)
verts=[];faces=[]
for (section,k),(v,f) in sorted(data.items()):
 mesh=bpy.data.meshes.new('Rock')
 mesh.from_pydata(v,[],f)
 ob=bpy.data.objects.new('Cliff' if not section else 'Sage'+str(section),mesh)
 sc.collection.objects.link(ob)
 bpy.context.view_layer.objects.active=ob
 mesh.remesh_voxel_size=.161 if section else .53
 bpy.ops.object.voxel_remesh()
 def mod(ty,**kw):
  m=ob.modifiers.new(ty,ty)
  for key,val in kw.items():setattr(m,key,val)
  bpy.ops.object.modifier_apply(modifier=m.name)
 mod('SMOOTH',factor=.89,iterations=5 if section else 3)
 normals=[v.normal.copy() for v in ob.data.vertices]
 for v in ob.data.vertices:
  p=v.co.copy()
  x,y,z=p
  n=noise.noise(Vector((x*.28,y*.29,z*1.35)))
  b=noise.noise(Vector((x*.79,y*.87,z*2.7)))
  w=.08 if section and y<70 else .22 if section else .82
  p+=normals[v.index]*(w*(n+.36*b))
  if section and y<72:
   cx,cz=[(-38,34),(-20,25),(0,39),(19,24),(36,33)][section-1]
   u=abs(x-cx)
   eye=math.exp(-((u-2.65)/1.8)**4-((z-cz-.08-.14*(u-2.65))/.46)**2)
   mouth=math.exp(-(u/1.94)**4-((z-cz+4.4)/.22)**2)
   p.y+=.61*eye+.24*mouth
  v.co=p
 mod('TRIANGULATE')
 target=2260 if section else 7950
 mod('DECIMATE',ratio=min(1,target/len(ob.data.polygons)),use_collapse_triangulate=True)
 mod('TRIANGULATE')
 mesh=ob.data
 mesh.update()
 off=len(verts)
 for v in mesh.vertices:
  x,y,z=v.co
  f=noise.noise(Vector((x*.13,y*.21,z*.64)))
  value=.76+.13*f+.09*math.sin(3*z+.3*x)+.12*v.normal.z+(.055 if section else 0)
  shade=max(0,min(31,round(value*31)))
  verts.append((round(x*100),round(z*100),round(-y*100),shade))
 for p in mesh.polygons:faces.append(tuple(off+i for i in p.vertices))
 print(section,len(mesh.polygons),flush=True)
assert len(faces)<20000
out=root/'Project'/'Relief.bin'
out.write_bytes(struct.pack('<II',len(verts),len(faces))+b''.join(struct.pack('<hhhB',*v) for v in verts)+b''.join(struct.pack('<HHH',*f) for f in faces))
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/'Relief.blend'))
