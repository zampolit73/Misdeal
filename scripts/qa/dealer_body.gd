extends Node3D
## Editor/CI study only. GLB is outside the player import graph.
var rig: Skeleton3D
var elbows: Array[int] = []
var wrists: Array[int] = []
var chest: int
var head: int
var beard: int
var eyes: Array[int] = []
var lids: Array[int] = []
var irises: Array[int] = []
var brows: Array[int] = []
var glance := 0.0
var digits: Array[int] = []
var portrait: MeshInstance3D

# Runtime glTF images may arrive without a mip chain. Generate it once per
# shared source texture so the material on each lock samples the same levels.
func _filter_maps(meshes: Array[Node]) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var filtered := {}
	for child: Node in meshes:
		var part := child as MeshInstance3D
		for index: int in range(part.mesh.get_surface_count()):
			var mat := part.mesh.surface_get_material(index) as StandardMaterial3D
			if mat == null:
				continue
			# COLOR_0 stores four visibility masks, including when the raw
			# geometry is viewed without the costume study enabled.
			mat.vertex_color_use_as_albedo = false
			if mat.albedo_texture == null:
				continue
			var source := mat.albedo_texture
			if not filtered.has(source):
				filtered[source] = source
				var img := source.get_image()
				if img != null and not img.is_empty() and not img.has_mipmaps() and not img.is_compressed():
					if img.generate_mipmaps() == OK:
						var texture := ImageTexture.create_from_image(img)
						filtered[source] = texture
						filtered[texture] = texture
			mat.albedo_texture = filtered[source]

