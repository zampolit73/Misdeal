extends Node2D
## Exact existing source artwork, state layers and authored animation, no
## newly generated images. All state is a deterministic movie-clock projection.
const ROOT := "res://assets/pixel/travel/"
const POST := ROOT+"last_dawn_posthouse/"
const STATION := ROOT+"last_dressing_station/"
const GRANARY := ROOT+"dead_rations_granary/"
const SIGNAL := ROOT+"pilot_01/last_signal/"
const CARD := ROOT+"batch_03/scene_08_faceless_card/"
const PROJECTION := Vector2(1280.0/1672.0,720.0/941.0)
const POST_REACTIONS := preload("res://scripts/travel/posthouse_reactions.gd")
const STATION_REACTIONS := preload("res://scripts/travel/dressing_station_reactions.gd")
const IMPACT := 3.22
const STATION_LIGHT := preload("res://shaders/dressing_station_layer.gdshader")
static var _textures: Dictionary = {}
var id := ""
var action := ""
var profile: Dictionary
var resolved := false
var state_key := "base"
var layers: Dictionary = {}
var reaction: Node2D
var bird: Sprite2D
var signal_poses: Array[Sprite2D] = []
var paper_poses: Array[Sprite2D] = []

func _tex(path: String) -> Texture2D:
	if _textures.has(path): return _textures[path]
	if not FileAccess.file_exists(path): return null
	var img := Image.new()
	var bytes := FileAccess.get_file_as_bytes(path)
	var status := img.load_webp_from_buffer(bytes) if path.ends_with(".webp") else img.load_png_from_buffer(bytes)
	if status!=OK: return null
	var result := ImageTexture.create_from_image(img)
	_textures[path]=result
	return result

func _layer(key: String, path: String, at: Vector2, factor: Vector2 = PROJECTION) -> Sprite2D:
	var tex := _tex(path)
	if tex==null: return null
	var s := Sprite2D.new()
	s.name=key
	s.texture=tex
	s.set_meta("source_path",path)
	s.centered=false
	s.position=at*factor
	s.scale=factor
	s.z_index=3
	s.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	s.visible=false
	add_child(s)
	layers[key]=s
	return s

func _source_layer(key: String, folder: String, name: String, layout: Dictionary) -> bool:
	var rect: Array = layout.get(name,[])
	if rect.size()!=4: return false
	return _layer(key,folder+name+".png",Vector2(rect[0],rect[1]))!=null

func _layout(folder: String) -> Dictionary:
	var info: Variant = JSON.parse_string(FileAccess.get_file_as_string(folder+"layers.json"))
	return info if info is Dictionary else {}

func build(scene_id: String, resolved_action: String, data: Dictionary, _shadow: Texture2D) -> bool:
	id=scene_id
	action=resolved_action
	profile=data
	match id:
		"unsent_letters":
			# Existing exact masked posthouse removes the live pigeon, existing
			# castle layer retains canonical corrected distant heraldry.
			var layout := _layout(POST)
			if not _source_layer("posthouse",POST,"posthouse",layout): return false
			if not _source_layer("castle",POST,"castle",layout): return false
			reaction=POST_REACTIONS.new()
			reaction.scale=PROJECTION
			reaction.z_index=5
			add_child(reaction)
			reaction.build(_tex(POST+"bone_pigeon.png"),_tex(POST+"open_paper.png"),_tex(POST+"approved_reference.png"))
			if not reaction.available: return false
			bird=reaction.bird
		"banner_seamstress":
			var layout := _layout(STATION)
			for state in ["passed","standard","bandages"]:
				if not _source_layer("station_"+state,STATION,"station_"+state,layout): return false
				# Keep the original station's restrained cloth, scissors and lamp
				# motion. Faces, hands, furniture and stone remain rigid.
				var station: Sprite2D=layers["station_"+state]
				var r: Array=layout["station_"+state]
				var material := ShaderMaterial.new()
				material.shader=STATION_LIGHT
				material.set_shader_parameter("kind",3)
				material.set_shader_parameter("source_rect",Vector4(r[0],r[1],r[2],r[3]))
				material.set_shader_parameter("outcome",["passed","standard","bandages"].find(state))
				station.material=material
			reaction=STATION_REACTIONS.new()
			reaction.scale=PROJECTION
			reaction.z_index=6
			add_child(reaction)
			if _tex(STATION+"scrap.png")==null or _tex(STATION+"scissors.png")==null or _tex(STATION+"bandage_rolls.png")==null: return false
			reaction.build(_tex(STATION+"scrap.png"),_tex(STATION+"scissors.png"),_tex(STATION+"bandage_rolls.png"))
		"false_weights":
			var layout := _layout(GRANARY)
			for state in ["clean_coins","storage_fair","floor_fair","ledger_fair","bribe_silence"]:
				if not _source_layer(state,GRANARY,state,layout): return false
		"last_signal":
			for i in 3:
				var pose := _layer("salvage_"+str(i),SIGNAL+"animation/salvage_action_"+str(i)+".png",Vector2(930,160))
				if pose==null: return false
				signal_poses.append(pose)
			for i in 4:
				var paper := _layer("paper_"+str(i),SIGNAL+"animation/paper_pose_"+str(i)+".png",Vector2.ZERO)
				if paper==null: return false
				paper.scale=PROJECTION*Vector2(230.0/627,175.0/627)
				paper_poses.append(paper)
			if _layer("signal_result",SIGNAL+"outcomes/"+action+".png",Vector2.ZERO,Vector2.ONE)==null: return false
		"faceless_card":
			# Every outcome is the exact original Batch03 registered alpha
			# painting (face and physical payment/reward in one source layer).
			if _layer("card_result",CARD+"outcomes/"+action+".png",Vector2.ZERO,Vector2.ONE)==null: return false
		_: return false
	seek(0.0,Vector2.ZERO)
	return true

func seek(t: float, _hand: Vector2) -> void:
	resolved=action not in ["leave","passed"] and t>=IMPACT
	state_key=action if resolved else "base"
	for layer in layers.values(): layer.visible=false
	match id:
		"unsent_letters":
			layers.posthouse.visible=true
			layers.castle.visible=true
			# The pigeon stays on the corrected perch until the group arrives.
			reaction.outcome=action if (action=="release" and t>=2.45) or resolved else "passed"
			reaction.update_time(maxf(0.0,t-2.45))
		"banner_seamstress":
			var station: Sprite2D=layers["station_"+(action if resolved else "passed")]
			station.visible=true
			(station.material as ShaderMaterial).set_shader_parameter("elapsed",t)
			reaction.outcome=action if resolved else "passed"
			reaction.update_time(maxf(0.0,t-IMPACT+0.95))
		"false_weights":
			layers.clean_coins.visible=true
			for key in ["storage_fair","ledger_fair","floor_fair"]:
				layers[key].visible=resolved and action=="fair"
			layers.bribe_silence.visible=resolved and action=="silence"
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
			layers.card_result.visible=resolved
