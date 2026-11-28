extends SceneTree
const FILM := preload("res://scripts/travel/cinematic_v5/ritual_v5.gd")
const VIS := preload("res://scripts/travel/travel_actor_visuals.gd")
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
	for id in FILM.RITUAL_IDS:
		for party in PARTIES:
			for action in FILM.ritual_actions(id,party):
				var context: String=id+"/"+action+"/"+str(party)
				var dog: bool="ranger" in party
				_check(stage.configure_scene(id,party,action,dog),context+" configure")
				if not stage.available: continue
				cases+=1
				var original: Node2D=stage.world
				var initial: Dictionary=stage.party_feet.duplicate()
				for t in [0.0,1.2,2.82,3.21,3.55,4.2,5.2,6.6]:
					stage.seek(t)
					_check(stage.world==original and stage.plate.visible and stage.visible_roles.size()==party.size(),context+" one scene actual party")
					_check(stage.prop_changed==(t>=3.22 and action!="leave"),context+" exact outcome clock")
					_check(is_instance_valid(stage.jack)==dog,context+" companion")
					for role in party:
						var actor: Sprite2D=stage.actors[role]
						var foot: Vector2=stage.party_feet[role]
						var bounds:=VIS.logical_image(actor.texture).get_used_rect()
						_check(absf(actor.position.y+(float(bounds.end.y)-48.0)*actor.scale.y-foot.y)<0.03,context+" planted soles")
						_check(actor.texture.get_image().get_width()==288 and stage.current_frame[role].height*stage.world.scale.x<266.0,context+" HD human scale")
					if dog:
						_check(absf(stage.jack.scale.x*56.0-stage._ppm(stage.dog_foot.y)*0.95)<0.02,context+" adult dog")
					if t==0.0:
						match id:
							"bone_tax": _check(_key(stage,"dish")=="empty_dish",context+" initial dish")
							"moon_seal": _check(_key(stage,"seal")=="seal",context+" intact seal")
							"echo_crypt": _check(not stage.resolved_patch.visible and _key(stage,"offering")=="coin_pile",context+" closed crypt")
					if t>=3.55:
						match id:
							"bone_tax":
								_check(stage.resolved_patch.visible==(action=="force"),context+" distinct guard outcome")
								_check(_key(stage,"dish")==("stake" if action=="gold" else ("blood_dish" if action=="blood" else "empty_dish")),context+" exact toll")
							"moon_seal":
								_check((_key(stage,"seal")=="seal")== (action=="leave"),context+" no duplicate seal")
								_check((_key(stage,"charred")=="charred")== (action=="burn"),context+" burnt seal")
								_check((_key(stage,"reward")=="coin_pile")== (action in ["keep","sell"]),context+" coin result")
							"echo_crypt":
								_check(stage.resolved_patch.visible==(action.begins_with("relic_") or action.begins_with("empty_")),context+" door exact state")
								_check((_key(stage,"relic")=="reliquary")==action.begins_with("relic_"),context+" relic outcome")
								_check((_key(stage,"empty")=="empty_box")==action.begins_with("empty_"),context+" empty outcome")
								_check((_key(stage,"dispatches")=="dispatches")== (action.begins_with("listen_") or action in ["relic_kept","empty_kept"]),context+" exact dispatches")
				stage.seek(0)
				_check(stage.party_feet==initial and not stage.prop_changed,context+" deterministic replay")
	_check(not stage.configure_scene("bone_tax",["knight"],"leave"),"reject unknown action")
	_check(not stage.configure_scene("moon_seal",["knight","knight"],"keep"),"reject duplicate role")
	var preview := (load("res://scenes/dev/travel_ritual_v5_preview.tscn") as PackedScene).instantiate()
	root.add_child(preview)
	preview.set_process(false)
	_check(preview.stage.available,"F6 scene")
	for key in [KEY_X,KEY_X,KEY_LEFT,KEY_1,KEY_Q,KEY_E,KEY_J,KEY_P,KEY_R,KEY_Z,KEY_3]:
		var event := InputEventKey.new()
		event.pressed=true
		event.keycode=key
		preview._unhandled_key_input(event)
		_check(preview.stage.available,"F6 controls")
	preview.free()
	stage.free()
	print("TRAVEL_RITUAL_V5_SMOKE: %d contexts · %d checks · %d failures"%[cases,checks,failures])
	quit(0 if failures==0 else 1)
