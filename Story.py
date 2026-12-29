"""Read only Shinobi's own save records. No network, plugin or Studio settings."""
import base64,json,os,re,sys,time
from pathlib import Path
from compression import zstd
root=Path(__file__).resolve().parent
folder=root/'Saves'
folder.mkdir(exist_ok=True)
import secrets,subprocess
if not (folder/'studio.key').exists():
 (folder/'studio.key').write_text(secrets.token_hex(24),'ascii')
if __name__=='__main__' and '--watch' not in sys.argv and '--collect' not in sys.argv:
 subprocess.run([sys.executable,str(root/'Anime/Roblox/build.py'),str(root/'Shinobi-Anime.rbxlx'),'--story'],check=True,cwd=root)
logs=Path(os.environ['LOCALAPPDATA'])/'Roblox'/'logs'
tag=b'SHINOBI_STORY_V1|'+(folder/'studio.key').read_bytes()+b'|'
pattern=re.compile(re.escape(tag)+rb'(-?\d{1,18})\|(\d{13})\|(\d{1,12})\|([A-Za-z0-9+/=]{1,65536})\|END')
positions={}
def collect():
 count=0
 for log in sorted(logs.glob('*_Studio_*_last.log'),key=lambda f:f.stat().st_mtime)[-20:]:
  try:
   with log.open('rb') as f:
    f.seek(positions.get(log,0))
    for line in f:
     if not line.endswith(b'\n'):break
     positions[log]=f.tell()
     if tag not in line:continue
     m=pattern.search(line)
     if not m:continue
     uid,stamp,rev,blob=[s.decode('ascii') for s in m.groups()]
     dest=folder/('Player_'+uid+'.json')
     if dest.exists():
      previous=json.loads(dest.read_bytes())
      if (int(rev),stamp)<=(previous['rev'],previous['stamp']):continue
     try:
      dec=zstd.ZstdDecompressor()
      plain=dec.decompress(base64.b64decode(blob,validate=True),max_length=180000)
      saved=json.loads(plain)
      d=saved['data']
      if not dec.eof or saved['rev']!=int(rev) or not d['created'] or d['training'] or len(d['look'])!=24 or len(d['bar'])!=11:continue
     except (ValueError,TypeError,KeyError,zstd.ZstdError):continue
     tmp=dest.with_suffix('.tmp')
     tmp.write_text(json.dumps(dict(stamp=stamp,rev=int(rev),payload=blob)),'ascii')
     if dest.exists():dest.with_suffix('.bak').write_bytes(dest.read_bytes())
     tmp.replace(dest);count+=1
  except OSError:continue
 return count
def prepare(test):
 saves={}
 for p in folder.glob('Player_*.json'):
  uid=p.stem[7:]
  if test:continue
  saves[uid]=json.loads(p.read_bytes())['payload']
 anime=True
 data=(root/('Shinobi-Anime.rbxlx' if anime else 'Shinobi-Solo.rbxlx')).read_bytes()
 old=b'<string name="Name">StoryProfiles</string><string name="Value">{}</string>'
 assert data.count(old)==1
 new=old.replace(b'{}',json.dumps(saves,separators=(',',':')).encode())
 dest=root/('Shinobi-Check.rbxlx' if test else 'Shinobi-Play.rbxlx')
 if anime:dest=root/'Ridge-Play.rbxlx'
 temp=dest.with_suffix('.new')
 temp.write_bytes(data.replace(old,new))
 try:temp.replace(dest)
 except PermissionError:
  dest=root/('Shinobi-Play-'+str(time.time_ns())+'.rbxlx')
  temp.replace(dest)
 return dest
if __name__=='__main__':
 print('Saved profiles:',collect())
 if '--collect' in sys.argv:sys.exit()
 if '--watch' not in sys.argv:
  path=prepare('--test' in sys.argv)
  print(path.name)
  if '--prepare' in sys.argv:sys.exit()
  os.startfile(str(path))
 last=time.monotonic()
 while time.monotonic()-last<5400:
  time.sleep(5)
  if collect():last=time.monotonic()
