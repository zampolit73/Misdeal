extends RefCounted
## Articulation of the two fitted HandRest surfaces. All pivots are expressed
## in the same skeleton space as tools/table_3d/dealer_body.py, hand_form.
const SPANS := [0.419,0.454,0.409,0.328]
var middle := PackedInt32Array()
var tips := PackedInt32Array()
var thumbs := PackedInt32Array()
var pads := PackedVector3Array()
var thumb_pads := PackedVector3Array()
var flex := PackedVector3Array()
var last_time := -INF
var stone: ShaderMaterial

func _bone(skel: Skeleton3D, parent: int, label: String, p: Vector3) -> int:
	var local := skel.get_bone_global_rest(parent).affine_inverse()*Transform3D(Basis.IDENTITY,p)
	var id := skel.add_bone(label)
	skel.set_bone_parent(id,parent)
	skel.set_bone_rest(id,local)
	skel.reset_bone_pose(id)
	return id

func _form(side: float, x: float, y: float, z: float) -> Vector3:
	return Vector3(side*(1.787+1.148*(x-1.724)),0.3+1.31*(y-0.30),1.46+1.056*(z-1.46))

func _joint(side: float, i: int, f: float, height: float) -> Vector3:
	var pitch := 0.091+0.025*minf(1.0,1.48*f)
	var bend: float = [-0.014,-0.002,0.01,0.032][i]
	bend += side*float([0.003,0.002,0.003,0.006][i])
	return _form(side,1.724+(i-1.5)*pitch+bend*smoothstep(0.35,0.91,f),height,1.738+SPANS[i]*f)

func bind(skel: Skeleton3D, digits: Array[int], wrists: Array[int]) -> void:
	flex.resize(8)
	for hand in 2:
		var side := 2.0*hand-1.0
		var suffix := "L" if hand==0 else "R"
		for i in 4:
			var label := suffix+str(i)
			var a := _bone(skel,digits[hand*4+i],"Middle"+label,_joint(side,i,0.476,0.423))
			var b := _bone(skel,a,"Distal"+label,_joint(side,i,0.752,0.366))
			middle.append(a)
			tips.append(b)
			pads.append(skel.get_bone_global_rest(b).affine_inverse()*_joint(side,i,0.94,0.3))
		var thumb := _bone(skel,wrists[hand],"ThumbTip"+suffix,_form(side,1.438,0.369,1.777))
		thumbs.append(thumb)
		thumb_pads.append(skel.get_bone_global_rest(thumb).affine_inverse()*_form(side,1.402,0.304,1.869))
		for prefix in ["Hand","Signets"]:
			var part := skel.get_node(prefix+suffix) as MeshInstance3D
			_fit(part,skel,hand,digits,wrists[hand])

func _fit(part: MeshInstance3D, skel: Skeleton3D, hand: int, digits: Array[int], wrist: int) -> void:
	var skin := part.skin.duplicate() as Skin
	var base := skin.get_bind_count()
	var slots := PackedInt32Array()
	slots.resize(base)
	slots.fill(-2)
	for k in base:
		var id := skin.get_bind_bone(k)
		if skin.get_bind_name(k)!=&"":
			id = skel.find_bone(skin.get_bind_name(k))
		if id==wrist:
			slots[k] = -1
		for j in 4:
			if id==digits[4*hand+j]:
				slots[k] = j
	for i in 4:
		for bone: int in [middle[hand*4+i],tips[hand*4+i]]:
			skin.add_bind(bone,skel.get_bone_global_rest(bone).affine_inverse())
	skin.add_bind(thumbs[hand],skel.get_bone_global_rest(thumbs[hand]).affine_inverse())
	var source := part.mesh
	var shaped := ArrayMesh.new()
	for s in source.get_surface_count():
		var data := source.surface_get_arrays(s)
		var mat := source.surface_get_material(s)
		var nail := mat.resource_name.begins_with("Horn")
		if nail or String(part.name).begins_with("Hand"):
			_weights(data,slots,base,nail)
		else:
			_jewel(data,mat.resource_name.begins_with("Garnet"),slots)
		shaped.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		shaped.surface_set_material(s,mat)
		shaped.surface_set_name(s,source.surface_get_name(s))
	part.skin = skin
	part.mesh = shaped

