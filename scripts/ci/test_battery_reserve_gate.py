#!/usr/bin/env python3
"""Require specific rejection of forged reserve arithmetic / plan and HP."""
import json
import shutil
import sys
import tempfile
from pathlib import Path

import verify_battery_campaign_early_support_pilot as pilot
import verify_battery_level_history as history
import verify_battery_campaign_replay as replay
from verify_battery_campaign_trial import read,check


def run(root):
    ident="mage-29228-baseline-7"
    p=root/"routes"/"holdout"/(ident+"-"+pilot.RESERVE+".log")
    _,tr,_=read(p)
    baseline=pilot.receipt(p,tr,False,"target")
    check(baseline[0]["reserve"]["fragile_rear"],"expected fragile mounted reference")
    outcomes=[]
    mutations=(
        ("forged_hp","BATTERY_REAR_RESERVE",lambda row:row["actors"][0].update(hp=999),"reserve actual source/actor differs"),
        ("forged_damage","BATTERY_REAR_RESERVE",lambda row:row["actors"][0].update(hit=0.1),"reserve invalid damage/threshold"),
        ("forged_dispatch","BATTERY_REAR_RESERVE",lambda row:row.update(fragile_rear=False),"reserve dispatch changed"),
        ("forged_plan","BATTERY_PREP",lambda row:row["plans"]["knight"][0].update(limit=2),"support actual mounted plan"),
    )
    for label,marker,mutation,expected in mutations:
        with tempfile.TemporaryDirectory() as tmp:
            path=Path(tmp)/p.name
            lines=p.read_text().splitlines()
            i=next(i for i,l in enumerate(lines) if l.startswith(marker+" "))
            row=json.loads(lines[i].split(" ",1)[1]);mutation(row)
            lines[i]=marker+" "+json.dumps(row)
            path.write_text("\n".join(lines)+"\n")
            try:
                pilot.receipt(path,tr,False,"target")
            except AssertionError as exc:
                check(str(exc)==expected,label+" wrong failure: "+str(exc))
                outcomes.append({"case":label,"rejected":True,"reason":str(exc)})
            else:
                raise AssertionError(label+" accepted")
    print("BATTERY69M_NEGATIVE",len(outcomes),"intended rejects")
    return outcomes

if __name__=="__main__":
    Path(sys.argv[2]).write_text(json.dumps(run(Path(sys.argv[1])),indent=2)+"\n")
