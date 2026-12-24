extends RefCounted
## Blender casts share the existing dealer's skeleton and material slots.
const CAST := preload("res://scripts/qa/keeper_cast.tres")
const SPANS := [0.419,0.454,0.409,0.328]
const PINCH_LIFT := 0.507
const PASS_OFFSET := Vector3(0.125,0.107,0.024)
var palms: Array[ShaderMaterial] = [null,null]
var nails: ShaderMaterial
var opening := 0.0
var grip := 0.0
var carry := 0.0
var hush := 0.0
var outcome := 0.0
var stroke := 0.0
var settings: Array[int] = []

var middle := PackedInt32Array()
var tips := PackedInt32Array()
var thumbs := PackedInt32Array()
# Contact samples at the low vertices of the cast, before skinning.
const SUPPORT := [Vector3(1.576279,0.298453,2.211629),Vector3(1.715232,0.29878,2.270382),
	Vector3(1.854722,0.300678,2.212698),Vector3(1.984486,0.304668,2.110267)]
var pads := PackedVector3Array()
var thumb_pads := PackedVector3Array()
var lift_tail := PackedFloat32Array()
var flex := PackedVector3Array()
var distal := PackedFloat32Array()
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

# Map the animation pivots to the longitudinal profile
# of the Blender cast before computing inverse binds.
func _reach(p: Vector3, finger: int) -> Vector3:
	var span: float = SPANS[finger]*1.056
	var u := (p.z-1.753568)/span
	var length: float = [0.042,0.066,0.053,0.031][finger]
	p.z += length*smoothstep(0.325,0.89,u)
	return p

func bind(skel: Skeleton3D, digits: Array[int], wrists: Array[int]) -> void:
	flex.resize(8)
	distal.resize(8)
	lift_tail.resize(8)
	for hand in 2:
		var side := 2.0*hand-1.0
		var suffix := "L" if hand==0 else "R"
		for i in 4:
			var label := suffix+str(i)
			var a := _bone(skel,digits[hand*4+i],"Middle"+label,_reach(_joint(side,i,0.476,0.423),i))
			var b := _bone(skel,a,"Distal"+label,_reach(_joint(side,i,0.752,0.366),i))
			middle.append(a)
			tips.append(b)
			pads.append(skel.get_bone_global_rest(b).affine_inverse()*(SUPPORT[i]*Vector3(side,1,1)))
		var thumb := _bone(skel,wrists[hand],"ThumbTip"+suffix,_form(side,1.438,0.369,1.777))
		thumbs.append(thumb)
		thumb_pads.append(skel.get_bone_global_rest(thumb).affine_inverse()*Vector3(1.40043*side,0.304368,1.900709))
		# The ring and its bezel turn together on the fitted digit.
		settings.append(_bone(skel,digits[hand*4+RING_FINGERS[hand]],"Setting"+suffix,SEATS[hand]))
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
	skin.add_bind(settings[hand],skel.get_bone_global_rest(settings[hand]).affine_inverse())
	var source := part.mesh
	var shaped := ArrayMesh.new()
	for s in source.get_surface_count():
		var data: Array
		var mat := source.surface_get_material(s)
		var nail := mat.resource_name.begins_with("Horn")
		if nail or String(part.name).begins_with("Hand"):
			data = _cast(slots,base,nail,hand)
		else:
			var face := mat.resource_name.begins_with("Garnet")
			if hand==0 and face:
				continue
			data = _jewel(hand,face,base+9)
		shaped.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		shaped.surface_set_material(shaped.get_surface_count()-1,mat)
		shaped.surface_set_name(shaped.get_surface_count()-1,source.surface_get_name(s))
	part.skin = skin
	part.mesh = shaped

# The export stores rest space and a pair of local bone IDs per vertex.
# Never apply the old GLB hand reshaping to the sculpted surfaces.
func _array(key: String) -> PackedByteArray:
	var compressed: PackedByteArray = CAST.get_meta(key)
	return compressed.decompress(CAST.get_meta(key+"_bytes"),FileAccess.COMPRESSION_DEFLATE)

