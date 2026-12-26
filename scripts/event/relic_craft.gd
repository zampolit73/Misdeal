extends RefCounted
## Shared, deterministic foundry for tabletop miniatures. All textures stay
## attached to local coordinates even while a piece spins or changes hands.
static var grain: Texture2D
static var relief: Texture2D
static var tarnish: Texture2D
static var shadow: Texture2D
static var boxes := {}

static func _maps() -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 1741
	noise.frequency = 0.049
	noise.fractal_octaves = 5
	noise.fractal_gain = 0.62
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	var pits := noise.get_seamless_image(128,128)
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0,0.28,0.44,0.56,0.74,1.0])
	ramp.colors = PackedColorArray([Color("302627"),Color("746154"),Color("b7a48b"),Color("dfd0b8"),Color("fff9ea"),Color.WHITE])
	var image := Image.create(128,128,false,Image.FORMAT_RGB8)
	var shade := Image.create(128,128,false,Image.FORMAT_RGBA8)
	var palette := PackedColorArray()
	for i in 256: palette.append(ramp.sample(i/255.0))
	var data := pits.get_data()
	for y in 128:
		for x in 128:
			var v := data[y*128+x]
			image.set_pixel(x,y,palette[v])
			var d := Vector2(x-63.5,y-63.5).length()/64.0
			shade.set_pixel(x,y,Color(0.038,0.012,0.006,0.83*(1.0-smoothstep(0.38,0.99,d))))
	image.generate_mipmaps()
	grain = ImageTexture.create_from_image(image)
	shadow = ImageTexture.create_from_image(shade)
	var normal := pits.duplicate() as Image
	normal.bump_map_to_normal_map(2.4)
	normal.generate_mipmaps()
	relief = ImageTexture.create_from_image(normal)
	pits.generate_mipmaps()
	tarnish = ImageTexture.create_from_image(pits)


static func finish(m: StandardMaterial3D, pitch: float, strength: float, gloss: float, stretch:=Vector3.ONE) -> void:
	if grain==null: _maps()
	m.uv1_triplanar = true
	m.uv1_triplanar_sharpness = 5.0
	m.uv1_scale = stretch*pitch
	m.albedo_texture = grain
	m.normal_enabled = true
	m.normal_texture = relief
	m.normal_scale = strength
	m.roughness_texture = tarnish
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.roughness = gloss
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


static func pool(parent: Node3D, p: Vector3, size: Vector2) -> MeshInstance3D:
	if shadow==null: _maps()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = shadow
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var quad := PlaneMesh.new()
	quad.size = size
	var node := MeshInstance3D.new()
	node.mesh = quad
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position = p
	parent.add_child(node)
	return node


# Split each face at the tangent lines. The six grids share analytic
# normals at the roundovers, leaving flat engraving surfaces in the middle.
static func block(size: Vector3, radius: float) -> Mesh:
	var key := Vector4(size.x,size.y,size.z,radius)
	if boxes.has(key): return boxes[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half_size := size*0.5
	var inner := half_size-Vector3.ONE*radius
	var cuts := [-1.0,-0.46,0.0,0.0,0.46,1.0]
	var dirs := [Vector3.RIGHT,Vector3.UP,Vector3.BACK]
	for j in 3:
		for side: int in [-1,1]:
			var n: Vector3 = dirs[j]*side
			var u: Vector3 = dirs[(j+1)%3]
			var v := u.cross(n)
			var base := (j*2+(1 if side>0 else 0))*36
			for row in 6:
				for col in 6:
					var raw := (n+u*signf(col-2.5)+v*signf(row-2.5))*inner
					var norm: Vector3 = (n+u*float(cuts[col])+v*float(cuts[row])).normalized()
					st.set_normal(norm)
					st.set_uv(Vector2(col,row)/5.0)
					st.add_vertex(raw+norm*radius)
					if row<5 and col<5:
						for k: int in [0,1,6,1,7,6]:
							st.add_index(base+row*6+col+k)
	st.generate_tangents()
	var shape := st.commit()
	if boxes.size()<128: boxes[key] = shape
	return shape
