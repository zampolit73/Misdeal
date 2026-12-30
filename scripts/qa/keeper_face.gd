extends RefCounted
## WIZARD 2.0 I. A reversible, rig-local sculpt. The three hashes bind the
## sparse Blender edits to the exact vertex order of the source head.
const CAST := preload("res://scripts/qa/keeper_face.tres")
const PIVOT := Vector3(0,1.894,0.395)
const SLOTS := ["Weathered","Crease","Vermilion"]
var jaw := -1
var _data := PackedByteArray()
var _cursor := 0
var _oral: ShaderMaterial
var _motion := Vector2.ZERO
var _previous := -INF


func fit(rig: Skeleton3D, head: int, face: MeshInstance3D) -> bool:
	var packed: PackedByteArray = CAST.get_meta("shape")
	_data = packed.decompress(int(CAST.get_meta("expanded")),FileAccess.COMPRESSION_DEFLATE)
	if _data.size()!=int(CAST.get_meta("expanded")):
		return false
	var surface := face.mesh as ArrayMesh
	var shape := ArrayMesh.new()
	var skin := face.skin.duplicate() as Skin
	var slot := skin.get_bind_count()
	var touched := 0
	for s in surface.get_surface_count():
		var mat := surface.surface_get_material(s)
		var data := surface.surface_get_arrays(s)
		if touched<SLOTS.size() and mat.resource_name==SLOTS[touched]:
			if not _correct(data,slot):
				return false
			touched+=1
		shape.add_surface_from_arrays(surface.surface_get_primitive_type(s),data)
		shape.surface_set_material(s,mat)
		shape.surface_set_name(s,surface.surface_get_name(s))
	if touched!=3:
		return false
	jaw = rig.add_bone("Mandible")
	rig.set_bone_parent(jaw,head)
	rig.set_bone_rest(jaw,rig.get_bone_global_rest(head).affine_inverse()*Transform3D(Basis.IDENTITY,PIVOT))
	rig.reset_bone_pose(jaw)
	skin.add_bind(jaw,rig.get_bone_global_rest(jaw).affine_inverse())
	face.skin = skin
	face.mesh = shape
	_arcades(rig,head)
	var valid := _cursor==_data.size()
	_data.clear()
	return valid


func _normal(at: int) -> Vector3:
	return Vector3(_data.decode_s8(at),_data.decode_s8(at+1),_data.decode_s8(at+2)).normalized()


func _correct(data: Array, slot: int) -> bool:
	var p: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var refs: PackedInt32Array = data[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
	var signature := HashingContext.new()
	signature.start(HashingContext.HASH_SHA256)
	signature.update(p.to_byte_array())
	if signature.finish()!=_data.slice(_cursor,_cursor+32):
		push_error("Keeper face source positions changed")
		return false
	_cursor += 32
	var count := _data.decode_u32(_cursor)
	_cursor += 4
	for k in count:
		var i := _data.decode_u16(_cursor)
		p[i]+=Vector3(_data.decode_s16(_cursor+2),_data.decode_s16(_cursor+4),_data.decode_s16(_cursor+6))/500000.0
		var new_normal := _normal(_cursor+8)
		if n[i].dot(new_normal)>0.15:
			n[i] = new_normal
		var lower := float(_data[_cursor+11])/255.0
		if lower>0.0:
			if weights[4*i]<0.999:
				return false
			refs[4*i+1] = slot
			weights[4*i] = 1.0-lower
			weights[4*i+1] = lower
		_cursor += 12
	data[Mesh.ARRAY_VERTEX] = p
	data[Mesh.ARRAY_NORMAL] = n
	data[Mesh.ARRAY_BONES] = refs
	data[Mesh.ARRAY_WEIGHTS] = weights
	return true


func _arcades(rig: Skeleton3D, head: int) -> void:
	var total := _data.decode_u16(_cursor)
	var triangles := _data.decode_u16(_cursor+2)
	_cursor+=4
	var builder := SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in total:
		var pos := Vector3(_data.decode_float(_cursor),_data.decode_float(_cursor+4),_data.decode_float(_cursor+8))
		var weight := float(_data[_cursor+16])/255.0
		var tone := _data[_cursor+15]
		builder.set_normal(_normal(_cursor+12))
		builder.set_uv(Vector2(pos.x,float(tone)))
		builder.set_bones(PackedInt32Array([head,jaw,0,0]))
		builder.set_weights(PackedFloat32Array([1.0-weight,weight,0.0,0.0]))
		builder.add_vertex(pos)
		_cursor+=17
	for i in triangles*3:
		builder.add_index(_data.decode_u16(_cursor))
		_cursor+=2
	var inside := MeshInstance3D.new()
	inside.name = "OralCavity"
	inside.mesh = builder.commit()
	inside.skin = rig.create_skin_from_rest_transforms()
	inside.skeleton = NodePath("..")
	inside.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_oral = ShaderMaterial.new()
	_oral.shader = Shader.new()
	_oral.shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform float opening;
uniform float lingual;
uniform float daylight;
void vertex(){
	if (UV.y>1.5 && UV.y<2.5){
		VERTEX.y+=lingual*0.017;
		VERTEX.z+=lingual*0.010;
	}
}
void fragment(){
	float front=1.0-smoothstep(0.034,0.108,abs(UV.x));
	float light=(0.08+0.92*smoothstep(0.05,0.8,opening))*front;
	vec3 tint=vec3(0.011,0.0016,0.002);
	if(UV.y>0.5 && UV.y<1.5){
		tint=vec3(0.46,0.323,0.202)*(0.26+0.74*max(0.0,dot(NORMAL,VIEW)));
	}else if(UV.y>1.5){
		tint=vec3(0.16,0.031,0.022);
	}
	ALBEDO=tint*(0.036+0.19*light);
	EMISSION=tint*(0.023+0.265*light)*mix(vec3(1.0),vec3(0.93,1.07,1.22),daylight);
	SPECULAR=0.05*light;
	ROUGHNESS=0.68;
}
"""
	inside.material_override = _oral
	rig.add_child(inside)
	print("KEEPER_FACE jaw=",jaw," oral=",total," triangles=",triangles)


# Speech release is slower than attack. A lip closure still takes priority.
# Heading and wrist timing belong to the table. Do not retime its clock.
func articulate(rig: Skeleton3D, time: float, voice: Vector2, contact: float, daylight: bool) -> Vector2:
	var dt := time-_previous
	_previous = time
	if dt<0.0 or dt>0.16:
		_motion = voice
	elif dt>0.0:
		var rate := 32.0 if voice.x>_motion.x or voice.x<0.12 else 18.0
		_motion = _motion.lerp(voice,1.0-exp(-rate*dt))
	var opening := smoothstep(0.052,0.96,_motion.x)
	var angle := 0.124*opening
	rig.set_bone_pose_rotation(jaw,Quaternion(Vector3.RIGHT,angle))
	_oral.set_shader_parameter("opening",opening)
	_oral.set_shader_parameter("lingual",contact)
	_oral.set_shader_parameter("daylight",float(daylight))
	return Vector2(opening,_motion.y)
