extends "res://scripts/ui/archive_cabinet.gd"

# All clocks are in seconds. Each pose references a full authored cel in the game atlas.
const THREADS := [[44,54],[43,54],[43,52],[42,57],[],[],[48,56],[45,53],[40,49],
	[47,56],[45,54],[43,51],[44,53],[41,50],[44,55],[45,54],[39,48],[43,51]]
const TOP := [14,14,16,19,0,0,17,18,16,17,18,16,14,15,21,21,23,38]
const POSES := preload(ROOT + "poses.json")
const PORTALS := preload(ROOT + "portals.webp")
const WAIT := 0.10
const APPEAR := 1.16
const BOSS := 7
const COMMANDER := 41
var actors: Array[Dictionary] = []
var gated := false
var art: Dictionary = {}
var _atlases: Dictionary = {}
var _voice_at := -1.0


func _ready() -> void:
	super()
	for key in ["glow","star","gold_arch","red_arch","ripples","halo"]:
		art[key] = load(ROOT+key+".webp")


func atlas_for(id: String) -> Texture2D:
	var source: String = POSES.data[id].atlas
	if not _atlases.has(source):
		var raw := Marshalls.base64_to_raw(FileAccess.get_file_as_string(source).strip_edges())
		var image := Image.new()
		if image.load_webp_from_buffer(raw) != OK:
			return null
		_atlases[source] = ImageTexture.create_from_image(image)
	return _atlases[source]


func populate(ids: Array, seen: Dictionary) -> void:
	actors.clear()
	for i in points.size():
		var id: String = ids[start+i]
		if not seen.has(id):
			actors.append({})
			continue
		var a: Dictionary = POSES.data[id].duplicate(true)
		a.sprite = atlas_for(id)
		if not a.fx.is_empty():
			a.transient = load(ROOT+"fx_%d.webp" % int(a.i))
		a.base = points[i]
		a.tint = Color.html(a.hue)
		a.accent = Color.html(a.motion.accent)
		a.cycle = 0.0
		for pair: Array in a.motion.rest:
			a.cycle += pair[1]
		a.heat = 0.0
		actors.append(a)


func select(slot: int) -> void:
	choice = slot
	age = 0
	_voice_at = -1
	gated = false
	if not actors[slot].is_empty():
		var id := int(actors[slot].i)
		gated = id in [BOSS,COMMANDER]
		if gated:
			var key := "gates" if id == BOSS else "banners"
			if not art.has(key):
				art[key] = load(ROOT+key+".webp")
			SoundDirector.play_feedback("warden-bell" if id == BOSS else "creak",0.93)
		_voice_at = 2.14 if gated else 1.68
	queue_redraw()


func replay() -> void:
	if choice < 0 or actors[choice].is_empty(): return
	gated = false
	age = 0.86
	_voice_at = 1.68


func _advance(delta: float) -> void:
	for i in actors.size():
		if actors[i].is_empty(): continue
		var tracking := i == hovered and dwell > WAIT
		actors[i].heat = move_toward(actors[i].heat,1.0 if tracking else 0.0,delta*(6.4 if tracking else 5.7))
	if _voice_at > 0 and age >= _voice_at:
		var id := int(actors[choice].i)
		var cue := "cloth-hit"
		if id in [1,15,32]: cue = "arrow-hit"
		elif id in [2,7,9,26,27,28,31,36,39,41]: cue = "metal"
		elif id in [3,4,6,19,23,29]: cue = "bones"
		SoundDirector.play_feedback(cue,1.0+0.03*(id%6))
		_voice_at = -1


func _blit(tex: Texture2D, dst: Rect2, mod: Color = Color.WHITE, source: Rect2 = Rect2()) -> void:
	if mod.a < 0.003: return
	if not source.has_area(): source = Rect2(Vector2.ZERO,tex.get_size())
	draw_texture_rect_region(tex,dst,source,mod)


func _line(a: Vector2, b: Vector2, col: Color, width: float) -> void:
	draw_line(a,b,col,width,true)


func _backdrop(slot: int,p: Vector2) -> void:
	if not actors[slot].is_empty():
		_blit(PORTALS,Rect2(p-Vector2(80,142),Vector2(160,160)),Color.WHITE,Rect2(160*actors[slot].scene,660,160,160))


