import pathlib, json, shutil, tempfile, sys
import verify_reward_checkpoint as g
source=pathlib.Path(sys.argv[1])
results=[]
def mutate_file(root, relative, key, fn):
    p=root/relative
    ls=p.read_text().splitlines()
    for i,l in enumerate(ls):
        if l.startswith(key+" "):
            data=json.loads(l[len(key)+1:])
            new=fn(data)
            if new is None: del ls[i]
            else: ls[i]=key+" "+json.dumps(new)
            break
    p.write_text("\n".join(ls)+"\n")
def phase(x): x["choice"]["phase"]=""; return x
def offer(x): x["options"][0]="not_an_offer"; return x
def rng(x): x["choice"]["rng"]["reward"]="-123";return x
def wrong_victory(x): x["phase"]="bonus_upgrade";return x
def altered_hp(x): x["receipt"]["state"]["hero_current_hp"]["knight"]+=1;return x
def missing(x): return None
tests=[
 ("blank_phase","reward/major_upgrade-auto-exact.log","REWARD_CHECKPOINT_PASS",phase,g.fixture),
 ("changed_offer","reward/bonus_upgrade-pause-exact.log","REWARD_CHECKPOINT_PASS",offer,g.fixture),
 ("altered_cold_rng","cold/death_wager-cold_read-exact.log","REWARD_CHECKPOINT_PASS",rng,g.fixture),
 ("wrong_battle_phase","natural/knight-29203-recruit-7-early.log","NATURAL_REWARD_CHECKPOINT",wrong_victory,g.natural),
 ("changed_natural_hp","natural/knight-29402-recruit-7-early.log","NATURAL_REWARD_CHECKPOINT",altered_hp,g.natural),
 ("missing_victory","natural/knight-29718-recruit-7-direct.log","NATURAL_REWARD_CHECKPOINT",missing,g.natural),
]
for name,rel,marker,fn,verify in tests:
 with tempfile.TemporaryDirectory() as tmp:
  root=pathlib.Path(tmp)
  for d in ("reward","cold","natural"):shutil.copytree(source/d,root/d)
  mutate_file(root,rel,marker,fn)
  try:
   verify(root);raise RuntimeError("negative control accepted: "+name)
  except AssertionError as e:
   results.append({"case":name,"rejected":True,"reason":str(e)})
pathlib.Path(sys.argv[2]).write_text(json.dumps(results,indent=2)+"\n");print("REWARD_CHECKPOINT_NEGATIVE",len(results),"rejected")
