"""Blender background tool to build lower-cost wardrobe meshes from the original GLB.
Collapse one material at a time, retaining authored tangent normals by proximity.
Run via pack_art.py mesh, with BLENDER set to the executable path.
"""
import bpy,json,sys
from mathutils import Vector,kdtree
from pathlib import Path
src,dst=map(Path,sys.argv[-2:])
jobs=json.loads(src.read_text())
bpy.ops.wm.read_factory_settings(use_empty=True)
scn=bpy.context.scene
def transform(rec,amount):
 name,material,verts,faces=rec
 n=len(faces)
 if n<=42:return [verts,faces]
 ratio=.18
 if n>480:ratio=.135
 if name.startswith(('Mouth','Nose','LidShut','Beard','IrisDot')):ratio=.122
 if name in ('Jaw',):ratio=.223
 if name in ('Kite','OldLocks','Wrap','PeakLine','ReedSeam','ReedHem'):ratio=.105
 if name in ('LidSurface',):ratio=.59
 if material in ('armour','sickle','feather','bronze'):ratio=.42
 if n<190:ratio=.36
 if n<=86:ratio=.51
 # Preserve thin bands, overlays and open fabric panels. Collapsing disjoint
 # quads creates holes, and reducing a raised cuff makes it cut into its sleeve.
 if name in ("ReedCoat","PeakCollar","Flap","Panel","Sheet") or len(verts)>=n*.84:
  return [verts,faces]
 ratio=max(36/n,min(1,ratio*amount))
 if name in ("LidSurface","IrisDot0","IrisDot1","IrisDot2"):ratio=max(ratio,.53*amount)
 if name=="Jaw":ratio=max(ratio,.27*amount)
 if name in ("Laces","ShoeSole","ReedCuff","Greave","Trouser","ShoeBase","ReedSleeve","ReedHem","ReedSeam","PeakLine"):
  ratio=max(ratio,.38 if amount>.7 else .12)
 if name=="Part":
  ratio=max(ratio,(.82 if material in ("trim","accent","band","ink") else .37)*max(.35,amount))
 if amount>.7 and name.startswith(('LidSurface','KiteSilk','NightStrand','OldLocksSilk','SunRay','KitePoint','KiteBlade','NightBlade','SunEdge','OldLocksTip','Mouth','NoseShade','NightMark')):ratio=1
 if name in ('ReedGuard','ReedSeal','ReedBinding','Obi','ObiClasp','Bracer','LegBind','ReedCuff','Satchel'):ratio=max(ratio,.56*amount)
 if material=="hair":ratio=max(ratio,.46*amount)
 if material=="rim":ratio=1
 if ratio>=1:return [verts,faces]
 pts=[v[:3] for v in verts]
 data=bpy.data.meshes.new(name)
 data.from_pydata(pts,[],faces)
 data.update()
 obj=bpy.data.objects.new(name,data)
 scn.collection.objects.link(obj)
 mod=obj.modifiers.new(name='Valley LOD',type='DECIMATE')
 mod.decimate_type='COLLAPSE'
 mod.use_collapse_triangulate=True
 mod.ratio=ratio
 dg=bpy.context.evaluated_depsgraph_get()
 target=obj.evaluated_get(dg)
 mesh=target.to_mesh()
 tree=kdtree.KDTree(len(verts))
 for i,x in enumerate(pts):tree.insert(x,i)
 tree.balance()
 xyz=[]
 for v in mesh.vertices:
  nn=Vector()
  for a,index,d in tree.find_n(v.co,3):
   nor=Vector(verts[index][3:])
   nn+=nor/(1.e-10+d*d)
  if nn.length>0:nn.normalize()
  else:nn=v.normal
  xyz.append(list(v.co)+list(nn))
 tri=[list(t.vertices) for t in mesh.loop_triangles]
 target.to_mesh_clear()
 bpy.data.objects.remove(obj,do_unlink=True)
 bpy.data.meshes.remove(data)
 if len(tri)<3:return [verts,faces]
 return [xyz,tri]
groups=[]
for amount in [1.0,.33]:
 results=[transform(rec,amount) for rec in jobs]
 print('Detail',amount,'tris',sum(len(row[1]) for row in results))
 groups.append(results)
dst.write_text(json.dumps(groups,separators=(',',':')))
