extends RefCounted
## Temporary ash front on full-size geometry. Restore authored PBR materials at rest.
const FRONT := preload("res://shaders/well_ash.gdshader")
var faces: Array[MeshInstance3D] = []
var originals: Array[Material] = []
var fronts: Array[ShaderMaterial] = []
var burning := false
var ash := MultiMeshInstance3D.new()

func _init(parent: Node3D, well: Node3D) -> void:
	var by_finish := {}
	for piece: MeshInstance3D in well.find_children("*","MeshInstance3D",true,false):
		var finish := piece.material_override as StandardMaterial3D
		if finish==null: continue
		if not by_finish.has(finish):
			var mat := ShaderMaterial.new()
			mat.shader = FRONT
			mat.set_shader_parameter("tint",finish.albedo_color)
			mat.set_shader_parameter("pitch",finish.uv1_scale)
			mat.set_shader_parameter("metal",finish.metallic)
			if finish.albedo_texture!=null:
				mat.set_shader_parameter("surface_map",finish.albedo_texture)
			by_finish[finish] = mat
		faces.append(piece)
		originals.append(finish)
		fronts.append(by_finish[finish])
	var dust := BoxMesh.new()
	dust.size = Vector3(0.028,0.038,0.012)
	var soot := StandardMaterial3D.new()
	soot.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	soot.vertex_color_use_as_albedo = true
	dust.material = soot
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = dust
	batch.instance_count = 144
	ash.multimesh = batch
	ash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(ash)

func draw(well: Node3D, amount: float, leaving: bool) -> void:
	var active := amount>0.0 and amount<1.0
	if burning!=active:
		burning = active
		for i in faces.size():
			faces[i].material_override = fronts[i] if active else originals[i]
	ash.visible = active
	if not active: return
	var origin := well.global_position
	for mat in fronts:
		mat.set_shader_parameter("origin",origin)
		mat.set_shader_parameter("fill",amount)
	for i in 144:
		var f := fposmod(i*0.618,1.0)
		var a := i*2.4+amount*1.8
		var drift := fposmod(i*0.3763+amount,1.0)
		var radius := 1.0+0.34*drift
		var pos := Vector3(1.49*cos(a)*radius,amount*1.32+0.48*drift-0.21,1.06*sin(a)*radius)
		if leaving: pos.y += 0.35*(1.0-amount)
		var size := maxf(0.001,sin(amount*PI)*sin(drift*PI)*(0.53+f))
		var basis := Basis.from_euler(Vector3(a,drift*TAU,amount*9.0+i)).scaled(Vector3.ONE*size)
		ash.multimesh.set_instance_transform(i,Transform3D(basis,well.position+pos))
		ash.multimesh.set_instance_color(i,Color("ffc76b") if i%4==0 else Color("867365").lerp(Color("2b2220"),f))
