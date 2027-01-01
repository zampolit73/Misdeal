extends "res://scripts/battle/cursed_armory/contact.gd"
## Finish on the campaign tick. Only the victory panel waits for the final fall.
## BattleUnit owns all simulation positions, stats, targeting and clocks.

# Start of painted poses 1 to 5, in seconds.
const FALL_TIMES := {
	"bone_thrall": [0.050,0.110,0.170,0.238,0.320],
	"bone_bailiff": [0.080,0.170,0.260,0.360,0.445],
	"crypt_guard": [0.100,0.190,0.310,0.415,0.485],
}
const CURTAIN := 0.70
var ending := false
var after_win := 0.0
var _wall_pose := Vector2(0.0, -1.0)

func _ready() -> void:
	super._ready()
	if campaign_armory and directional_ready and living_forge and battle_backdrop.living_material != null:
		battle_backdrop.living_material.set_shader_parameter("cursed_wall", true)

# The suit is the only clock for the reaction. A cancelled windup cannot kick
# the pennant or start recovery. The F6 plate B never opts in.
func _sync_cursed_wall(delta: float) -> void:
	if not campaign_armory or not directional_ready or not living_forge or (battle_backdrop.living_paused and not battle_finished):
		return
	var forge: ShaderMaterial = battle_backdrop.living_material
	if forge == null or not is_instance_valid(armory_hazard):
		return
	var pose := Vector2(0.0, -1.0)
	if armory_hazard.running:
		if armory_hazard.phase == SWEEP.WARN:
			pose.x = clampf(1.0 - armory_hazard.remaining / SWEEP.WARNING_SECONDS, 0.0, 1.0)
		elif armory_hazard.phase == SWEEP.RECOVER:
			pose.y = maxf(0.0, SWEEP.RECOVERY_SECONDS - armory_hazard.remaining)
	elif not battle_finished:
		# Ease the blades down after an interruption without faking an impact.
		pose.x = move_toward(_wall_pose.x, 0.0, delta * 3.6)
		if _wall_pose.y >= 0.0 and _wall_pose.y + delta < SWEEP.RECOVERY_SECONDS:
			pose.y = _wall_pose.y + delta
	if pose != _wall_pose:
		_wall_pose = pose
		forge.set_shader_parameter("sweep", pose)

func _finish_battle(player_won: bool) -> void:
	if battle_finished:
		return
	super._finish_battle(player_won)
	_sync_cursed_wall(0.0)
	if player_won and campaign_armory and directional_ready and not _result_save_pending:
		ending = true
		$ResultOverlay.hide()

func _process(delta: float) -> void:
	super._process(delta)
	if combat_live and not battle_finished:
		_sync_cursed_wall(delta)
	if ending:
		after_win += delta
		if after_win >= CURTAIN-0.00001:
			_show_verdict()

func _show_verdict() -> void:
	ending = false
	$ResultOverlay.show()
	_ink.queue_redraw()

