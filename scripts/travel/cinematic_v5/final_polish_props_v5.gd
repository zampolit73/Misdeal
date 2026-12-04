extends "res://scripts/travel/cinematic_v5/final_source_props_v5.gd"
## Registered local original-art overlays on the five newly framed plates.
const POLISH := ROOT+"cinematic_v5/final_polish/"
const GRAIN := preload("res://scripts/travel/cinematic_v5/granary_grain_v5.gd")
const STORAGE := preload("res://scripts/travel/cinematic_v5/granary_storage_v5.gd")
var grain_spill: Node2D
var storage_door: Node2D

func _registered(key: String, file: String) -> bool:
	return _layer(key,POLISH+id+"/"+file+".webp",Vector2.ZERO,Vector2.ONE)!=null

func build(scene_id: String, resolved_action: String, data: Dictionary, _shadow: Texture2D) -> bool:
	id=scene_id
	action=resolved_action
	profile=data
	match id:
		"unsent_letters":
			reaction=POST_REACTIONS.new()
			reaction.scale=Vector2.ONE*0.62
			reaction.position=Vector2(-9,86)
			reaction.z_index=5
			add_child(reaction)
			reaction.build(_tex(POST+"bone_pigeon.png"),_tex(POST+"open_paper.png"),_tex(POST+"approved_reference.png"))
			if not reaction.available: return false
			reaction.paper.position=(Vector2(357,405)-reaction.position)/reaction.scale
			bird=reaction.bird
		"banner_seamstress":
			for state in ["passed","standard","bandages"]:
				if not _registered("station_"+state,"station_"+state): return false
			reaction=STATION_REACTIONS.new()
			reaction.position=Vector2(25,60)
			reaction.scale=Vector2.ONE*0.58
			reaction.z_index=6
			add_child(reaction)
			if _tex(STATION+"scrap.png")==null or _tex(STATION+"scissors.png")==null or _tex(STATION+"bandage_rolls.png")==null: return false
			reaction.build(_tex(STATION+"scrap.png"),_tex(STATION+"scissors.png"),_tex(STATION+"bandage_rolls.png"))
			reaction.scissors.position=(Vector2(246,410)-reaction.position)/reaction.scale
			reaction.rolls.position=(Vector2(180,445)-reaction.position)/reaction.scale
		"false_weights":
			for key in ["source_scarecrows","ledger_fair","floor_fair","bribe_silence","storage_gate_occlusion"]:
				if not _registered(key,key): return false
			if not _registered("storage_fair","storage_open"): return false
			var gate_tex := _tex(POLISH+id+"/storage_gate.webp")
			if gate_tex==null: return false
			storage_door=STORAGE.new()
			storage_door.name="StorageDoor"
			add_child(storage_door)
			storage_door.build(gate_tex,layers.storage_fair,layers.storage_gate_occlusion)
			if action=="fair":
				grain_spill=GRAIN.new()
				grain_spill.name="GrainSpill"
				grain_spill.z_index=4
				add_child(grain_spill)
				grain_spill.build(layers.floor_fair)
		"last_signal":
			for i in 3:
				if not _registered("salvage_"+str(i),"salvage_"+str(i)): return false
				signal_poses.append(layers["salvage_"+str(i)])
			for i in 4:
				var paper := _layer("paper_"+str(i),SIGNAL+"animation/paper_pose_"+str(i)+".png",Vector2.ZERO)
				if paper==null: return false
				paper.scale=PROJECTION*Vector2(230.0/627,175.0/627)
				paper_poses.append(paper)
			if action!="passed" and not _registered("signal_result",action): return false
		"faceless_card":
			var base := _layer("card_base",CARD+"outcomes/leave.png",Vector2.ZERO,Vector2.ONE)
			var result := _layer("card_result",CARD+"outcomes/"+action+".png",Vector2.ZERO,Vector2.ONE)
			if base==null or result==null: return false
			for cel in [base,result]:
				cel.position=Vector2(456,112)
				cel.scale=Vector2(0.55,0.63)
				var table_plate := _tex(POLISH+id+"/plate.webp")
				if table_plate==null: return false
				var material := ShaderMaterial.new()
				material.shader=preload("res://shaders/travel_faceless_card_composite_qa.gdshader")
				material.set_shader_parameter("table_plate",table_plate)
				material.set_shader_parameter("legacy_blank",base.texture)
				material.set_shader_parameter("blank_card",cel==base or action=="leave")
				material.set_shader_parameter("fragmented_card",cel==result and action in ["burn_debt","burn_gold","reveal_upgrade_empty"])
				cel.material=material
		_: return false
	seek(0.0,Vector2.ZERO)
	return true

func seek(t: float, _hand: Vector2) -> void:
	resolved=action not in ["leave","passed"] and t>=IMPACT
	state_key=action if resolved else "base"
	for layer in layers.values(): layer.visible=false
	match id:
		"unsent_letters":
			reaction.outcome=action if (action=="release" and t>=2.45) or resolved else "passed"
			reaction.update_time(maxf(0.0,t-2.45))
		"banner_seamstress":
			layers["station_"+(action if resolved else "passed")].visible=true
			reaction.outcome=action if resolved else "passed"
			reaction.update_time(maxf(0.0,t-IMPACT+0.95))
		"false_weights":
			layers.source_scarecrows.visible=true
			for key in ["ledger_fair","floor_fair"]:
				layers[key].visible=resolved and action=="fair"
			storage_door.seek(t,action=="fair")
			layers.bribe_silence.visible=resolved and action=="silence"
			if is_instance_valid(grain_spill): grain_spill.seek(t-IMPACT)
		"last_signal":
			if resolved:
				layers.signal_result.visible=true
			elif t>=2.45 and action=="salvage":
				signal_poses[mini(int((t-2.45)/0.26),2)].visible=true
			elif t>=2.45 and action=="truth":
				var u := smoothstep(2.45,IMPACT,t)
				var paper := paper_poses[mini(int((t-2.45)/0.19),3)]
				paper.visible=true
				paper.position=(Vector2(600,920).lerp(Vector2(710,720),u)+Vector2(0,-20*sin(PI*u)))*PROJECTION
		"faceless_card":
			layers.card_base.visible=not resolved
			layers.card_result.visible=resolved
