import bpy,math,os
from mathutils import Vector
D=bpy.data
sc=bpy.context.scene
out=os.path.dirname(os.path.abspath(__file__))
sc.render.engine="CYCLES"
sc.cycles.samples=5
sc.cycles.use_denoising=False
sc.render.resolution_x=960
sc.render.resolution_y=920
sc.render.resolution_percentage=100
sc.view_settings.view_transform="Standard"
sc.world=D.worlds.new("Sky")
sc.world.color=(.19,.33,.48)
cam=D.objects.new("Portrait",D.cameras.new("Portrait"))
sc.collection.objects.link(cam)
sc.camera=cam
cam.data.type="ORTHO"
cam.data.ortho_scale=.475
cam.data.clip_start=.01
def rgb(h):return tuple((int(h[i:i+2],16)/255)**2.2 for i in [0,2,4])
def paint(m,c):
 m.diffuse_color=(*c,1)
 m.use_nodes=True
 t=m.node_tree;t.nodes.clear()
 def add(typ,x):
  a=t.nodes.new("ShaderNode"+typ);a.location=(x,0);return a
 geom=add("NewGeometry",-900)
 dot=add("VectorMath",-645)
 dot.operation='DOT_PRODUCT'
 t.links.new(geom.outputs['Normal'],dot.inputs[0])
 dot.inputs[1].default_value=(-.69,.55,.47)
 ramp=add('ValToRGB',-400)
 t.links.new(dot.outputs[1],ramp.inputs[0])
 r=ramp.color_ramp;r.interpolation='CONSTANT'
 r.elements[1].position=.125
 r.elements[1].color=(*c,1)
 scale=(.79,.56,.58) if m.name=='skin' else (.52,.56,.67)
 if m.name in ('iris','line','glint','lash','blush','lidshadow','pupil','ivory','irisLow','shade','rim','crease'):scale=(1,1,1)
 r.elements[0].color=(*(x*y for x,y in zip(c,scale)),1)
 e=add('Emission',-70)
 t.links.new(ramp.outputs[0],e.inputs[0])
 t.links.new(e.outputs[0],add("OutputMaterial",170).inputs[0])
colors=dict(hair='223454',skin='ffe3cc',iris='cc3442',irisLow='ff7254',rim='465d82',band='1b2944',ivory='fffaff',cloth='f0f7ff')
for m in list(D.materials):
 paint(m,rgb(colors[m.name]) if m.name in colors else m.diffuse_color[:3])
def view(style,angle,name):
 for ob in D.objects:
  if ob.type!='MESH':continue
  hidden=ob.name.startswith(('OldLocks','Vow','RoadScroll','Mala','Sandal','Greave','Glaive','Whisker','LidShut','Beard','Shelf','Crossed','SleeveBand','Swift','Bun','Raven','Maple','Mask','Frost','Trail','Pearl','Cheek','Mouth1','Mouth0','Nose1','Nose2','NoseShade1','NoseShade2','Flap','Scarf')+tuple(s for s in ('Kite','Night','Sun') if s!=style)) or ob.parent.name in ('Ribbon0','Ribbon2')
  if ob.name.startswith(('TrouserSlim','TrouserWide','TrouserField','SlimTape','WideTie','FieldBag','FieldBelt','Hood','WrapShirt')):hidden=True
  if ob.parent==D.objects['Lids']:
   variant='Quiet' if 'Quiet' in ob.name else 'Flare' if 'Flare' in ob.name else 'Base'
   hidden=variant!={'Night':'Quiet','Sun':'Flare','Kite':'Base'}[style]
  if style=='Sun' and ob.name.startswith('IrisDot'):hidden=True
  if style=='Night' and ob.name.startswith('Mouth'):hidden=not ob.name.startswith('Mouth0')
  if style=='Sun' and ob.name.startswith('Nose'):hidden=not ob.name.startswith(('NoseShade1','Nose1'))
  ob.hide_render=hidden;ob.hide_set(hidden)
  if ob.name.startswith('Trouser'):
   ob.data.materials[0]=D.materials['band']
  if ob.name.startswith('PeakCollar'):ob.data.materials[0]=D.materials['cloth']
 if style=='Night':
  paint(D.materials['cloth'],rgb('3b495d'))
  paint(D.materials['hair'],rgb('192b42'))
 if style=='Sun':
  paint(D.materials['hair'],rgb('ffcc38'))
  paint(D.materials['rim'],rgb('fff1a0'))
  paint(D.materials['cloth'],rgb('932822'))
  paint(D.materials['iris'],rgb('8556b2'))
  paint(D.materials['irisLow'],rgb('ffecab'))
 bpy.context.view_layer.update()
 focus=D.objects['Head'].matrix_world @ Vector((0,.03,.13))
 cam.data.ortho_scale=.62 if style=='Sun' else .47
 cam.location=focus+Vector((math.sin(angle),math.cos(angle),.059))
 cam.rotation_euler=(focus-cam.location).to_track_quat('-Z','Y').to_euler()
 sc.render.filepath=out+'/'+name+'.png'
 bpy.ops.render.render(write_still=True)
 if name=='Sei':
  bpy.context.preferences.filepaths.save_version=0
  bpy.ops.wm.save_as_mainfile(filepath=out+'/Portrait.blend')
