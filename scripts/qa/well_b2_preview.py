"""Prepare an isolated film checkout only. No change to a player's project."""
import os
from pathlib import Path

assert os.getenv("GITHUB_ACTIONS") == "true" and os.getenv("RITUAL")
assert os.environ["SAMPLE"] in ("well", "blood", "leave")
driver = Path("scripts/qa/ritual_film.gd")
src = driver.read_text()
old = '\t\t"well": await play("whispering_well",1,35,"knight","well",true)'
assert src.count(old) == 1
src = src.replace(old, old + '''
        "blood": await play("whispering_well",0,35,"knight","blood",true)
        "leave": await play("whispering_well",2,35,"knight","leave",true)'''.replace('    ', '\t'))
src = src.replace('if tag=="well" or id in', 'if id=="whispering_well" or id in')
# All buttons are genuine game buttons. Capture each with a shared opening,
# then let the live, settled well play long enough for a reading loop.
src = src.replace('for frame in 205:', 'for frame in 326:')
src = src.replace('(80 if movie', '(176 if movie').replace('(158 if movie','(254 if movie')
src = src.replace('index in [18,32,55,78,82,87,92,98,110]', 'index in [18,32,55,78,174,178,183,188,194,206]')
src = src.replace('paid = true', 'print("B2_PICK ",tag," ",frame)\n\t\t\tpaid = true')
# Record the exact frame at which continuation was pressed and the party result.
src = src.replace('root.continue_button.pressed.emit()', '''if RunState.gold != (10 if slot==1 else 35): return fail("bad well price")
        if RunState.party_roles.has("mage") != (slot!=2): return fail("bad well party")
        if RunState.get_event_outcome(id) != ["rescue_blood","rescue_gold","leave_lost"][slot]: return fail("bad well outcome")
        print("B2_CONTINUE ",tag," ",next_frame," ",RunState.get_hero_max_hp("knight"))
        root.continue_button.pressed.emit()'''.replace('    ', '\t'))
driver.write_text(src)
# Keep the established geometry, source atlas, acquisition and return animation.
# A short face is printed before the native 3D press. The interactive viewer
# shows the numeric forecast beside the dealt cards during focus only.
ritual = Path("scripts/event/table_ritual.gd")
src = ritual.read_text()
old = '\tvar heading := _type(page,"Action",action,109,38,17,SKIN.EVENT_TITLE,Color("2a160c"))'
assert src.count(old)==1
src = src.replace(old, '''    if id=="whispering_well" and RunState.can_recruit_companion("mage"):
        action = ["ОТДАТЬ КРОВЬ","БРОСИТЬ МОНЕТЫ","ОТОЙТИ"][index]
        cost = ["Шрам · −12 макс. HP",cost.replace("золота","золотых"),"Без платы"][index]
        outcome = ["Маг вступит в отряд.\\nШрам останется.","Маг вступит в отряд.\\nБез шрама.","Маг будет потерян\\nдо конца забега."][index]
'''.replace("    ","\t") + old)
src=src.replace('var effect_y := price_y + price_h','var effect_y := price_y + price_h + (5 if id=="whispering_well" else 0)')
ritual.write_text(src)
