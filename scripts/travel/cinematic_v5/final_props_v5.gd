extends "res://scripts/travel/cinematic_v5/relic_props_v5.gd"
## Shared physical props and original 20-cel bone pigeon, no progression effects.
const ATLAS := "res://assets/pixel/travel/cinematic_v5/final_batch/props.webp"
const CARD_ATLAS := "res://assets/pixel/travel/cinematic_v5/final_batch/card_faces.webp"
const REWARD_ATLAS := "res://assets/pixel/travel/cinematic_v5/final_batch/card_rewards.webp"
const CARD_KEYS := ["witnesses","lines","red_lines","empty_face","shattered","risk_lines","future","relic_face"]
const REWARD_KEYS := ["upgrade_reward","risk_reward","wrapped_relic","old_coins"]
const BIRD_PATH := "res://assets/pixel/travel/last_dawn_posthouse/bone_pigeon.png"
const FINAL_KEYS := ["envelope","letter","bandages","scissors","banner","weight","ledger","coins","brazier","torn","blank","mask","scar","burnt","upgrade","relic_card"]
var bird: Sprite2D
var beaks: Array = []

func _tile(img: Image, index: int) -> Texture2D:
	var cel := img.get_region(Rect2i((index%4)*CELL,(index/4)*CELL,CELL,CELL))
	var bounds := cel.get_used_rect()
	if bounds.size.x<4 or bounds.size.y<4: return null
	return ImageTexture.create_from_image(cel.get_region(bounds))

func build(scene_id: String, resolved_action: String, data: Dictionary, shadow: Texture2D) -> bool:
	id=scene_id
	action=resolved_action
	profile=data
	shadow_texture=shadow
	if _cache.has("final"):
		textures=_cache.final
	else:
		var art := Image.new()
		if art.load_webp_from_buffer(FileAccess.get_file_as_bytes(ATLAS))!=OK or art.get_size()!=Vector2i(CELL*4,CELL*4): return false
		for i in FINAL_KEYS.size():
			var tex := _tile(art,i)
			if tex==null: return false
			textures[FINAL_KEYS[i]]=tex
		for pack in [[CARD_ATLAS,CARD_KEYS,Vector2i(768,384)],[REWARD_ATLAS,REWARD_KEYS,Vector2i(768,192)]]:
			if art.load_webp_from_buffer(FileAccess.get_file_as_bytes(pack[0]))!=OK or art.get_size()!=pack[2]: return false
			for i in pack[1].size():
				var tex := _tile(art,i)
				if tex==null: return false
				textures[pack[1][i]]=tex
		var approved := Image.new()
		if approved.load_webp_from_buffer(FileAccess.get_file_as_bytes(ROOT+"wizard_tithe/props.webp"))!=OK: return false
		textures["coin"]=_tile(approved,5)
		for tex in textures.values():
			if tex==null: return false
		_cache["final"]=textures
	if id=="unsent_letters":
		var tex := load(BIRD_PATH) as Texture2D
		if tex==null or tex.get_size()!=Vector2(960,768): return false
		var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://assets/pixel/travel/last_dawn_posthouse/beaks.json"))
		if not parsed is Array or parsed.size()!=20: return false
		beaks=parsed
		bird=Sprite2D.new()
		bird.name="BonePigeon"
		bird.texture=tex
		bird.hframes=5
		bird.vframes=4
		bird.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		bird.z_index=9
		add_child(bird)
	seek(0,Vector2.ZERO)
	return true

