extends Node3D
## Split only the transient draw of this one desk. Preserve its authored mesh,
## atlas, studs, nine signatures, steel bands, wax seal, and exact resting pose.
const DESK := preload("res://scripts/table/fate_table_props.gd")
const PAGES := preload("res://assets/pixel/ui/squad_dossier_codex/living.webp")
const PIVOT := Vector3(-0.410,0.109,0.0)
const SCREEN := Vector2(217,238)
const SPAN := 201.0
const DEPTH := 3.2
var scene: MeshInstance3D
var saved: Mesh
var hinge: Node3D
var leaf: MeshInstance3D
var camera: Camera3D
var home: Transform3D
var free_sheet := ImmediateMesh.new()
var lining: StandardMaterial3D
var loose: StandardMaterial3D
var restored := false

# Query the same procedural builders for the ranges occupied by each binding.
class Binding extends "res://scripts/table/fate_table_props.gd":
	var block := PackedInt32Array()
	var cover := PackedInt32Array()
	var fittings := false
	func capture(begin_at: int, lid: bool) -> void:
		var runs := indices.slice(begin_at)
		if lid: cover.append_array(runs)
		else: block.append_array(runs)

	func _board(at: Vector3, half: Vector2, h: float, b: float, kind: int, value: float) -> void:
		var start := indices.size()
		super._board(at,half,h,b,kind,value)
		capture(start,at.y>=0.108)

	func _leaf(binding: bool) -> void:
		var start := indices.size()
		super._leaf(binding)
		fittings = true
		capture(start,true)

	func _turn(frame: Transform3D, section: Array, kind: int, sides := 32, seed := 0.0) -> void:
		var start := indices.size()
		super._turn(frame,section,kind,sides,seed)
		capture(start,fittings)

func _with_indices(template: Array, order: PackedInt32Array) -> ArrayMesh:
	var data := template.duplicate()
	data[Mesh.ARRAY_INDEX] = order
	var shape := ArrayMesh.new()
	shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return shape

func _part(parent: Node3D, resource: Mesh, local: Transform3D, coat: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = resource
	part.material_override = coat
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.transform = local
	parent.add_child(part)
	return part

func fit(desk: MeshInstance3D, lens: Camera3D) -> void:
	scene = desk
	camera = lens
	saved = desk.mesh
	var raw := saved.surface_get_arrays(0)
	var order: PackedInt32Array = raw[Mesh.ARRAY_INDEX]
	var cuts := Binding.new()
	cuts._candles()
	cuts.cover.clear()
	cuts.block.clear()
	cuts.fittings = false
	var first := cuts.indices.size()
	cuts._binding()
	var last := cuts.indices.size()
	assert(cuts.block.size()+cuts.cover.size()==last-first)
	assert(order.slice(first,last)==cuts.indices.slice(first,last))
	# The chart, candles and loose change remain seated in the original mesh.
	var keep := order.slice(0,first)
	keep.append_array(order.slice(last))
	scene.mesh = _with_indices(raw,keep)
	home = desk.global_transform*DESK.TOME_FRAME*Transform3D(Basis.IDENTITY,PIVOT)
	global_transform = home
	hinge = Node3D.new()
	add_child(hinge)
	var local := home.affine_inverse()*desk.global_transform
	_part(self,_with_indices(raw,cuts.block),local,desk.material_override)
	_part(hinge,_with_indices(raw,cuts.cover),local,desk.material_override)
	lining = StandardMaterial3D.new()
	lining.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lining.cull_mode = BaseMaterial3D.CULL_DISABLED
	lining.vertex_color_use_as_albedo = true
	lining.vertex_color_is_srgb = true
	lining.albedo_texture = PAGES
	loose = lining.duplicate()
	for is_left in [false,true]:
		var paper := ImmediateMesh.new()
		_write_page(paper,is_left,0.0,false)
		_part(hinge if is_left else self,paper,Transform3D.IDENTITY,lining)
	leaf = _part(self,free_sheet,Transform3D.IDENTITY,loose)

func _write_page(mesh: ImmediateMesh, left: bool, turn: float, flying: bool) -> void:
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 37:
		var f := i/36.0
		var angle := turn*PI + sin(PI*turn)*(0.09-0.52*f)
		var gutter := 0.23*exp(-f*13.0)
		var tint := 0.99-gutter+0.038*sin(PI*f)
		if flying: tint *= 0.79+0.15*cos(angle)
		var width := 0.009+0.808*f
		for edge in 2:
			var x := width*cos(angle)
			var y := 0.004+0.016*sin(PI*f)
			if left: y = -y-0.002
			if flying: y += width*sin(angle)+0.029+0.038*edge*f*sin(PI*turn)
			var u := (0.492-0.407*f) if left else 0.536+0.395*f
			mesh.surface_set_uv(Vector2(u,0.169+0.64*edge))
			mesh.surface_set_color(Color(tint,tint*0.96,tint*0.89))
			mesh.surface_add_vertex(Vector3(x,y,(float(edge)-0.5)*1.121))
	mesh.surface_end()

func animate(amount: float) -> void:
	if restored: return
	var reach := smoothstep(0.0,0.82,amount)
	var open := smoothstep(0.21,0.92,amount)
	var focus := camera.project_position(SCREEN,DEPTH)
	var unit := focus.distance_to(camera.project_position(SCREEN+Vector2(SPAN,0),DEPTH))
	var target := Transform3D(camera.global_basis*Basis(Vector3.RIGHT,PI*0.5),focus)
	# Keep the left edge in shot as the clasp swings past the vertical.
	var frame := home.interpolate_with(target,reach)
	frame.origin += camera.global_basis.y*0.16*sin(reach*PI)
	frame.origin += camera.global_basis.x*0.11*sin(reach*PI)
	frame.basis = frame.basis.scaled(Vector3.ONE*lerpf(1.0,unit,reach))
	global_transform = frame
	hinge.rotation.z = PI*open
	var leaf_t := smoothstep(0.53,1.0,amount)
	leaf.visible = leaf_t>0 and leaf_t<1
	if leaf.visible:
		_write_page(free_sheet,false,leaf_t,true)

func reset() -> void:
	if not restored and is_instance_valid(scene):
		scene.mesh = saved
	restored = true
	hide()

func _exit_tree() -> void:
	reset()
