extends Node3D
## Standalone studio rig. All three models share the same origin and scale.
var level := -1
var diameter := 0.0

func select_pixels(pixels: float) -> int:
	var next := 0 if pixels >= 160.0 else (1 if pixels >= 64.0 else 2)
	# Hysteresis for camera motion around each switch.
	if level==0 and pixels>=144.0:
		next=0
	elif level==1 and pixels>=58.0 and pixels<176.0:
		next=1
	elif level==2 and pixels<70.0:
		next=2
	if next!=level:
		level=next
		for i in 3:
			get_child(i).visible=i==level
	return level

func track(camera: Camera3D, size: Vector2) -> int:
	var span := size.y if camera.keep_aspect==Camera3D.KEEP_HEIGHT else size.x
	var depth := maxf(camera.near,-camera.to_local(global_position).z)
	var field := camera.size if camera.projection==Camera3D.PROJECTION_ORTHOGONAL else 2.0*depth*tan(deg_to_rad(camera.fov)*0.5)
	var dimensions := global_basis.get_scale().abs()
	return select_pixels(diameter*dimensions[dimensions.max_axis_index()]*span/field)

func _process(_dt: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera and diameter>0.0 and get_child_count()==3:
		track(camera,get_viewport().get_visible_rect().size)