func mount() -> bool:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file("res://tools/table_3d/body.glb", state) != OK:
		return false
	var model := doc.generate_scene(state)
	if model == null:
		return false
	add_child(model)
	rig = model.find_child("Skeleton3D", true, false) as Skeleton3D
	if rig == null:
		return false
	beard = rig.find_bone("Beard")
	chest = rig.find_bone("Chest")
	head = rig.find_bone("Head")
	portrait = model.find_child("Visage", true, false) as MeshInstance3D
	if head < 0 or portrait == null:
		return false
	for suffix: String in ["L", "R"]:
		lids.append(rig.find_bone("Lid"+suffix))
		irises.append(rig.find_bone("Iris"+suffix))
		brows.append(rig.find_bone("Brow"+suffix))
		eyes.append(rig.find_bone("Blink"+suffix))
		for finger: int in range(4):
			digits.append(rig.find_bone("Digit"+suffix+str(finger)))
		elbows.append(rig.find_bone("Elbow"+suffix))
		wrists.append(rig.find_bone("Wrist"+suffix))
	if lids.has(-1) or irises.has(-1) or brows.has(-1) or beard < 0 or eyes.has(-1) or digits.has(-1) or chest < 0 or elbows.has(-1) or wrists.has(-1):
		return false
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	_filter_maps(meshes)
	var skin := ShaderMaterial.new()
	skin.shader = Shader.new()
	skin.shader.code = """
shader_type spatial;
render_mode diffuse_burley;
uniform vec4 complexion : source_color;
void fragment() {
	// Rest-space staining follows the digits as the dealer drums on the table.
	float y = UV.y;
	float spacing = 0.091+0.025*clamp((y-0.438)*3.54,0.0,1.0);
	float ridge = 0.5-0.5*cos(6.283185*(UV.x-0.394)/spacing);
	float joint = exp(-pow(abs(y-0.432)*20.0,2.0))*ridge;
	// Sample the crease pairs at the actual proximal and distal joints.
	float finger = clamp(floor((UV.x-0.394)/spacing)+2.0,0.0,3.0);
	float span = finger < 0.5 ? 0.419 : (finger < 1.5 ? 0.454 : (finger < 2.5 ? 0.409 : 0.328));
	float along = (y-0.438)/span+0.043*(1.0-ridge);
	float digits_mask = smoothstep(0.175,0.235,UV.x);
	float pores = fract(52.982*fract(dot(floor(UV*vec2(88.0,106.0)),vec2(0.06711,0.00584))));
	float pigment = 0.93+0.14*pores+0.05*sin(36.0*UV.x+5.0*sin(y*23.0));
	float fold = min(abs(along-0.476),abs(along-0.752));
	float aa = clamp(fwidth(along),0.012,0.125);
	float bend = digits_mask*(1.0-smoothstep(0.009,0.018+aa*0.51,fold));
	float crown = exp(-pow(abs(along-0.455)*11.0,2.0));
	float cuticle = digits_mask*(1.0-smoothstep(0.008,0.013+aa*0.53,abs(along-0.85)));
	float tendon = smoothstep(0.19,0.40,y)*(1.0-smoothstep(0.44,0.70,y))*ridge;
	vec3 base = complexion.rgb*mix(0.64,1.0,smoothstep(0.11,0.34,y));
	// Dark valleys between the tendons, warm knuckle pads, cool worn tips.
	float occlusion = 1.0-0.29*(1.0-ridge)*smoothstep(0.27,0.42,y)*digits_mask;
	float edge = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),2.0);
	float pad = exp(-pow(abs(along-0.735)*22.0,2.0))*digits_mask;
	float tone = 0.94+0.24*tendon+0.19*crown+0.18*pad-0.37*bend-0.22*cuticle;
	// A shallow cool vein crosses the back of the hand. Rest UVs keep it fixed
	// during wrist turns, and the footprint broadens it at gameplay distance.
	float axis=0.424+0.39*(y-0.28)+0.009*sin(42.0*y+7.208)+0.004*sin(73.0*y);
	float spread=0.011+0.45*fwidth(UV.x);
	float vein=exp(-pow(abs(UV.x-axis)/spread,2.0)-pow(abs(y-0.322)/0.137,4.0))*0.011/spread;
	base*=vec3(1.0-0.19*vein,1.0-0.04*vein,1.0+0.03*vein);
	// The inter-finger and ring shadows travel with the hand. Sample
	// world light with the current skinned normal during a dismissal.
	vec3 n = normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	float contact = 0.36+0.64*COLOR.r;
	float candle = max(0.0,dot(n,normalize(vec3(-0.76,0.51,0.81))))*COLOR.g;
	float window = pow(max(0.0,dot(n,normalize(vec3(0.88,0.51,-0.21)))),2.0)*COLOR.b;
	float warm = (0.45+0.55*COLOR.a)*smoothstep(0.25,0.76,y);
	vec3 flesh = base*vec3(0.86,0.94,1.04)*tone*occlusion*pigment;
	flesh += joint*vec3(0.070,0.030,0.016);
	ALBEDO = flesh*contact*(1.0-0.46*edge);
	EMISSION = (vec3(0.137,0.075,0.038)*candle*(0.46+edge)
		+vec3(0.13,0.17,0.24)*window*(0.22+edge)
		+flesh*vec3(0.18,0.12,0.09)*warm)*contact;
	ROUGHNESS = clamp(0.70-0.10*joint-0.08*crown+0.08*pores,0.55,0.85);
	SPECULAR = 0.16;
}
"""
	skin.set_shader_parameter("complexion", Color("80523e"))
	var metal := ShaderMaterial.new()
	metal.shader = Shader.new()
	metal.shader.code = """
shader_type spatial;
void fragment(){
	// Narrow highlights from the candle banks separated by dark tarnish.
	vec3 r=normalize(mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL));
	float hit=pow(max(0.0,dot(r,normalize(vec3(-0.66,0.68,0.34)))),14.0);
	float rim=pow(max(0.0,dot(r,normalize(vec3(0.87,0.45,0.19)))),20.0);
	float band=pow(max(0.0,1.0-abs(r.y-0.58)),6.0);
	ALBEDO=vec3(0.46,0.243,0.086)*(0.58+0.42*COLOR.r);
	METALLIC=0.66;
	ROUGHNESS=0.32;
	EMISSION=vec3(0.93,0.69,0.34)*(hit*(0.51+0.49*COLOR.g)+0.33*band*COLOR.a)
		+vec3(0.56,0.51,0.40)*rim*(0.55+0.45*COLOR.b);
}
"""
	# The tiny interlocked links have a broader response than the signets.
	var filigree := ShaderMaterial.new()
	filigree.shader = Shader.new()
	filigree.shader.code = """
shader_type spatial;
render_mode cull_disabled;
void fragment(){
	vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	float key=max(0.0,dot(n,normalize(vec3(-0.68,0.53,0.48))));
	float rim=max(0.0,dot(n,normalize(vec3(0.83,0.34,0.13))));
	ALBEDO=vec3(0.44,0.244,0.097)*(0.53+0.47*COLOR.r);
	ROUGHNESS=0.52;
	METALLIC=0.53;
	SPECULAR=0.20;
	EMISSION=vec3(0.43,0.26,0.11)*(0.21+0.89*key*COLOR.g+0.26*COLOR.a)
		+vec3(0.25,0.21,0.16)*rim*COLOR.b;
}
"""
	for mesh: MeshInstance3D in meshes:
		if String(mesh.name).begins_with("Signets") or mesh.name == &"Mantlet":
			for j: int in range(mesh.mesh.get_surface_count()):
				var finish := mesh.mesh.surface_get_material(j) as StandardMaterial3D
				if finish == null:
					continue
				if finish.resource_name.begins_with("PatinatedBrass"):
					mesh.set_surface_override_material(j,filigree if mesh.name == &"Mantlet" else metal)
				elif finish.resource_name.begins_with("Horn"):
					finish.roughness = 0.48
					finish.albedo_color = Color("815948")
				elif finish.resource_name.begins_with("Garnet"):
					finish.roughness = 0.32
					finish.emission_enabled = true
					finish.emission = Color("45070b")
		if String(mesh.name).begins_with("Hand"):
			mesh.material_override = skin
		if mesh.name in [&"Cowl", &"SleeveL", &"SleeveR", &"Mantlet"]:
			for i: int in range(mesh.mesh.get_surface_count()):
				var seam := mesh.mesh.surface_get_material(i) as StandardMaterial3D
				if seam != null and seam.resource_name in ["OldGold","Burnished"]:
					seam.albedo_color = Color("401214")
					seam.metallic = 0.36
					seam.roughness = 0.68
		if mesh.skin == null:
			return false
		if mesh.name in [&"Visage", &"Mantlet", &"Cowl"]:
			mesh.hide()
			# The hood lining is occluded from the hall. Prevent the blue
			# environment reflection from outlining the cheeks.
			if mesh.name == &"Cowl":
				for i: int in range(mesh.mesh.get_surface_count()):
					var mat := mesh.mesh.surface_get_material(i)
					if mat != null and mat.resource_name == "Shadow":
						var lining := StandardMaterial3D.new()
						lining.cull_mode = BaseMaterial3D.CULL_DISABLED
						lining.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
						lining.albedo_color = Color("09050a")
						mesh.set_surface_override_material(i, lining)
	return meshes.size() == 10

