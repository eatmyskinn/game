"""Build the portable Studio place from Luau + local Blender payloads. Python 3.14+."""
from pathlib import Path
import math,sys,xml.etree.ElementTree as ET, html, json,base64,re
from import_data import ROOT,write
from collections import Counter
top=ET.Element('roblox',version="4",attrib={'xmlns:xmime':'http://www.w3.org/2005/05/xmlmime','xmlns:xsi':'http://www.w3.org/2001/XMLSchema-instance'})
for value in ['null','nil']:ET.SubElement(top,'External').text=value
count=Counter()
def obj(parent,kind,name):
 count[kind]+=1
 e=ET.SubElement(parent,'Item',{'class':kind,'referent':'RBX%08d'%sum(count.values())})
 ET.SubElement(e,'Properties')
 prop(e,'string','Name',name)
 return e
def prop(e,kind,key,value):
 p=ET.SubElement(e[0],kind,name=key)
 if kind in ('Vector3','CoordinateFrame','Color3'):
  keys='R G B' if kind=='Color3' else 'X Y Z R00 R01 R02 R10 R11 R12 R20 R21 R22'
  for k,v in zip(keys.split(),value):ET.SubElement(p,k).text=('%0.6f'%v).rstrip('0').rstrip('.')
 else:p.text=str(value).lower() if isinstance(value,bool) else str(value)
def color(rgb):return [int(rgb[i:i+2],16)/255 for i in (0,2,4)]
def vec(v,s=3):return [x*s for x in v]
def part(folder,name,pos,size,col,material=272,yaw=0.,pitch=0.,roll=0.,shape=1,opacity=1,shadow=True,collide=False):
 assert min(size)>0,(name,pos,size)
 if material==896 and folder[0][0].text.startswith('10 •'):name='RidgeBase_'+name
 p=obj(folder,'Part',name)
 x,y,z=pitch,yaw,roll
 sx,cx=math.sin(x),math.cos(x)
 sy,cy=math.sin(y),math.cos(y)
 sz,cz=math.sin(z),math.cos(z)
 mat=[cy*cz+sy*sx*sz,-cy*sz+sy*sx*cz,sy*cx,cx*sz,cx*cz,-sx,-sy*cz+cy*sx*sz,sy*sz+cy*sx*cz,cy*cx]
 prop(p,'CoordinateFrame','CFrame',vec(pos)+mat)
 prop(p,'Vector3','size',vec(size))
 prop(p,'Color3uint8','Color3uint8',int('ff'+col,16))
 prop(p,'token','Material',material)
 prop(p,'token','shape',1 if shape==0 else shape)
 if shape==0:
  mesh=obj(p,'SpecialMesh','Кисть')
  prop(mesh,'token','MeshType',3)
 prop(p,'bool','Anchored',True)
 prop(p,'bool','CanCollide',collide)
 prop(p,'bool','CanQuery',collide)
 prop(p,'bool','CanTouch',False)
 if not shadow or max(size)<.48 or (min(size)<.045 and max(size)<2.5):prop(p,'bool','CastShadow',False)
 if opacity!=1:prop(p,'float','Transparency',1-opacity)
 prop(p,'token','TopSurface',0)
 prop(p,'token','BottomSurface',0)
 return p
def file_script(parent,src,kind="ModuleScript"):
 n=obj(parent,kind,src.stem.split('.')[0])
 prop(n,'ProtectedString','Source',src.read_text(encoding="utf-8"))
 if kind!="ModuleScript":prop(n,'bool','Disabled',False)
 return n
