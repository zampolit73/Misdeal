extends Node2D
## Embossing, corner light and the painted rule between the two registers.
var ratio := -1.0
var levels := 0
var ruler := Color("8b5636")
var shadow := Color("432514")
var light := Color("f3d095")
var clock := 0.0

func _ready() -> void:
	name = "FolioDetail"
	z_index = 1

func _process(delta: float) -> void:
	clock += delta
	queue_redraw()

func _draw() -> void:
	# Reflected candlelight, kept off the text.
	var flick := 0.76 + 0.12*sin(clock*4.3) + 0.09*sin(clock*8.0)
	for step in 18:
		draw_circle(Vector2(27,32), 6.0+step*6.5,Color(1.0,0.5,0.11,0.026*flick))
	if ratio >= 0.0:
		draw_rect(Rect2(357,557,264,7), Color("35251e"))
		draw_rect(Rect2(358,558,262*ratio,5),Color("ab382b"))
		draw_rect(Rect2(358,558,262*ratio,1),Color("f99465"))
		draw_rect(Rect2(357,557,264,7),Color("b78f57"),false,1)
	for i in 3:
		var center := Vector2(762+i*156,169)
		if i != 0:
			draw_line(center-Vector2(127,0),center-Vector2(29,0),ruler,1.4,true)
			draw_circle(center-Vector2(78,0),3,ruler)
		if i < levels:
			_seal(center)
		else:
			draw_circle(center,23,shadow,false,1.6,true)
			draw_circle(center,20,Color("996e49"),false,1.0,true)
	var axis := 339
	for a in [Vector2(713,860),Vector2(1012,1174)]:
		draw_line(Vector2(a.x,axis),Vector2(a.y,axis),ruler,1.0,true)
	# Etched sword, point towards the fore edge.
	draw_line(Vector2(866,axis),Vector2(913,axis),shadow,4.0,true)
	draw_circle(Vector2(867,axis),5,shadow)
	draw_circle(Vector2(867,axis),2.5,light)
	for i in 5:
		var x := 876.0+i*4
		draw_line(Vector2(x,axis-2),Vector2(x+2,axis+2),light,1,true)
	draw_colored_polygon(PackedVector2Array([Vector2(900,axis-5),Vector2(983,axis-2),Vector2(1008,axis),Vector2(983,axis+3),Vector2(900,axis+5)]),shadow)
	draw_line(Vector2(902,axis-2),Vector2(986,axis),light,2,true)
	draw_line(Vector2(899,axis-12),Vector2(899,axis+12),shadow,4,true)
	for s in [-1,1]:
		draw_circle(Vector2(899,axis+12*s),3,shadow)
		draw_circle(Vector2(899,axis+12*s),1.4,light)

func _seal(at: Vector2) -> void:
	var edge := PackedVector2Array()
	for step in 80:
		var angle := TAU*step/80.0
		var r := 27.0 + sin(7*angle) + 1.9*cos(5*angle) + sin(3*angle+0.45)
		edge.append(at+Vector2.from_angle(angle)*r)
	edge.append(edge[0])
	draw_circle(at+Vector2(1,3),28,Color("44150977"))
	draw_colored_polygon(edge,Color("821511"))
	draw_polyline(edge,Color("470d0b"),1.4,true)
	draw_arc(at,25,3.25,5.2,24,Color("ed7850"),2.2,true)
	draw_circle(at,21,Color("430703"))
	draw_circle(at,19,Color("951813"))
	draw_circle(at,17,Color("70100b"))
	draw_arc(at,19,0.5,2.9,26,Color("dc5131"),1.5,true)
	for j in 28:
		draw_circle(at+Vector2.from_angle(TAU*j/28.0)*16,0.7,Color("d7814d"))