func _draw_collection() -> void:
	for i in actors.size():
		var a := actors[i]
		if a.is_empty():
			draw_texture_rect_region(HARDWARE,Rect2(points[i]-Vector2(43,85),Vector2(86,86)),SEAL,Color(0.56,0.55,0.67))
			continue
		var h: float = smoothstep(0,1,a.heat)
		if h > 0:
			_glow(a.base - Vector2(0,60),Vector2(91,88),a.accent,h*0.31)
			_sprite(art.red_arch if int(a.i) in [BOSS,COMMANDER] else art.gold_arch,a.base-Vector2(0,51),Vector2(190,186),Color.WHITE,h)
		_actor(a,false,i==choice,i==hovered)
	var selected := actors[choice]
	if selected.is_empty():
		draw_texture_rect_region(HARDWARE,Rect2(1217,302,172,172),SEAL)
		return
	var scene := int(selected.scene)
	_blit(PORTALS,Rect2(1143,152,320,330),Color.WHITE,Rect2((scene%4)*320,floori(scene/4.0)*330,320,330))
	if int(selected.i) == BOSS: _ritual()
	_actor(selected,true,true,choice == hovered)
	if gated and age < APPEAR: _doors()
	if int(selected.i) in [BOSS,COMMANDER]: _cinders()


func _reveal() -> float:
	if not gated: return 0.0
	return smoothstep(0.0,0.27,age)*(1.0-smoothstep(0.91,1.72,age))

func _ritual() -> void:
	var pulse := 0.5+0.5*sin(age*3.7)
	var heat := _reveal()
	var at := Vector2(1303,344)
	_glow(at,Vector2(161,152),Color("a4090d"),0.23+heat*0.54)
	_glow(at+Vector2(0,88),Vector2(149,36),Color("ff240a"),0.29+0.15*pulse)
	_sprite(art.halo,at,Vector2.ONE*(194+38*heat),Color.WHITE,0.22+0.13*pulse+0.53*heat)
	for side in [-1,1]:
		_glow(at+Vector2(140*side,-8),Vector2(22,26),Color("ff1908"),0.37+heat*0.56)

func _doors() -> void:
	var q := smoothstep(0.43,1.14,age)
	var f := roundi(q*24)
	var brightness := 0.64 + 0.36*smoothstep(0.0,0.26,age)
	var src := Rect2(2+(f%5)*290,2+floori(f/5.0)*290,286,278)
	_blit(art.banners if int(actors[choice].i) == COMMANDER else art.gates,Rect2(1160,198,286,278),Color(brightness,brightness,brightness,1.0-smoothstep(0.99,1.16,age)),src)
	if int(actors[choice].i) == COMMANDER: return
	var flame := smoothstep(0.08,0.37,age)*(1.0-smoothstep(0.42,0.58,age))
	for side in [-1,1]:
		var p := Vector2(1303+side*17,322)
		_glow(p,Vector2(18,18),Color("ff0e06"),flame)
		_sprite(art.star,p,Vector2(23,17),Color("ffdc7b"),flame)
	var seam := smoothstep(0.25,0.49,age)*(1.0-smoothstep(0.5,0.76,age))
	_glow(Vector2(1303,330),Vector2(15,138),Color("ff5a0f"),0.82*seam)
	_sprite(art.star,Vector2(1303,279),Vector2(92,144)*seam,Color("ffe1a0"),seam)

func _cinders() -> void:
	var heat := _reveal()
	for i in 32:
		var phase := fposmod(elapsed*(0.29 + 0.025*(i%7))+i*0.61,1.0)
		var dx := 112*cos(i*6.16) + 12*sin(i+phase*3.5)
		var p := Vector2(1303+dx,465-phase*209)
		var opacity := sin(phase*PI)*(0.29+heat*0.66)
		var size := Vector2(3+i%3,6+i%4)*(0.8+0.46*heat)
		_sprite(art.star,p,size,Color("ffae53") if i%3 else Color("ff5717"),opacity)

