"""Roblox-compatible packing of the project's own mesh and texture assets.
All inputs are local. This script never signs in or uploads anything.
"""
import base64, json, math, os, struct, subprocess as sp, sys, shutil
from compression import zstd
from import_data import ROOT,G,write,record
from collections import Counter
def pack(name,raw):
 content=base64.b64encode(zstd.compress(bytes(raw),level=12)).decode()
 write('Assets/'+name+'.blob',content)
 print(name, len(raw),'->',len(content),'bytes')
def quatrot(v,r):
 x,y,z,w=r
 a,b,c=v
 i,j,k=2*(y*c-z*b),2*(z*a-x*c),2*(x*b-y*a)
 return a+w*i+y*k-z*j,b+w*j+z*i-x*k,c+w*k+x*j-y*i
def transform(v,trans,norm=False):
 for node in trans:
  s=node.get("scale",(1,1,1))
  v=tuple((a/b if norm else a*b) for a,b in zip(v,s))
  v=quatrot(v,node.get("rotation",(0,0,0,1)))
  if not norm:v=tuple(a+b for a,b in zip(v,node.get("translation",(0,0,0))))
 if norm:
  d=max(.00001,math.sqrt(sum(a*a for a in v)))
  v=tuple(a/d for a in v)
 return v
def srgb(c):
 return max(0,min(255,round(255*(c*12.92 if c<=.0031308 else 1.055*c**(1/2.4)-.055))))
def geometry(f):
 b=(G/(f+'.glb')).read_bytes()
 end=20+struct.unpack_from('<I',b,12)[0]
 g=json.loads(b[20:end])
 raw=memoryview(b)[end+8:]
 def acc(key):
  a=g['accessors'][key]
  v=g['bufferViews'][a['bufferView']]
  off=v.get('byteOffset',0)+a.get('byteOffset',0)
  code={5121:'B',5123:'H',5125:'I',5126:'f'}[a['componentType']]
  fmt='<'+code*{'SCALAR':1,'VEC3':3}[a['type']]
  stride=v.get('byteStride',struct.calcsize(fmt))
  return [struct.unpack_from(fmt,raw,off+stride*i) for i in range(a['count'])]
 def rgb(m):
  return ''.join('%02x'%srgb(c) for c in m.get('pbrMetallicRoughness',{}).get('baseColorFactor',[1,1,1])[:3])
 scale=20000 if f=='Shinobi' else 2400
 data=bytearray()
 jointdata=[]
 info=[]
 groups=Counter()
 jobs=[]
 def walk(key,parent,trans):
  n=g['nodes'][key]
  role=n.get('name','').split('.')[0]
  assert 'matrix' not in n
  if 'mesh' in n:
   for q in g['meshes'][n['mesh']]['primitives']:
    m=g['materials'][q['material']]
    verts=acc(q['attributes']['POSITION'])
    norms=acc(q['attributes']['NORMAL'])
    inds=acc(q['indices'])
    packed=[]
    for vertex,normal in zip(verts,norms):
     pt=transform(vertex,[n]+trans)
     nm=transform(normal,[n]+trans,True)
     packed.append([*pt,*nm])
    jobs.append([role,m['name'],packed,[[ix[0] for ix in inds[i:i+3]] for i in range(0,len(inds),3)]])
    info.append([parent,role,m['name'],rgb(m)])
    groups[parent]+=len(inds)//3
   trans=[n]+trans
  elif role in ('PoleRack','TravelRoll'):trans=[n]+trans
  else:
   jointdata.append([role,parent,*n.get('translation',(0,0,0))])
   parent=role
   trans=[]
  for child in n.get('children',[]):walk(child,parent,trans)
 for k in g['scenes'][0]['nodes']:walk(k,'',[])
 print('triangles',sum(groups.values()),groups)
 if f=="Shinobi" and "full" not in sys.argv:
  import tempfile
  from pathlib import Path
  with tempfile.TemporaryDirectory() as work:
   src,dst=Path(work)/'input.json',Path(work)/'result.json'
   src.write_text(json.dumps(jobs))
   sp.run([os.environ.get("BLENDER","blender"),"-b","--factory-startup","--python-exit-code","2","--python",str(ROOT/"reduce.py"),"--",str(src),str(dst)],check=True)
   arrays=json.loads(dst.read_text())
 else:arrays=[[row[2:] for row in jobs]]
 for lod in arrays:
  for rec,(verts,inds) in zip(info,lod,strict=True):
   rec.extend([len(data),len(verts),len(inds)])
   for v in verts:
    data.extend(struct.pack('<hhhbbb',*[round(i*scale) for i in v[:3]],*[round(i*127) for i in v[3:]]))
   for tri in inds:data.extend(struct.pack('<HHH',*tri))
 pack(f,data)
 return dict(joints=jointdata,parts=info,scale=scale)
def images():
 ff=os.environ.get('FFMPEG') or shutil.which('ffmpeg')
 if not ff:raise RuntimeError('Set FFMPEG to the local path of ffmpeg.')
 meta={}
 for name,w,h in [('vision',448,448),('techniques',560,560),('kit',560,560),('autumn',1024,576),('valley_map',816,816),('scroll',496,760)]+[('faces/p%d'%i,152,152) for i in range(6)]+[('faces/hair%d'%i,120,120) for i in range(7)]:
  src=G/(name+'.png')
  if not src.is_file():continue
  # The Studio texture API reads a flat buffer of pixels instead of PNG data.
  data=bytearray(sp.check_output([ff,'-v','error','-i',str(src),'-vf',f'scale={w}:{h}:flags=lanczos','-f','rawvideo','-pix_fmt','rgba','-frames:v','1','pipe:1']))
  assert len(data)==w*h*4
  dst=src.stem
  meta[dst]=[w,h]
  pack(dst,data)
 write('Shared/Atlas.luau','return '+record(meta)+'\n')
if __name__=="__main__":
 if 'images' not in sys.argv:
  for f in ['Shinobi','Heron']:write('Shared/'+f+'Rig.luau','return '+record(geometry(f))+'\n')
 if 'mesh' not in sys.argv:images()
