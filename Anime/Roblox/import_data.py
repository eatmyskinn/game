"""Translate balance constants and keyframes from the sibling Godot project."""
from pathlib import Path
import json,re,ast,math,sys
ROOT=Path(__file__).parent
G=ROOT.parent/'Project'
rules=(G/'rules.gd').read_text(encoding="utf-8")
def array(k,s=rules):
 return ast.literal_eval(re.search(r'^const '+k+r'\s*=\s*(\[.*\])\s*$',s,re.M)[1])
def dic(k):
 return ast.literal_eval(re.search(r'^const '+k+r'\s*=\s*(\{[^}]*\})',rules,re.M)[1])
def lua(o):
 if isinstance(o,str):return json.dumps(o,ensure_ascii=False)
 if isinstance(o,bool):return 'true' if o else 'false'
 if isinstance(o,float):return str(round(o,6))
 if isinstance(o,int):return str(o)
 if isinstance(o,(tuple,list)):return '{'+','.join(lua(el) for el in o)+'}'
 if isinstance(o,dict):return '{\n'+',\n'.join('  ['+lua(k)+'] = '+lua(v) for k,v in o.items())+'\n}'
 raise TypeError(o)
def record(t):
 return '{\n'+',\n'.join('  '+k+' = '+lua(v) for k,v in t.items())+'\n}'
def zero(seq):return dict(enumerate(seq))
def write(path,src):
 (ROOT/path).write_text(src,encoding='utf-8',newline='\n')
def make():
 data={k:zero(array(k)) for k in ('names','rarity','colors','traits','skills','ranks','shards','prices','weights','need','cost','outfits','blades','art_names','art_colors')}
 data.update({k:array(k) for k in ('line_pool','element_pool','eyes','limits','rewards','talent_info','perks','drill_names','drill_tips')})
 data.update({k:dic(k) for k in ('moves','detail','enemy')})
 data['world']={k:float(v) for k,v in re.findall(r'([a-z_]+)=([\d.]+)',re.search(r'const world=(\{[^}]*\})',rules)[1])}
 fighters=(G/'fighters.gd').read_text(encoding="utf-8")
 data['fighters']=array('names',fighters)
 data['looks']=ast.literal_eval(re.search(r'const looks=(\[.*?\])\s*const kits',fighters,re.S)[1])
 data['kits']=array('kits',fighters)
 data['blades'][2]='Парные клинки'
 data['blades'][3]='Копьё цапли'
 assert len(data['moves'])==49
 write('Shared/Balance.luau','-- School and attack identifiers match the Windows edition.\n-- Wind-up, active time, recovery, cost, cooldown, damage, reach (metres).\nreturn '+record(data)+'\n')
 poses=json.loads((G/'poses.json').read_text())
 assert len(poses['clips'])==10
 write('Shared/Poses.luau','-- Baked rotations of the editable Blender rig.\nreturn '+record(poses)+'\n')
 print('Imported',len(data['names']),'schools/elements,',sum(map(len,data['skills'].values())),'school techniques,',len(data['moves']),'attack definitions,',len(poses['clips']),'clips')
if __name__=='__main__':make()
