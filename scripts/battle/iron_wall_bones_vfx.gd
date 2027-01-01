extends Node2D
## Act I skeletons and archers. Read the current pose after BattleUnit has selected it.
## Only the damage signal can create a contact. Flight never schedules a hit.
signal landed(source_id: int, victim_id: int)

const INK := Color("392820")
const BONE := Color("ffedc1")
const ASH := Color("b49978")
const STEEL := Color("94c3b8")
const WHITE := Color("efffe8")
const RUST := Color("d85e32")
const BRASS := Color("f6ac50")
const RELEASE := 0.11
const LIFE := 0.48
var enemies: Array[BattleUnit] = []
var contacts: Array[Dictionary] = []
# Key by shooter, not by target. Two archers can shoot the same hero.
var flights: Dictionary[int, Dictionary] = {}
var blades: Array[Dictionary] = []

func bind(units: Array) -> void:
	z_as_relative = false
	z_index = 1044
	process_priority = 3
	for u: BattleUnit in units:
		if not u.alive:
			continue
		if u.team == 1 and u.visual_role in ["skeleton", "bone_archer"]:
			enemies.append(u)
		u.diagnostic_damage.connect(_hit)

func _edge(source: Vector2, victim: BattleUnit) -> Vector2:
	var center := to_local(victim._effect_origin())
	var rim := 28.0 if victim.visual_role == "knight" else 13.0
	return Vector2(center.x + signf(source.x-center.x)*rim, clampf(source.y-19, center.y-38, center.y-4))

func _hit(actor: BattleUnit, victim: BattleUnit, loss: float) -> void:
	var outgoing := actor in enemies
	if loss <= 0 or (not outgoing and victim not in enemies):
		return
	var origin := to_local(actor._effect_origin())
	var center := to_local(victim._effect_origin())
	var side := 1.0 if center.x >= origin.x else -1.0
	var point := _edge(origin, victim) if outgoing else center + Vector2(-side*16,-18)
	if contacts.size() >= 12:
		contacts.pop_front()
	contacts.append({"frame":Engine.get_process_frames(), "age":0.0, "victim":weakref(victim),
		"kind":actor.visual_role if outgoing else "fracture", "source":origin, "point":point,
		"side":side, "shield":victim.visual_role == "knight", "dead":not victim.alive})
	landed.emit(actor.get_instance_id(), victim.get_instance_id())

func _reset_pose() -> void:
	for u in enemies:
		if is_instance_valid(u) and is_instance_valid(u.art_sprite):
			u.art_sprite.offset = Vector2.ZERO

func _exit_tree() -> void:
	_reset_pose()

func _process(delta: float) -> void:
	_reset_pose()
	for i in range(contacts.size()-1,-1,-1):
		var mark := contacts[i]
		if mark.frame != Engine.get_process_frames():
			mark.age += delta
		if mark.age >= LIFE:
			contacts.remove_at(i)
			continue
		if mark.kind == "fracture":
			var u := mark.victim.get_ref() as BattleUnit
			if is_instance_valid(u) and u.alive and u.frame_state == "hit":
				var kick := sin(PI*minf(1.0,mark.age/0.15))
				u.art_sprite.offset = Vector2(roundf(mark.side*2*kick),-roundf(kick))
	var active := false
	blades.clear()
	var previous := flights
	flights = {}
	for u in enemies:
		if not is_instance_valid(u) or not u.alive:
			continue
		active = true
		if not u.combat_started or u.visual_moving or not is_instance_valid(u.target) or not u.target.alive:
			continue
		if u.attack_cooldown <= 0 or u.attack_cooldown > RELEASE or u.frame_state == "hit":
			continue
		var bow := u.visual_role == "bone_archer"
		var id := u.get_instance_id()
		var art := u.art_sprite
		var side := -1.0 if art.flip_h else 1.0
		if art.texture != u.sprite_frames.get_frame_texture("attack", 2 if bow else 1):
			# Hit stop can hold the already released pose for several frames.
			if bow and u.hit_stop_time > 0 and previous.has(id) and previous[id].target == u.target.get_instance_id():
				flights[id] = previous[id]
			continue
		var t := 1.0-u.attack_cooldown/RELEASE
		if bow:
			# The old draw cel contains an arrow. Use the atlas' empty bow in flight.
			var start := to_local(art.to_global(Vector2(side*30,-5)))
			flights[id] = {"start":start, "end":_edge(to_local(u._effect_origin()),u.target),
				"t":t, "target":u.target.get_instance_id()}
			art.texture = u.sprite_frames.get_frame_texture("attack",4)
			u._sync_rim_visual()
		else:
			blades.append({"hilt":to_local(art.to_global(Vector2(-side*18,-13))),
				"tip":to_local(art.to_global(Vector2(side*11,-31))), "t":t})
	queue_redraw()
	if not active and contacts.is_empty():
		set_process(false)

func _line(a: Vector2, b: Vector2, color: Color, width: float, opacity: float) -> void:
	draw_line(a.round(),b.round(),Color(color,clampf(opacity,0,1)),width)