func _timeline(track: Array, t: float) -> int:
	for pair: Array in track:
		t -= float(pair[1])
		if t < 0: return int(pair[0])
	return int(track[-1][0])

func _frame(a: Dictionary, u: float, big: bool, watch: bool = false) -> int:
	var arrival := age - (0.73 if gated else 0.0)
	if big and arrival < 0.47:
		if arrival < 0: return 0
		return 8 if arrival < 0.14 else (9 if arrival < 0.30 else 10)
	if u >= 0.0:
		for cel: Array in a.attack:
			if u < cel[0]: return int(cel[1])
	if watch and dwell >= WAIT and not big:
		# Let the creature relax even if the mouse stays over the same niche.
		var hold := dwell - WAIT
		if hold < 1.5: return _timeline(a.motion.alert,hold)
		if hold < 2.0: return _timeline(a.motion.alert,(2.0 - hold) * 1.84)
	return _timeline(a.motion.rest,fposmod(elapsed + a.motion.phase,a.cycle))

func _actor(a: Dictionary, big: bool, active: bool, under_cursor: bool) -> void:
	var id := int(a.i)
	var z := float(a.z) * (1.0 if big else 0.5)
	var pos: Vector2 = Vector2(1303,474) if big else a.base
	if id == 1: pos.x -= 16.0 if big else 4.0
	if id == 3: pos.x -= 7.0 if big else 3.0
	var arriving := active and gated
	var intro := age - (0.73 if arriving else 0.0)
	var u := fmod(age,5.4) - (1.54 if arriving and age < 5.4 else 1.08) if active else -1.0
	var watch := under_cursor and not active and dwell > WAIT
	var cel := _frame(a,u,big,watch)
	var dx := 0.0
	if big and intro < 0.47 and intro > 0.0:
		dx = -(8.0 if id == BOSS else 13.0)*(1.0-smoothstep(0.0,0.47,intro))
	elif u >= 0 and u < 1.4:
		var dist := float(a.reach)
		dx = dist*(-0.6*smoothstep(0.0,0.25,u) + 1.6*smoothstep(0.45,0.72,u) - smoothstep(0.9,1.28,u))
	var lift := 0.0
	if u >= 0.23 and u <= 0.77: lift = float(a.jump)*sin(PI*(u-0.23)/0.54)
	var origin := (pos+Vector2(dx-a.cx,-a.cy-lift)*z).round()
	var cell := Vector2(a.w,a.h)
	var dims := cell*z
	var src := Rect2(Vector2(cel%6,floori(cel/6.0))*cell,cell)
	var heat := float(a.heat) if not active else 0.0
	var light := 1.0
	if big and arriving: light = smoothstep(0.59,1.23,age)
	_glow(pos-Vector2(0,37)*z,Vector2(39,47)*z,a.tint,0.17+0.06*sin(2.0*elapsed+id)+0.13*heat)
	_glow(pos,Vector2(41+lift,5)*z,Color.BLACK,0.98-0.065*lift)
	if id == 3 and THREADS[cel].size() == 2:
		for j in 2:
			var tip := origin+Vector2(THREADS[cel][j],TOP[cel]+2)*z
			var anchor := origin+Vector2(39+19*j,2)*z
			_line(anchor,tip,Color("b6845ca1"),0.61*z)
			var thread := fposmod(elapsed*0.63+0.42*j,1.0)
			_sprite(art.star,anchor.lerp(tip,thread),Vector2(4,7)*z,Color("ffe3a3"),(0.33+0.62*heat)*sin(thread*PI))
	if id in [10,11]:
		for i in 2:
			var wave := fposmod(0.44*elapsed+i*0.5,1.0)
			var p := pos+Vector2(13-27*i,-1)*z
			_sprite(art.ripples,p,Vector2(37,5)*(wave+0.28)*z,Color("92e3ea"),sin(wave*PI)*(0.32+0.34*heat))
	_blit(a.sprite,Rect2(origin+Vector2(-1,2)*z,dims),Color(0,0,0,0.55),src)
	_blit(a.sprite,Rect2(origin,dims),Color(0.10+0.90*light,0.03+0.97*light,0.04+0.96*light),src)
	if heat > 0.0 or (big and arriving and age < 1.23):
		var intensity := heat*0.16 if not big else (1.0-light)*0.32
		_blit(a.sprite,Rect2(origin,dims),Color(a.accent,intensity),src)
	_details(a,id,cel,origin,z,heat,big,active,u)
	if a.effect != "legacy": _accent(a,cel,origin,z,heat,big,active,u)
	var k := roundi(u*30)-7
	if k >= 0 and k < a.fx.size() and a.fx[k] != null:
		var d: Array = a.fx[k]
		var scale_factor := z / 3.0
		var size := Vector2(d[2],d[3])
		var xy := origin+Vector2(d[0],d[1])*scale_factor
		_blit(a.transient,Rect2(xy,size*scale_factor),Color.WHITE,Rect2(Vector2(d[4],d[5]),size))

