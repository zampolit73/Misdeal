extends "res://scripts/dev/armory_alignment.gd"
## J. The contact tick is I's. Reactions use the existing strong-hit decision.
## Keep a single accent at the original collision, even when either unit turns.

# Horizontal travel, time to peak, hold until, finish. The suit checks the
# blow on the spot. The Watchman gives ground before catching his balance.
const CATCH := {
	"crypt_guard": Vector4(7,0.045,0.080,0.200),
	"bone_bailiff": Vector4(19,0.102,0.135,0.248),
	"bone_thrall": Vector4(27,0.056,0.074,0.185),
}
const SPREAD := [-1.20,-0.67,-0.25,0.29,0.75,1.40]

func _ready() -> void:
	super._ready()
	if directional_ready:
		deal_label.text = "J · ВЕС УДАРА"
		HUD.fit_battle_progress(deal_label)

func _pose_actors() -> void:
	super._pose_actors()
	if not combat_live or battle_finished or not directional_ready:
		return
	for actor: BattleUnit in contacts:
		var hit: Dictionary = contacts[actor]
		if not actor.alive or not impacts.has(actor):
			continue
		var t: float = combat_elapsed-hit.at
		if t == 0.0:
			_pin_contact(actor,hit)
		elif t < 0.25 and actor.frame_state == "hit":
			_catch_weight(actor,hit,t)
	if is_instance_valid(knight) and knight.alive and swings.has(knight) and not impacts.has(knight):
		_finish_cut(swings[knight])

func _pin_contact(actor: BattleUnit, hit: Dictionary) -> void:
	var source: BattleUnit = impacts[actor].source
	if source == armory_hazard.source and _sweep_at == combat_elapsed and actor == knight and braced_at != combat_elapsed:
		hit.swept = true
	if not hit.strong or source != knight or not swings.has(source) or targets.get(source) != actor:
		return
	var swing: Dictionary = swings[source]
	if swing.at != hit.at or not releases.has(source) or releases[source].at != hit.at:
		return
	# Pin the point only after the wrist angle and both offsets are known.
	hit.edge = _anchor(source,swing.get("tip",STEEL_TIP))
	hit.material = actor.visual_role
	swing.resistance = actor.visual_role
	swing.contact_offset = source.art_sprite.offset*source.art_sprite.scale

# I finalizes the wrist origin after the strike tween. Keep the accent
# pinned to that same painted point, never to a later recovery pose.
func _place_glint(swing: Dictionary) -> void:
	super._place_glint(swing)
	if not swing.has("resistance") or releases.get(knight,{}).get("at") != swing.at:
		return
	var hit: Dictionary = contacts.get(targets.get(knight),{})
	if hit.has("edge") and hit.at == swing.at:
		hit.edge = releases[knight].origin

func _shift(actor: BattleUnit, delta: Vector2) -> void:
	var art := actor.art_sprite
	var offset := (art.offset*art.scale+delta).round()
	art.offset = offset/art.scale
	actor.rim_sprite.offset = offset/actor.rim_sprite.scale

func _catch_weight(actor: BattleUnit, hit: Dictionary, t: float) -> void:
	var axis: float = hit.direction.x
	if hit.get("swept",false):
		var check := smoothstep(0.0,0.06,t)*(1.0-smoothstep(0.08,0.21,t))
		_shift(actor,Vector2(axis*9.0,2.0)*check)
		return
	if not hit.strong or not CATCH.has(actor.visual_role):
		return
	var timing: Vector4 = CATCH[actor.visual_role]
	if t >= timing.w:
		return
	var push := smoothstep(0.0,timing.y,t)*(1.0-smoothstep(timing.z,timing.w,t))
	if actor == armory_hazard.source and armory_hazard.held and enemy_modes.get(actor) != "hit":
		# The warning, cancellation and resolved sweep always own the axe.
		if enemy_modes.get(actor) == "charge":
			_shift(actor,Vector2(axis*timing.x,2)*push)
		return
	if enemy_modes.get(actor) != "hit":
		return
	var cel := 1 if t <= timing.z+0.025 else 2
	var distance := timing.x*axis
	var sink := 0.0
	if actor == smith:
		if t < 0.05:
			cel = 0
		sink = 3.0*push
	elif actor == flank:
		# Lift the leading foot briefly, then land on the crouched cel.
		sink = -4.0*push+5.0*smoothstep(0.065,0.110,t)*(1.0-smoothstep(0.11,0.18,t))
	else:
		sink = 2.0*push
	_dress(actor,"hit",actor.sprite_frames.get_frame_texture("hit",cel),Vector2(distance*push,sink))

