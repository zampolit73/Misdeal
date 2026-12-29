extends Control
## A traveling brass edge reveals the next room. Retargets without blocking input.
const CABINET := preload("res://scripts/ui/archive_cabinet.gd")
const TIME := 0.46
var _time := TIME
var _forward := true
var _origin := 0.0
var _destination := 0.0


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size = Vector2(1280,720)
	z_index = 8
	set_process(false)


func travel(source: float, destination: float) -> void:
	_forward = destination > source
	_origin = source if _time >= TIME else _cursor()
	_destination = destination
	_time = 0
	SoundDirector.play_feedback("paper",0.84 if _forward else 1.04)
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	_time = minf(TIME,_time+delta)
	queue_redraw()
	if _time >= TIME:
		set_process(false)


func _cursor() -> float:
	return lerpf(_origin,_destination,smoothstep(0.0,TIME*0.81,_time))


func _draw() -> void:
	var q := _time/TIME
	if q >= 1.0: return
	var a := sin(PI*q)
	var cursor := _cursor()
	draw_line(Vector2(_origin,95),Vector2(cursor,95),Color(CABINET.GOLD,a*0.83),2)
	draw_texture_rect(CABINET.STAR,Rect2(cursor-33,62,66,66),false,Color(CABINET.GOLD,a))
	var k := 1.0-pow(1.0-q,2.35)
	var sign_x := 1 if _forward else -1
	var edge := lerpf(-48,1328,k) if _forward else lerpf(1328,-48,k)
	var alpha := 0.96*(1-smoothstep(0.05,0.93,q))
	var x := clampf(edge,0,1280)
	draw_rect(Rect2(x if _forward else 0,164,1280-x if _forward else x,556),Color(0.046,0.021,0.015,alpha))
	draw_texture_rect(CABINET.GLOW,Rect2(edge-73,130,146,640),false,Color(0.98,0.46,0.13,0.48*a))
	for dx in [-4,0,2]:
		draw_line(Vector2(edge+dx,164),Vector2(edge+dx,720),Color(CABINET.GOLD,a*(0.95 if dx==0 else 0.34)),1.4)
	for n in 24:
		var f := fposmod(n*0.61+q*1.3,1)
		var at := Vector2(edge-sign_x*111*f*f,189+(147*n)%509-42*f)
		var d := (1.0-f)*(6+n%6)
		draw_texture_rect(CABINET.STAR,Rect2(at,Vector2.ONE*d),false,Color(CABINET.GOLD,a*(1-f)))
