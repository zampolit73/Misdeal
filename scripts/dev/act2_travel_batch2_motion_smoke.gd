extends SceneTree
const FILM := preload("res://scripts/travel/act2_batch2_motion.gd")
const STORY := preload("res://resources/travel/act2/batch2_storyboard.json")
const PREVIEW := "res://scenes/dev/act2_travel_batch2_motion.tscn"
const VIS := preload("res://scripts/travel/travel_actor_visuals.gd")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool,label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("TRAVEL II motion: "+label)

# Exact HD alpha bounds, not the transparent logical frame.
func _silhouette(node: Sprite2D) -> Rect2:
	var image := node.texture.get_image()
	var used := image.get_used_rect()
	var logical := node.texture.get_size()
	var ratio := logical / Vector2(image.get_size())
	var local := Vector2(used.position)*ratio-logical*0.5
	var extent := Vector2(used.size)*ratio
	if node.flip_h:
		local.x = -local.x-extent.x
	return Rect2(node.position+local*node.scale,extent*node.scale)

func _run() -> void:
	var view: Control = (load(PREVIEW) as PackedScene).instantiate()
	root.add_child(view)
	await process_frame
	_check(view.safe and is_instance_valid(view.stage),"isolated F6 with real layers")
	if not is_instance_valid(view.stage):
		quit(1)
		return
	var cases := 0
	for s in STORY.data.size():
		var p: Dictionary=STORY.data[s]
		for b in p.branches.size():
			var branch: Dictionary=p.branches[b]
			for roster in view.PARTIES.size():
				cases+=1
				view.scene_index=s
				view.branch_index=b
				view.party_index=roster
				_check(view.replay(),"real resolver: "+p.id+"/"+branch.id)
				if not is_instance_valid(view.stage):
					quit(1)
					return
				var stage: Node2D=view.stage
				var state: Node=view.state
				var gold: int=state.gold
				var health: Dictionary=state.hero_current_hp.duplicate()
				var facts: Dictionary=view.model.facts.duplicate()
				var history: int=view.model.history.size()
				_check(stage.available and stage.required_missing(p.id).is_empty() and stage.action==branch.id,"all authored layers loaded")
				_check(state.get_event_outcome(p.id)==branch.id and stage.roles==state.party_roles and history==(2 if branch.id=="restore_iron" else 1),"exact resolved roster and event")
				_check(gold==40+int(branch.gold),"resolved gold")
				for flag in branch.flags:
					_check(facts.has(flag),"actual path fact "+str(flag))
				if branch.id=="restore_iron":
					_check(facts.has("repair_iron") and state.get_event_outcome("act2_horseshoe_on_door")=="iron","true preceding iron choice")
				for role in stage.roles:
					_check(is_equal_approx(float(health[role]),maxf(1.0,state.get_hero_max_hp(role)-30.0)+float(branch.heal)),"actual healing delta")
				for t in [0.0,0.7,1.6,2.7,3.2,3.6,4.2,4.9,5.3,5.8,6.5,7.6,8.4,9.6]:
					stage.seek(t)
					for role in stage.roles:
						var actor: Sprite2D=stage.actors[role]
						var rank: int=stage.roles.find(role)
						var foot: Vector2=stage.party_feet[role]
						var bounds := _silhouette(actor)
						var before: Vector2=stage._route(maxf(0.0,t-0.01),rank)
						var after: Vector2=stage._route(minf(FILM.FILM_END,t+0.01),rank)
						var moving: bool=stage.current_frame[role].clip=="walk"
						var sole:=float(VIS.logical_image(actor.texture).get_used_rect().end.y)
						_check(absf(actor.position.y+(sole-48)*actor.scale.y-foot.y)<0.02,"grounded approved hero")
						if moving and absf(after.x-before.x)>0.001:
							_check(actor.flip_h==(after.x<before.x),"correct signed facing")
						if not stage.motion.get("boat_route",false) or t<=FILM.BOARD_START:
							var right: bool=stage.profile.side>0
							_check(bounds.position.x>=float(stage.profile.clear) if right else bounds.end.x<=float(stage.profile.clear),"protected action zone %s %s %s %s" % [p.id,branch.id,role,t])
						if t>=FILM.IN_END and t<=minf(FILM.OUT_START,FILM.BOARD_START if branch.id=="boat" else FILM.OUT_START):
							_check(bounds.position.x>=0 and bounds.end.x<=1280,"whole waiting hero in frame")
							for key in stage.npc_shadows:
								var npc: Sprite2D=stage.layer_nodes[key]
								if npc.visible:
									_check(not bounds.intersects(_silhouette(npc)),"hero does not hide NPC")
							for other in stage.roles:
								if stage.roles.find(other)<rank:
									_check(not bounds.intersects(_silhouette(stage.actors[other])),"waiting silhouettes separate")
						if branch.id=="boat" and t>=FILM.SAIL_START:
							_check(not moving and stage.boarded[role] and not stage.shadows[role].visible,"passenger not walking or casting ground shadow")
							_check(foot.is_equal_approx(stage._vec(stage.profile.seats[rank])+stage._boat_offset(t)),"passenger follows shared boat")
					if s==1:
						var gear: Sprite2D=stage.layer_nodes.gear
						var repaired: bool=stage.motion.get("spin",false) and t>4.9
						_check(is_zero_approx(gear.rotation)==not repaired,"gear only spins in repair")
						_check((float(stage.plate.material.get_shader_parameter("turns"))>0.0)==repaired,"millstone phase only after repair")
						_check(stage.flour_particles.size()==20 and stage.flour_particles.all(func(node):return node.visible==repaired),"flour only after repair")
					if s==2:
						var boat: Sprite2D=stage.layer_nodes.boat
						var front: Sprite2D=stage.layer_nodes.hull_front
						_check(boat.position.is_equal_approx(front.position) and boat.scale.is_equal_approx(front.scale),"hull exact common transform")
						_check(stage.layer_nodes.boatman.visible==(branch.id=="boat" and t>=5.29),"actual ferry driver only when hired")
						if branch.id=="boat" and t>=FILM.SAIL_START:
							var boat_bounds:=_silhouette(boat)
							for role in stage.roles:
								_check(boat_bounds.has_point(stage.party_feet[role]),"passengers inside boat bounds")
							var driver: Sprite2D=stage.layer_nodes.boatman
							_check(boat_bounds.has_point(driver.position) and driver.z_index<front.z_index,"driver within vessel behind hull")
				stage.seek(0.0)
				_check(state.gold==gold and state.hero_current_hp==health and view.model.facts==facts and view.model.history.size()==history,"seek cannot mutate resolver")
				_check(stage.layer_nodes.values().all(func(node): return node.texture!=null),"no missing texture")
	_check(cases==63,"nine outcomes / seven parties")
	view.free()
	print("TRAVEL II motion: %d/%d checks; %d failures; %d cases" % [checks-failures,checks,failures,cases])
	quit(0 if failures==0 else 1)
