import bpy,math,os
from mathutils import Vector
D=bpy.data
sc=bpy.context.scene
cam=sc.camera
sc.render.resolution_x=sc.render.resolution_y=272
sc.cycles.samples=6
sc.world.color=(.31,.45,.56)
styles=('Raven','Bun','Maple','Swift','Sun','Night','Kite')
dest=os.path.join(os.path.dirname(os.path.abspath(__file__)),'Project','faces')
for j,style in enumerate(styles):
 for ob in D.objects:
  if ob.type!='MESH':continue
  name=ob.name.split('.')[0]
  if name.startswith(styles):ob.hide_render=not name.startswith(style)
  if name.startswith('OldLocks'):ob.hide_render=j>=4
  if name.startswith(('RavenLight','IrisDot','SwordGrip','Scabbard')):ob.hide_render=True
  ob.hide_set(ob.hide_render)
 angle=[.39,1.14,-.96,.79,-.35,.35,-.48][j]
 cam.data.ortho_scale=[.59,.63,.63,.64,.65,.56,.58][j]
 focus=D.objects['Head'].matrix_world @ Vector((0,-.045 if j in (1,2,3) else 0,.116 if j in (2,5) else .168))
 cam.location=focus+Vector((math.sin(angle),math.cos(angle),.07))
 cam.rotation_euler=(focus-cam.location).to_track_quat('-Z','Y').to_euler()
 sc.render.filepath=os.path.join(dest,'hair%d.png'%j)
 bpy.ops.render.render(write_still=True)
