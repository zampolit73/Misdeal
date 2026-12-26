extends Node2D
## Native foreground accents. No input, timing or changes to the run.
const INK := preload("res://shaders/ritual_engraving.gdshader")
const ART := preload("res://scripts/ui/card_art_catalog.gd")

var ink: ShaderMaterial
var story: int
var rescue: bool
var age := 0.0
var after := -1.0
var choice := -1

func install(id: String, kind: int, knight_available: bool) -> void:
	story = kind
	rescue = knight_available
	var print_view := TextureRect.new()
	print_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	print_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	print_view.texture = ART.get_run_card_texture(id)
	print_view.position = Vector2(-254,-83)
	print_view.size = Vector2(508,166)
	print_view.show_behind_parent = true
	ink = ShaderMaterial.new()
	ink.shader = INK
	ink.set_shader_parameter("story",story)
	ink.set_shader_parameter("captive",rescue)
	print_view.material = ink
	add_child(print_view)


func advance(t: float, elapsed: float, selected: int) -> void:
	age = t
	after = elapsed
	choice = selected
	ink.set_shader_parameter("age",age)
	ink.set_shader_parameter("after",after)
	ink.set_shader_parameter("choice",choice)
	queue_redraw()


func _draw() -> void:
	modulate.a = smoothstep(0.0,0.32,age)
	match story:
		1: _coins()
		2: _altar()
		3: _chains()
		4: _coals()


func _coins() -> void:
	for i in 12:
		var t := clampf((age-i*0.042)/0.67,0.0,1.0)
		var dist := 1.0-pow(1.0-t,3.0)
		var far := 1.0 if i%2 else -1.0
		var point := Vector2(far*(83+i*13)*dist,31.0+sin(i*4.8)*14)
		var collect := 0.0
		if choice in [0,1,2] and i < [3,7,12][choice]:
			collect = smoothstep(0.08+i*0.027,0.64+i*0.027,after)
			point += Vector2(far*86.0,-23.0)*collect
		var shadow := point+Vector2(1,4)
		draw_set_transform(shadow,0,Vector2(1,0.39))
		draw_circle(Vector2.ZERO,14,Color(0,0,0,0.6*(1-collect)))
		var lift := absf(sin(2.6*t*PI))*61*(1.0-t)+sin(PI*collect)*52
		draw_set_transform(point-Vector2(0,lift),0.17*sin(i*0.9),Vector2(1,0.48+0.46*absf(sin(t*PI*3.0)))*maxf(0.001,1.0-collect))
		if collect >= 0.995: continue
		draw_circle(Vector2(0,3),13,Color("683319"),true,-1,true)
		draw_circle(Vector2.ZERO,13,Color("b67b36"),true,-1,true)
		draw_arc(Vector2.ZERO,12,PI,TAU,22,Color("ffdc86"),1.5,true)
		draw_arc(Vector2.ZERO,9,0,TAU,24,Color("6f3713"),1.2,true)
		for j in 3:
			draw_line(Vector2(-4+j*4,-5),Vector2(-4+j*4,5),Color("ffe08c"),1.5,true)


func _altar() -> void:
	for side: int in [-1,1]:
		var last := Vector2(side*53,27)
		for j in 17:
			var u := clampf((age-0.31)*1.6-j*0.052,0,1)
			var n := cos(j*32.49+side*6.8)*sin(j*3.93+side*0.9)
			var next := Vector2(side*(60+j*8+n*4),26+n*8-j*0.56+sin(j*0.76)*6)
			if u>0:
				var tip := last.lerp(next,u)
				var hot := Color(0.84,0.13,0.042,(0.48+0.21*sin(age*4-j*0.25))*(1.0-float(j)/19.0))
				draw_line(last,tip,Color(0.22,0.05,0.02,0.47),3.7,true)
				draw_line(last,tip,hot,1.3,true)
				if j%4 == 1: draw_line(last,tip+Vector2(side*14,n*16),Color(hot,hot.a*0.7),1.0,true)
			last = next
	_sparks(Vector2(0,-8),Color("ff6139"),110)


func _chains() -> void:
	var freed := choice == 0 or (not rescue and choice == 1)
	var burst := smoothstep(0.12,0.8,after) if freed else 0.0
	for side: int in [-1,1]:
		for i in 16:
			var u := float(i)/15.0
			var x := side*(6+i*13+127*burst*(1-u))
			var y := 36.0-39*u*u+sin(u*PI)*4 + 39*burst*(1-u) + sin(age*5.7+i*0.4)*(1.0-u)
			y -= sin(burst*PI)*33*(1-u)
			draw_set_transform(Vector2(x,y),-side*0.36*u+sin(burst*PI)*i*0.09,Vector2(1.0,0.67 if i%2 else 0.28))
			draw_arc(Vector2(0,2),10,0,TAU,24,Color("100e11"),6,true)
			draw_arc(Vector2.ZERO,10,0,TAU,24,Color("554f49"),3.4,true)
			draw_arc(Vector2.ZERO,10,3.6,5.7,14,Color("d4ae7c"),1.55,true)
			draw_arc(Vector2.ZERO,10,0.3,1.8,14,Color("969a98"),1,true)
	draw_set_transform(Vector2.ZERO)
	if burst>0 and burst<1:
		_sparks(Vector2(0,31),Color("ffd986"),142)


func _coals() -> void:
	var decay := 1.0-smoothstep(0,0.9,after)*0.75 if choice > 1 else 1.0
	for i in 10:
		var fire := Vector2(21+sin(i*8.4)*14,28)
		var tip := fire + Vector2(6*sin(6.7*age+i),(-21-12*sin(i+age*7))*decay)
		draw_colored_polygon(PackedVector2Array([fire+Vector2(-5,0),tip,fire+Vector2(5,0)]),Color(1.0,0.41+i*0.04,0.12,0.20*decay))
	_sparks(Vector2(21,27),Color("ffbe63"),94)


func _sparks(from: Vector2, color: Color, width: float) -> void:
	for i in 24:
		var u := fposmod(age*(0.28+0.11*cos(i*3.0))+i*0.237,1.0)
		var p := from+Vector2(width*sin(i*7.0)*u+7*sin(age*3+i),-u*72)
		var hue := Color(color,sin(u*PI))
		draw_circle(p,3.0,Color(hue,hue.a*0.12))
		draw_line(p,p+Vector2(0.9,-1.7),hue,1.3,true)