# The full-screen battle Control consumes pointer events before unhandled
# input. Capture the skip first so it cannot click through to the result.
func _input(event: InputEvent) -> void:
	if ending and (event.is_action_pressed("ui_accept") or
			(event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or
			(event is InputEventScreenTouch and event.pressed)):
		get_viewport().set_input_as_handled()
		_show_verdict()
		return

# Keep the original slide budget and direction. The Watchman loses his
# footing first. The Armorer catches his weight on one knee. The suit
# arrests the first movement, then shifts again as the plates hit the floor.
func _glide(role: String, t: float) -> float:
	match role:
		"bone_thrall":
			return 0.79*smoothstep(0.0,0.125,t)+0.21*smoothstep(0.105,0.365,t)
		"bone_bailiff":
			return 0.61*smoothstep(0.0,0.155,t)+0.39*smoothstep(0.245,0.425,t)
		_:
			return 0.30*smoothstep(0.0,0.085,t)+0.70*smoothstep(0.275,0.480,t)

func _age(fall: Dictionary) -> float:
	return maxf(0.0,combat_elapsed-float(fall.at)+after_win)

func display_point(actor: BattleUnit) -> Vector2:
	if actor.alive or not falls.has(actor):
		return super.display_point(actor)
	var fall: Dictionary = falls[actor]
	var shift := Vector2(fall.travel)*_glide(actor.visual_role,_age(fall))
	return view*actor.position + Vector2(lanes.get(actor,Vector2.ZERO)) + Vector2(steps.get(actor,Vector2.ZERO)) + shift.round()

func _pose_actors() -> void:
	super._pose_actors()
	if not directional_ready or (battle_finished and not ending):
		return
	for victim: BattleUnit in falls:
		var fall: Dictionary = falls[victim]
		var age := _age(fall)
		if age > 0.62 or victim.alive or victim.frame_state != "death":
			continue
		var times: Array = FALL_TIMES[victim.visual_role]
		var cel := 0
		while cel < times.size() and age >= times[cel]-0.00001:
			cel += 1
		victim.art_sprite.texture = victim.sprite_frames.get_frame_texture("death",cel)
		victim._sync_rim_visual()
		if (age == 0.0 and not fall.has("blade") and is_instance_valid(knight) and knight.alive
				and targets.get(knight) == victim and strikes.get(knight) == fall.at
				and contacts[victim].role == "knight" and not impacts.has(knight)):
			_last_cut(victim,fall)
		if ending and fall.has("blade") and age < 0.37:
			_lower_blade(fall,age)
		if age >= times[4] and not fall.has("landing"):
			var side := -1.0 if victim.art_sprite.flip_h else 1.0
			var front := 19.0 if victim == flank else (27.0 if victim == smith else 14.0)
			fall.landing = (display_point(victim)+Vector2(side*front,BattleUnit.FLOOR_CONTACT_Y)).round()

# Lower late poses behind surviving fighters without moving the nodes.
func _submit_actors() -> void:
	super._submit_actors()
	for victim: BattleUnit in falls:
		if is_instance_valid(victim) and not victim.alive and _age(falls[victim]) >= FALL_TIMES[victim.visual_role][3]:
			RenderingServer.canvas_item_set_z_index(victim.get_canvas_item(),1)

# Reuse the measured wrist poses on the first death cel. The target is
# sampled once, never tracked through its collapse or a change of target.
func _last_cut(victim: BattleUnit, fall: Dictionary) -> void:
	if not swings.has(knight) or swings[knight].at != fall.at or not releases.has(knight):
		return
	var swing: Dictionary = swings[knight]
	var art := knight.art_sprite
	if ending:
		_paint(knight,3,Vector2.ZERO)
	_fit_contact(knight,victim,swing)
	if swing.has("pose"):
		art.texture = swing.pose
		knight._sync_rim_visual()
	if swing.has("adjust"):
		_shift(knight,swing.adjust)
	swing.resistance = victim.visual_role
	swing.contact_offset = art.offset*art.scale
	fall.blade = art.texture
	fall.offset = swing.contact_offset
	fall.side = -1.0 if art.flip_h else 1.0
	contacts[victim].edge = _anchor(knight,swing.get("tip",STEEL_TIP))
	contacts[victim].material = victim.visual_role
	_place_glint(swing)

func _lower_blade(fall: Dictionary, t: float) -> void:
	if not is_instance_valid(knight) or not knight.alive:
		return
	var side: float = fall.side
	if t < 0.09:
		knight.art_sprite.texture = fall.blade
		knight._sync_rim_visual()
		_shift(knight,Vector2(fall.offset)-knight.art_sprite.offset*knight.art_sprite.scale)
	elif t < 0.19:
		_paint(knight,4,Vector2(side*7.0,2.0)*(1.0-smoothstep(0.09,0.19,t)))
	else:
		_paint(knight,5,Vector2(-side*5.0,1.0)*(1.0-smoothstep(0.19,0.37,t)))

func _draw_contact() -> void:
	super._draw_contact()
	if not directional_ready or (battle_finished and not ending):
		return
	for victim: BattleUnit in falls:
		var fall: Dictionary = falls[victim]
		var t := _age(fall)
		if ending and t < 0.15:
			# The common live effects have stopped with the battle.
			_draw_hit_accent(display_point(victim),contacts[victim],t)
		if fall.has("landing"):
			_ground_hit(victim,fall,t-FALL_TIMES[victim.visual_role][4])

func _ground_hit(victim: BattleUnit, fall: Dictionary, t: float) -> void:
	if t < 0.0 or t >= 0.19:
		return
	var plate: bool = victim == armory_hazard.source
	var side := -1.0 if fall.travel.x < 0.0 else 1.0
	var origin: Vector2 = fall.landing
	var f := t/0.19
	var n := 8 if plate else (6 if victim == smith else 4)
	for i in n:
		var dx := (i%2*2-1)*side
		var speed := float(15+(i*11)%25)
		var height := float(4+(i*5)%11) if plate else float(2+i%5)
		var offset := Vector2(dx*(3.0+speed*f),-4.0*height*f*(1.0-f))
		var color := Color("ffd48b") if plate and i%2 == 0 else Color("aa8762")
		var p := (origin+offset).round()
		_ink.draw_rect(Rect2(p,Vector2(3 if i%3==0 else 2,2)),Color(color,0.9*(1.0-f*f)))
		if plate and f < 0.45 and i%2 == 0:
			_chip(origin+offset*0.45,p,1.45*(1.0-f),Color(color,1.0-2.0*f))
