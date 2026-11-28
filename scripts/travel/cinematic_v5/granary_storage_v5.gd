extends Node2D
## Real hinged grille in front of the existing storage aperture. The bars
## are original source wood pixels; the interior does not follow the door.
const OPEN_START := 2.54
const OPEN_END := 3.22
const INTERIOR_START := 2.88
const HINGE_TOP := Vector2(398,213)
const HINGE_BOTTOM := Vector2(398,317)
const LEAF_WIDTH := 68.0
var opening := 0.0
var interior_alpha := 0.0
var gate: Polygon2D
var interior: Sprite2D
var occlusion: Sprite2D

func build(gate_texture: Texture2D, open_layer: Sprite2D, front_layer: Sprite2D) -> void:
	interior=open_layer
	occlusion=front_layer
	occlusion.z_index=5
	gate=Polygon2D.new()
	gate.name="HingedStorageGrille"
	gate.texture=gate_texture
	gate.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	gate.antialiased=true
	var sz:=gate_texture.get_size()
	gate.uv=PackedVector2Array([Vector2.ZERO,Vector2(sz.x,0.0),sz,Vector2(0.0,sz.y)])
	gate.z_index=4
	add_child(gate)
	seek(0.0,false)

func seek(t: float, fair: bool) -> void:
	opening=smoothstep(OPEN_START,OPEN_END,t) if fair else 0.0
	var angle:=opening*deg_to_rad(117.0)
	var x:=LEAF_WIDTH*cos(angle)
	# At the edge-on point leave one narrow visible bar, never a degenerate
	# quad. The hinge pivots stay attached to the original left jamb.
	if absf(x)<1.2: x=1.2 if x>=0.0 else -1.2
	var far_top:=HINGE_TOP+Vector2(x,12.0*cos(angle)+7.0*sin(angle))
	var far_bottom:=HINGE_BOTTOM+Vector2(x,10.0*cos(angle)+14.0*sin(angle))
	gate.polygon=PackedVector2Array([HINGE_TOP,far_top,far_bottom,HINGE_BOTTOM])
	var brightness:=lerpf(1.0,0.84,opening)
	gate.color=Color(brightness,brightness,brightness,1.0)
	# The fixed source frame and foreground scale cover the hinge/leaf edge.
	occlusion.visible=true
	# Change only the sack pixels in the existing opening, AFTER the leaf
	# starts to clear it. Source lamp, jamb, shelf and foreground never move.
	interior_alpha=smoothstep(INTERIOR_START,OPEN_END,t) if fair else 0.0
	interior.visible=interior_alpha>0.0
	interior.modulate.a=interior_alpha
