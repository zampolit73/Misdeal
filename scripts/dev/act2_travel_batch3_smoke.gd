extends SceneTree
const FILM := preload("res://scripts/travel/act2_batch3_motion.gd")
const PREVIEW := "res://scenes/dev/act2_travel_batch3.tscn"
const VIS := preload("res://scripts/travel/travel_actor_visuals.gd")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool,label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("TRAVEL II forest: "+label)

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
	var story: Array = view._story()
	for s in story.size():
		var p: Dictionary=story[s]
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
				_check(state.get_event_outcome(p.id)==branch.id and stage.roles==state.party_roles and history==1,"exact resolved roster and event")
				_check(gold==40+int(branch.get("gold",0)),"resolved gold")
				for flag in branch.get("flags",[]):
					_check(facts.has(flag),"actual path fact "+str(flag))
				for role in stage.roles:
					_check(is_equal_approx(float(health[role]),maxf(1.0,state.get_hero_max_hp(role)-30.0)+float(branch.get("heal",0))),"actual healing delta")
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
						var resting: bool=branch.id=="rest" and t>=3.6+rank*0.12 and t<5.48-rank*0.06
						_check((stage.current_frame[role].clip=="kneel")==resting,"living kneel only during paid rest")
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
									_check(not bounds.intersects(_silhouette(stage.actors[other])),"waiting silhouettes separate %s %s %s %s" % [branch.id,role,other,t])
					# Branch-specific physical outcomes, and only actual economic effects.
					if s==0:
						var picked: bool=t>=(4.65 if branch.id=="share" else 5.05)
						_check(stage.layer_nodes.grain.visible!=picked,"grain exists exactly once")
						_check((stage.layer_nodes.carter.texture==stage.layer_frames.carter[1])==picked,"carter actually carries grain after handoff")
					if s==1:
						var housed: bool=branch.id=="shelter" and t>=4.5
						_check((stage.layer_nodes.family.texture==stage.layer_frames.family[1])==housed,"family only occupies rest pose when shelter given")
						_check(stage.layer_nodes.blanket.visible!=housed,"no duplicated blanket")
					if s==2:
						var packing: bool=branch.id=="escort" and t>=3.55 and t<5.25
						_check((stage.layer_nodes.runner.texture==stage.layer_frames.runner[1])==packing,"packing cels only on escort")
						_check(stage.layer_nodes.supplies.visible==(branch.id=="escort" and t>=3.4 and t<5.25),"supplies only on escort")
					var paid: bool=branch.id in ["reserve","rest","hire"] and t>=3.4 and t<4.75
					if not (branch.id=="reserve" and t<3.45):
						_check(stage.layer_nodes.purse.visible==paid,"purse only where actual payment")
				stage.seek(0.0)
				_check(state.gold==gold and state.hero_current_hp==health and view.model.facts==facts and view.model.history.size()==history,"seek cannot mutate resolver")
				_check(stage.layer_nodes.values().all(func(node): return node.texture!=null),"no missing texture")
	_check(cases==49,"seven outcomes / seven parties")
	view.free()
	print("TRAVEL II forest: %d/%d checks; %d failures; %d cases" % [checks-failures,checks,failures,cases])
	quit(0 if failures==0 else 1)
