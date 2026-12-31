extends Node2D
## Iron Wall. One mark per confirmed primary hit.
## Positions are in UnitsLayer space, mirrored about the recipient.
const INK := Color("412921")
const IRON := Color("b99772")
const HOT := Color("fff6cb")
const BRASS := Color("ffb550")
const RUST := Color("ca5524")
const IVORY := Color("f2dfbb")
const DUST := Color("bba98e")
enum Power { NORMAL, FINISH }
const SIZE := [1.0, 1.29]
const SPARKS := [8, 13]
const CHIPS := [5, 8]
const LIFE := 0.47
const LIMIT := 6
var marks: Array[Dictionary] = []
var _ground := Node2D.new()
var _light := PointLight2D.new()
var _pulse: Dictionary = {}
var _sequence := 0

func _ready() -> void:
	# Below captions and the foreground parapet. Shards behind the feet
	# use their own depth, never the victim's health/name layer.
	z_index = 1040
	process_priority = -2
	_ground.z_as_relative = false
	_ground.z_index = 94
	add_child(_ground)
	_ground.draw.connect(_draw_ground)
	var mask := GradientTexture2D.new()
	mask.width = 96
	mask.height = 96
	mask.fill = GradientTexture2D.FILL_RADIAL
	mask.fill_from = Vector2(0.5,0.5)
	mask.fill_to = Vector2(1.0,0.5)
	var falloff := Gradient.new()
	falloff.offsets = PackedFloat32Array([0.0,0.2,0.55,1.0])
	falloff.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0.6), Color(1,1,1,0.15), Color(1,1,1,0)])
	mask.gradient = falloff
	_light.texture = mask
	_light.height = 32
	_light.range_z_min = 0
	_light.range_z_max = 999
	_light.enabled = false
	add_child(_light)
	set_process(false)

func clear() -> void:
	_light.enabled = false
	marks.clear()
	_pulse = {}
	_redraw()
	set_process(false)

func covers(source: String, victim: String) -> bool:
	return ((source == "knight" and victim in ["crypt_guard","skeleton","bone_archer"]) \
		or (victim == "knight" and source in ["crypt_guard","skeleton"]))

func impact(source: Vector2, victim: Vector2, target_role: String, lethal: bool) -> void:
	var side := 1.0 if victim.x >= source.x else -1.0
	var incoming := target_role == "knight"
	# Store power per contact. A counter-hit can land before the shards settle.
	var power := Power.FINISH if lethal and not incoming else Power.NORMAL
	var bone := target_role in ["skeleton","bone_archer"]
	# D412 strike cel 3 reaches 63px forward. The guard's leading rim
	# sits 29px before its centre. Stay on the painted shield in diagonals.
	var rim := 28.0 if incoming else (17.0 if bone else 29.0)
	var edge := victim.x - side * rim
	var height := clampf(source.y - 19.0, victim.y - 38.0, victim.y - 4.0)
	var point := Vector2(edge,height).round()
	_sequence += 1
	if marks.size() >= LIMIT:
		marks.pop_front()
	var mark := {"point":point, "origin":source, "target":victim, "side":side,
		"bone":bone, "incoming":incoming, "age":0.0, "seed":_sequence, "power":power}
	marks.append(mark)
	_pulse = mark
	_light.position = point
	_light.color = Color("ffdfab") if bone else Color("ffab55")
	_light.texture_scale = SIZE[power] * 1.56
	_update_light()
	_redraw()
	set_process(true)

func _update_light() -> void:
	var t := float(_pulse.age)
	_light.enabled = t < 0.125
	if _light.enabled:
		var strength := 0.58 if _pulse.bone else 1.0
		_light.energy = strength * [1.18,2.2][_pulse.power] * pow(1.0-t/0.125,2.0)

func _redraw() -> void:
	queue_redraw()
	_ground.queue_redraw()

func _process(delta: float) -> void:
	for i in range(marks.size()-1,-1,-1):
		marks[i].age += delta
		if marks[i].age >= LIFE:
			marks.remove_at(i)
	if marks.is_empty():
		clear()
		return
	_update_light()
	_redraw()

func _draw() -> void:
	for m in marks:
		var t := float(m.age)
		var k := float(SIZE[m.power])
		var p: Vector2 = m.point
		var s := float(m.side)
		if not m.incoming:
			_blade(m,t,k)
		elif t < 0.12:
			_shield(m,t,k)
		var tint := IVORY if m.bone else BRASS
		var core := maxf(0.0,1.0-t/(0.064+0.028*k))
		if core > 0.0:
			var reach := k * (0.4 + 0.6*core)
			# Broken, asymmetric glints along the struck edge.
			_splinter(p,Vector2(-s*5,-14)*reach,2.4*k,Color(tint,core))
			_splinter(p,Vector2(s*3,9)*reach,1.7*k,Color(tint,core))
			_splinter(p,Vector2(-s*13,-2)*reach,1.55*k,Color(HOT,core))
			_splinter(p,Vector2(s*8,1)*reach,1.1*k,Color(HOT,core))
			var size := maxf(1.0,roundf(3.0*k*core))
			draw_rect(Rect2(p-Vector2.ONE*size,Vector2.ONE*size*2),Color(HOT,core))
		_eject(m,t,k)

func _splinter(p: Vector2, extent: Vector2, width: float, tint: Color) -> void:
	var n := extent.normalized().orthogonal() * width
	draw_colored_polygon(PackedVector2Array([p+n,p+extent,p-n]),tint)