func _cast(slots: PackedInt32Array, base: int, nail: bool, hand: int) -> Array:
	var key := "nail_" if nail else "skin_"
	var profile := key+"left_" if hand==0 else key
	var pts := _array(profile+"pos").to_vector3_array()
	var normals := _array(profile+"normal").to_vector3_array()
	var uv := _array(key+"uv").to_vector2_array()
	var idx := _array(key+"index").to_int32_array()
	var links := _array(key+"bind")
	var remap := PackedInt32Array([slots.find(-1)])
	for i in 4:
		remap.append(slots.find(i))
	for i in 9:
		remap.append(base+i)
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	var ids := PackedVector2Array()
	var masks := PackedColorArray()
	bones.resize(4*pts.size())
	weights.resize(bones.size())
	if nail:
		ids.resize(pts.size())
	else:
		masks.resize(pts.size())
	var side := hand*2.0-1.0
	for j in pts.size():
		var k := 4*j
		var root := links[k]
		var share := links.decode_u16(k+2)/65535.0
		bones[k] = remap[root]
		bones[k+1] = remap[links[k+1]]
		weights[k] = 1.0-share
		weights[k+1] = share
		pts[j].x *= side
		normals[j].x *= side
		if nail:
			ids[j] = Vector2(0 if root==13 else (root-4)*0.5,side)
		else:
			var n := normals[j]
			var vent := smoothstep(0.293,0.419,pts[j].y)
			var open := 0.32+0.43*vent+0.25*maxf(0,n.y)
			var fire := 0.56+0.42*n.dot(Vector3(-0.74,0.50,0.43))
			var sky := 0.51+0.45*n.dot(Vector3(0.74,0.53,-0.41))
			masks[j] = Color(open,fire,sky,0.76-0.21*n.y)
	if hand==0:
		idx.reverse()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = idx
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	if nail:
		arrays[Mesh.ARRAY_TEX_UV2] = ids
	else:
		arrays[Mesh.ARRAY_COLOR] = masks
		arrays[Mesh.ARRAY_TEX_UV2] = _array("fold_L" if hand==0 else "fold_R").to_vector2_array()
	return arrays

# A short turned silver band and an octagonal onyx seal. All dimensions
# refer to the fitted proximal joints in the GLB's rest space.
const SEATS := [Vector3(-1.962,0.479,1.854),Vector3(1.619,0.470,1.874)]
const RING_FINGERS := [3,0]

func _piece(tool: SurfaceTool, bind_id: int, point: Vector3, uv: Vector2, normal: Vector3, metal: bool = true) -> void:
	tool.set_bones(PackedInt32Array([bind_id,0,0,0]))
	tool.set_weights(PackedFloat32Array([1.0,0.0,0.0,0.0]))
	tool.set_uv(uv)
	tool.set_normal(normal)
	# Local exposure of the band to ambient light, candles, window and table.
	# The underside is sheltered by the finger. The crown clears the knuckle.
	if metal:
		var open := 0.68+0.32*normal.y
		var fire := 0.62+0.38*normal.dot(Vector3(0.77,0.61,-0.19))
		var sky := 0.59+0.41*normal.dot(Vector3(-0.76,0.52,-0.38))
		var bounce := 0.71-0.29*normal.y
		tool.set_color(Color(open,fire,sky,bounce))
	tool.add_vertex(point)

