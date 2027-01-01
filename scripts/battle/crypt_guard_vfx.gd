extends Node2D
## Iron Wall only. The two guards can swing independently, including on one frame.
signal landed(source_id: int, victim_id: int)

const STEEL := Color("9dc9dd")
const EDGE := Color("ffefca")
const FIRE := Color("ffae4c")
const RUST := Color("bb5725")
var guards: Array[BattleUnit] = []
var contacts: Array[Dictionary] = []
var intended := {}

func bind(units: Array) -> void:
	z_as_relative = false
	z_index = 1044
	# Age old trails before this tick's actual contacts.
	process_priority = -3
	for unit: BattleUnit in units:
		if unit.team == 1 and unit.visual_role == "crypt_guard":
			guards.append(unit)
		unit.diagnostic_attack.connect(_aim)
		unit.diagnostic_damage.connect(_hit)

func _aim(actor: BattleUnit, victim: BattleUnit) -> void:
	intended[actor.get_instance_id()] = victim.get_instance_id()

func _hit(actor: BattleUnit, victim: BattleUnit, loss: float) -> void:
	var swing := actor in guards
	if loss <= 0 or (not swing and victim not in guards):
		return
	var main: bool = intended.get(actor.get_instance_id()) == victim.get_instance_id()
	var guard := actor if swing else victim
	var side := -1.0 if guard.art_sprite.flip_h else 1.0
	var root := to_local(guard._effect_origin())
	var target := to_local(victim._effect_origin())
	var point := target + Vector2(-side * 11, -14) if swing else root + Vector2(side * 35, -18)
	if contacts.size() >= 12:
		contacts.pop_front()
	contacts.append({"age":0.0, "guard":weakref(guard), "swing":swing, "side":side,
			"main":main, "root":root, "point":point, "magic":actor.visual_role == "mage",
			"dead":not victim.alive})
	landed.emit(actor.get_instance_id(), victim.get_instance_id())
	queue_redraw()

func _reset_pose() -> void:
	for g in guards:
		if is_instance_valid(g) and is_instance_valid(g.art_sprite):
			g.art_sprite.offset = Vector2.ZERO

func _exit_tree() -> void:
	_reset_pose()

func _process(delta: float) -> void:
	_reset_pose()
	for i in range(contacts.size()-1,-1,-1):
		var m: Dictionary = contacts[i]
		m.age += delta
		if m.age >= 0.34:
			contacts.remove_at(i)
			continue
		var g := m.guard.get_ref() as BattleUnit
		if not is_instance_valid(g) or not g.alive or g.frame_state != "hit" or m.swing:
			continue
		# Recoil is two source pixels. Do not displace the collision body or the HUD.
		var kick := sin(minf(m.age / 0.16, 1.0) * PI) * (2.0 if m.main else 1.0)
		g.art_sprite.offset = Vector2(-float(m.side) * roundf(kick), roundf(0.45*kick))
	queue_redraw()

func _stroke(a: Vector2,b: Vector2,c: Color,w: float,alpha: float) -> void:
	draw_line(a.round(),b.round(),Color(c,clampf(alpha,0.0,1.0)),w)

func _glint(p: Vector2, r: float, alpha: float) -> void:
	_stroke(p-Vector2(r,0),p+Vector2(r,0),EDGE,1.3,alpha)
	_stroke(p-Vector2(0,r*0.8),p+Vector2(0,r*0.8),EDGE,1,alpha)
	draw_rect(Rect2(p.round()-Vector2(1,1),Vector2(3,3)),Color(EDGE,alpha))

