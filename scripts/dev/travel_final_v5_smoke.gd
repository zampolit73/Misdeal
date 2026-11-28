extends SceneTree
const FILM := preload("res://scripts/travel/cinematic_v5/final_v5.gd")
const VIS := preload("res://scripts/travel/travel_actor_visuals.gd")
# Read against the committed Batch03 paintings, not the displayed choice label.
# Several choices share the same initial action but yield different physical results.
const CARD_EXPECTED := {
	"reveal_gold":["mask","old_coins"], "reveal_relic":["empty_face","wrapped_relic"],
	"reveal_relic_empty":["empty_face","old_coins"],
	"reveal_upgrade":["lines","upgrade_reward"], "reveal_upgrade_empty":["shattered","old_coins"],
	"bribe":["lines","old_coins"], "bribe_scar":["red_lines","old_coins"],
	"burn_debt":["burnt",""], "burn_gold":["shattered","old_coins"],
	"witnessless":["witnesses","old_coins"],
	"scarred_relic":["red_lines","wrapped_relic"], "scarred_empty":["red_lines","old_coins"],
	"riskbound_upgrade":["risk_lines","risk_reward"], "riskbound_empty":["risk_lines","old_coins"],
	"leave":["blank",""]
}
const PARTIES := [["knight"],["mage","ranger"],["knight","ranger","mage"]]
var cases := 0
var checks := 0
var failures := 0
func _initialize() -> void:
	_run.call_deferred()
func _check(ok: bool, what: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(what)
func _key(stage: Node2D, slot: String) -> String:
	var prop: Sprite2D=stage.transactions.pieces.get(slot)
	return str(prop.get_meta("prop_key")) if is_instance_valid(prop) and prop.visible else ""
func _run() -> void:
	var stage := FILM.new()
	root.add_child(stage)
	for id in FILM.FINAL_IDS:
		for party in PARTIES:
			for action in FILM.final_actions(id,party):
				var context: String=id+"/"+action+"/"+str(party)
				var dog: bool="ranger" in party
				_check(stage.configure_scene(id,party,action,dog),context+" configure")
				if not stage.available: continue
				cases+=1
				var original: Node2D=stage.world
				var initial: Dictionary=stage.party_feet.duplicate()
				for t in [0.0,1.2,2.82,3.21,3.55,4.2,5.2,6.6]:
					stage.seek(t)
					_check(stage.world==original and stage.plate.visible and stage.visible_roles.size()==party.size(),context+" continuous actual party")
					_check(stage.action==action and stage.prop_changed==(t>=3.22 and action not in ["leave","passed"]),context+" exact action clock")
					_check(is_instance_valid(stage.jack)==dog,context+" companion")
					for role in party:
						var actor: Sprite2D=stage.actors[role]
						var foot: Vector2=stage.party_feet[role]
						var bounds:=VIS.logical_image(actor.texture).get_used_rect()
						_check(absf(actor.position.y+(float(bounds.end.y)-48.0)*actor.scale.y-foot.y)<0.03,context+" planted soles")
						_check(actor.texture.get_image().get_width()==288 and stage.current_frame[role].height*stage.world.scale.x<280.0,context+" HD human scale")
					if dog:
						_check(absf(stage.jack.scale.x*56.0-stage._ppm(stage.dog_foot.y)*0.95)<0.02,context+" adult dog")
					if action in ["leave","passed"]:
						_check(stage.action_role.is_empty(),context+" no forced interaction on pass")
					if id=="unsent_letters":
						_check(is_instance_valid(stage.transactions.bird),context+" one actual bird")
						_check(stage.transactions.bird.visible==(action!="release" or t<5.72),context+" exact pigeon flight")
						if t>=4.2 and t<5.72 and action=="release":
							_check(_key(stage,"letter")=="envelope",context+" one carried letter")
					if id=="faceless_card" and t<3.22:
						_check(_key(stage,"card")=="blank" and _key(stage,"coins")=="" and _key(stage,"upgrade")=="" and _key(stage,"reliquary")=="",context+" no premature resolved state")
					if t>=3.55:
						match id:
							"banner_seamstress":
								_check(stage.result_patch.visible==(action=="bandages"),context+" cut banner only on bandages")
							"false_weights":
								_check(stage.result_patch.visible==(action=="fair"),context+" opened storage only on fair")
								_check((_key(stage,"bribe")=="coins")== (action=="silence"),context+" bribe coins")
							"last_signal":
								_check(stage.result_patch.visible==(action=="salvage"),context+" empty pole only on salvage")
								_check((_key(stage,"torn")=="torn")== (action=="truth"),context+" torn promise")
							"faceless_card":
								var expected: Array=CARD_EXPECTED[action]
								_check(_key(stage,"card")==expected[0],context+" exact original card face")
								var reward_keys: Array[String]=[]
								for slot in ["coins","upgrade","reliquary"]:
									var key := _key(stage,slot)
									if not key.is_empty(): reward_keys.append(key)
								_check(reward_keys==([] if expected[1]=="" else [expected[1]]),context+" exact original reward object (no duplicate)")
								_check((_key(stage,"card") in ["burnt","shattered"])==(action.begins_with("burn_") or action=="reveal_upgrade_empty"),context+" burnt state")
								_check((_key(stage,"card")=="witnesses")==(action=="witnessless"),context+" witnesses")
								_check((_key(stage,"upgrade")!="")== (action in ["reveal_upgrade","riskbound_upgrade"]),context+" upgrade outcome")
								_check((_key(stage,"reliquary")=="wrapped_relic")== (action in ["reveal_relic","scarred_relic"]),context+" relic outcome")
								_check((_key(stage,"coins")=="old_coins")== (action in ["reveal_gold","reveal_relic_empty","reveal_upgrade_empty","burn_gold","scarred_empty","riskbound_empty","bribe","bribe_scar","witnessless"]),context+" coin outcome")
				stage.seek(0)
				_check(stage.party_feet==initial and not stage.prop_changed,context+" deterministic replay")
	_check(not stage.configure_scene("unsent_letters",["knight"],"leave"),"reject invalid action")
	_check(not stage.configure_scene("faceless_card",["mage","ranger"],"witnessless"),"reject ineligible party")
	_check(not stage.configure_scene("false_weights",["knight","knight"],"fair"),"reject duplicate role")
	var preview := (load("res://scenes/dev/travel_final_v5_preview.tscn") as PackedScene).instantiate()
	root.add_child(preview)
	preview.set_process(false)
	_check(preview.stage.available,"F6 scene")
	for key in [KEY_X,KEY_X,KEY_X,KEY_X,KEY_LEFT,KEY_1,KEY_Q,KEY_E,KEY_J,KEY_P,KEY_R,KEY_Z,KEY_3]:
		var event := InputEventKey.new()
		event.pressed=true
		event.keycode=key
		preview._unhandled_key_input(event)
		_check(preview.stage.available,"F6 controls")
	preview.free()
	stage.free()
	print("TRAVEL_FINAL_V5_SMOKE: %d contexts · %d checks · %d failures"%[cases,checks,failures])
	quit(0 if failures==0 else 1)
