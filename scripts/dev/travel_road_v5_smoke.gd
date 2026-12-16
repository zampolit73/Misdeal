extends SceneTree
const VIS := preload("res://scripts/travel/travel_actor_visuals.gd")
const ROAD := preload("res://scripts/travel/cinematic_v5/road_v5.gd")
const PARTIES := [["knight"],["ranger"],["mage"],["knight","ranger"],["knight","mage"],["ranger","mage"],["knight","ranger","mage"]]
var cases := 0
var checks := 0
var errors := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, message: String) -> void:
	checks+=1
	if not condition:
		errors+=1
		push_error(message)

func _run() -> void:
	var stage := ROAD.new()
	root.add_child(stage)
	for id in ROAD.IDS:
		for party in PARTIES:
			for action in ROAD.scene_actions(id,party):
				cases+=1
				var caption := "%s/%s/%s" % [id,action,str(party)]
				_check(stage.configure_scene(id,party,action,"ranger" in party,true),caption+" config")
				if not stage.available: continue
				var initial := stage.party_feet.duplicate()
				var new_climb: bool = id=="whispering_well" and action.begins_with("rescue_")
				_check(stage.well_recovery_preview==new_climb,caption+" new mage only for actual rescue outcomes")
				var new_loss: bool = id=="whispering_well" and action=="leave_lost"
				_check(stage.well_loss_preview==new_loss,caption+" canonical loss only for actual loss outcome")
				if id=="rattling_bridge" and action in ["abandon","loot_recruitment"]:
					var poses := [0,0,1,2,1,0] if action=="abandon" else [0,1,1,1,1,0]
					var times := [0.0,3.55,3.98,4.30,5.2,0.0]
					for i in times.size():
						stage.seek(times[i])
						var seated := stage.waiting_layer
						_check(seated.visible and not stage.actors.has("ranger") and seated.texture==stage.ranger_poses[poses[i]],caption+" stranded pose")
						var sole := float(VIS.logical_image(seated.texture).get_used_rect().end.y)-48.0
						_check(absf(seated.position.y+sole*seated.scale.y-500.0)<0.01,caption+" planted on deck")
				if stage.joining=="ranger":
					for f in 6:
						stage.seek(ROAD.RISE_TIMES[f]+0.001)
						_check(stage.actors.ranger.texture==stage.ranger_poses[f],caption+" recovery pose")
						_check(stage.party_feet.ranger==Vector2(966,500),caption+" planted rise")
						_check(stage.actors.ranger.visible==(f>0) and stage.waiting_layer.visible==(f==0),caption+" one Ranger")
					var steps := {}
					for tick in range(159):
						stage.seek(tick/24.0)
						if tick>=78:
							var dog_foot: Vector2 = stage.jack_shadow.position
							_check(dog_foot.x>stage.party_feet[stage.order[0]].x+65 and dog_foot.x<stage.party_feet.ranger.x-60,caption+" separate Jack lane")
							_check(dog_foot.y>stage.party_feet.ranger.y and dog_foot.x<1114.0-0.51*(dog_foot.y-275.0),caption+" Jack inside near rail")
						if tick>=102:
							_check(stage.current_frame.ranger.clip=="walk" and stage.actors.ranger.texture==stage.ranger_stride[stage.current_frame.ranger.frame],caption+" local walking sheet after turn")
							steps[stage.current_frame.ranger.frame]=true
							if tick==102: _check(stage.current_frame.ranger.frame==0,caption+" continuous contact foot")
						_check(stage.party_feet.ranger.x>stage.party_feet[stage.order[0]].x+64,caption+" clear rescue lane")
					_check(steps.size()==6,caption+" complete stride")
					stage.seek(0.0)
					_check(stage.waiting_layer.texture==stage.ranger_poses[0] and stage.waiting_layer.visible,caption+" seated replay")
				if id=="whispering_well":
					var paid: bool = action.begins_with("pay_") or action=="rescue_gold"
					_check(is_instance_valid(stage.well_coin)==paid,caption+" paid shots only")
					_check(is_instance_valid(stage.well_gift)==(action=="gift_upgrade"),caption+" flask only for gift")
					_check(is_instance_valid(stage.well_blood)==(action=="rescue_blood"),caption+" blood only for blood rescue")
					if action in ["gift_upgrade","rescue_blood"]:
						stage.seek(2.60)
						_check(not stage.world.visible and stage.well_stage.is_visible_in_tree(),caption+" party out of insert")
						_check(stage.well_stage.scale.x>2.0 and stage.world.scale.x<1.2,caption+" independent well camera")
						for hero in stage.actors.values():
							_check(not hero.is_visible_in_tree(),caption+" no actor in detail")
						stage.seek(4.55)
						_check(stage.world.visible and stage.world.transform==stage.well_stage.transform,caption+" return to shared framing")
						stage.seek(0.0)
					if action=="rescue_blood":
						var blood := stage.well_blood
						stage.seek(2.50)
						var bead := blood.bead.global_position
						_check(blood.bead.is_visible_in_tree() and stage.waiting_layer.is_visible_in_tree(),caption+" payment beside waiting Mage")
						stage.seek(2.69)
						_check(blood.bead.global_position.y>bead.y and blood.bead.position.x>570.0,caption+" falling clear of Mage")
						stage.seek(2.75)
						_check(not blood.bead.visible and blood.age>0.0,caption+" water contact")
						stage.seek(3.16)
						_check(blood.cloth.position.is_equal_approx(blood.REST) and not stage.state_layer.visible,caption+" folded cloth registered")
						stage.seek(ROAD.HANDOFF)
						_check(stage.world.visible and stage.actors.mage.is_visible_in_tree() and not blood.cloth.visible and stage.state_layer.modulate.a==1.0,caption+" single cloth during rise")
						stage.seek(2.50)
						_check(blood.bead.global_position.is_equal_approx(bead) and not stage.state_layer.visible,caption+" repeat without residue")
						stage.seek(0.0)
						_check(not blood.visible and stage.world.visible,caption+" origin reset")
					if action=="gift_upgrade":
						var gift := stage.well_gift
						var rest := gift.flask.transform
						stage.seek(ROAD.HANDOFF-0.55)
						_check(stage.shot=="detail" and gift.palm.visible and gift.thumb.visible,caption+" hand reaches flask")
						_check(gift.flask.transform.is_equal_approx(rest),caption+" flask stays until contact")
						for offset in [-0.38,-0.15,0.0,0.24,0.52]:
							stage.seek(ROAD.HANDOFF+offset)
							_check(gift.palm.transform==gift.thumb.transform and gift.palm.position==gift.flask.position,caption+" registered grip")
							_check(not gift.stain.is_visible_in_tree() or gift.stain.modulate.a==0.0,caption+" dry until drop")
						stage.seek(ROAD.HANDOFF)
						_check(gift.flask.to_global(gift.MOUTH).y>720.0 and gift.contact.modulate.a==0.0,caption+" drink at camera")
						stage.seek(ROAD.HANDOFF+0.43)
						var sample := gift.drop.global_position
						_check(gift.drop.visible and not is_instance_valid(stage.well_coin),caption+" one last drop")
						stage.seek(ROAD.HANDOFF+0.52)
						_check(gift.drop.global_position.y>sample.y,caption+" falling water")
						stage.seek(ROAD.HANDOFF+1.12)
						_check(stage.shot=="wide" and not gift.palm.visible and not gift.drop.visible and gift.stain.modulate.a>0.7,caption+" wet stone after sip")
						_check(gift.flask.transform.is_equal_approx(rest) and gift.contact.modulate.a==1.0,caption+" flask grounded")
						stage.seek(ROAD.HANDOFF+0.43)
						_check(gift.drop.global_position.is_equal_approx(sample),caption+" reversible gift")
						stage.seek(0.0)
						_check(not gift.stain.is_visible_in_tree() and not gift.thumb.visible and not gift.drop.visible,caption+" clean restart")
					if paid:
						stage.seek(ROAD.WELL_THROW-0.01)
						_check(not stage.well_coin.visible,caption+" no early coin")
						stage.seek(ROAD.WELL_THROW)
						var start_coin := stage.well_coin.position
						_check(stage.well_coin.visible and not stage.state_layer.visible,caption+" throw precedes reward")
						stage.seek(ROAD.HANDOFF-0.30)
						var arc := stage.well_coin.transform
						_check(arc.origin.y<260.0 and arc.origin.x<start_coin.x,caption+" clears rim")
						stage.seek(ROAD.HANDOFF)
						_check(not stage.well_coin.visible and stage.state_layer.visible,caption+" one handoff")
						_check(stage.well_coin.position.distance_to(stage.ripple.transform*Vector2(489,344))<0.01,caption+" ripple at impact")
						stage.seek(ROAD.HANDOFF+0.34)
						if not new_climb:
							_check((stage.state_layer.transform*Vector2(555,380)).y<340.0,caption+" reward above water")
							for role in party:
								_check(stage.party_feet[role].x>760,caption+" keep rim clear")
						stage.seek(ROAD.HANDOFF+0.72)
						_check(stage.state_layer.transform.is_equal_approx(Transform2D.IDENTITY) and stage.state_layer.modulate.is_equal_approx(Color.WHITE),caption+" exact painted resting pose")
						stage.seek(ROAD.HANDOFF-0.30)
						_check(stage.well_coin.visible and stage.well_coin.transform==arc and not stage.state_layer.visible,caption+" deterministic reverse seek")
				_check(stage.well_grips.size()==(2 if new_loss else 0),caption+" grips only on canonical refusal")
				if new_loss:
					var start: Vector2 = stage.waiting_layer.position
					_check(stage.waiting_layer.texture==stage.well_mage_poses[0] and not stage.actors.has("mage"),caption+" same approved Mage without new party actor")
					_check(not is_instance_valid(stage.state_layer) and not is_instance_valid(stage.sink_layer),caption+" no old painted Mage")
					stage.seek(ROAD.HANDOFF-0.1)
					_check(stage.shot=="detail" and not stage.world.visible and stage.well_stage.scale.x>2.0 and stage.world.scale.x<1.2,caption+" refusal insert isolates party scale")
					_check(stage.waiting_layer.position==start and not stage.well_rim.visible,caption+" both hands still on the lip before refusal")
					stage.seek(ROAD.HANDOFF+0.19)
					var slip := stage.waiting_layer.transform
					_check(not stage.well_grips[0].visible and stage.well_grips[1].is_visible_in_tree(),caption+" one last grip")
					var knuckles := Vector2(17,36)
					_check((slip*knuckles).distance_to(start+knuckles*stage.waiting_layer.scale)<0.01,caption+" last grip stays pinned")
					stage.seek(ROAD.HANDOFF+0.35)
					_check(stage.waiting_layer.visible and stage.well_rim.visible and stage.waiting_layer.position.y>start.y,caption+" real descent behind original rim")
					stage.seek(ROAD.HANDOFF+0.46)
					_check(not stage.well_grips[1].visible and stage.waiting_layer.position.y>slip.origin.y,caption+" both hands clear before descent")
					var bounds := Rect2(VIS.logical_image(stage.waiting_layer.texture).get_used_rect())
					bounds.position -= Vector2(48,48)
					var lowest := 0.0
					for tick in range(86):
						stage.seek(ROAD.HANDOFF+tick*0.01)
						var projected := stage.waiting_layer.global_transform*bounds
						lowest = maxf(lowest,projected.end.y)
					_check(lowest<622.0,caption+" entire falling cel stays above narration even behind stone")
					stage.seek(ROAD.WELL_SINK_END)
					_check(not stage.waiting_layer.visible,caption+" Mage disappears into well")
					stage.seek(ROAD.HANDOFF+1.4)
					_check(stage.shot=="wide" and stage.world.visible and stage.world.transform==stage.well_stage.transform,caption+" party returns to same framing")
					stage.seek(ROAD.HANDOFF+0.19)
					_check(stage.waiting_layer.transform==slip and stage.well_grips[1].is_visible_in_tree(),caption+" reverse seek to last grip")
					stage.seek(0.0)
					_check(stage.waiting_layer.rotation==0.0 and stage.waiting_layer.modulate==Color(0.88,0.91,1.0) and not stage.well_grips[1].visible,caption+" reset light and pose")
					_check(stage.waiting_layer.visible and stage.waiting_layer.position==start,caption+" deterministic loss replay")
				if new_climb:
					for f in range(6):
						var time: float = ROAD.WELL_MAGE_TIMES[f]+0.001
						stage.seek(time)
						_check(stage.actors["mage"].texture==stage.well_mage_poses[f],caption+" dedicated climb cel")
						_check(stage.actors["mage"].visible==(f>0) and stage.waiting_layer.visible==(f==0),caption+" one same Mage through handoff")
					stage.seek(4.19)
					_check(stage.party_feet.mage.y>=550.0 and stage.shadows.mage.visible,caption+" grounded before walk")
					stage.seek(ROAD.ARRIVAL)
					for role in party:
						if role!="mage": _check(stage.party_feet[role].x>=805.0,caption+" waiting party clears climbing lane")
					stage.seek(0.0)
				_check(stage.actors.size()==party.size(),caption+" actual party only")
				for t in [0.0,1.2,2.54,3.21,3.23,3.7,4.3,5.5,6.6]:
					stage.seek(t)
					var expected: int = party.size() - (1 if not stage.joining.is_empty() and t<ROAD.HANDOFF else 0)
					_check(stage.visible_roles.size()==expected,caption+" recruit present only after handoff")
					if is_instance_valid(stage.waiting_layer) and not stage.joining.is_empty():
						_check(stage.waiting_layer.visible==(t<ROAD.HANDOFF),caption+" no duplicate waiting recruit")
					if is_instance_valid(stage.jack):
						_check(stage.jack.visible==("ranger" in stage.visible_roles),caption+" companion follows actual Ranger")
					var tr: Transform2D = stage.world.transform
					_check(tr.origin.x<=0.01 and tr.origin.y<=0.01 and tr.origin.x+1280*tr.x.length()>=1279.9 and tr.origin.y+720*tr.y.length()>=719.9,caption+" camera coverage")
					for role in party:
						var unit: Sprite2D = stage.actors[role]
						var foot: Vector2 = stage.party_feet[role]
						var height: float = stage.current_frame[role].height
						var bounds := VIS.logical_image(unit.texture).get_used_rect()
						_check(absf(unit.position.y+(float(bounds.end.y)-48)*unit.scale.y-foot.y)<0.02,caption+" actual frame sole")
						_check(height>0 and is_finite(height) and foot.is_finite(),caption+" finite ground projection")
						_check(unit.visible==(role in stage.visible_roles),caption+" correct actor identity")
					if id=="lost_purse":
						var detail: bool = t>=ROAD.INSERT_IN and t<ROAD.INSERT_OUT
						_check(stage.insert.visible==detail and stage.world.visible!=detail,caption+" exclusive wide/detail shot")
						if action!="untouched":
							_check(is_instance_valid(stage.insert_grip),caption+" original grip present")
							_check(not (stage.insert_grip.visible and stage.reaching_hand.visible),caption+" only one hand")
							_check(not stage.insert_grip.visible or (detail and t>=ROAD.HANDOFF),caption+" no early loot")
							_check(not stage.reaching_hand.visible or (detail and t<ROAD.HANDOFF),caption+" empty approach only")
						else:
							_check(not is_instance_valid(stage.insert_grip),caption+" no invented grip")
						if t>=ROAD.INSERT_OUT:
							_check(-tr.origin.x/tr.x.length()>390.0,caption+" stale baked purse offscreen")
						if detail and action!="untouched" and t>ROAD.HANDOFF+0.16:
							_check(stage.insert_result.modulate.a>0.99,caption+" final actual outcome visible")
					elif is_instance_valid(stage.state_layer) and action!="leave_lost":
						_check(stage.state_layer.visible==(t>=ROAD.HANDOFF),caption+" outcome committed at handoff")
				if id=="lost_purse" and action!="untouched":
					stage.seek(ROAD.HANDOFF-0.001)
					var reach := stage.reaching_hand.transform
					_check(stage.reaching_hand.visible and stage.reach_shadow.visible and stage.insert_result.modulate.a==0.0,caption+" empty reach")
					stage.seek(ROAD.HANDOFF)
					_check(stage.insert_grip.visible and not stage.reaching_hand.visible and stage.insert_result.modulate.a==1.0,caption+" atomic transfer")
					_check(reach.origin.distance_to(stage.insert_grip.position)<0.1,caption+" wrist registration")
					stage.seek(4.08)
					_check(not stage.insert_grip.visible and not stage.grip_shadow.visible,caption+" clean payoff")
					stage.seek(ROAD.HANDOFF-0.001)
					_check(stage.reaching_hand.visible and stage.reaching_hand.transform==reach,caption+" exact rewind")
				if id=="rattling_bridge" and action.begins_with("rush_"):
					stage.seek(2.90)
					for role in party:
						_check(stage.current_frame[role].clip=="walk",caption+" approach continues until slip")
					if action=="rush_success":
						var prior := float(stage.party_feet[party[0]].x)
						for sample in range(30,41):
							stage.seek(sample*0.1)
							_check(stage.party_feet[party[0]].x>prior and stage.current_frame[party[0]].clip=="walk",caption+" no success pause")
							prior = stage.party_feet[party[0]].x
					else:
						stage.seek(3.38)
						_check(stage.actors[party[0]].rotation < -0.1,caption+" leader reacts to slip")
						stage.seek(4.32)
						for role in party:
							_check(stage.current_frame[role].clip=="walk",caption+" ranks recover")
				if id=="rattling_bridge" and action=="careful":
					stage.seek(2.7)
					var before: Vector2 = stage.party_feet[party[0]]
					stage.seek(3.7)
					_check(stage.party_feet[party[0]].distance_to(before)>20.0,caption+" careful crosses without transaction stop")
				stage.seek(6.6)
				for role in party:
					_check(stage.party_feet[role].x>initial[role].x,caption+" progresses toward exit")
				stage.seek(0.0)
				_check(stage.party_feet==initial and not stage.prop_changed,caption+" deterministic replay")
			if "ranger" in party:
				var action: String = ROAD.scene_actions(id,party)[0]
				_check(stage.configure_scene(id,party,action,false) and not is_instance_valid(stage.jack),"no invented Jack")
	for crossing in ["careful","rush_success","rush_failure","scavenge"]:
		_check(stage.configure_scene("rattling_bridge",["knight"],crossing),"bridge fixture")
		_check(stage.planks.size()==(0 if crossing=="scavenge" else 7),"crossing-only geometry")
		stage.seek(3.35)
		var loaded: Vector2 = stage.party_feet.knight
		_check(loaded==stage.shadows.knight.position and loaded==stage.current_frame.knight.foot,"contact shadow follows planks")
		if crossing=="rush_failure":
			_check(stage.planks[3].polygon[4].y-stage.planks[3].uv[4].y>6.0,"slip loads the loose board")
		stage.seek(5.1)
		stage.seek(3.35)
		_check(loaded==stage.party_feet.knight,"deterministic deck replay")
	for lineup in [["ranger","knight","mage"],["knight","ranger","mage"],["mage","knight","ranger"]]:
		for crossing in ["careful","rush_success","rush_failure"]:
			_check(stage.configure_scene("rattling_bridge",lineup,crossing,true),"crossing with Jack")
			for i in 67:
				stage.seek(i*0.1)
				var one: Vector2 = stage.party_feet[lineup[0]]
				var two: Vector2 = stage.party_feet[lineup[1]]
				var three: Vector2 = stage.party_feet[lineup[2]]
				_check(one.x>two.x and two.x>three.x,"preserve marching order")
				_check(stage.jack.visible and stage.jack_shadow.position.y>stage.party_feet.ranger.y,"Jack on near side")
			if crossing=="rush_failure" and lineup[0]=="ranger":
				stage.seek(3.10)
				var planted := stage.jack_shadow.position
				for instant in [3.23,3.35,3.48,3.73]:
					stage.seek(instant)
					_check(stage.jack_shadow.position==planted and stage.jack_shadow.global_position.y<648.0,"Jack holds his own board clear of captions")
			stage.seek(6.6)
			var finish := stage.jack.position
			stage.seek(0.0)
			stage.seek(6.6)
			_check(stage.jack.position==finish,"replay Jack from the same route")
	_check(not stage.configure_scene("rattling_bridge",["knight"],"recruit"),"no rescue without actual Ranger")
	_check(not stage.configure_scene("rattling_bridge",["knight","ranger"],"abandon"),"no lost Ranger in party")
	_check(not stage.configure_scene("whispering_well",["knight"],"rescue_gold"),"no rescue without actual mage")
	_check(not stage.configure_scene("lost_purse",["knight","knight"],"safe"),"duplicate party rejected")
	_check(stage.configure_scene("whispering_well",["knight","mage"],"rescue_gold") and not stage.well_recovery_preview,"already approved live Well stays intact")
	_check(stage.configure_scene("whispering_well",["knight"],"leave_lost") and not stage.well_loss_preview and is_instance_valid(stage.sink_layer),"approved live loss stays intact until separate approval")
	print("TRAVEL_ROAD_V5_SMOKE: %d contexts · %d checks · %d failures"%[cases,checks,errors])
	stage.free()
	quit(0 if errors==0 else 1)
