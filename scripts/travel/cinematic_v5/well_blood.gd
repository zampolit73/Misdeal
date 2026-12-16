extends Node2D
## Blood rescue only. Hold the existing folded cloth over the open
## water beside the Mage, then leave it at the authored handoff mark.
const GLOVE := preload("res://scripts/travel/cinematic_v5/well_gift.gd")
const REST := Vector2(607,380)
const HOLD := Vector2(653,251)
const EDGE := Vector2(-61,6)
const IMPACT := Vector2(593,340)
const RELEASE := -0.78
const LAND := -0.51
var palm: Polygon2D
var thumb: Polygon2D
var cloth: Sprite2D
var bead: Polygon2D
var age := -1.0

func setup(texture: Texture2D, glove: Texture2D) -> void:
	palm = GLOVE.glove_piece(self,glove,false)
	cloth = Sprite2D.new()
	cloth.texture = texture
	cloth.centered = false
	cloth.offset = -REST
	cloth.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(cloth)
	thumb = GLOVE.glove_piece(self,glove,true)
	bead = Polygon2D.new()
	bead.polygon = PackedVector2Array([
		Vector2(0,-5),Vector2(2.6,-0.5),Vector2(2.8,1.8),Vector2(1.4,3.5),
		Vector2(-1,3.7),Vector2(-2.8,2),Vector2(-2.5,-0.4)
	])
	bead.vertex_colors = PackedColorArray([
		Color("8e2130"),Color("711320"),Color("560e18"),Color("8f1423"),
		Color("be2430"),Color("ed7350"),Color("ca3231")
	])
	add_child(bead)

func close_up(dt: float) -> bool:
	return dt>=-1.32 and dt<0.0

func camera(dt: float) -> Transform2D:
	var push := smoothstep(-1.32,-0.37,dt)
	var zoom := lerpf(2.20,2.48,push)
	var focus := Vector2(509,319).lerp(Vector2(527,321),push)
	return Transform2D(0,Vector2.ONE*zoom,0,Vector2(640,360)-focus*zoom)

func seek(dt: float) -> void:
	var enter := 1.0-smoothstep(-1.31,-0.95,dt)
	var set_down := smoothstep(-0.46,-0.13,dt)
	var pull := smoothstep(-0.13,0.04,dt)
	var press := smoothstep(-0.94,RELEASE,dt)*(1.0-smoothstep(RELEASE,-0.59,dt))
	var center := HOLD.lerp(REST,set_down)+Vector2(224,54)*enter
	var tilt := -0.21*(1.0-set_down)
	cloth.transform = Transform2D(tilt,Vector2(1.0,1.0-0.16*press),0,center)
	cloth.modulate = Color.WHITE.lerp(Color(1.34,1.04,1.05),1.0-set_down)
	var grip := center+Vector2(180,85)*pull
	palm.transform = Transform2D(-0.20+0.08*set_down,Vector2.ONE*0.91,0,grip)
	thumb.transform = palm.transform
	thumb.position.y -= press*3.5
	palm.modulate = Color(0.89,0.92,1.05)
	thumb.modulate = palm.modulate
	# Freeze the drip point at release, independent of the returning wrist.
	var lip := HOLD+Vector2(EDGE.x,EDGE.y*0.84).rotated(-0.21)
	var fall := clampf((dt-RELEASE)/(LAND-RELEASE),0.0,1.0)
	var grow := smoothstep(-0.96,RELEASE,dt)
	bead.visible = dt>=-0.96 and dt<LAND
	bead.position = lip.lerp(IMPACT,fall*fall)
	bead.scale = Vector2(1.0,1.0+0.43*fall)*grow
	z_index = 5 if dt<0.0 else 2
	age = dt-LAND
	visible = close_up(dt) or (dt>=0.0 and age<0.94)
	for item in [palm,thumb,cloth]:
		item.visible = close_up(dt)
	queue_redraw()

func _draw() -> void:
	if age<=0.0 or age>=0.94: return
	# The reflection breaks up in the narrow gap between sleeve and stone.
	var u := age/0.94
	var radius := 31.0*(1.0-pow(1.0-u,2.8))
	var ink := Color("7e1a29").lerp(Color("080911"),smoothstep(0.04,0.58,u))
	ink.a = 0.92*(1.0-smoothstep(0.59,1.0,u))
	draw_set_transform(IMPACT,0.0,Vector2(1,0.31))
	draw_circle(Vector2.ZERO,radius,ink)
	for i in 2:
		var wave := u-i*0.17
		if wave<=0.0: continue
		var r := 30.0*(1.0-pow(1.0-wave,3.0))
		var light := Color("e56943").lerp(Color("402133"),smoothstep(0.04,0.65,wave))
		light.a = 0.9*(1.0-smoothstep(0.2,0.82,wave))
		draw_arc(Vector2.ZERO,r,0.2,2.85,22,light,1.65,true)
		draw_arc(Vector2.ZERO,r,3.38,5.88,22,light,1.2,true)
