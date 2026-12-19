extends RefCounted
## Temporary inner silhouette contour, only for a substantially obscured Jack.
## Sample actual alpha masks in depth order; never move or reorder combat art.
# Optional screen-space movement for blockers in the Cursed Armory. Jack stays
# anchored to the floor. Other battles use the identity transform.
var projected_offsets := {}
var project_offsets_only := false
var _images: Dictionary = {}
var _edges: Dictionary = {}
var _overlay: Sprite2D
var ratio := 0.0
var active := false
var _needed := false

func _image(sprite: Sprite2D) -> Image:
	var id := sprite.texture.get_instance_id()
	if not _images.has(id):
		_images[id] = sprite.texture.get_image()
	return _images[id] as Image

func _opaque_at(image: Image, rect: Rect2, local: Vector2, flip_h: bool, flip_v: bool) -> bool:
	if not rect.has_point(local) or not rect.has_area():
		return false
	var uv := (local - rect.position) / rect.size
	var x := clampi(int(uv.x * image.get_width()), 0, image.get_width()-1)
	var y := clampi(int(uv.y * image.get_height()), 0, image.get_height()-1)
	if flip_h: x = image.get_width()-1-x
	if flip_v: y = image.get_height()-1-y
	return image.get_pixel(x,y).a >= 0.5

func _edge(sprite: Sprite2D, img: Image) -> Texture2D:
	var id := sprite.texture.get_instance_id()
	if not _edges.has(id):
		var edge := Image.create_empty(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
		for y in range(img.get_height()):
			for x in range(img.get_width()):
				if img.get_pixel(x,y).a < 0.5: continue
				if x == 0 or y == 0 or x == img.get_width()-1 or y == img.get_height()-1 or img.get_pixel(x-1,y).a < 0.5 or img.get_pixel(x+1,y).a < 0.5 or img.get_pixel(x,y-1).a < 0.5 or img.get_pixel(x,y+1).a < 0.5:
					edge.set_pixel(x,y,Color(1.0,0.88,0.64,0.78))
		_edges[id] = ImageTexture.create_from_image(edge)
	return _edges[id] as Texture2D

func clear() -> void:
	ratio = 0.0
	active = false
	_needed = false
	if is_instance_valid(_overlay): _overlay.hide()

func update(units: Array[BattleUnit], layer: Node, enabled: bool, floor_view := Transform2D.IDENTITY) -> void:
	var pet: BattleUnit
	for actor in units:
		if is_instance_valid(actor) and actor.alive and actor.team == 0 and actor.visual_role == "jack":
			pet = actor
			break
	if pet == null or not is_instance_valid(pet.art_sprite) or pet.art_sprite.texture == null or not pet.art_sprite.is_visible_in_tree():
		clear()
		return
	var art := pet.art_sprite
	var img := _image(art)
	if img == null or img.is_empty():
		clear()
		return
	var rect := art.get_rect()
	var projected := project_offsets_only or floor_view != Transform2D.IDENTITY
	var pet_transform := art.global_transform
	var pet_point := pet.position
	if projected:
		pet_point = floor_view * pet.position + Vector2(projected_offsets.get(pet, Vector2.ZERO))
		pet_transform.origin += pet_point - pet.position
	var pet_depth := int(pet_point.y) if projected else pet.z_index
	var pet_bounds: Rect2 = pet_transform * rect
	var blockers: Array[Dictionary] = []
	for actor in units:
		if not is_instance_valid(actor) or actor == pet or not actor.alive: continue
		var point := floor_view * actor.position + Vector2(projected_offsets.get(actor, Vector2.ZERO)) if projected else actor.position
		var depth := int(point.y) if projected else actor.z_index
		if depth < pet_depth or (depth == pet_depth and actor.get_index() <= pet.get_index()): continue
		var other := actor.art_sprite
		if not is_instance_valid(other) or other.texture == null or not other.is_visible_in_tree() or actor.modulate.a < 0.8: continue
		var other_transform := other.global_transform
		if projected:
			other_transform.origin += point - actor.position
		var bounds: Rect2 = other_transform * other.get_rect()
		if not bounds.intersects(pet_bounds): continue
		var mask := _image(other)
		if mask == null or mask.is_empty(): continue
		blockers.append({"image":mask,"rect":other.get_rect(),"inverse":other_transform.affine_inverse(),"flip_h":other.flip_h,"flip_v":other.flip_v})
	var total := 0
	var hidden := 0
	if not blockers.is_empty():
		var used := img.get_used_rect()
		for y in range(used.position.y,used.end.y,3):
			for x in range(used.position.x,used.end.x,3):
				if img.get_pixel(x,y).a < 0.5: continue
				total += 1
				var uv := Vector2((x+0.5)/img.get_width(),(y+0.5)/img.get_height())
				if art.flip_h: uv.x = 1.0-uv.x
				if art.flip_v: uv.y = 1.0-uv.y
				var point := pet_transform * (rect.position + uv * rect.size)
				for b in blockers:
					if _opaque_at(b.image,b.rect,b.inverse * point,b.flip_h,b.flip_v):
						hidden += 1
						break
	ratio = float(hidden)/float(total) if total > 0 else 0.0
	# Hysteresis prevents flicker at the threshold; no effect when unobscured.
	_needed = ratio >= (0.30 if _needed else 0.50)
	active = enabled and _needed
	if not active:
		if is_instance_valid(_overlay): _overlay.hide()
		return
	if not is_instance_valid(_overlay):
		_overlay = Sprite2D.new()
		_overlay.name = "JackOcclusionContour"
		_overlay.z_as_relative = false
		_overlay.z_index = 1890
		_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		layer.add_child(_overlay)
	_overlay.texture = _edge(art,img)
	_overlay.centered = art.centered
	_overlay.offset = art.offset
	_overlay.flip_h = art.flip_h
	_overlay.flip_v = art.flip_v
	_overlay.global_transform = pet_transform
	_overlay.modulate = Color(1,1,1,0.65)
	_overlay.show()
