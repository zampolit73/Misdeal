extends SceneTree
const PROFILE := preload("res://scripts/battle/living_arena_profile.gd")
const SQUARE_PLATE := "res://assets/pixel/battle/arenas/firing_square_v1.webp"
const SQUARE_FLOOR := Rect2i(300, 444, 701, 117)


func _initialize() -> void:
	# An assertion interrupts the call before it can quit. Default to failure
	# so a bad capture cannot leave this headless SceneTree running forever.
	quit(0 if _audit() else 1)


func _audit() -> bool:
	var args := OS.get_cmdline_user_args()
	var base := args[0]
	var v2 := args.has("--v2")
	var v3 := args.has("--v3")
	var ids: Array = PROFILE.V2_ARENAS if v2 else PROFILE.PILOTS
	if v3:
		ids = PROFILE.V3_ARENAS
		for batch in range(PROFILE.V3_BATCHES.size()):
			if args.has("--batch-"+str(batch+1)):
				ids = PROFILE.V3_BATCHES[batch]
	for arg in args.slice(1):
		if not arg.begins_with("--"):
			ids = [arg]
			break
	var results: Array[Dictionary] = []
	for id in ids:
		var original := Image.load_from_file(base.path_join(id+"_before.webp"))
		var first := Image.load_from_file(base.path_join(id+"_motion_000.webp"))
		var last := Image.load_from_file(base.path_join(id+("_motion_011.webp" if v3 else ("_motion_035.webp" if v2 else "_motion_095.webp"))))
		if v3:
			assert(original.get_size() == Vector2i(1280,720) and last.get_size() == original.get_size())
			var floor := Rect2i(0, PROFILE.V3_FLOOR_Y, 1280, 720-PROFILE.V3_FLOOR_Y)
			var protected_pixels := original.get_region(floor).get_data()
			for frame in range(12):
				var sample := Image.load_from_file(base.path_join(id+"_motion_%03d.webp"%frame))
				assert(sample.get_region(floor).get_data() == protected_pixels, id+" changed floor on frame "+str(frame))
			var resized := Image.load_from_file(base.path_join(id+"_resized.webp"))
			assert(resized.get_size() == Vector2i(960,540), id+" resize capture")
		var moving := 0
		var protected_changes := 0
		var max_delta := 0.0
		for y in range(0,720,2):
			for x in range(0,1280,2):
				var a := first.get_pixel(x,y)
				var b := last.get_pixel(x,y)
				var difference := absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)
				if difference>0.001: moving+=1
				max_delta=maxf(max_delta,difference)
				var protected := y>=356 and y<=540 if id=="black_crossing" else SQUARE_FLOOR.has_point(Vector2i(x, y))
				if v2: protected = y >= 380
				if v3: protected = y >= PROFILE.V3_FLOOR_Y
				if protected and original.get_pixel(x,y)!=b: protected_changes+=1
		assert(moving>10,"Not a static mockup: "+id)
		var row := {"arena":id,"changed_sample_pixels":moving,"max_rgb_sum_delta":max_delta,"sampling_step":2}
		if id == "firing_square" and _is_wet_square(original):
			# Approved V2 lights animate on the stones. Both endpoints must
			# keep every patch of paving aligned with the unlit source.
			var initial := first.get_region(SQUARE_FLOOR).get_data()
			assert(protected_changes > 0 and initial != last.get_region(SQUARE_FLOOR).get_data(), "Missing reflections")
			for sample: Image in [first, last]:
				if not _paving_aligned(original, sample):
					return false
			row["lit_floor_changes"] = protected_changes
			row["paving_aligned"] = true
		else:
			assert(protected_changes==0,"Protected floor pixels changed: "+id+" "+str(protected_changes))
			row["protected_floor_changes"] = protected_changes
		results.append(row)
	if v2:
		var phase_i := Image.load_from_file(base.path_join("warden_phase_i.webp"))
		var phase_ii := Image.load_from_file(base.path_join("warden_phase_ii.webp"))
		var changed := 0
		for y in range(0,720,2):
			for x in range(0,1280,2):
				if phase_i.get_pixel(x,y) == phase_ii.get_pixel(x,y): continue
				assert(y < 380, "Phase II must leave all walkable-floor samples intact")
				changed += 1
		assert(changed > 100, "Phase II must make a local visible difference")
		results.append({"arena":"warden","phase_two_changed_sample_pixels":changed,"protected_floor_changes":0,"sampling_step":2})
	var file := FileAccess.open(base.path_join("pixel_audit.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(results,"\t"))
	print("LIVING_PIXEL_AUDIT_PASS: ",results)
	return true


func _is_wet_square(original: Image) -> bool:
	# Archived pilot captures and the fallback keep the strict static test.
	var plate := Image.new()
	if plate.load_webp_from_buffer(FileAccess.get_file_as_bytes(SQUARE_PLATE)) != OK:
		return false
	plate.convert(original.get_format())
	return plate.get_size() == original.get_size() and plate.get_data() == original.get_data()


func _edge(image: Image, x: int, y: int) -> int:
	# A discrete Laplacian rejects a local brightness offset.
	return 4 * image.get_pixel(x, y).g8 - image.get_pixel(x - 1, y).g8 - image.get_pixel(x + 1, y).g8 \
		- image.get_pixel(x, y - 1).g8 - image.get_pixel(x, y + 1).g8


func _paving_aligned(plate: Image, lit: Image) -> bool:
	# Compare the joint pattern at the authored position against each
	# one-pixel neighbour. A missing or flat patch also fails this test.
	const OFFSETS := [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	for top in range(SQUARE_FLOOR.position.y, SQUARE_FLOOR.end.y, 39):
		for left in range(SQUARE_FLOOR.position.x, SQUARE_FLOOR.end.x, 64):
			var error := PackedInt32Array([0, 0, 0, 0, 0])
			for y in range(top, mini(top + 39, SQUARE_FLOOR.end.y)):
				for x in range(left, mini(left + 64, SQUARE_FLOOR.end.x)):
					var base := _edge(plate, x, y)
					for i in OFFSETS.size():
						var d: Vector2i = OFFSETS[i]
						error[i] += absi(base - _edge(lit, x + d.x, y + d.y))
			for i in range(1, error.size()):
				if error[0] >= error[i]:
					push_error("Firing Square paving displaced near %s" % Vector2i(left, top))
					return false
	return true
