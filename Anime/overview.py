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
 if str(folder).startswith("10 •") and material==896:return
 if opacity<.45 or pos[2]>130 or pos[2]<-145:return
 v,f=data[col,shape]
 pts,faces=prims[shape]
 off=len(v)
 m=Matrix.Translation(Vector(pos))@Matrix.Rotation(yaw,4,'Y')@Matrix.Rotation(pitch,4,'X')@Matrix.Rotation(roll,4,'Z')@Matrix.Diagonal(Vector((*size,1)))
 for p in pts:
  x,y,z=m@p
  v.append((x,-z,y))
 f.extend([tuple(off+j for j in face) for face in faces])
scenery.make(None,part,lambda *a:a[-1])
for (col,k),(v,f) in data.items():
 mesh=bpy.data.meshes.new(col)
 mesh.from_pydata(v,[],f)
 ob=bpy.data.objects.new(col,mesh)
 sc.collection.objects.link(ob)
 mat=bpy.data.materials.new(col)
 mat.diffuse_color=(*(pow(int(col[i:i+2],16)/255,2.2) for i in [0,2,4]),1)
 mat.roughness=1
 mesh.materials.append(mat)
 if k==0:
  for p in mesh.polygons:p.use_smooth=True
import struct
raw=(root/'Project'/'Relief.bin').read_bytes()
nv,nf=struct.unpack_from('<II',raw)
rows=list(struct.iter_unpack('<hhhB',raw[8:8+nv*7]))
tris=list(struct.iter_unpack('<HHH',raw[8+nv*7:]))
mesh=bpy.data.meshes.new('Ridge')
mesh.from_pydata([(x*.01,-z*.01,y*.01) for x,y,z,c in rows],[],tris)
ob=bpy.data.objects.new('Ridge',mesh)
sc.collection.objects.link(ob)
for i in range(32):
 mat=bpy.data.materials.new('Layer')
 mat.diffuse_color=(*(pow((a+b*i/31)/255,2.2) for a,b in [(116,134),(47,133),(31,86)]),1)
 mat.roughness=1
 mesh.materials.append(mat)
for p in mesh.polygons:p.material_index=round(sum(rows[i][-1] for i in p.vertices)/3)
sc.render.engine='CYCLES'
sc.cycles.samples=2
sc.cycles.max_bounces=1
sc.cycles.use_denoising=True
sc.render.resolution_x=1100
sc.render.resolution_y=620
sc.render.resolution_percentage=100
sc.world=bpy.data.worlds.new('Sky')
sc.world.color=(.42,.66,1)
sc.view_settings.view_transform='AgX'
sc.view_settings.look='AgX - Medium High Contrast'
bpy.ops.object.light_add(type='SUN')
sun=bpy.context.object
sun.data.energy=4
sun.data.angle=.09
sun.rotation_euler=(.78,-.66,.08)
bpy.ops.object.camera_add()
cam=sc.camera=bpy.context.object
cam.data.clip_end=650
for name,at,target,lens in [('Panorama',(3,-56,19),(0,37,19),28),('Lane',(2,-8,2.2),(10,9,3),23),('Ridge',(16,35,26),(0,77,32),32)]:
 cam.location=at
 cam.rotation_euler=(Vector(target)-Vector(at)).to_track_quat('-Z','Y').to_euler()
 cam.data.lens=lens
 sc.render.filepath=str(root/(name+'Light.jpg'))
 sc.render.image_settings.file_format='JPEG'
 bpy.ops.render.render(write_still=True)