func _details(a: Dictionary, id: int, cel: int, origin: Vector2, z: float, heat: float, big: bool, active: bool, u: float) -> void:
	var emph := maxf(heat,0.75 if active else 0.0)
	if id in [5,7,10] and a.lights[cel] != null:
		var l: Array = a.lights[cel]
		var lamp := origin+Vector2(l[0],l[1])*z
		var hue := Color("ff2818") if id == BOSS else Color("ff9518")
		var intensity := 0.38 + 0.13*sin(11*elapsed) + 0.25*emph
		_glow(lamp,Vector2(22,22)*z,hue,intensity)
		_sprite(art.star,lamp,Vector2(15,16)*z,Color("ffdf8b"),0.75 + 0.2*emph)
		if id != BOSS: _glow(origin+Vector2(l[0],91)*z,Vector2(12,2)*z,hue,0.28+emph*0.21)
	if id == 0:
		var book := origin+Vector2(66,46)*z
		var power := 0.26+0.12*cos(8*elapsed)+0.31*emph
		_glow(book,Vector2(16,11)*z,Color("ffac45"),power)
		for j in 6:
			var phase := fposmod(elapsed*0.67+j*0.17,1.0)
			var p := book+Vector2(sin(j+5*phase)*6,-24*phase)*z
			_sprite(art.star,p,Vector2(2,3)*z,Color("ffe99c"),sin(PI*phase)*(0.5+emph*0.5))
	if id == 1 and cel == 15:
		var arrow := origin+Vector2(81,42)*z
		_glow(arrow,Vector2(11,8)*z,Color("6bbdff"),0.47)
		_sprite(art.star,arrow,Vector2(10,11)*z,Color("daffff"),0.92)
	if id in [2,8] and cel < 4:
		var glint := fposmod(elapsed*0.47+0.21*id,1.0)
		var where := Vector2(61+glint*12,47-3*glint) if id == 2 else Vector2(57+glint*21,38+3*glint)
		_sprite(art.star,origin+where*z,Vector2(9,10)*z,Color("ffde99") if id==2 else Color("bdedff"),pow(sin(glint*PI),8)*0.91)
	if id == 11 or id == 6:
		for j in 3:
			var r := fposmod(0.42*elapsed+0.351*j,1.0)
			var p := origin+Vector2(23+12*j+sin(7*r+j)*7,90-24*r)*z
			_sprite(art.star,p,Vector2(4,5)*z,a.accent,sin(PI*r)*(0.42+0.46*emph))
	if big or heat > 0.0:
		for j in 13:
			var phase := fposmod(elapsed*(0.102+(j%4)*0.014)+0.713*j,1.0)
			var p := origin+Vector2(a.cx+39*sin(4.63*j)+4*sin(5*phase+j),a.cy-1-phase*82)*z
			_sprite(art.star,p,Vector2(1.8,2.5)*z,a.accent,sin(PI*phase)*emph*0.65)

func _burst(at: Vector2, z: float, t: float, hue: Color, n: int = 12) -> void:
	if t < 0 or t > 0.55: return
	for j in n:
		var d := t/(0.35+0.2*absf(sin(j*3.33)))
		if d > 1.0: continue
		var v := Vector2(12*sin(j*1.59)-5, -11-20*absf(sin(4.13*j)))
		var p := at + (v*d+Vector2(0,27*d*d))*z
		_line(p,p+(v+Vector2(0,54*d))*0.085*z,Color(hue,1.0-d),z*(0.9-0.58*d))

