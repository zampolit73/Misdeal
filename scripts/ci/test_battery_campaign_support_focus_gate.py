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
def alter_fixture(x):
 x['attacks'][0]['encounter']='qa_wrong_encounter';return x
def alter_controller(x):
 x['attacks'][0]['court']={'present':True};return x

# Prove the unmodified input reaches every case check before injecting faults.
v.verify_case(source,c)
tests=[
 ('wrong_second_priority','guarded_support_finish','BATTERY_PREP',alter_order,lambda _:True,"support actual mounted plan"),
 ('wrong_position','guarded_support_finish','BATTERY_PREP',alter_point,lambda _:True,"support coordinates not mounted"),
 ('resumed_rng','guarded_support_finish-resumed','BATTERY_RNG_RECEIPT',alter_rng,lambda _:True,"candidate Continue RNG mismatch"),
 ('blank_reward_phase','guarded_support_finish','BATTERY_TRIAL',alter_phase,lambda x:x['kind']=='resume_leave',"new phase changed on Continue"),
 ('negative_attack_time','guarded_support_finish','BATTERY_ENEMY_ATTACKS',alter_attack_time,lambda x:bool(x['attacks']),"enemy attack timestamp outside actual battle"),
 ('wrong_fixture','guarded_support_finish','BATTERY_ENEMY_ATTACKS',alter_fixture,lambda x:bool(x['attacks']),"enemy attack fixture/controller mismatch"),
 ('unexpected_controller','guarded_support_finish','BATTERY_ENEMY_ATTACKS',alter_controller,lambda x:bool(x['attacks']),"enemy attack fixture/controller mismatch")
]
out=[]
for tag,arm,marker,mutate,predicate,expected_reason in tests:
 with tempfile.TemporaryDirectory() as td:
  root=pathlib.Path(td)
  for sub in ('probes','routes'):
   dest=root/sub/'holdout';dest.mkdir(parents=True)
   for p in (source/sub/'holdout').glob(base+'*.log'):shutil.copy2(p,dest/p.name)
  p=root/'routes'/'holdout'/f'{base}-{arm}.log'
  lines=p.read_text().splitlines()
  indices=[i for i,line in enumerate(lines) if line.startswith(marker+' ') and predicate(json.loads(line[len(marker)+1:]))]
  if not indices: raise RuntimeError('missing mutation target')
  i=indices[-1] if tag=='resumed_rng' else indices[0]
  x=json.loads(lines[i][len(marker)+1:])
  lines[i]=marker+' '+json.dumps(mutate(x))
  p.write_text('\n'.join(lines)+'\n')
  try:
   v.verify_case(root,c)
  except AssertionError as e:
   if expected_reason != str(e):
    raise RuntimeError(tag+' rejected by wrong gate: '+str(e))
   out.append({'case':tag,'rejected':True,'reason':str(e)})
  else:raise RuntimeError('mutation accepted '+tag)
pathlib.Path(sys.argv[2]).write_text(json.dumps(out,ensure_ascii=False,indent=2)+"\n")
print("BATTERY69I_NEGATIVE",len(out),"rejected")