func _jewel(hand: int, face: bool, bind_id: int) -> Array:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center: Vector3 = SEATS[hand]
	var frame := Basis(Vector3.UP,-0.103)*Basis(Vector3.RIGHT,0.13 if hand==1 else -0.06)
	if not face:
		# Closed, bevelled cross section with slightly recessed engraving.
		var profile := [Vector2(-1,-0.006),Vector2(-1,0.001),Vector2(-0.85,0.004),
			Vector2(-0.69,0.004),Vector2(-0.58,0.0025),Vector2(-0.29,0.0025),Vector2(0,0.0025),Vector2(0.29,0.0025),Vector2(0.58,0.0025),
			Vector2(0.69,0.004),Vector2(0.85,0.004),Vector2(1,0.001),
			Vector2(1,-0.006),Vector2(-1,-0.006)]
		var radius := Vector2(0.039,0.045) if hand==0 else Vector2(0.043,0.049)
		for i in 160:
			for j in profile.size()-1:
				for k: int in [0,1,2,2,1,3]:
					var u := (i+(k%2))/160.0
					var a := TAU*u
					var sample: Vector2 = profile[j+(k>>1)]
					var radial := Vector2(sin(a),cos(a))
					var span := 0.016 if hand==0 else 0.021+0.020*pow(maxf(0,cos(a)),4)
					var chisel := absf(fposmod(20.0*u,1.0)-0.5)+0.56*absf(sample.x)
					var recess := 0.00155*(1.0-smoothstep(0.02,0.16,absf(chisel-0.37)))
					var q := radial*(radius+Vector2.ONE*(sample.y-recess))
					var cut: Vector2 = profile[j+1]-profile[j]
					var n := Vector3(radial.x,radial.y,0)*cut.x*span-Vector3.BACK*cut.y
					_piece(tool,bind_id,center+frame*Vector3(q.x,q.y,span*sample.x),Vector2(u,sample.x),frame*n.normalized())
	if hand==1:
		var seat := center+frame*Vector3(0,0.058,0)
		var tilt := frame*Basis(Vector3.RIGHT,0.095)
		var path := [Vector2(0.64,-0.019),Vector2(1,0.0),Vector2(1,0.011),
			Vector2(0.94,0.015),Vector2(0.82,0.015),Vector2(0.80,0.013)]
		if face:
			path = [Vector2(0.805,0.013),Vector2(0.744,0.016),Vector2(0,0.016)]
		for i in 8:
			for j in path.size()-1:
				var pts: Array[Vector3] = []
				var coords: Array[Vector2] = []
				for k in 4:
					var a := TAU*(i+0.5+k%2)/8.0
					var step: Vector2 = path[j+(k>>1)]
					var xy := Vector2(cos(a),sin(a))*step.x
					pts.append(seat+tilt*Vector3(xy.x*0.061,step.y,xy.y*0.075))
					coords.append(xy/0.744 if face else Vector2(2.0+float(i+k%2)/8.0,step.x))
				var normal := (pts[2]-pts[0]).cross(pts[1]-pts[0]).normalized()
				var order := [0,1,2] if face and j==1 else [0,1,2,1,3,2]
				for k: int in order:
					_piece(tool,bind_id,pts[k],coords[k],normal,not face)
		if face:
			# Physical gold inlay with two sloped shoulders. Coordinates
			# match the anti-aliased distant inscription in dealer_body.
			var top := seat+tilt*Vector3(0,0.016,0)
			for slope in [-1.0,1.0]:
				_inlay(tool,bind_id,top,tilt,Vector2(-0.415-0.223*slope,-0.36),
					Vector2(-0.415+0.223*slope,0.36),0.026,0.0012+0.0001*slope)
			for x in [0.038,0.297,0.556]:
				_inlay(tool,bind_id,top,tilt,Vector2(x,-0.36),Vector2(x,0.36),0.031,0.0013)
				for y in [-0.358,0.358]:
					_inlay(tool,bind_id,top,tilt,Vector2(x-0.085,y),Vector2(x+0.085,y),0.024,0.0014)
	return tool.commit_to_arrays()