if not os.path.exists(out+'/Project/faces'):os.makedirs(out+'/Project/faces')
if '--cards' not in __import__('sys').argv:
 view('Kite',0,'Sei')
 view('Kite',.63,'Turn')
 view('Night',-.27,'Reina')
 view('Sun',.2,'Sun')
# Regenerate all six in-game selection thumbnails from the same 3D assets.
sc.render.resolution_x=sc.render.resolution_y=480
sc.cycles.samples=6
for j,(style,hair,cloth,skin,band,iris,mouth,nose) in enumerate([
 ('Kite','1d2e4a','eefbff','ffe3cb','29223b','cf3340',2,0),
 ('Night','18253e','33475b','ffe3cb','29223b','cf3340',0,0),
 ('Raven','201932','306667','754336','b12d35','cf3340',2,0),
 ('Sun','ffcc29','a92c26','ffe3cb','29223b','ae82ff',2,1),
 ('Swift','272850','205777','ffe3cb','deb967','e99930',0,2),
 ('Maple','8b233d','514287','ffe3cb','b12d35','ae82ff',2,1)]):
 for k,h in dict(hair=hair,cloth=cloth,skin=skin,band=band,iris=iris,irisLow='ff8163' if j<3 else 'ffe1ad',rim=['526487','495b83','504370','fff4a8','61619a','cc5871'][j],accent=('25c5be' if j==4 else '956adb' if j==5 else 'ed3d31')).items():paint(D.materials[k],rgb(h))
 for ob in D.objects:
  if ob.type!='MESH':continue
  n=ob.name.split('.')[0]
  hidden=n.startswith(('Vow','RoadScroll','Mala','Sandal','Greave','Glaive','Whisker','LidShut','Beard','Shelf','Crossed','SleeveBand','Bun','Mask','Frost','Pearl')+tuple(s for s in ('Kite','Sun','Night','Swift','Raven','Maple') if s!=style))
  if n.startswith(('TrouserSlim','TrouserWide','TrouserField','SlimTape','WideTie','FieldBag','FieldBelt','Hood','WrapShirt')):hidden=True
  if n.startswith('RavenLight'):hidden=True
  if n.startswith('OldLocks'):hidden=j not in (2,4,5)
  if n.startswith('Mouth'):hidden=n!='Mouth'+str(mouth)
  if n.startswith('Nose'):hidden=n not in ('Nose'+str(nose),'NoseShade'+str(nose))
  if n.startswith('Peak'):hidden=j not in (0,1,3)
  if n.startswith('Scarf') or ob.parent.name in ('Ribbon0','Ribbon2'):hidden=j in (0,1,3)
  if n.startswith(('Cheek','Trail')):hidden=j!=2
  if n.startswith('Reed'):hidden=j in (2,3)
  if n.startswith('Flap'):hidden=j not in (2,3)
  if ob.name.startswith(('TrouserSlim','TrouserWide','TrouserField','SlimTape','WideTie','FieldBag','FieldBelt','Hood','WrapShirt')):hidden=True
  if ob.parent==D.objects['Lids']:
   variant='Quiet' if 'Quiet' in n else 'Flare' if 'Flare' in n else 'Base'
   hidden=variant!={'Night':'Quiet','Sun':'Flare'}.get(style,'Base') or (j>2 and n.startswith('IrisDot'))
  ob.hide_render=hidden;ob.hide_set(hidden)
 cam.data.ortho_scale=.545
 angle=(-.075 if j%2 else .075)
 focus=D.objects['Head'].matrix_world @ Vector((0,.03,.136))
 cam.location=focus+Vector((math.sin(angle),math.cos(angle),.05))
 cam.rotation_euler=(focus-cam.location).to_track_quat('-Z','Y').to_euler()
 sc.render.filepath=out+'/Project/faces/p%d.png'%j
 bpy.ops.render.render(write_still=True)