func _postal(t: float, hand: Vector2) -> void:
	var desk := _point("prop")
	var perch := _point("perch")
	var bird_width := float(profile.bird_scale)
	var launch := smoothstep(3.22,5.72,t) if action=="release" else 0.0
	var descent := smoothstep(2.40,3.12,t) if action=="release" else 0.0
	bird.scale=Vector2.ONE*lerpf(bird_width*lerpf(1.0,1.15,descent),bird_width*0.34,launch)
	bird.position=perch+Vector2(0,-13)
	bird.frame=int(t*1.7)%4
	bird.visible=true
	bird.modulate.a=1.0
	if action=="release" and t>=2.40:
		var rest := desk+Vector2(-14,-27)
		if t<3.12:
			bird.frame=4+mini(int((t-2.4)*12),5)
			bird.position=(perch+Vector2(0,-13)).bezier_interpolate(perch+Vector2(70,-45),rest+Vector2(-45,-70),rest,descent)
		elif t<3.22:
			bird.position=rest
			bird.frame=3
		else:
			bird.frame=10+int((t-3.22)*16)%10
			bird.position=rest.bezier_interpolate(rest+Vector2(30,-145),_point("flight_end")+Vector2(120,15),_point("flight_end"),launch)
			bird.modulate.a=1.0-smoothstep(5.28,5.72,t)
			bird.visible=bird.modulate.a>0.01
	var beak := Vector2(beaks[bird.frame][0],beaks[bird.frame][1])*bird.scale.x+bird.position
	if action=="release":
		if t<3.12:
			_show("letter","envelope",desk,27)
		elif bird.visible:
			_show("letter","envelope",beak,27.0*bird.scale.x/bird_width,0.0,-0.18,bird.modulate.a,0)
	elif action=="read":
		if t>=2.6 and t<IMPACT:
			_fly("letter","envelope",desk,hand,27,smoothstep(2.6,IMPACT,t),6,0.12)
		else:
			_show("letter","letter" if resolved else "envelope",desk,42 if resolved else 27,0.0,sin(t*2.0)*0.02)
	else: _show("letter","envelope",desk,27)

func _sewing(t: float, hand: Vector2) -> void:
	var at := _point("prop")
	var w := float(profile.get("prop_width",34))
	if action=="bandages" and resolved:
		if t<3.72:
			var u := smoothstep(IMPACT,3.72,t)
			_fly("rolls","bandages",at,hand,w,u,8,0.2,1.0-smoothstep(0.85,1.0,u))


func _granary(t: float, hand: Vector2) -> void:
	var at := _point("prop")
	if action=="silence":
		if resolved: _show("bribe","coins",at,31)
		for i in 3:
			var u := (t-2.66-i*0.1)/0.35
			if u>=0 and u<1: _fly("coin"+str(i),"coin",hand,at,7,u,8,0.5)
	elif action=="fair" and resolved:
		var pan := _point("scale_pan")
		_fly("weight","weight",pan,at+Vector2(-23,28),19,smoothstep(IMPACT,3.72,t),8,-0.4)

func _signal(t: float, hand: Vector2) -> void:
	var at := _point("prop")
	if action=="truth":
		if resolved: _show("torn","torn",at,34)
		elif t>=2.53: _show("oath","letter",hand,28,0,0.12)
	elif action=="salvage" and resolved:
		var u := smoothstep(IMPACT,3.72,t)
		_show("brazier","brazier",_point("brazier").lerp(hand,u),32,0,0.25*u,1.0-smoothstep(0.84,1.0,u),0)

func _faceless(t: float, hand: Vector2) -> void:
	var at := _point("prop")
	var card := "blank"
	if resolved:
		match action:
			"burn_debt": card="burnt"
			"burn_gold","reveal_upgrade_empty": card="shattered"
			"bribe_scar","scarred_relic","scarred_empty": card="red_lines"
			"reveal_upgrade","bribe": card="lines"
			"riskbound_upgrade","riskbound_empty": card="risk_lines"
			"reveal_relic","reveal_relic_empty": card="empty_face"
			"reveal_gold": card="mask"
			"witnessless": card="witnesses"
	_show("card",card,at,30,0,0,1.0)
	if not resolved and action!="leave" and t>=2.53:
		var u := smoothstep(2.53,IMPACT,t)
		_show("card",card,at,30,5.0*sin(PI*u),0.13*sin(PI*u))
	if not resolved: return
	if action in ["reveal_gold","reveal_relic_empty","reveal_upgrade_empty","burn_gold","scarred_empty","riskbound_empty","bribe","bribe_scar","witnessless"]:
		_show("coins","old_coins",at+Vector2(34,5),24)
	elif action in ["reveal_relic","scarred_relic"]:
		_show("reliquary","wrapped_relic",at+Vector2(36,3),31)
	elif action=="reveal_upgrade": _show("upgrade","upgrade_reward",at+Vector2(39,3),30)
	elif action=="riskbound_upgrade": _show("upgrade","risk_reward",at+Vector2(39,3),30)

func seek(t: float, hand: Vector2) -> void:
	elapsed=t
	resolved=action not in ["leave","passed"] and t>=IMPACT
	state_key=action if resolved else "base"
	for piece in pieces.values(): piece.visible=false
	for shade in shades.values(): shade.visible=false
	match id:
		"unsent_letters": _postal(t,hand)
		"banner_seamstress": _sewing(t,hand)
		"false_weights": _granary(t,hand)
		"last_signal": _signal(t,hand)
		"faceless_card": _faceless(t,hand)