func _inlay(tool: SurfaceTool, bind_id: int, seat: Vector3, tilt: Basis,
		a: Vector2, b: Vector2, width: float, height: float) -> void:
	var across := (b-a).normalized().orthogonal()*width
	var profile := [Vector2(-1,0),Vector2(-0.55,height),Vector2(0.55,height),Vector2(1,0)]
	for j in 3:
		var points: Array[Vector3] = []
		var tex: Array[Vector2] = []
		for k in 4:
			var step: Vector2 = profile[j+(k>>1)]
			var p := (a if k%2==0 else b)+across*step.x
			tex.append(p)
			points.append(seat+tilt*Vector3(p.x*0.045384,step.y,p.y*0.0558))
		var n := (points[2]-points[0]).cross(points[1]-points[0]).normalized()
		var order := [0,1,2,1,3,2]
		if n.dot(tilt.y)<0:
			order.reverse()
			n = -n
		for k: int in order:
			_piece(tool,bind_id,points[k],tex[k],n,false)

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
		var turn := polish*(0.5+0.5*cos(6.7*(pause-9.60)))
		var hold := grip if hand==0 else 0.0
		var free := (1.0-hush)*(1.0-hold)*(1.0-sweep)
		var close := maxf(-outcome,0.0)*free
		var caress := maxf(outcome,0.0)*free
		var spin := (0.14*turn-0.047*polish)*free
		skel.set_bone_pose_rotation(settings[hand],Quaternion(Vector3(0,-0.22,1).normalized(),spin))
		# Oppose the thumb a fraction ahead of the long fingers, then
		# return to the measured contact pose when the card arrives.
		var lead_in := smoothstep(0.0,0.13,progress)*(1.0-smoothstep(0.35,0.63,progress))
		var thumb := 0.16*polish+0.12*turn+(0.31+0.087*lead_in)*sweep+0.023*attention
		thumb = lerpf(thumb*(1.0-hush)+0.23*close,0.0,hold)
		skel.set_bone_pose_rotation(thumbs[hand],Quaternion(Vector3.UP,side*thumb*0.94)*Quaternion(Vector3.RIGHT,-thumb))
		for finger in 4:
			var index := hand*4+finger
			var tap := 0.0
			var gather := 0.0
			if hand==0:
				for start: float in [5.31,6.25,6.82,21.72]:
					var t := pause-start-0.119*(3-finger)
					var scale: float = [1.0,0.94,0.81,0.47][finger]
					if start>6.0 and finger>1:
						continue
					if start>6.5 and finger==1:
						continue
					tap += scale*smoothstep(0.0,0.226,t)*(1.0-smoothstep(0.247,0.36,t))
					gather += scale*smoothstep(0.061,0.254,t)*(1.0-smoothstep(0.254,0.349,t))
			var twist := turn
			var arch := polish*float([0.138,0.057,0.033,0.012][finger])+turn*float([0.116,0.072,0.031,0.014][finger])
			var lead := float(finger)/3.0
			# The index leads the throw. The outer fingers close later and
			# unfurl one by one while the wrist returns to the table.
			var lag := 0.16*lead
			var release := smoothstep(0.51+lag,0.82+0.16*lead,progress)
			var curl := sweep*smoothstep(0.04,0.25+lag,progress)*(1.0-release)*(0.18+0.99*lead)
			var settle := smoothstep(0.58,0.79,progress)*(1.0-smoothstep(0.87,1.0,progress))
			if selected>=0 and selected!=hand:
				lift_tail[index] = (0.162-0.033*finger)*settle
			else:
				lift_tail[index] *= 1.0-blend
			var feel := smoothstep(0.02,0.86,absf(mood))*0.042*(0.65+0.35*sin(3.7*time+index))
			feel += (0.049*attention+0.103*suspicion) if finger==0 else 0.009*attention
			var lift := 0.005+0.005*sin(1.81*time+index)+0.008*lead
			lift += (0.34*tap+arch+feel)*(1.0-sweep)+0.097*curl+lift_tail[index]
			var fold := (0.266*gather+0.87*arch+feel*0.71)*(1.0-sweep)+0.426*curl+0.53*lift_tail[index]
			# Relaxed resting cascade. Raise the base as the last joints bend
			# so that the pad remains supported rather than sliding below the felt.
			var rest: float = [0.046,0.098,0.183,0.261][finger]
			rest *= (1.0-close)*(1.0-caress)*(1.0-sweep)*(1.0-polish)*(1.0-tap)
			lift += 0.60*rest+0.081*lead*curl
			fold += rest
			# Loosen the fan at release, then close the outside fingers in order.
			var relaxed := (1.0-sweep)*(1.0-close)*(1.0-tap)*(1.0-polish)
			var drift := 0.5+0.5*sin(1.59*time-0.57*finger+side)
			var fan := side*(finger-1.4)*(0.010-0.022*curl-relaxed*(0.036+0.009*drift))
			# Shift the resting axes independently. Fade into the measured
			# pinch below and keep the signet clear of the middle finger.
			var splay: float = [0.010,-0.009,-0.029,-0.022][finger] if hand==0 else [-0.019,0.014,-0.005,-0.030][finger]
			fan += side*splay*relaxed
			var idle := relaxed*(0.011+0.014*finger)*drift
			lift += 0.61*idle
			fold += idle
			if finger==0 or finger==1:
				fan += side*(-1.0 if finger==0 else 1.0)*0.021*twist
			var tense := close*(0.76+0.24*lead)
			var drag := caress*sin(stroke*TAU-0.49*finger)
			lift += 0.474*tense+0.043*caress+0.028*drag
			fold += 0.79*tense+0.063*caress+0.054*drag
			fan += side*(0.026*drag-0.012*tense*(finger-1.5))
			var target := Vector3(lift,fold,fan).lerp(Vector3(0.006,0.0,0.0),hush)
			var value := flex[index].lerp(target,blend)
			if hold>0.0:
				# Open from the middle joint without folding the web at the root.
				var pinch := Vector3(PINCH_LIFT+0.12*opening,0.255-1.42*opening,0.0322) if finger==0 else Vector3(0.09-0.016*finger,0.083,0.0)
				value = value.lerp(pinch,hold)
			flex[index] = value
			skel.set_bone_pose_rotation(digits[index],Quaternion(Vector3.UP,value.z)*Quaternion(Vector3.RIGHT,-value.x))
			skel.set_bone_pose_rotation(middle[index],Quaternion(Vector3.RIGHT,value.y))
			# The fingertip follows the middle joint during flexion. During
			# extension never carry a stale bend down into the table or card.
			var ratio: float = [0.59,0.61,0.58,0.54][finger]
			var end := value.y*ratio
			var response := lerpf(23.0-6.0*lead,34.0,smoothstep(0.06,0.38,value.y))
			var follow := 1.0 if elapsed<0.0 or elapsed>0.2 else 1.0-exp(-response*elapsed)
			var trailing := minf(end,lerpf(distal[index],end,follow))
			distal[index] = lerpf(trailing,end,hold)
			skel.set_bone_pose_rotation(tips[index],Quaternion(Vector3.RIGHT,distal[index]))

func light(heat: float) -> void:
	if nails==null:
		return
	nails.set_shader_parameter("flame",heat)
	for hand in 2:
		var effort := Vector4.ZERO
		for j in 4:
			var v := flex[hand*4+j]
			effort[j] = clampf(1.75*v.y+0.8*v.x,0.0,1.0)
		palms[hand].set_shader_parameter("effort",effort)
		palms[hand].set_shader_parameter("flame",heat)

# The stage samples this before arm IK. The sheet then follows the solved
# wrist in the same frame. The final link arrests the idle before it parts.
func deal(age: float, final_link: bool) -> void:
	grip = smoothstep(-0.17,-0.015,age)*(1.0-smoothstep(0.258,0.418,age))
	carry = grip*(0.22+0.78*smoothstep(-0.02,0.203,age))
	opening = 0.078*(1.0-smoothstep(0.0,0.070,age))+0.126*smoothstep(0.182,0.255,age)
	hush = smoothstep(0.42,0.62,age)*(1.0-smoothstep(0.95,1.28,age)) if final_link else 0.0