func _glint(p: Vector2, r: float, c: Color, alpha: float) -> void:
	_line(p-Vector2(r,0),p+Vector2(r,0),c,1.5,alpha)
	_line(p-Vector2(0,r*0.7),p+Vector2(0,r*0.7),c,1.5,alpha)
	draw_rect(Rect2(p.round()-Vector2.ONE,Vector2(3,3)),Color(WHITE,alpha))

func _arrow(p: Vector2, axis: Vector2, alpha: float) -> void:
	var n := axis.orthogonal()
	var tail := p-axis*34
	_line(tail,p,INK,4,alpha)
	_line(tail,p,BONE,1.6,alpha)
	for sign_y in [-1,1]:
		_line(tail+axis*8,tail+n*sign_y*3,RUST,2.6,alpha)
		_line(p-axis*8+n*sign_y*3,p,STEEL,2,alpha)
	_line(p-axis*5,p,WHITE,2,alpha)

func _shoot(flight: Dictionary) -> void:
	var a: Vector2 = flight.start
	var b: Vector2 = flight.end
	var t: float = flight.t
	var lift := minf(absf(b.x-a.x)*0.06,16.0)
	var tip := a.lerp(b,t)-Vector2(0,4*lift*t*(1-t))
	var axis := (b-a-Vector2(0,4*lift*(1-2*t))).normalized()
	var tail := tip-axis*34
	_line(tail-axis*minf(30,t*80),tail,BRASS,2,0.42)
	_arrow(tip,axis,1.0)
	_glint(tip,3,WHITE,0.9)
	if t < 0.4:
		_glint(a,5,BRASS,1.0-t/0.4)

func _deflect(m: Dictionary) -> void:
	var t: float = m.age/0.24
	if t >= 1: return
	var p: Vector2 = m.point
	var side: float = m.side
	if t < 0.45:
		_glint(p,10*(1-t),BONE,1-t)
	# The shield flicks the shaft back. Softer targets hold it briefly.
	var tip := p+Vector2(-side*33*t,-80*t+112*t*t) if m.shield else p
	var angle := side*(t*1.6 if m.shield else sin(18*t)*0.13*(1-t))
	_arrow(tip,Vector2(side,0).rotated(angle),1.0-t*t)
	for i in 5:
		var ray := Vector2(-side,0).rotated((i-2)*0.54)
		var q := p+ray*(5+t*(18+7*(i%3)))+Vector2(0,22*t*t)
		_line(q-ray*5*(1-t),q,BRASS if m.shield else ASH,2,1.0-t)

func _slash(m: Dictionary) -> void:
	var t: float = m.age/0.16
	if t >= 1: return
	var side: float = m.side
	var a: Vector2 = m.source + Vector2(side*14,-66)
	var c: Vector2 = m.point
	var b := Vector2(c.x+side*9,a.y+4)
	# Collapse the outer edge into the real point of contact.
	var last := a.lerp(b,t).lerp(b.lerp(c,t),t)
	for i in range(1,17):
		var f := i/16.0
		var u := lerpf(t,1.0,f)
		var p := a.lerp(b,u).lerp(b.lerp(c,u),u)
		var alpha := (1.0-t)*sqrt(f)
		_line(last,p,STEEL,2+7*sin(PI*f),0.44*alpha)
		_line(last,p,WHITE,2.0,alpha)
		last = p
	# Knight already owns the flash on his shield.
	if not m.shield:
		_glint(c,9,WHITE,1-t)

func _fracture(m: Dictionary) -> void:
	var t: float = m.age/LIFE
	var p: Vector2 = m.point
	var side: float = m.side
	var count := 6 if m.dead else 3
	for i in count:
		var k := minf(1,t*(1.0+0.09*(i%3)))
		var height := (58.0+float((i*13)%37))*(1.0 if m.dead else 0.72)
		var y: float
		if k > 0.8:
			y = 52-7*sin((k-0.8)*PI*5)
		else:
			y = 52*(k/0.8)-height*4*(k/0.8)*(1.0-k/0.8)
		var travel := (17+i*11) if i%3 != 0 else (-29-i*6)
		var q := p+Vector2(side*travel*k,y)
		var axis := Vector2.from_angle(i*1.8+k*(6+i))
		var len_px := (5.0+i%3) if m.dead else 3.5
		var alpha := 1.0-smoothstep(0.56,1.0,k)
		_line(q+Vector2(0,1)-axis*len_px,q+Vector2(0,1)+axis*len_px,INK,4,alpha)
		_line(q-axis*len_px,q+axis*len_px,ASH,3,alpha)
		_line(q-axis*len_px,q+axis*len_px*0.5,BONE,2,alpha)
		_line(q+axis*len_px*0.5,q+axis*len_px+axis.orthogonal()*2,BONE,2,alpha)

func _draw() -> void:
	for blade in blades:
		var t: float = blade.t
		var p: Vector2 = blade.hilt.lerp(blade.tip,t)
		_line(blade.hilt,p,STEEL,2.0,0.7)
		_glint(p,4+4*t,WHITE,0.96)
	for id in flights:
		_shoot(flights[id])
	for m in contacts:
		match m.kind:
			"skeleton": _slash(m)
			"bone_archer": _deflect(m)
			"fracture": _fracture(m)
