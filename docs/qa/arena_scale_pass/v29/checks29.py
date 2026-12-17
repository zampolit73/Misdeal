from pathlib import Path
from collections import defaultdict
import re
def lines(f):
 return [l for l in Path(f).read_text(encoding='utf-8-sig').splitlines() if l.startswith(('SAMPLE ','CONTACT ','ROOM ','STRIKE ','LINES ','CAPTION ','V29 OK'))]
def normalized(f):
 return [s.rsplit(' ',1)[0]+' '+str(round(float(s.split()[-1]),10)) if s.startswith('STRIKE ') else s for s in lines(f)]
assert normalized('reach/trace-60.log')==normalized('win29/windows.log')
for hz in (30,60,120):
 rows=lines(f'reach/trace-{hz}.log')
 data=defaultdict(list)
 hits=[]
 for row in rows:
  if row.startswith('STRIKE '): hits.append(row.split())
  if row.startswith('SAMPLE '):
   data['before' if 'before' in row else 'after']+=hits
   hits=[]
  if row.startswith('LINES '):print(hz,row)
  if row.startswith('ROOM '):assert all(int(v)==0 for v in re.findall(r'\d+',row.split(' ',2)[2]))
  if row.startswith('CAPTION '): assert row.startswith('CAPTION [0, 0]')
 for k,v in data.items():
  print(hz,k,'Knight swings',len(v),'touch',sum(int(l[4]) for l in v),'crossbow',sum(l[1].endswith('crossbow') for l in v),'crossbow touch',sum(int(l[4]) for l in v if l[1].endswith('crossbow')),'max distance',round(max((float(l[2])**2+float(l[3])**2)**.5 for l in v),1))
 assert [l for l in data['before'] if l[1].endswith('crossbow')]==[l for l in data['after'] if l[1].endswith('crossbow')]
 for a,b in zip(data['before'],data['after'],strict=True):
  assert a[1]==b[1] and a[5]==b[5]
  if a[4]!=b[4]:print(a[1],a[2:5],b[2:5])
 assert len(data['after'])==46 and all(x[4]=='1' for x in data['after'])
