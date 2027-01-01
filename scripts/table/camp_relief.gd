extends Node3D
## A sculpted picture theatre. The contours and slopes below index the original B
## artwork in a 1280 by 720 coordinate system. Only the miniature is in the mesh.
const ART := preload("res://assets/pixel/ui/camp_abc/b.webp")
const INLAY := preload("res://scripts/table/camp_relief.gdshader")
const TOP := [
	[12, 407], [17, 384], [30, 364], [47, 352], [48, 342], [76, 328], [83, 318], [98, 311],
	[104, 286], [108, 298], [136, 278], [152, 259], [157, 221], [163, 249], [199, 238],
	[232, 215], [241, 180], [246, 211], [276, 230], [308, 242], [331, 246], [338, 212],
	[344, 232], [383, 223], [399, 232], [408, 250], [428, 248], [442, 214], [473, 205],
	[485, 214], [495, 250], [515, 254], [519, 211], [526, 165], [530, 151], [534, 173],
	[576, 188], [613, 185], [630, 191], [611, 201], [612, 207], [622, 216], [604, 215],
	[591, 226], [596, 234], [578, 231], [560, 241], [534, 239], [525, 278], [551, 271],
	[558, 260], [595, 252], [613, 242], [636, 233], [651, 235], [652, 202], [660, 190],
	[701, 173], [719, 180], [740, 202], [750, 218], [773, 215], [789, 242], [805, 258],
	[813, 259], [818, 235], [844, 220], [863, 230], [887, 258], [890, 290], [906, 288],
	[908, 236], [920, 194], [929, 228], [936, 229], [937, 259], [948, 246], [955, 225],
	[977, 217], [1004, 192], [1046, 176], [1064, 183], [1075, 196], [1081, 168],
	[1093, 169], [1101, 225], [1107, 224], [1118, 248], [1148, 239], [1157, 228],
	[1162, 253], [1181, 266], [1186, 321], [1208, 332], [1227, 343], [1235, 361],
	[1248, 376], [1256, 394], [1266, 405]]
const BASE := [[12, 408], [21, 444], [40, 462], [65, 476], [99, 491], [114, 507], [124, 505],
	[142, 502], [198, 512], [274, 520], [381, 528], [451, 532], [588, 534], [622, 537],
	[635, 551], [649, 536], [859, 532], [978, 525], [1078, 515], [1147, 502], [1166, 506],
	[1176, 493], [1216, 472], [1252, 447], [1266, 406]]
var _sources: Array[Vector3] = []
var enamel := ShaderMaterial.new()
var contact := ShaderMaterial.new()
var lights: Array[OmniLight3D] = []
var last := -1
var onset := -2.
var motes: Array[MeshInstance3D] = []


func _foot(x: float) -> float:
	for i in range(1, BASE.size()):
		var a: Array = BASE[i-1]
		var b: Array = BASE[i]
		if x <= b[0]:
			return lerpf(a[1], b[1], (x-a[0])/(b[0]-a[0]))
	return 406.

# Place the engraved lip on the leather. Give walls and figures actual relief
# behind it, using the seated lens as the design projection.
func _world(x: float, y: float) -> Vector3:
	var floor_y := _foot(x)
	var slope := 2.54/8.4
	var fy := (.555*(floor_y-548.)+486.-360.)/869.1
	var dz := 2.889*(1.-fy*slope)/(slope+fy)+clampf((floor_y-y)*.0073, 0., 1.33)
	var py := (.555*(y-548.)+486.-360.)/869.1
	var drop := dz*(slope+py)/(1.-py*slope)
	var depth := (dz+slope*drop)/sqrt(1.+slope*slope)
	return Vector3((x-640.)*.555*depth/869.1, 3.99-drop, 7.85-dz)


func _corner(st: SurfaceTool, a: Array, v: float) -> void:
	var x := float(a[0])
	var y := lerpf(a[1], _foot(x), v)
	st.set_uv(Vector2(x/1280., y/720.))
	st.add_vertex(_world(x, y))


func build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(1, TOP.size()):
		var a: Array = TOP[i-1]
		var b: Array = TOP[i]
		for j in 18:
			var v := j/18.
			var w := (j+1.)/18.
			_corner(st, a, v)
			_corner(st, b, v)
			_corner(st, b, w)
			_corner(st, a, v)
			_corner(st, b, w)
			_corner(st, a, w)
	st.index()
	var relief := MeshInstance3D.new()
	relief.name = "AbbeyRelief"
	relief.mesh = st.commit()
	enamel.shader = INLAY
	enamel.set_shader_parameter("enamel", ART)
	relief.material_override = enamel
	relief.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(relief)
	var shade := MeshInstance3D.new()
	var ellipse := PlaneMesh.new()
	ellipse.size = Vector2(7.1, 3.19)
	shade.mesh = ellipse
	contact.shader = INLAY
	contact.set_shader_parameter("shadow", true)
	contact.render_priority = -6
	shade.material_override = contact
	shade.position = Vector3(0, 1.103, .46)
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shade)
	for i in 3:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3([-1.89, .45, 2.01][i], 1.6, .76)
		lamp.light_color = [Color("ff8431"), Color("ffd883"), Color("ff4a26")][i]
		lamp.omni_range = 2.02
		lamp.light_energy = 0.
		add_child(lamp)
		lights.append(lamp)
	_sources.assign([_world(294., 398.), _world(1038., 305.)])
	var pearl := SphereMesh.new()
	pearl.radius = .009
	pearl.height = .022
	pearl.radial_segments = 4
	pearl.rings = 2
	var brass := StandardMaterial3D.new()
	brass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	brass.albedo_color = Color("ffae4e")
	pearl.material = brass
	for i in 34:
		var spark := MeshInstance3D.new()
		spark.mesh = pearl
		spark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		motes.append(spark)
		add_child(spark)
	update_scene(0., Vector3.RIGHT, 0., -1.)


func update_scene(t: float, heat: Vector3, reveal: float, since: float) -> void:
	visible = reveal > .005
	var index := heat.max_axis_index()
	if last != index:
		onset = t
		last = index
	enamel.set_shader_parameter("show_piece", reveal)
	enamel.set_shader_parameter("choice", heat)
	enamel.set_shader_parameter("t", t)
	enamel.set_shader_parameter("pulse", clampf((t-onset)*1.4, 0., 1.))
	enamel.set_shader_parameter("seal", exp(-since*3.4) if since >= 0. else 0.)
	contact.set_shader_parameter("show_piece", reveal)
	for i in 3:
		lights[i].light_energy = (.16+.86*heat[i])*reveal*(.93+.07*sin(8.*t+4.5*i))
	for i in motes.size():
		var k := 0 if i < 20 else 2
		var origin := _sources[0 if k == 0 else 1]
		var f := fposmod(t*(.41+.16*sin(i*9.))+i*.618, 1.)
		motes[i].position = origin+Vector3(.14*sin(i*12.+f*2.)+.05*cos(t*3.+i), f*(.46+.26*cos(25.*i)), .16)
		motes[i].scale = Vector3.ONE*maxf(.001, sin(PI*f)*(.32+.88*heat[k])*smoothstep(.54, 1., reveal))