func reveal_head(ink: Material) -> void:
	# Preserve the modeled eyes, skin, lips and hair as distinct lit surfaces.
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec4 pigment : source_color;
uniform float shine;
uniform sampler2D sculpt : source_color, filter_linear_mipmap, repeat_disable;
uniform float painted;
uniform float locks;
void fragment(){
	float x = UV2.x-0.5;
	float y = (1.0-UV2.y)*3.0;
	// Rest-space coordinates stay on the face through turns. Only the
	// occlusion is baked. Direct and grazing light follow the animated pose.
	float center=1.0-smoothstep(0.14,0.32,abs(x));
	float hood=1.0-0.81*smoothstep(2.036,2.208,y+abs(x)*0.20);
	float orbit=length(vec2((abs(x)-0.13)*9.2,(y-2.047)*17.0));
	float socket=1.0-smoothstep(0.19,1.19,orbit);
	float nose=exp(-pow(abs(x)*24.0,2.0)-pow(abs(y-1.94)*11.0,2.0));
	float cheek=exp(-pow(abs(abs(x)-0.17)*11.0,2.0)-pow(abs(y-1.95)*17.0,2.0));
	vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	// At small projected widths, average whisker normals over the beard
	// volume. Preserve more of the modeled relief on the inspection camera.
	float far_field=smoothstep(0.003,0.008,fwidth(x));
	vec3 jaw=normalize(vec3(x*2.65,-0.16,1.0));
	n=normalize(mix(n,jaw,locks*(0.56+0.22*far_field)));
	NORMAL=normalize(mat3(VIEW_MATRIX)*n);
	float key=clamp(0.21+0.79*dot(n,normalize(vec3(-0.76,0.51,0.81))),0.0,1.0);
	float sky=max(0.0,dot(n,normalize(vec3(0.88,0.51,-0.21))));
	float table=clamp(0.26+0.74*dot(n,normalize(vec3(-0.31,-0.32,1.0))),0.0,1.0);
	float ao=0.36+0.64*COLOR.r;
	float warm=key*(0.14+0.86*COLOR.g);
	float bounce=table*(0.24+0.76*COLOR.a);
	float cool=sky*sky*(0.17+0.83*COLOR.b);
	vec3 texel=texture(sculpt,UV,-0.16+0.48*locks*far_field).rgb;
	vec3 grey=vec3(dot(texel,vec3(0.23,0.64,0.13)));
	vec3 skin=mix(texel,grey,0.24)*vec3(0.92,1.01,1.07);
	skin*=mix(vec3(1.0),vec3(1.09,0.94,0.87),cheek);
	float veil=hood*(0.18+0.82*center)*(1.0-0.29*socket);
	vec3 diffuse=skin*(0.50+0.45*warm+0.13*nose)*veil*ao;
	// Low candle bounce reaches the lower eyelids under the visor.
	vec3 scatter=skin*(vec3(0.36,0.255,0.17)*warm+vec3(0.23,0.175,0.143)*bounce
		+vec3(0.08,0.105,0.155)*(0.28+cool))*veil*ao;
	scatter+=vec3(0.075,0.044,0.026)*nose*warm;
	vec3 silver=mix(texel,grey,0.64)*vec3(1.01,0.97,0.96);
	float depth=(0.49+0.51*COLOR.r)*(0.50+0.50*center)*hood;
	vec3 hair=silver*depth*(0.44+0.37*warm+0.19*bounce);
	vec3 glint=silver*depth*(vec3(0.35,0.28,0.24)*warm+vec3(0.19,0.18,0.18)
		+vec3(0.18,0.26,0.39)*cool+vec3(0.10,0.073,0.055)*bounce);
	vec3 under=mix(pigment.rgb*veil,mix(diffuse,hair,locks),painted);
	ALBEDO=mix(under,pigment.rgb*0.71,shine);
	EMISSION=mix(scatter,glint,locks)*painted+pigment.rgb*shine*(0.30+0.21*shine);
	SPECULAR=mix(0.105*veil*ao,0.015,locks)+0.15*shine;
	ROUGHNESS=0.73+0.25*locks-0.37*shine;
}
"""
	for index: int in range(portrait.mesh.get_surface_count()):
		var source := portrait.mesh.surface_get_material(index) as StandardMaterial3D
		if source == null:
			continue
		var mat := ShaderMaterial.new()
		mat.shader = shader
		mat.set_shader_parameter("sculpt",source.albedo_texture if source.albedo_texture != null else ink.get_shader_parameter("portrait"))
		mat.set_shader_parameter("painted",1.0 if source.albedo_texture != null else 0.0)
		mat.set_shader_parameter("locks",1.0 if source.resource_name in ["IronGrey","Charcoal","Silver"] else 0.0)
		mat.set_shader_parameter("pigment",source.albedo_color)
		mat.set_shader_parameter("shine",1.0 if source.resource_name in ["Iris","Catchlight"] else (0.37 if source.resource_name == "Sclera" else 0.0))
		portrait.set_surface_override_material(index,mat)
	for part: String in ["Visage", "Cowl", "Mantlet"]:
		(rig.find_child(part, true, false) as MeshInstance3D).show()

func aim(yaw: float, pitch: float, focus_yaw: float = INF) -> void:
	glance = clampf((yaw if is_inf(focus_yaw) else focus_yaw) * 8.0,-1.0,1.0)
	rig.set_bone_pose_rotation(head, Quaternion(Vector3.UP, yaw) * Quaternion(Vector3.RIGHT, pitch))

func pose(time: float, selected: int, beat: float) -> void:
	var blink := 1.0 - smoothstep(0.015,0.122,absf(fposmod(time,4.8)-2.0))
	var glance_down := absf(glance)
	for i: int in range(2):
		var side := -1.0 if i == 0 else 1.0
		var raised := maxf(0.0,side*glance)
		var squint := 0.005*glance_down + 0.006*beat
		# Lid and lash move together. The sclera closes toward the lower rim.
		_offset(lids[i],Vector3(0,-0.044*blink-squint*(1.0-blink),0.007*blink))
		_offset(eyes[i],Vector3(0,-0.017*blink,0))
		rig.set_bone_pose_scale(eyes[i],Vector3(1.0,1.0-0.985*blink,1.0))
		_offset(irises[i],Vector3(0.012*glance,-0.004*glance_down,-0.004*side*glance))
		_offset(brows[i],Vector3(0,0.034*raised-0.009*glance_down-0.012*beat,0.0))
	rig.set_bone_pose_rotation(beard,Quaternion(Vector3.RIGHT,0.013*sin(time*1.9)+beat*0.047))
	for index: int in range(digits.size()):
		var phase := fposmod(time+float(index%4)*0.12+float(index/4)*2.5,5.0)
		var lift := 1.0-smoothstep(0.0,0.36,absf(phase-1.42))
		rig.set_bone_pose_rotation(digits[index],Quaternion(Vector3.RIGHT,-0.21*lift))
	# Rotate the chest about the vertical to keep both hands supported.
	rig.set_bone_pose_rotation(chest, Quaternion(Vector3.UP, 0.005*sin(time*1.35)))
	for i: int in range(2):
		var sweep := beat if selected >= 0 and selected != i else 0.0
		var inward := 1.0 if i == 0 else -1.0
		rig.set_bone_pose_rotation(elbows[i], Quaternion(Vector3.UP, inward*0.14*sweep) * Quaternion(Vector3.RIGHT, -0.19*sweep))
		rig.set_bone_pose_rotation(wrists[i], Quaternion(Vector3.RIGHT, 0.115*sweep) * Quaternion(Vector3.BACK, inward*0.12*sweep))

func _offset(bone: int, delta: Vector3) -> void:
	rig.set_bone_pose_position(bone,rig.get_bone_rest(bone).origin+delta)

func check_motion() -> bool:
	pose(0, -1, 0)
	rig.force_update_all_bone_transforms()
	pose(2.0,-1,0.0)
	if rig.get_bone_pose_position(lids[0]).y >= rig.get_bone_rest(lids[0]).origin.y-0.04:
		return false
	pose(0.0,-1,0.0)
	for yaw: float in [-0.17, 0.17]:
		aim(yaw, 0.085)
		pose(0.0,-1,0.0)
		if (rig.get_bone_pose_position(irises[0]).x-rig.get_bone_rest(irises[0]).origin.x)*signf(yaw)<0.01:
			return false
		rig.force_update_all_bone_transforms()
		var nose := rig.get_bone_global_pose(head) * Vector3(0, 0.39, 0.61)
		if nose.x * signf(yaw) < 0.09:
			return false
	aim(0.0, 0.0)
	var rest := [rig.get_bone_global_pose(wrists[0]).origin, rig.get_bone_global_pose(wrists[1]).origin]
	for pick: int in range(2):
		pose(0, pick, 1)
		rig.force_update_all_bone_transforms()
		var moving := 1-pick
		var origin: Vector3 = rest[moving]
		if rig.get_bone_global_pose(wrists[moving]).origin.y < origin.y + 0.15:
			return false
		if not rig.get_bone_global_pose(wrists[pick]).origin.is_equal_approx(rest[pick]):
			return false
	pose(0, -1, 0)
	rig.force_update_all_bone_transforms()
	return rig.get_bone_global_pose(wrists[0]).origin.is_equal_approx(rest[0]) and rig.get_bone_global_pose(wrists[1]).origin.is_equal_approx(rest[1])
