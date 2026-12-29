extends SceneTree
## Exercise the shipped scene through viewport input. The specimen archive is RAM only.
## Run with --fixed-fps 30. No player profile is opened for writing.
var screen: Control
var cursor: TextureRect
var frame := 0
var visited: Array[String] = []
var archive: RefCounted


func _initialize() -> void:
	_run.call_deferred()


func _sample() -> RefCounted:
	var script: GDScript = load("res://scripts/core/wizard_archive.gd")
	var profile: RefCounted = script.new()
	var ids: Array = root.get_node("RunState").ARTIFACT_PATHS.keys()
	for i in [0,1,2,3,5,6,7,8,10,12,14,15,17,18,21,23]:
		profile.relics[ids[i]] = true
	for group in [script.ENEMY_IDS,script.ARMORY_ENEMY_IDS,script.KENNELS_ENEMY_IDS,script.ACT2_ENEMY_IDS]:
		for key in group: profile.enemies[key] = true
	profile.history["outpost"] = {"role":"knight","party":["knight","ranger","mage"],
		"date":"2026-12-29T12:18:00","won":true,"oath":2,"card":13,"last_deal":false,"style":"",
		"relics":[ids[0],ids[6],ids[3],ids[21]],"echo":{"accepted":2,"declined":1}}
	profile.history["defeat"] = {"role":"mage","party":["mage","knight"],
		"date":"2026-12-28T18:46:00","won":false,"oath":1,"card":8,"last_deal":true,"style":"",
		"relics":[ids[2],ids[14]],"echo":{"accepted":0,"declined":2}}
	for item in [["ranger",1],["mage",0]]:
		profile.history[item[0]] = {"role":item[0],"party":[item[0]],"date":"2026-12-27T15:02:00",
			"won":true,"oath":item[1],"card":13,"last_deal":false,"style":"","relics":[ids[5]]}
	for id in ["solo_xiii","trio_xiii","no_last_deal","first_step","four_cards","eight_cards",
			"twelve_cards","first_battle","first_defeat","first_victory","first_relic","three_relics",
			"six_relics","ten_enemies","all_enemies","first_companion","trio_formed","first_wager","last_deal_accepted"]:
		profile.achievements[id] = {"run_uid":"outpost","earned_at":"2026-12-29T12:18:00" if id=="trio_xiii" else "2026-12-27T15:02:00"}
	return profile


func _frames(count: int) -> void:
	for i in count:
		frame += 1
		await process_frame


func _move(destination: Vector2, ticks: int) -> void:
	var origin := cursor.position
	for i in ticks:
		var motion := InputEventMouseMotion.new()
		motion.position = origin.lerp(destination,smoothstep(0,ticks,i+1))
		motion.relative = motion.position-cursor.position
		cursor.position = motion.position
		root.push_input(motion,true)
		await _frames(1)


func _click(button: Button, hold: int, travel := 11) -> void:
	assert(button.is_visible_in_tree() and not button.disabled,button.accessibility_name)
	var point := button.get_global_rect().get_center()
	await _move(point,travel)
	assert(root.gui_get_hovered_control()==button, "Obscured target " + button.accessibility_name)
	for down in [true,false]:
		var tap := InputEventMouseButton.new()
		tap.position = point
		tap.pressed = down
		tap.button_index = MOUSE_BUTTON_LEFT
		cursor.scale = Vector2.ONE*(0.78 if down else 1.0)
		root.push_input(tap,true)
		await _frames(2)
	await _move(button.get_global_rect().end+Vector2(-6,5),6)
	await _frames(hold)


func _mark(label: String) -> void:
	print("ARCHIVE_FRAME ",frame," ",label)


func _run() -> void:
	screen = (load("res://scenes/archive/wizard_archive.tscn") as PackedScene).instantiate()
	archive = _sample()
	var before := var_to_bytes([archive.relics,archive.enemies,archive.achievements,archive.history])
	screen._archive = archive
	root.add_child(screen)
	current_scene = screen
	cursor = TextureRect.new()
	var arrow := AtlasTexture.new()
	arrow.atlas = screen.CABINET.HARDWARE
	arrow.region = Rect2(697,0,40,48)
	cursor.texture = arrow
	cursor.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cursor.size = Vector2(31,37)
	cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cursor.position = Vector2(654,390)
	cursor.z_index = 50
	screen.add_child(cursor)
	_mark("reliquary")
	var cabinet: Control = screen._reliquary
	await _frames(74)
	for index in [6,3,11]:
		await _click(cabinet._buttons[index],61)
	assert(cabinet._stage.items[11]==null)
	await _click(cabinet._next,61)
	await _click(cabinet._buttons[8],61)
	await _click(cabinet._previous,37)
	_mark("bestiary")
	await _click(screen._tabs[1],66)
	var book: Control = screen._bestiary
	for page in book._page_count:
		if page>0: await _click(book._next,68)
		_mark("folio_%d" % (page+1))
		for i in book._stage.actors.size():
			var id: String = book._enemy_ids[page*book._page_size+i]
			if i>0:
				await _click(book._slots[i],80 if id in ["bone_warden","gart"] else 55,10)
			assert(book._selected==i and not book._stage.actors[i].is_empty())
			assert(int(book._stage.actors[i].i)==visited.size(),id)
			visited.append(id)
			if id in ["bone_warden","gart"]:
				await _click(book._replay,44)
	assert(visited.size()==42)
	_mark("chronicle")
	await _click(screen._tabs[2],201)
	var chronicle: Control = screen._chronicle
	await _click(chronicle._relic_next,43)
	await _click(chronicle._rows[1],133)
	_mark("styles")
	await _click(screen._tabs[3],61)
	var trials: Control = screen._challenges
	await _click(trials._buttons[1],57)
	await _click(trials._buttons[2],57)
	_mark("medals")
	await _click(trials._navigation[1],34)
	await _click(trials._collection_buttons[1],70)
	await _click(trials._achievement_next,62)
	await _click(trials._collection_buttons[2],52)
	_mark("oaths")
	await _click(trials._navigation[2],46)
	for i in [4,5,6,7]:
		await _click(trials._buttons[i],45)
	_mark("return")
	await _click(screen._tabs[0],64)
	assert(before==var_to_bytes([archive.relics,archive.enemies,archive.achievements,archive.history]))
	await root.get_node("SoundDirector").release_for_exit()
	print("ARCHIVE_FILM_PASS ",frame," frames, 42 creatures, profile unchanged")
	quit()