func _prep(g: BattleUnit) -> void:
	if not g.alive or g.attack_cooldown <= 0 or g.attack_cooldown > 0.11 or not is_instance_valid(g.target) or not g.target.alive:
		return
	var art := g.art_sprite
	if art.texture != g.sprite_frames.get_frame_texture("attack",2):
		return
	var side := -1.0 if art.flip_h else 1.0
	var p := to_local(art.global_position)
	var a := p + Vector2(-side*21,-28)
	var b := p + Vector2(side*19,-48)
	var t := clampf(1.0-g.attack_cooldown/0.11,0,1)
	var q := a.lerp(b,t)
	_stroke(a.lerp(b,maxf(0,t-0.46)),q,STEEL,2,0.84)
	_glint(q,4+4*sin(PI*t),0.94)

func _cut(m: Dictionary) -> void:
	var t := float(m.age)/0.18
	if t >= 1: return
	var side: float = m.side
	var h: Vector2 = m.root + Vector2(-side*13,-30)
	var end: Vector2 = m.point
	var start := h + Vector2(side*34,-33)
	var bend := Vector2(end.x + side*7, h.y-31)
	var fade := 1.0-smoothstep(0.012,0.18,float(m.age))
	# The leading edge is already at the struck unit on the damage frame.
	for j in 14:
		var u := lerpf(t,1.0,float(j)/14.0)
		var v := lerpf(t,1.0,float(j+1)/14.0)
		var a := start.bezier_interpolate(bend,end+Vector2(0,-18),end,u)
		var b := start.bezier_interpolate(bend,end+Vector2(0,-18),end,v)
		var width := (2+10*sin(u*PI))*fade
		_stroke(a,b,STEEL,width,0.34*fade)
		_stroke(a,b,EDGE,1+2*u,fade*u)
		if j in [3,4,5,6,8,9]:
			var n := (h-a).normalized()*8
			_stroke(a+n,b+n,STEEL,1.5,0.86*fade)

func _brace(m: Dictionary) -> void:
	var g := m.guard.get_ref() as BattleUnit
	if not is_instance_valid(g) or not g.alive or g.frame_state != "hit" or m.age > 0.18:
		return
	var s: float = m.side
	var p := to_local(g.art_sprite.to_global(g.art_sprite.offset))
	var a := p + Vector2(37*s,-20)
	var b := p + Vector2(25*s,-14)
	var c := p + Vector2(44*s,36)
	var d := p + Vector2(46*s,1)
	var k := (1.0-smoothstep(0.035,0.18,float(m.age)))*(1.0 if m.main else 0.6)
	var metal := STEEL if m.magic else FIRE
	draw_colored_polygon(PackedVector2Array([a,b,c,d]),Color(metal,k*0.25))
	_stroke(a,b,EDGE,2,k)
	_stroke(b,c,metal,2,k)
	_stroke(d,c,EDGE,1,k)
	_stroke(a,d,metal,2,k)
	_glint(b.lerp(c,float(m.age)/0.18),6,k)

func _sparks(m: Dictionary) -> void:
	var t: float = m.age
	var p: Vector2 = m.point
	var s: float = m.side
	var size := 1.0 if m.main else 0.52
	var tint := STEEL if m.magic else FIRE
	if t < 0.09:
		_glint(p,14*size,1.0-t/0.09)
	for i in (7 if m.main else 3):
		var v := Vector2(s*(75+(i*53)%140),-178+(i*79)%260)*size
		if i%3 == 1: v.x *= -0.52
		var q := p + v*t + Vector2(0,365*t*t)
		var fade := 1.0-smoothstep(0.055,0.235+0.014*i,t)
		var tail := q - (v+Vector2(0,730*t))*(0.05*fade)
		_stroke(tail,q,tint if i%3 else RUST,1.8,fade)
		_stroke(q.lerp(tail,0.32),q,EDGE,1.2,fade)
		if m.dead and i%2 == 0:
			draw_rect(Rect2(q.round(),Vector2(3,3)),Color(RUST,fade))

func _draw() -> void:
	for g in guards:
		if is_instance_valid(g) and g.is_visible_in_tree(): _prep(g)
	for m in contacts:
		if m.swing:
			if m.main: _cut(m)
		else:
			_brace(m)
		_sparks(m)
