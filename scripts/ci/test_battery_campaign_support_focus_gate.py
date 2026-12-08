import sys,json,pathlib,tempfile,shutil
import verify_battery_campaign_support_focus_pilot as v
source=pathlib.Path(sys.argv[1])/'pilot'
c=('knight','29402','recruit','assault','7')
base='knight-29402-recruit-7'
def alter_order(x):x['plans']['mage'][1]['priority']='nearest';return x
def alter_point(x):x['final'][1]['point'][0]+=1;return x
def alter_rng(x):x['rng']['states']['combat']='-123';return x
def alter_phase(x):x['save']['phase']='';return x
def alter_attack_time(x):
 x['attacks'][0]['time']=-1
 return x
tests=[
 ('wrong_second_priority','guarded_support_finish','BATTERY_PREP',alter_order,lambda _:True),
 ('wrong_position','guarded_support_finish','BATTERY_PREP',alter_point,lambda _:True),
 ('resumed_rng','guarded_support_finish-resumed','BATTERY_RNG_RECEIPT',alter_rng,lambda _:True),
 ('blank_reward_phase','guarded_support_finish','BATTERY_TRIAL',alter_phase,lambda x:x['kind']=='resume_leave'),
 ('negative_attack_time','guarded_support_finish','BATTERY_ENEMY_ATTACKS',alter_attack_time,lambda x:bool(x['attacks']))
]
out=[]
for tag,arm,marker,mutate,predicate in tests:
 with tempfile.TemporaryDirectory() as td:
  root=pathlib.Path(td)
  for sub in ('probes','routes'):
   dest=root/sub/'holdout';dest.mkdir(parents=True)
   for p in (source/sub/'holdout').glob(base+'*.log'):shutil.copy2(p,dest/p.name)
  p=root/'routes'/'holdout'/f'{base}-{arm}.log'
  lines=p.read_text().splitlines()
  for i,line in enumerate(lines):
   if line.startswith(marker+' '):
    x=json.loads(line[len(marker)+1:])
    if predicate(x):
     lines[i]=marker+' '+json.dumps(mutate(x));break
  else: raise RuntimeError('missing mutation target')
  p.write_text('\n'.join(lines)+'\n')
  try:
   v.verify_case(root,c)
  except AssertionError as e:
   out.append({'case':tag,'rejected':True,'reason':str(e)})
  else:raise RuntimeError('mutation accepted '+tag)
pathlib.Path(sys.argv[2]).write_text(json.dumps(out,ensure_ascii=False,indent=2)+"\n")
print("BATTERY69I_NEGATIVE",len(out),"rejected")
