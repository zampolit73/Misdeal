extends Node2D
## First-person insert for gift_upgrade. Time is relative to the existing
## road handoff. Every pose can be reconstructed after a seek or pause.
const REST := Vector2(503,384)
const MOUTH := Vector2(-38,8)
const GRIP := Vector2(139,172)
const TAKE := -0.55
const SET_DOWN := 0.66
var flask: Polygon2D
var palm: Polygon2D
var thumb: Polygon2D
var stain: Polygon2D
var contact: Sprite2D
var hand_shadow: Sprite2D
var drop: Polygon2D

static func _piece(parent: Node2D, tex: Texture2D, vertices: PackedVector2Array, pivot: Vector2) -> Polygon2D:
	var piece := Polygon2D.new()
	piece.texture = tex
	piece.uv = vertices
	var points := PackedVector2Array()
	for point in vertices: points.append(point-pivot)
	piece.polygon = points
	piece.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	parent.add_child(piece)
	return piece

# Both Well inserts use the same clean silhouette without the purse coins.
static func glove_piece(parent: Node2D, glove: Texture2D, front: bool) -> Polygon2D:
	if front:
		return _piece(parent,glove,PackedVector2Array([
			Vector2(112,189),Vector2(114,184),Vector2(118,181),Vector2(124,179),
			Vector2(130,178),Vector2(136,178.5),Vector2(146,180.7),
			Vector2(164,186),Vector2(196,199),Vector2(179,233),Vector2(133,218),
			Vector2(113,199)
		]),GRIP)
	return _piece(parent,glove,PackedVector2Array([
		Vector2(131,0),Vector2(131,144),Vector2(125,147),Vector2(121,150),
		Vector2(120,153),Vector2(121,157),Vector2(126,162),Vector2(137,173),
		Vector2(119,180),Vector2(112,188),Vector2(113,199),Vector2(127,212),
		Vector2(127,451),Vector2(330,451),Vector2(330,0)
	]),GRIP)

func _shade(tex: Texture2D) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = tex
	add_child(sprite)
	return sprite

func setup(outcome: Sprite2D, glove: Texture2D, shade: Texture2D) -> void:
	# The supplied overlay includes a rectangular slab. Sample the steel
	# and wet patch separately so the real carved stone remains visible.
	outcome.self_modulate.a = 0.0
	stain = _piece(outcome,outcome.texture,PackedVector2Array([
		Vector2(557,378),Vector2(562,376.6),Vector2(570,376),Vector2(574,374.5),
		Vector2(584,374.5),Vector2(588,373),Vector2(593,374),Vector2(601,375.5),
		Vector2(606,376),Vector2(605,377.5),Vector2(595,378),Vector2(587,380),
		Vector2(576,379.5),Vector2(570,381),Vector2(562,380)
	]),Vector2(582,375))
	contact = _shade(shade)
	hand_shadow = _shade(shade)
	# Split the approved empty grip at the thumb. The vessel is held
	# between the two surfaces throughout the lift and return.
	palm = glove_piece(self,glove,false)
	flask = _piece(self,outcome.texture,PackedVector2Array([
		Vector2(589.5,368),Vector2(590.5,365),Vector2(593,363.5),Vector2(597,362),
		Vector2(599,361.5),Vector2(601,358),Vector2(607,354.8),Vector2(618,351.6),
		Vector2(628,350.2),Vector2(634,350.2),Vector2(640,351.5),Vector2(645,354),
		Vector2(648,356.7),Vector2(649.3,359.7),Vector2(648.7,363),Vector2(646,366),
		Vector2(638,369),Vector2(626,372),Vector2(615,373.5),Vector2(607,372.3),
		Vector2(600,373.4),Vector2(596,374),Vector2(592,373),Vector2(590,371)
	]),Vector2(631,361))
	thumb = glove_piece(self,glove,true)
	drop = Polygon2D.new()
	drop.polygon = PackedVector2Array([
		Vector2(0,-3),Vector2(1.4,0),Vector2(1,1.4),Vector2(-0.9,1.4),Vector2(-1.4,0)
	])
	drop.vertex_colors = PackedColorArray([
		Color("315261"),Color("487286"),Color("305367"),Color("9eb5bc"),Color("6898a7")
	])
	add_child(drop)

func close_up(dt: float) -> bool:
	return dt>=-0.83 and dt<1.04

func camera(dt: float) -> Transform2D:
	# Brief downward glance as the burning water reaches the throat.
	var dip := smoothstep(-0.03,0.09,dt)*(1.0-smoothstep(0.09,0.40,dt))
	var focus := Vector2(433,342+8*dip)
	var zoom := 3.43+0.13*smoothstep(-0.83,0.0,dt)-0.13*smoothstep(0.20,1.04,dt)
	return Transform2D(0,Vector2.ONE*zoom,0,Vector2(640,360)-focus*zoom)

func seek(dt: float) -> void:
	var reach := smoothstep(-0.82,TAKE,dt)
	var release := smoothstep(SET_DOWN+0.04,1.02,dt)
	var lift := smoothstep(TAKE,-0.28,dt)
	var sip := smoothstep(-0.35,-0.015,dt)
	var lower := smoothstep(0.085,0.39,dt)
	var land := smoothstep(0.42,SET_DOWN,dt)
	var up := lift-land
	var tip := sip-lower
	# The neck travels towards the viewer. Tip it back before the
	# contact shadow returns, with a short hesitation over the lip.
	var at := REST+Vector2(-6,-54)*up+Vector2(-25,84)*tip
	var size := 1.0+0.22*up+0.89*tip
	var angle := -0.09*up-0.81*tip
	flask.transform = Transform2D(angle,Vector2.ONE*size,0,at)
	flask.modulate = Color(1.38,1.27,1.16).lerp(Color(1.66,1.54,1.31),up)
	var distance := 1.0-reach+release
	var wrist := at+Vector2(112,91)*distance
	var pose := Transform2D(0.07-0.39*tip+0.16*distance,Vector2.ONE*0.49*size,0,wrist)
	palm.transform = pose
	thumb.transform = pose
	palm.visible = close_up(dt) and distance<1.0
	thumb.visible = palm.visible
	palm.modulate = Color(0.91,0.95,1.08)
	thumb.modulate = palm.modulate
	contact.position = REST+Vector2(-10,5)
	contact.scale = Vector2(1.58,1.15)
	contact.rotation = -0.19
	contact.modulate.a = 1.0-up
	hand_shadow.position = wrist+Vector2(25,20)
	hand_shadow.scale = Vector2(1.8,1.5)
	hand_shadow.modulate.a = (1.0-distance)*(1.0-up)
	# The last drop separates at the pause and falls under gravity.
	var fall := clampf((dt-0.39)/0.17,0.0,1.0)
	var lip := REST+Vector2(-6,-54)+(MOUTH*1.22).rotated(-0.09)
	drop.visible = dt>=0.39 and dt<0.56
	drop.position = lip+Vector2(0,REST.y+9-lip.y)*fall*fall
	drop.scale = Vector2(0.71,0.95+0.60*fall)
	stain.position = Vector2(lip.x,REST.y+9)
	stain.scale = Vector2.ONE*lerpf(0.08,0.75,smoothstep(0.56,0.82,dt))
	stain.modulate.a = 0.80*smoothstep(0.56,0.66,dt)