def manifest():
 from pack_art import pack
 pack("Sandstone",(ROOT.parent/"Project"/"Relief.bin").read_bytes())
 pack("Blades",(ROOT.parent/"Project"/"Armory.bin").read_bytes())
 data={src.stem:(len(src.read_text().strip())+149999)//150000 for src in sorted((ROOT/'Assets').glob('*.blob'))}
 write("Shared/Manifest.luau","return {"+",".join(k+"="+str(v) for k,v in data.items())+"}\n")
def build():
 manifest()
 workspace=obj(top,"Workspace","Workspace")
 prop(workspace,'bool','StreamingEnabled',False)
 cam=obj(workspace,'Camera','Camera')
 ang=-.22
 prop(cam,'CoordinateFrame','CFrame',vec((0,5.1,17.4))+[1,0,0,0,math.cos(ang),-math.sin(ang),0,math.sin(ang),math.cos(ang)])
 prop(cam,'CoordinateFrame','Focus',vec((0,1.4,1))+[1,0,0,0,1,0,0,0,1])
 prop(workspace,'Ref','CurrentCamera',cam.attrib['referent'])
 light=obj(top,'Lighting','Lighting')
 for k,v in dict(Ambient='685e79',OutdoorAmbient='8da5bc',ColorShift_Top='ffcf93',ColorShift_Bottom='b1b8dc',FogColor='b3cfde').items():prop(light,'Color3',k,color(v))
 prop(light,'bool','GlobalShadows',True)
 for k,v in dict(Brightness=2.48,ClockTime=16.28,ShadowSoftness=.36,EnvironmentDiffuseScale=.43,FogEnd=680,FogStart=168,ExposureCompensation=.02).items():prop(light,'float',k,v)
 air=obj(light,"Atmosphere","Вечерняя дымка")
 prop(air,'Color3','Color',color('ffe8ca'))
 prop(air,'Color3','Decay',color('889fc1'))
 for k,v in dict(Density=.248,Offset=.19,Haze=1.14,Glare=.21).items():prop(air,'float',k,v)
 bloom=obj(light,'BloomEffect','Сияние')
 for k,v in dict(Intensity=.115,Size=21,Threshold=1.73).items():prop(bloom,'float',k,v)
 rays=obj(light,'SunRaysEffect','Солнечный свет')
 prop(rays,'float','Intensity',.062)
 prop(rays,'float','Spread',.79)
 cc=obj(light,'ColorCorrectionEffect','Солнечный песчаник')
 prop(cc,'float','Saturation',.07)
 prop(cc,'float','Contrast',.091)
 world=obj(workspace,'Folder','Valley')
 if (ROOT/'scenery.py').exists():
  import scenery
  scenery.make(world,part,obj)
 else:
  part(world,'Двор',(0,-.52,0),(94,1,64),'ddbb84',1296,collide=True)
  for z in (-19,-27,-35):
   for j in [-1,1]:
    part(world,'Опора',(4*j,3,z),(.64,6,.64),'c63824',512)
    part(world,'Камень',(4*j,.46,z),(.82,.93,.82),'323047',800)
   part(world,'Балка',(0,5.2,z),(10,.36,.48),'b73223',512)
   part(world,'Лак',(0,6.1,z),(11.8,.47,.94),'302d40',512)
 storage=obj(top,'ReplicatedStorage','ReplicatedStorage')
 root=obj(storage,'Folder','Shinobi')
 for name in ['Command','Sync','Effects','State']:obj(root,"RemoteEvent",name)
 for src in sorted((ROOT/'Shared').glob('*.luau')):file_script(root,src)
 assets=obj(root,'Folder','Packed')
 for src in sorted((ROOT/'Assets').glob('*.blob')):
  folder=obj(assets,'Folder',src.stem)
  token=src.read_text().strip()
  for i in range(0,len(token),150000):
   value=obj(folder,'StringValue','B%04d'%(i//150000+1))
   prop(value,'string','Value',token[i:i+150000])
 ss=obj(top,'ServerScriptService','ServerScriptService')
 sp=obj(top,'StarterPlayer','StarterPlayer')
 ls=obj(sp,'StarterPlayerScripts','StarterPlayerScripts')
 for directory,target,suffix,kind in [('Server',ss,'.server','Script'),('Client',ls,'.client','LocalScript')]:
  for src in sorted((ROOT/directory).glob('*.luau')):file_script(target,src,kind if src.stem.endswith(suffix) else 'ModuleScript')
 test=obj(top,'ServerStorage','ServerStorage')
 if '--story' in sys.argv:
  key=obj(test,'StringValue','LocalStoryKey')
  prop(key,'string','Value',(ROOT.parent.parent/'Saves'/'studio.key').read_text('ascii'))
  profiles=obj(test,'StringValue','StoryProfiles')
  prop(profiles,'string','Value','{}')
 unit=obj(test,'Folder','UnitTest')
 cases=obj(unit,'Folder','Cases')
 for f in sorted((ROOT/'Tests').glob('*.luau')):
  if f.name=='UnitTestRunner.server.luau':
   script=file_script(ss,f,'Script')
   script[0].find('bool[@name="Disabled"]').text="true"
  else:file_script(unit if f.name=='RunUnitTest.luau' else cases,f)
 dst=Path(sys.argv[1]) if len(sys.argv)>1 else ROOT.parent/'Shinobi-Start.rbxlx'
 ET.ElementTree(top).write(dst,encoding='utf-8',xml_declaration=False,short_empty_elements=False)
 print(dst.name, round(dst.stat().st_size/1048576,2),'MiB',dict(count))
if __name__=="__main__":build()