# Keep the painted wrist in the cut. A hard surface throws the point up.
# The lighter target lets the arm carry through, then the shield comes back.
func _finish_cut(swing: Dictionary) -> void:
	var t: float = combat_elapsed-swing.at
	if not swing.has("resistance") or t < 0.055 or t >= 0.40 or strikes.get(knight) != swing.at:
		return
	var plate: bool = swing.resistance == "crypt_guard"
	var side := -1.0 if knight.art_sprite.flip_h else 1.0
	var turn := 0.085 if plate else 0.105
	var finish := 0.155 if plate else 0.185
	var release := smoothstep(turn,finish,t)
	if t < finish:
		var angle: int = swing.get("angle",0)
		var arc := lerpf(angle,(-24.0 if plate else 38.0),release)
		var nearest := 0
		for key: int in guard_cuts:
			if absf(key-arc)<absf(nearest-arc):
				nearest = key
		var cel: Dictionary = guard_cuts.get(nearest,{})
		var sprite := knight.art_sprite
		sprite.texture = cel.get("pose",knight.sprite_frames.get_frame_texture("attack",3))
		knight._sync_rim_visual()
		swing.follow_tip = cel.get("tip",STEEL_TIP)
		var end := Vector2(-side*9.0,0.0) if plate else Vector2(side*11.0,3.0)
		var target := Vector2(swing.contact_offset).lerp(end,release)
		_shift(knight,target-sprite.offset*sprite.scale)
	else:
		var weight := 1.0-smoothstep(finish,0.37,t)
		_paint(knight,5,Vector2(-side*(9.0 if plate else 3.0),1.0)*weight)

func _knight_edge(actor: BattleUnit, side: float, age: float) -> Vector2:
	if age >= 0.055 and swings.has(actor) and swings[actor].has("follow_tip"):
		return _anchor(actor,swings[actor].follow_tip)
	return super._knight_edge(actor,side,age)

# Replace the generic cross, never draw a second flash. Short directional
# fragments cool as they fall. The light target gets only three dull flecks.
func _draw_hit_accent(point: Vector2, mark: Dictionary, age: float) -> void:
	if not mark.has("edge"):
		super._draw_hit_accent(point,mark,age)
		return
	var at: Vector2 = mark.edge
	var plate: bool = mark.material == "crypt_guard"
	var count := 6 if plate else (4 if mark.material == "bone_bailiff" else 3)
	var duration := 0.15 if plate else 0.12
	var t := age/duration
	if t >= 1.0:
		return
	var bearing: Vector2 = mark.direction
	var axis := Vector2(bearing.x*0.65,-0.82).normalized()
	var light := Color("fff2bf") if plate else Color("ffd690")
	var color := light.lerp(Color("a65a32"),t)
	var fall := Vector2.DOWN*16.0*t*t
	for i in count:
		var ray := axis.rotated(SPREAD[i] if plate else SPREAD[i+1])
		var reach := (34.0 if plate else 25.0)-float((i*7)%13)
		var head := at+ray*reach*(0.32+0.68*t)+fall
		var tail := at+ray*reach*t+fall*0.68
		_chip(tail.round(),head.round(),(2.3-1.4*t),Color(color,1.0-t*t))
		if t > 0.22:
			_ink.draw_rect(Rect2(head.round(),Vector2(2,2)),Color(light,1.0-t))
	if age < 0.04:
		_ink.draw_rect(Rect2(at-Vector2(2,2),Vector2(5,5)),light)
