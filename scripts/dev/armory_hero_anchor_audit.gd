extends "res://scripts/dev/armory_choreography_audit.gd"
## D412 art regression. Run with -- heroes 4 0 focus at 60 fixed FPS.
## Read the textures actually mounted in G, including any atlas regions.
const EXPECTED := ["knight_release","ranger_draw","ranger_release","mage_prep1","mage_prep2","mage_release"]
var seen_anchors := {}
var max_distance := {}
var images := {}

func _run() -> void:
	if OS.get_cmdline_user_args() != PackedStringArray(["heroes","4","0","focus"]):
		push_error("Use the center trio fixture with -- heroes 4 0 focus")
		quit(1)
		return
	await super._run()

func _frame() -> void:
	await super._frame()
	if current != "g" or not is_instance_valid(active) or not active.combat_live or active.battle_finished:
		return
	for u: BattleUnit in active.styled:
		if not u.alive:
			continue
		var release: Dictionary = active.releases.get(u,{})
		if release.get("at") == active.combat_elapsed and release.has("origin"):
			_measure_anchor(u,u.visual_role+"_release",release.origin)
		elif active.preparing.has(u):
			var cel: int = active.preparing[u].cel
			if u.visual_role == "mage":
				_measure_anchor(u,"mage_prep"+str(cel),active._anchor(u,active.CRYSTAL[cel]))
			elif u.visual_role == "ranger" and cel == 3:
				_measure_anchor(u,"ranger_draw",active._anchor(u,active.FULL_DRAW))

func _measure_anchor(u: BattleUnit, label: String, point: Vector2) -> void:
	var s := u.art_sprite
	if not images.has(s.texture):
		images[s.texture] = s.texture.get_image()
	var texture: Image = images[s.texture]
	var local: Vector2 = (point-active.display_point(u)-s.position)/s.scale-s.get_rect().position
	if s.flip_h:
		local.x = texture.get_width()-local.x
	var shortest := INF
	# Check the violet crystal or the outer hand / steel edge, independent
	# of G's authored coordinates. Measure in projected screen pixels.
	for x in range(texture.get_width()):
		if (u.visual_role == "ranger" and x < 69) or (u.visual_role == "knight" and x < 88):
			continue
		for y in range(texture.get_height()):
			var pixel := texture.get_pixel(x,y)
			if pixel.a < 0.5:
				continue
			if u.visual_role == "mage" and (pixel.b-pixel.g < 0.21 or pixel.b < 0.66):
				continue
			var distance := (s.scale*(Vector2(x+0.5,y+0.5)-local)).length()
			shortest = minf(shortest,distance)
	_check(shortest <= 3.0,label+" too far from painted feature: "+str(shortest))
	seen_anchors[label] = seen_anchors.get(label,0)+1
	max_distance[label] = maxf(shortest,max_distance.get(label,0.0))

func _capture(candidate: String, suffix: String) -> void:
	await super._capture(candidate,suffix)
	if candidate != "g" or suffix != "result":
		return
	for label in EXPECTED:
		_check(seen_anchors.has(label),"observed "+label)
	print("ANCHOR_RESULT ",JSON.stringify({"samples":seen_anchors,"max_px":max_distance}))
