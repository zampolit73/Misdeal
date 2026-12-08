#!/usr/bin/env python3
"""Actual native render/physical pointer and matching full headless receipts."""
import hashlib
import json
import struct
import sys
from pathlib import Path
import verify_battery_campaign_replay as replay
import verify_battery_campaign_early_support_pilot as pilot
import verify_battery_campaign_support_focus_pilot as support
import verify_battery_level_history as history
from verify_battery_campaign_trial import check, read, rows, route
from check_battery_exit_hygiene import scan

REFERENCE=Path("docs/qa/combat_diversity_69m/native_reference.json")
NAMES=("01_preparation","02_warning","03_discharge","04_result","05_reward","06_table_after")

def verify(root,ident):
    ref=next(r for r in json.loads(REFERENCE.read_text()) if r["case"]==ident)
    log=root/"native.log"
    ctrl,tr,digest=read(log)
    info=replay.markers(log,"BATTERY_NATIVE")
    summary=rows(info,"summary")
    check(len(summary)==1 and summary[0]["renderer"]=="X11","not native X11")
    check([x["name"] for x in rows(info,"capture")]==list(NAMES),"missing native animation/reward stages")
    prep=rows(info,"preparation_input")
    check(len(prep)==1 and prep[0]["drag"],"missing native drag")
    buttons=rows(info,"button"); pointer=replay.markers(log,"BATTERY_NATIVE_POINTER")
    check([x["action"] for x in pointer]==[x["action"] for x in buttons],"missing native button correspondence")
    check(all(sum((p-a)**2 for p,a in zip(x["point"],x["actual"],strict=True))<=1 for x in pointer),"native pointer not on control")
    check({"table_resume_click","battle_start","battle_continue","resume_click","reward"}<={x["action"] for x in buttons},"missing native input actions")
    # Native artifacts have the fixed basename native.log; do not dispatch by the headless filename convention.
    ps=support.support_guarded_receipt(log,tr,False,ref["target"],pilot.RESERVE,4,reserve=True)
    check(ps[0]["reserve"]==ref["reserve"],"native actual reserve differs")
    mount=replay.markers(log,"BATTERY_REPLAY_PRE")[0]["receipt"]
    check(history.digest(mount)==ref["mount_checkpoint_sha256"],"native mounted state differs")
    rng=replay.markers(log,"BATTERY_RNG_RECEIPT")
    check(len(rng)==ref["rng_count"] and history.digest(rng)==ref["rng_sha256"],"native exact RNG differs")
    rr=replay.markers(log,"BATTERY_TABLE_RESUME")
    check([x["phase"] for x in rr]==["leave","return"] and rr[0]["receipt"]==rr[1]["receipt"],"native Table Continue differs")
    arm=route(ctrl,tr,digest,"battery135",ref["target"],int(ref["input"][-2]),lane_bounds=(90,279,1080,163))
    check(all(arm[k]==v for k,v in ref["arm"].items()),"native complete campaign result differs")
    captures={f["name"]:f["fields"] for f in rows(info,"capture")}
    cycle=ref["arm"]["attempts"][0]["bolt"]["cycles"][0]
    check(captures["02_warning"]["lock"]==captures["03_discharge"]["lock"]==cycle["lock"] and captures["02_warning"]["phase"]==1 and captures["03_discharge"]["phase"]==2,"native warning/discharge differs")
    check(captures["01_preparation"]["actors"]==ps[0]["final"] and captures["01_preparation"]["formation"]==arm["formation"],"native mounted preparation capture differs")
    check(captures["04_result"]["won"] and captures["05_reward"]["card"]==ref["target"] and captures["06_table_after"]["slot"]==int(ref["input"][-2]),"native reward/result differs")
    frames=[]
    for n in NAMES:
        data=(root/(n+".png")).read_bytes()
        check(data[:8]==b"\x89PNG\r\n\x1a\n" and struct.unpack(">II",data[16:24])==(1280,720),"native PNG dimensions")
        frames.append({"name":n,"sha256":hashlib.sha256(data).hexdigest()})
    check(len({f["sha256"] for f in frames})==len(frames),"native duplicated frames")
    hygiene=scan(log,int((root/"native.exit").read_text()),pilot.RESERVE)
    result={"case":ident,"measured_native_match":True,"checks":summary[0]["checks"],"presses":summary[0]["presses"],"frames":frames,
            "hygiene":{k:v for k,v in hygiene.items() if k!="receipts"}}
    (root/"native_results.json").write_text(json.dumps(result,indent=2)+"\n")
    print("BATTERY69M_NATIVE",ident,"matched",summary[0]["checks"],"checks",len(frames),"frames")
    return 1 if not hygiene["complete"] or hygiene["teardown_lines"] or hygiene["runtime_errors"] or hygiene["exit_code"] else 0

if __name__=="__main__":
    sys.exit(verify(Path(sys.argv[1]),sys.argv[2]))
