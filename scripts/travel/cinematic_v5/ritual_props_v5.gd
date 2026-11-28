extends "res://scripts/travel/cinematic_v5/relic_props_v5.gd"
## Local props for three distinct Batch03 transactions. Only presentation.
const ATLAS := "res://assets/pixel/travel/cinematic_v5/ritual_batch/props.webp"
const RITUAL_KEYS := ["seal","socket_seal","charred","blood_dish","dispatches","reliquary","empty_box","coin_pile"]

func _tile(img: Image, index: int) -> Texture2D:
	var tile := img.get_region(Rect2i((index%4)*CELL,(index/4)*CELL,CELL,CELL))
	var used := tile.get_used_rect()
	if used.size.x<4 or used.size.y<4: return null
	return ImageTexture.create_from_image(tile.get_region(used))

func build(scene_id: String, resolved_action: String, data: Dictionary, shadow: Texture2D) -> bool:
	id=scene_id
	action=resolved_action
	profile=data
	shadow_texture=shadow
	if _cache.has("ritual"):
		textures=_cache.ritual
	else:
		var art := Image.new()
		if art.load_webp_from_buffer(FileAccess.get_file_as_bytes(ATLAS))!=OK or art.get_size()!=Vector2i(768,384): return false
		for i in RITUAL_KEYS.size():
			var tex := _tile(art,i)
			if tex==null: return false
			textures[RITUAL_KEYS[i]]=tex
		var approved := Image.new()
		if approved.load_webp_from_buffer(FileAccess.get_file_as_bytes(ROOT+"debtor_bones/props.webp"))!=OK: return false
		textures["stake"]=_tile(approved,4)
		textures["empty_dish"]=_tile(approved,5)
		if approved.load_webp_from_buffer(FileAccess.get_file_as_bytes(ROOT+"wizard_tithe/props.webp"))!=OK: return false
		textures["coin"]=_tile(approved,5)
		for tex in textures.values():
			if tex==null: return false
		_cache["ritual"]=textures
	seek(0.0,Vector2.ZERO)
	return true

func _tax(t: float, hand: Vector2) -> void:
	var at := _point("dish")
	var w := float(profile.dish_width)
	# The dish stays grounded on the counter. The guard receives the small
	# payment in his extended palm before the tabletop result settles.
	var palm := _point("palm")
	var key := "empty_dish"
	if action=="force" and t>=3.08:
		var fall := smoothstep(3.08,3.35,t)
		at=at.lerp(_point("fallen_dish"),fall)
		_show("dish",key,at,w,9.0*sin(PI*fall),-0.20*fall)
		return
	if resolved:
		if action=="gold": key="stake"
		elif action=="blood": key="blood_dish"
	_show("dish",key,at,w)
	if action=="gold":
		for i in 3:
			var u: float=(t-2.65-i*0.09)/0.34
			if u>=0.0 and u<1.0:
				_fly("coin"+str(i),"coin",hand,palm-Vector2(0,3),7.0,u,8.0,0.6)
	if action=="blood":
		var u := (t-2.82)/0.32
		if u>=0 and u<1: _fly("blood","blood_dish",hand,palm-Vector2(0,4),4.0,u,2.0,0.0)

func _moon(t: float, hand: Vector2) -> void:
	var seal_at := _point("seal")
	var w := float(profile.seal_width)
	var brazier := _point("brazier")
	if action=="leave" or t<2.62:
		_show("seal","seal",seal_at,w)
		return
	if action=="burn":
		var u := smoothstep(2.62,IMPACT,t)
		if not resolved: _fly("seal","seal",seal_at,brazier,w,u,17.0,0.32)
		else: _show("charred","charred",brazier,w*0.85,0.0,0.0,0.90,0.25)
		return
	if not resolved:
		var u := smoothstep(2.62,IMPACT,t)
		_show("seal","seal",seal_at.lerp(hand,u),w,10.0*sin(PI*u),0.2*u,1.0-smoothstep(0.7,1.0,u))
	else:
		var reward := _point("keep_coins") if action=="keep" else seal_at
		_show("reward","coin_pile",reward,28.0)
		if action=="keep":
			for i in 2:
				var u := (t-IMPACT-i*0.08)/0.40
				if u>=0.0 and u<1.0: _fly("reward_coin"+str(i),"coin",reward,hand,7.0,u,9.0,0.33,1.0-smoothstep(0.75,1.0,u))

func _crypt(t: float, hand: Vector2) -> void:
	var desk := _point("offering")
	var socket := _point("socket")
	var kept := action.ends_with("_kept")
	var opening := action.begins_with("relic_") or action.begins_with("empty_")
	var gold := action.begins_with("gold_")
	if not resolved or action=="leave": _show("offering","coin_pile",desk,30.0)
	if kept and t>=2.62:
		var u := smoothstep(2.62,3.00,t)
		if not opening or t<3.05:
			_show("seal","socket_seal",hand.lerp(socket,u),float(profile.socket_width),0.0,0.0,1.0 if not opening else 1.0-smoothstep(3.0,3.07,t),0.0)
	if resolved:
		if action.begins_with("relic_"):
			_show("relic","reliquary",desk,41.0)
			if kept: _show("dispatches","dispatches",desk+Vector2(46,-2),32.0)
		elif action.begins_with("empty_"):
			_show("empty","empty_box",desk,41.0)
			if kept: _show("dispatches","dispatches",desk+Vector2(46,-2),32.0)
			else: _show("reward","coin_pile",desk+Vector2(46,-2),26.0)
		elif action.begins_with("listen_"):
			_show("dispatches","dispatches",desk+Vector2(-6,0),38.0)
	if gold:
		for i in 3:
			var u := (t-2.73-i*0.12)/0.40
			if u>=0 and u<1: _fly("coin"+str(i),"coin",desk,hand,7.0,u,9.0,0.7,1.0-smoothstep(0.8,1.0,u))

func seek(t: float, hand: Vector2) -> void:
	elapsed=t
	resolved=action!="leave" and t>=IMPACT
	state_key=action if resolved else "base"
	for piece in pieces.values(): piece.visible=false
	for shade in shades.values(): shade.visible=false
	match id:
		"bone_tax": _tax(t,hand)
		"moon_seal": _moon(t,hand)
		"echo_crypt": _crypt(t,hand)