func _blade(m: Dictionary, t: float, k: float) -> void:
	# A tapered edge from the high guard into the forward cel. The arc
	# recedes into the blade and never persists over an interrupted pose.
	var u := t / (0.044+0.073*k)
	if u >= 0.965: return
	var s := float(m.side)
	var p: Vector2 = m.point
	var h := minf(39.0*k, maxf(10.0,p.y-float(m.origin.y)+60.0))
	var fade := 1.0 - smoothstep(0.12,1.0,u)
	var top := p + Vector2(-s*(17.0+7.0*k),-h)
	var bend := p + Vector2(s*(3.2+3.5*k),-h*0.61)
	var points := PackedVector2Array()
	var inner := PackedVector2Array()
	for j in 13:
		var x := lerpf(0.86*u,1.0,float(j)/12.0)
		var q := top.lerp(bend,x).lerp(bend.lerp(p,x),x)
		var w := (0.45 + 4.2*pow(k,2.0)) * sin(PI*x) * fade
		points.append(q)
		if j > 0 and j < 12:
			inner.append(q-Vector2(s*w,0.0))
	inner.reverse()
	draw_colored_polygon(points+inner,Color(IRON,0.45*fade))
	draw_polyline(points,Color(HOT,0.97*fade),1.45*k)
	if m.power == Power.FINISH:
		for j in range(2,10):
			var shift := Vector2(4*s,-1)
			draw_line(points[j]+shift,points[j+1]+shift,Color(BRASS,0.59*fade),1.0)
	# Stay inside the existing sword with a travelling specular highlight.
	var grip: Vector2 = m.origin + Vector2(s*9.0,-33.0)
	var tip: Vector2 = m.origin + Vector2(s*63.0,-16.0)
	draw_line(grip.lerp(tip,0.35+u*0.44),tip,Color(HOT,fade*0.9),1.6*k)

func _shield(m: Dictionary, t: float, k: float) -> void:
	var s := float(m.side)
	var fade := 1.0-t/0.12
	var p: Vector2 = m.point
	# Only the metal glint vibrates. Preserve the hit pose and HP loss.
	var tremor := s * sin(t*118.0)*2.4*fade*k
	var a := p + Vector2(tremor,0.0)
	draw_line(a+Vector2(-s*3,-13)*k,a,Color(HOT,0.83*fade),1.9*k)
	draw_line(a,a+Vector2(s*6,17)*k,Color(BRASS,0.85*fade),1.5*k)

func _eject(m: Dictionary, t: float, k: float) -> void:
	var p: Vector2 = m.point
	var s := float(m.side)
	var bone := bool(m.bone)
	var count := int(CHIPS[m.power] if bone else SPARKS[m.power])
	var floor_y := float(m.target.y)+34.0
	for i in count:
		var phase := float(i)*2.39996 + float(m.seed)*0.41
		var r := 0.5+0.5*sin(phase*3.18)
		var sign_x := s if (i%3==0) != bone else -s
		var velocity := Vector2(sign_x*(40.0+148.0*r),-40.0-130.0*sin(phase))
		velocity *= k * (0.85 if bone else 1.28)
		var a := t + 0.009
		var gravity := 1410.0
		var hit := (sqrt(velocity.y*velocity.y+2.0*gravity*(floor_y-p.y))-velocity.y)/gravity
		var pos := p + velocity*a + Vector2(0,gravity*0.5*a*a)
		var fall := a-hit
		if fall >= 0.0:
			pos.y = minf(floor_y,floor_y-73.0*fall+0.5*gravity*fall*fall)
			pos.x -= velocity.x*fall*0.55
		var span := 0.23+0.18*r if bone or i%4==0 else 0.11+0.12*r
		if a >= span: continue
		var fade := 1.0-smoothstep(span*0.46,span,a)
		pos = pos.round()
		if bone:
			var axis := Vector2.from_angle(phase+a*(9.0+19.0*r)) * (1.8+2.7*r)*k
			var n := axis.orthogonal()*0.48
			var corners := PackedVector2Array([pos-axis,pos+n,pos+axis*0.8,pos-n*0.56])
			draw_colored_polygon(corners,Color(DUST,fade))
			draw_line(pos-axis,pos+n,Color(IVORY,fade),1.35)
			draw_line(pos-n*0.56,pos+axis*0.8,Color(INK,fade*0.8),1.0)
		else:
			var trail := (velocity+Vector2(0,gravity*a)) * minf(0.035,a) * fade
			if fall >= 0.0: trail = Vector2(velocity.x*0.009,0)
			var color := HOT.lerp(BRASS,minf(1.0,a*13.0)).lerp(RUST,smoothstep(0.06,0.25,a))
			draw_line(pos-trail,pos,Color(color,fade),1.0+r*0.8)
			draw_rect(Rect2(pos,Vector2.ONE*(1.0+roundf(r))),Color(HOT.lerp(color,0.5),fade))

func _draw_ground() -> void:
	for m in marks:
		var t := float(m.age)
		var k := float(SIZE[m.power])
		var s := float(m.side)
		var foot: Vector2 = (m.target if m.incoming else m.origin) + Vector2(-s*18,35)
		if t < 0.15:
			var base := Vector2(m.point.x,foot.y)
			for i in 5:
				var half := Vector2((20.0-i*3.0)*k,0)
				var offset := Vector2(sin(i*3.9)*5.0,i*1.7-4)
				_ground.draw_line(base+offset-half,base+offset+half,Color(BRASS,0.23*(1.0-t/0.15)),1.1)
		if m.incoming: continue
		for i in (4 if m.power == Power.NORMAL else 7):
			var u := (t-0.012*i)/0.29
			if u <= 0.0 or u >= 1.0: continue
			var p := foot + Vector2(-s*(6+i*3.9)*(1.0-pow(1.0-u,3.0))*k,-(2+i%3*3)*u+i%2*2)
			_ground.draw_rect(Rect2(p.round(), Vector2(3+i%3,1+i%2)), Color(DUST,0.5*sin(u*PI)*(1-u)))