func _weights(data: Array, slots: PackedInt32Array, base: int, nail: bool) -> void:
	var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
	var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
	var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var roots := PackedInt32Array([-1,-1,-1,-1])
	for k in slots.size():
		if slots[k]>=0:
			roots[slots[k]]=k
	for j in points.size():
		var k := 4*j
		# Ease the web across the two adjacent proximal bones. Their original
		# hard partition folds the skin when only one knuckle is raised.
		if not nail and uv[j].y>0.422 and uv[j].y<0.557:
			var pitch := 0.091+0.025*clampf((uv[j].y-0.438)*3.54,0.0,1.0)
			var axis := (uv[j].x-0.394)/pitch+1.5
			var left := floori(axis)
			if left>=0 and left<3:
				var width := 0.36*(1.0-smoothstep(0.493,0.557,uv[j].y))
				var x := axis-left-0.5
				if absf(x)<width:
					for lane in 2:
						var idx := k+lane
						var original := slots[bones[idx]]
						if weights[idx]<=0 or original<0:
							continue
						var share := smoothstep(-width,width,x)
						var total := weights[idx]
						bones[idx] = roots[left]
						weights[idx] = total*(1.0-share)
						bones[k+2] = roots[left+1]
						weights[k+2] = total*share
						break
					continue
		# The web and the first knuckle keep the original wrist blend.
		if weights[k]<0.999 or slots[bones[k]] < -1:
			continue
		var finger := slots[bones[k]]
		var to := base+8
		var amount := 1.0
		if finger==-1:
			if not nail:
				amount = smoothstep(0.410,0.513,uv[j].y)*(1.0-smoothstep(0.141,0.181,uv[j].x))
		else:
			var f: float = 1.0 if nail else (uv[j].y-0.438)/SPANS[finger]
			to = base+2*finger
			if f>0.625:
				bones[k] = to
				to += 1
				amount = smoothstep(0.677,0.81,f)
			else:
				amount = smoothstep(0.373,0.566,f)
		if amount>0.0:
			bones[k+1] = to
			weights[k] = 1.0-amount
			weights[k+1] = amount
		if nail:
			# Round the existing fitted plate into the lateral nail folds.
			var x := uv[j].x*2.0-1.0
			var y := uv[j].y
			var crown := (1.0-x*x)*sin(PI*y)
			var edge := smoothstep(0.73,1.0,absf(x))*smoothstep(0.66,1.0,y)
			points[j] += normals[j]*(0.00068+0.0013*crown-0.0014*edge)
			points[j].z -= 0.003*edge
			normals[j] = (normals[j]+Vector3(0.17*x,0.0,0.11*(y-0.4))).normalized()
	data[Mesh.ARRAY_BONES] = bones
	data[Mesh.ARRAY_WEIGHTS] = weights
	data[Mesh.ARRAY_VERTEX] = points
	data[Mesh.ARRAY_NORMAL] = normals

func _jewel(data: Array, gem: bool, slots: PackedInt32Array) -> void:
	# The geometric centre survives even on primitives without exported UVs.
	var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
	var st := PackedVector2Array()
	st.resize(points.size())
	var bounds := AABB(points[0],Vector3.ZERO)
	for p in points:
		bounds = bounds.expand(p)
	for j in points.size():
		var p := points[j]
		if gem:
			st[j] = Vector2((p.x-bounds.position.x)/bounds.size.x,(p.z-bounds.position.z)/bounds.size.z)
		else:
			var i := clampi(slots[bones[j*4]],0,2)
			var center := _joint(signf(p.x),i,0.246,0.422)
			var d := p-center
			# Seam lies beneath the finger. Encode the band number and cross section.
			st[j] = Vector2(atan2(d.x,d.y)/TAU+0.5+2.0*i,0.5+(d.z+0.23*d.y)/0.042)
	data[Mesh.ARRAY_TEX_UV2] = st

# Independent MCP extension and PIP flexion. Let the distal joint trail
# slightly on the rise and straighten before the pad reaches the table.
func pose(skel: Skeleton3D, digits: Array[int], time: float, pause: float, selected: int,
		beat: float, progress: float, mood: float, suspicion: float, attention: float) -> void:
	var elapsed := time-last_time
	last_time = time
	var blend := 1.0 if elapsed<0.0 or elapsed>0.2 else 1.0-exp(-32.0*elapsed)
	var watch := smoothstep(8.98,9.47,pause)*(1.0-smoothstep(10.16,10.86,pause))
	for hand in 2:
		var side := hand*2.0-1.0
		var sweep := clampf(beat,0,1) if selected>=0 and selected!=hand else 0.0
		var polish := watch if hand==1 else 0.0
		var thumb := 0.11*polish+0.19*sweep+0.017*attention
		skel.set_bone_pose_rotation(thumbs[hand],Quaternion(Vector3.UP,side*thumb*0.67)*Quaternion(Vector3.RIGHT,-thumb))
		for finger in 4:
			var index := hand*4+finger
			var tap := 0.0
			var gather := 0.0
			if hand==0:
				for start: float in [5.31,6.25,21.72]:
					var t := pause-start-0.119*(3-finger)
					var scale: float = [1.0,0.94,0.81,0.47][finger]
					if start>6.0 and finger>1:
						continue
					if start>20.0 and finger==1:
						continue
					tap += scale*smoothstep(0.0,0.226,t)*(1.0-smoothstep(0.247,0.36,t))
					gather += scale*smoothstep(0.061,0.254,t)*(1.0-smoothstep(0.254,0.349,t))
			var twist := polish*(0.54+0.46*cos(7.6*(pause-9.47)))
			var arch := polish*float([0.040,0.174,0.105,0.026][finger])
			var lead := float(finger)/3.0
			var curl := sweep*(0.68+0.32*sin(PI*(progress-0.18*lead)))*(0.32+0.68*lead)
			var feel := smoothstep(0.02,0.86,absf(mood))*0.042*(0.65+0.35*sin(3.7*time+index))
			feel += (0.049*attention+0.103*suspicion) if finger==0 else 0.009*attention
			var lift := 0.005+0.005*sin(1.81*time+index)+0.008*lead
			lift += (0.34*tap+arch+feel)*(1.0-sweep)+0.122*curl
			var fold := (0.21*gather+0.87*arch+feel*0.71)*(1.0-sweep)+0.39*curl
			var fan := side*(finger-1.4)*(0.023-0.043*curl)
			if finger==1 or finger==2:
				fan += side*(1.0 if finger==1 else -1.0)*0.031*twist
			var value := flex[index].lerp(Vector3(lift,fold,fan),blend)
			flex[index] = value
			skel.set_bone_pose_rotation(digits[index],Quaternion(Vector3.UP,value.z)*Quaternion(Vector3.RIGHT,-value.x))
			skel.set_bone_pose_rotation(middle[index],Quaternion(Vector3.RIGHT,value.y))
			skel.set_bone_pose_rotation(tips[index],Quaternion(Vector3.RIGHT,0.59*value.y))