func _shine(p: Vector2,z: float,hue: Color,power: float) -> void:
	if power < 0.01: return
	_glow(p,Vector2(14,14)*z,hue,0.69*power)
	_sprite(art.star,p,Vector2(9,12)*z,Color("fff1b7"),power)

func _slash(p: Vector2, z: float, t: float, angle: float, r: float, hue: Color) -> void:
	if t < -0.1 or t > 0.28: return
	var intensity := smoothstep(-0.1,0.015,t)*(1-smoothstep(0.04,0.28,t))
	var prev := Vector2.ZERO
	for j in 17:
		var f := j/16.0
		var a := angle - 0.97 + f*1.94 + t*1.65
		var point := p + Vector2(cos(a),sin(a))*r*z
		if j>0:
			var strength := sin(PI*(f-0.031))
			_line(prev,point,Color(hue,0.32*intensity),maxf(1.0,4.5*strength*z))
			_line(prev,point,Color(hue,intensity*0.92),maxf(0.8,1.42*strength*z))
		prev = point

func _accent(a: Dictionary,cel: int,o: Vector2,z: float,heat: float,big: bool,active: bool,u: float) -> void:
	var id := int(a.i)
	var tone: Color = a.accent
	var primary := big or active or heat > 0.1
	var light := 0.65+0.11*cos(10*elapsed+id)+0.24*heat
	var center := o+Vector2(a.cx,a.cy-43)*z
	var ground := o+Vector2(a.cx,a.cy-2)*z
	var target := o+Vector2(a.px,a.py)*z
	var t := u - float(a.impact)
	var effect: String = a.effect
	if id in [15,16,22] and a.lights[cel]!=null:
		var lamp: Array = a.lights[cel]
		_shine(o+Vector2(lamp[0],lamp[1])*z,z,tone,light)
	if id == 12 or id == 18:
		for xy: Array in a.lamps[cel]:
			_shine(o+Vector2(xy[0],xy[1])*z,z,tone,light)
	if id in [21,25]:
		for xy: Array in a.lamps[cel]:
			_glow(o+Vector2(xy[0],xy[1])*z,Vector2(9,9)*z,tone,light*0.81)
	if id == 37 and cel != 15 and cel != 16:
		var grip := o + Vector2(62,53)*z
		if cel == 14: grip = o + Vector2(27,24)*z
		if cel == 13: grip = o + Vector2(41,52)*z
		if cel == 17: grip = o + Vector2(28,68)*z
		if cel < 6 or cel >= 13: _glow(grip,Vector2(11,11)*z,tone,light*0.56)
	if id == 24 and (cel<4 or cel in [12,13,14,15,16,17]):
		var tips := [[75,39],[77,37],[77,33],[78,43],[],[],[],[],[],[],[],[],[74,50],[70,38],[75,43],[81,41],[67,44],[85,31]]
		var point := o+Vector2(tips[cel][0],tips[cel][1])*z
		for j in 2:
			var end := point+Vector2(3*sin(elapsed*4+j*3.0)+4*j,19+j*6)*z
			_line(point,end,Color("e6b267a1"),z*0.42)
			_sprite(art.star,end,Vector2(4,5)*z,tone,light)
	if id == 13 and cel < 4:
		var censer := o + Vector2(72 if cel!=3 else 77,62 if cel!=3 else 55)*z
		for j in 5:
			var f := fposmod(elapsed*0.57+j*0.2,1.0)
			_glow(censer+Vector2(4*sin(f*6+elapsed),-f*27)*z,Vector2(5+6*f,8+5*f)*z,Color("cbceda"),0.32*sin(PI*f))
	if not primary: return
	if id in [9,26,27,28,31,36,39,40] and cel<4:
		var p := fposmod(0.45*elapsed+id*0.21,1.0)
		var spot := o+Vector2(a.cx+12+10*p,a.cy-52-8*p)*z
		_sprite(art.star,spot,Vector2(9,9)*z,Color("eae4cc"),pow(sin(PI*p),14)*0.70)
	if t < -0.32 or t>0.66: return
	var strength := smoothstep(-0.19,0.04,t)*(1.0-smoothstep(0.13,0.55,t))
	match effect:
		"arrow","bolt":
			var launch := 0.0 if id!=33 else float(a.attack[3][0])-float(a.impact)
			var progress := (t-launch)/0.15
			if progress<0:
				_shine(target,z,tone,strength*0.72)
			elif progress<1:
				var tip := target+Vector2(17*progress,0)*z
				_line(tip-Vector2(20,0)*z,tip,Color("ffe4a5"),0.86*z)
				_line(tip-Vector2(4,1.4)*z,tip,Color.WHITE,z)
				_line(tip-Vector2(4,-1.4)*z,tip,Color.WHITE,z)
				_glow(tip-Vector2(9,0)*z,Vector2(15,2.5)*z,tone,0.65)
			_burst(target+Vector2(14,0)*z,z,t-launch-0.14,tone,7)
		"flask","firepot":
			var delay := 0.11 if effect=="flask" else 0.0
			var d := (t-delay)/0.25
			var end := o+Vector2(87,85)*z
			if d>=0 and d<1:
				var projectile := target.lerp(end,d)-Vector2(0,18*sin(d*PI))*z
				_glow(projectile,Vector2(13,13)*z,tone,0.85)
				_glow(projectile,Vector2(6,6)*z,Color("411506"),1)
				_glow(projectile,Vector2(3.5,3.5)*z,tone,1)
				_line(projectile-Vector2(1.7,4)*z,projectile-Vector2(1,2)*z,tone,z*1.75)
			if d>=1:
				_burst(end,z,t-delay-0.25,tone,19)
				_glow(end,Vector2(19,11)*z,tone,1.0-smoothstep(1,2.25,d))
		"bell","scale","command","medic","banner":
			if id==14: target = o + Vector2(84,36)*z
			if id==34: target = ground+Vector2(7,0)*z
			if id==38: target = o+Vector2(35,29)*z
			for j in 2:
				var p := (t-j*0.10)/0.44
				if p < 0.0 or p > 1.0: continue
				var height := 10.0 if id==34 else 30.0
				_sprite(art.ripples,target,Vector2(44,height)*z*(p+0.16),tone,0.93*(1-p))
			_glow(target,Vector2(17,17)*z,tone,strength*0.54)
			if id in [14,34,38]:
				for j in 5:
					var at := ground+Vector2(22*sin(j*4.4),-8-absf(sin(j*3.5))*12-45*t)*z
					_sprite(art.star,at,Vector2(4,7)*z,tone,strength)
		"axe","chop","sabre","knife","leader","rake":
			var radius := 31.0 if id!=26 else 44.0
			var pivot := center+Vector2(8,0)*z
			var angle := -0.36 if id!=36 else 0.1
			_slash(pivot,z,t,angle,radius,tone)
			if id==40 or id==4: _slash(pivot+Vector2(2,5)*z,z,t-0.10,-0.05,25,tone)
			_burst(target,z,t+0.01,tone)
		"ram","hound":
			_burst(ground+Vector2(-18,0)*z,z,t+0.15,tone,10)
			_glow(ground+Vector2(-18,-2)*z,Vector2(18,6)*z,tone,0.45*strength)
			_shine(target,z,tone,strength*0.63)
		"snare":
			var d := smoothstep(-0.08,0.32,t)
			_sprite(art.ripples,ground+Vector2(26,0)*z,Vector2(38-16*d,7)*z,tone,strength)
			_slash(center+Vector2(13,0)*z,z,t,0,23,tone)
		"shield","thrust","hammer":
			_shine(target,z,tone,strength)
			_burst(target,z,t,tone,10)
			if effect=="thrust":
				_line(target-Vector2(22,0)*z,target,Color(tone,strength*0.83),0.72*z)
		"guide","flame","smoke","venom","thread":
			if id == 13:
				_glow(target,Vector2(17,24)*z,Color("e2d7c5"),0.34*strength)
			_burst(target,z,t,tone,10)
			_shine(target,z,tone,strength*0.85)
