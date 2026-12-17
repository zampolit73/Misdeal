from pathlib import Path
import ast,re
def normalized(f):
 seq=[]
 for s in Path(f).read_text(encoding='utf-8-sig').splitlines():
  if s.startswith(('STRIKE ','ENEMY ')):s=s.rsplit(' ',1)[0]+' '+str(round(float(s.split()[-1]),10))
  if s.startswith(('FORCED_ROOM ','STANDARD_END ','STRIKE ','ENEMY ','EDGE ','SAMPLE ','ROOM ','LINES ','V31 OK','CAPTION ')):seq.append(s)
 return seq
assert normalized('recovery/trace-60.log')==normalized('win31/windows.log')
for hz in [30,60,120]:
 data={'before':[],'after':[]}
 hits=[]
 for s in normalized(f'recovery/trace-{hz}.log'):
  if s.startswith('STANDARD_END '): break
  if s.startswith(('STRIKE ','ENEMY ')): hits.append(s.split())
  if s.startswith('SAMPLE '):
   data['before' if 'before' in s else 'after']+=hits
   hits=[]
  if s.startswith('ROOM '):assert all(int(v)==0 for v in re.findall(r'\d+',s.split(' ',2)[2]))
  if s.startswith('CAPTION '):assert s.startswith('CAPTION [0, 0]')
  if s.startswith('LINES '):assert s.endswith('[0, 0]')
  if s.startswith('EDGE '):
   edge=[ast.literal_eval(v) for v in re.findall(r'\[[0-9, ]+\]',s)]
   assert len(edge)==3 and edge[0][1]==edge[1][1]==0
   print(hz,s)
 for side,vals in data.items():
  for role in ['STRIKE','ENEMY','road_cleaver','royal_deserter_shield','road_field_medic']:
   a=[v for v in vals if role==v[0] or (v[0]=='ENEMY' and v[1]==role)]
   print(hz,side,role,sum(int(v[-2]) for v in a),'/',len(a),'max',round(max((float(v[-4])**2+float(v[-3])**2)**.5 for v in a),1))
 for a,b in zip(*data.values(),strict=True):
  assert a[:-4]==b[:-4] and a[-1]==b[-1]
  if b[-2]=='0':print('MISS',a,b)
  assert b[-2]=='1'
from math import ceil
for hz in [30,60,120]:
 standard,special=Path(f'recovery/trace-{hz}.log').read_text().split('STANDARD_END ')
 assert special.count('REDIRECT ')==4
 assert special.count('FORCED_ROOM ')==2
 for l in special.splitlines():
  if l.startswith('FORCED_ROOM '):print(l)
  if l.startswith(('STRIKE ','ENEMY ')):assert l.split()[-2]=='1'
 for mode,label in [(2,'return'),(3,'switch')]:
  rows=[l.split() for l in (standard if mode==2 else special).splitlines() if l.startswith('MOTION ')]
  for s in ('0','1'):
   a=[r for r in rows if r[1]==s and r[mode]=='1']
   if not a:continue
   step=sorted(float(r[4]) for r in a)
   turn=sorted(float(r[5]) for r in a)
   k=ceil(.95*len(a))-1
   print(hz,label,s,len(a),'step p95/max',step[k],step[-1],'delta p95/max',turn[k],turn[-1],'sum',round(sum(turn),2))
