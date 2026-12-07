extends RefCounted
## Four independent authored cels, extending only a per-instance original pack.
const ATLAS := "res://assets/pixel/units/qa_combat_diversity_armory/armorer_b_down.webp.b64"
const CELL := Vector2i(160,104)
const FAR := "qa_attack_down_far"
const CLOSE := "qa_attack_down_close"

static func install(frames: SpriteFrames) -> bool:
	if frames==null or not frames.has_animation("attack") or frames.get_frame_count("attack")!=6:
		return false
	var image := Image.new()
	var raw := Marshalls.base64_to_raw(FileAccess.get_file_as_string(ATLAS).strip_edges())
	if raw.is_empty() or image.load_webp_from_buffer(raw)!=OK or image.get_size()!=Vector2i(640,104):
		return false
	image.convert(Image.FORMAT_RGBA8)
	var distinct: Dictionary = {}
	var atlas := ImageTexture.create_from_image(image)
	var tiles: Array[AtlasTexture] = []
	for index in range(4):
		var r := Rect2i(Vector2i(index*CELL.x,0),CELL)
		var cel := image.get_region(r)
		var bounds := cel.get_used_rect()
		if not bounds.has_area() or bounds.position.x<2 or bounds.position.y<2 or bounds.end.x>158 or bounds.end.y!=101:
			return false
		var h := HashingContext.new()
		h.start(HashingContext.HASH_SHA256)
		h.update(cel.get_data())
		var digest := h.finish().hex_encode()
		if distinct.has(digest):
			return false
		distinct[digest] = true
		var tile := AtlasTexture.new()
		tile.atlas = atlas
		tile.region = Rect2(r)
		tile.filter_clip = true
		tiles.append(tile)
	for i in range(2):
		var clip: String = [FAR,CLOSE][i]
		frames.add_animation(clip)
		frames.set_animation_speed(clip,frames.get_animation_speed("attack"))
		frames.set_animation_loop(clip,false)
		for cel in range(6):
			frames.add_frame(clip,tiles[i*2+cel-3] if cel in [3,4] else frames.get_frame_texture("attack",cel))
	return distinct.size()==4

static func choose(source: Vector2,target: Vector2) -> String:
	var d := target-source
	# The existing horizontal pose is still correct for upper/even targets.
	# Close lower targets need a short elbow-bent strike; far lower targets
	# need the down-reaching pose rather than moving the character's feet.
	if d.y>=48.0 and absf(d.x)<70.0:
		return CLOSE
	if d.y>=24.0 and absf(d.x)>=70.0:
		return FAR
	return "attack"
