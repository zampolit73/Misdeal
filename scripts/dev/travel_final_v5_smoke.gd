extends SceneTree
const FILM := preload("res://scripts/travel/cinematic_v5/final_v5.gd")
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
func _visible(stage: Node2D, key: String) -> bool:
	var prop: Sprite2D=stage.transactions.layers.get(key)
	return is_instance_valid(prop) and prop.visible

func _exact_source(layer: Sprite2D, path: String) -> bool:
	if layer.get_meta("source_path","")!=path: return false
	var img := Image.new()
	if img.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK: return false
	return layer.texture.get_image().get_data()==img.get_data()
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
				_check(stage.plate.texture.get_size()==Vector2(1280,720),context+" new integrated plate")
				if id=="faceless_card":
					var source_result: String = "res://assets/pixel/travel/batch_03/scene_08_faceless_card/outcomes/"+action+".png"
					_check(_exact_source(stage.transactions.layers.card_result,source_result),context+" exact original outcome image")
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
						_check(actor.texture.get_image().get_width()==288 and stage.current_frame[role].height*stage.world.scale.x<390.0,context+" HD human scale")
					if dog:
						_check(absf(stage.jack.scale.x*56.0-stage._ppm(stage.dog_foot.y)*0.95)<0.02,context+" adult dog")
					if action in ["leave","passed"]:
						_check(stage.action_role.is_empty(),context+" no forced interaction on pass")
					var after: bool=t>=3.22 and action not in ["leave","passed"]
					match id:
						"unsent_letters":
							_check(is_instance_valid(stage.transactions.bird),context+" one original bone pigeon")
							_check(stage.transactions.bird.visible==(action!="release" or t<5.95),context+" exact bird flight")
							_check(stage.transactions.reaction.paper.visible==(after and action=="read"),context+" original opened paper")
							if t>=3.55 and t<5.95 and action=="release":
								_check(stage.transactions.reaction.letter.visible,context+" one carried envelope")
						"banner_seamstress":
							for state in ["passed","standard","bandages"]:
								_check(_visible(stage,"station_"+state)==(state==(action if after else "passed")),context+" exact source station state")
						"false_weights":
							_check(_visible(stage,"source_scarecrows"),context+" original registered scarecrow pixels")
							for key in ["ledger_fair","floor_fair"]:
								_check(_visible(stage,key)==(after and action=="fair"),context+" actual sacks/ledger/spilled grain")
							var door: Node2D=stage.transactions.storage_door
							_check(is_instance_valid(door) and door.gate.polygon.size()==4,context+" hinged grille")
							_check(door.gate.polygon[0]==door.HINGE_TOP and door.gate.polygon[3]==door.HINGE_BOTTOM,context+" fixed door hinge")
							_check(_visible(stage,"storage_fair")==(action=="fair" and t>door.INTERIOR_START),context+" open sack behind grille")
							_check(_visible(stage,"storage_gate_occlusion"),context+" original frame and scale occlusion")
							if action!="fair" or t<door.OPEN_START:
								_check(door.opening==0.0 and door.interior_alpha==0.0,context+" store remains closed")
							elif t>=door.OPEN_END:
								_check(door.opening==1.0 and door.interior_alpha==1.0 and door.gate.polygon[1].x<door.HINGE_TOP.x,context+" fully open gate visible")
							else:
								_check(door.opening>0.0 and door.opening<1.0,context+" actual hinged motion")
							_check(_visible(stage,"bribe_silence")==(after and action=="silence"),context+" original payment")
							var spill: Node2D=stage.transactions.grain_spill
							_check(is_instance_valid(spill)==(action=="fair"),context+" spill only on opened storage")
							if is_instance_valid(spill):
								_check(spill.floor_progress>=0.0 and spill.floor_progress<=1.0,context+" bounded trail reveal")
								if not after:
									_check(spill.floor_progress==0.0 and spill.airborne.is_empty() and spill.rolling.is_empty(),context+" no grain before opening")
								if t==3.55:
									_check(not spill.airborne.is_empty() and spill.floor_progress==0.0,context+" falling kernels precede floor")
								if t==4.2:
									_check(not spill.airborne.is_empty() and not spill.rolling.is_empty() and spill.floor_progress>0.0 and spill.floor_progress<1.0,context+" active pour/bouncing and progressive trail")
								if t==6.6:
									_check(spill.floor_progress==1.0 and spill.airborne.is_empty() and spill.rolling.is_empty() and spill.settled_connector.size()==38,context+" settled original trail and connector")

						"last_signal":
							_check(_visible(stage,"signal_result")==after,context+" exact settled watchman state")
							var pose_count := 0
							for pose in stage.transactions.signal_poses:
								if pose.visible: pose_count+=1
							_check(pose_count==int(action=="salvage" and t>=2.45 and not after),context+" original local watchman pose")
						"faceless_card":
							_check(_visible(stage,"card_result")==after,context+" one exact source card face and reward patch")
				if id=="false_weights" and action=="fair":
					stage.seek(4.2)
					var spill: Node2D=stage.transactions.grain_spill
					var snapshot: Array=[spill.airborne.duplicate(true),spill.rolling.duplicate(true),spill.floor_progress,spill.settled_connector.duplicate(true),stage.transactions.storage_door.gate.polygon.duplicate()]
					stage.seek(6.6)
					stage.seek(4.2)
					_check(snapshot==[spill.airborne,spill.rolling,spill.floor_progress,spill.settled_connector,stage.transactions.storage_door.gate.polygon],context+" deterministic spill and gate on rewind")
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
