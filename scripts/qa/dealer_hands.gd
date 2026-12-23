extends RefCounted
## Articulation of the two fitted HandRest surfaces. All pivots are expressed
## in the same skeleton space as tools/table_3d/dealer_body.py, hand_form.
const SPANS := [0.419,0.454,0.409,0.328]
const PINCH_LIFT := 0.512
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

# Extend the shafts below the rings. Apply the longitudinal correction
# to the skin, nail bed and both pivots before building the inverse binds.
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
			pads.append(skel.get_bone_global_rest(b).affine_inverse()*_contour(_joint(side,i,0.94,0.3),i))
		var thumb := _bone(skel,wrists[hand],"ThumbTip"+suffix,_form(side,1.438,0.369,1.777))
		thumbs.append(thumb)
		thumb_pads.append(skel.get_bone_global_rest(thumb).affine_inverse()*_form(side,1.402,0.304,1.869))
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
		var data := source.surface_get_arrays(s)
		var mat := source.surface_get_material(s)
		var nail := mat.resource_name.begins_with("Horn")
		if nail or String(part.name).begins_with("Hand"):
			_weights(data,slots,base,nail)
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

# Shape the pads and the fitted nail plates in the same bind space.
# The lateral axis follows the thumb, about 25 degrees off the other digits.
func _pad(p: Vector3, finger: int) -> Vector3:
	var side := signf(p.x)
	if finger<0:
		if p.z<1.754 or absf(p.x)>1.56:
			return p
		var forward := Vector3(-0.426*side,0,0.905).normalized()
		var lateral := Vector3(forward.z,0,-forward.x)
		var origin := Vector3(1.429*side,0.363,1.874)
		var local := p-origin
		var t := local.dot(forward)
		var x := local.dot(lateral)
		var mask := smoothstep(-0.097,-0.032,t)*(1.0-smoothstep(0.064,0.102,absf(x)))
		# Roll the upper pad towards the nail. Keep the weight-bearing
		# underside level and replace the flat end with an oval cap.
		var top := smoothstep(-0.054,0.04,local.y)
		var bulge := maxf(0.0,1.0-pow(absf(x)/0.058,2.0)-pow(absf(local.y)/0.078,2.0))
		var along := 0.014*bulge*smoothstep(0.018,0.057,t)+0.016*top
		var edge := smoothstep(0.022,0.066,t)
		var trim := (-0.19*edge-0.095*(1.0-edge))*x
		var height := -0.009*edge*top+0.005*edge*(1.0-top)+0.0006*top*(1.0-edge)
		return p+mask*(lateral*trim+forward*along+Vector3.UP*height)
	var tip := _joint(side,finger,0.91,0.33)
	var depth := p.z-tip.z
	if depth < -0.069:
		return p
	var x := (p.x-tip.x)/(0.042 if finger==3 else 0.051)
	var roll := smoothstep(-0.034,0.037,depth)
	var taper := 1.0-0.065*roll
	var soft := maxf(0.0,1.0-x*x)
	var cap := 0.0065*soft*roll-0.0035*roll*(1.0-soft)
	return Vector3(lerpf(tip.x,p.x,taper),p.y+0.003*roll*(1.0-soft),p.z+cap)

# Preserve the base and the two ring seats. Use the same longitudinal
# coordinate on the fitted skin and nail, which have unrelated UV islands.
func _contour(point: Vector3, finger: int) -> Vector3:
	if finger<0:
		return point
	var side := signf(point.x)
	var f: float = (point.z-_form(side,1.724,0.3,1.738).z)/(1.056*SPANS[finger])
	if f<=0.322:
		return point
	var axis := _joint(side,finger,clampf(f,0.0,1.0),0.33)
	var shaft := smoothstep(0.322,0.464,f)*(1.0-smoothstep(0.68,0.845,f))
	var waist := exp(-pow((f-0.636)*12.0,2.0))
	var knuckle := exp(-pow((f-0.466)*13.0,2.0))
	var taper: float = [0.133,0.139,0.166,0.112][finger]
	# Keep a continuous taper from the proximal joint to the tuft. The
	# same map is used on the nail so it does not slide off its bed.
	var tuft := smoothstep(0.68,0.905,f)
	var width := 1.0-taper*shaft+0.017*waist-0.022*knuckle-0.126*tuft
	# Let the outer two digits converge gently towards the middle.
	var curve: float = [0.0,0.006,-0.009,-0.028][finger]
	var arc := smoothstep(0.423,0.98,f)
	var p := point
	p.x = axis.x+(point.x-axis.x)*width+side*curve*arc
	# Ease the high proximal ridge into a lower, slightly asymmetric crown.
	# Do not move the table-facing pad or the index's gripping surface.
	var top := smoothstep(0.346,0.465,p.y)
	var profile: float = [0.017,0.012,0.014,0.031][finger]
	p.y -= top*(profile*shaft+0.002*waist+0.004*knuckle)
	p.y += 0.0028*knuckle*side*(point.x-axis.x)*18.0*top
	return _reach(p,finger)

func _surface_normals(data: Array, points: PackedVector3Array, normals: PackedVector3Array, edited: PackedByteArray) -> void:
	var idx: PackedInt32Array = data[Mesh.ARRAY_INDEX]
	var smooth := PackedVector3Array()
	smooth.resize(points.size())
	for i in range(0,idx.size(),3):
		var a := idx[i]
		var b := idx[i+1]
		var c := idx[i+2]
		if edited[a]+edited[b]+edited[c]==0:
			continue
		var n := (points[c]-points[a]).cross(points[b]-points[a])
		smooth[a] += n
		smooth[b] += n
		smooth[c] += n
	for i in points.size():
		if edited[i] and smooth[i].length_squared()>1e-18:
			var n := smooth[i].normalized()
			if n.dot(normals[i])>0.0:
				normals[i] = normals[i].lerp(n,0.79).normalized()

func _weights(data: Array, slots: PackedInt32Array, base: int, nail: bool) -> void:
	var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
	var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
	var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var plate_ids := PackedVector2Array()
	if nail:
		plate_ids.resize(points.size())
	var edited := PackedByteArray()
	edited.resize(points.size())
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
		var shaped := _contour(_pad(points[j],finger),finger)
		edited[j] = int(nail or shaped!=points[j])
		points[j] = shaped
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
			# UV islands overlap. Give each fitted plate a stable wear pattern.
			plate_ids[j] = Vector2(float(finger+1),signf(points[j].x))
			# Round the existing fitted plate into the lateral nail folds.
			var x := uv[j].x*2.0-1.0
			var y := uv[j].y
			var crown := (1.0-x*x)*sin(PI*y)
			var edge := smoothstep(0.73,1.0,absf(x))*smoothstep(0.66,1.0,y)
			points[j] += normals[j]*(0.00035+0.00116*crown-0.0014*edge)
			points[j].z -= 0.003*edge
			# Narrow only the free corners. Keep the root inside its fold.
			points[j].x -= 0.0017*x*y*y
			points[j].z += 0.0016*(1.0-x*x)*y+0.0011*y*y*y*sin(7.4*x+float(finger)*2.8)
			normals[j] = (normals[j]+Vector3(0.17*x,0.0,0.11*(y-0.4))).normalized()
	if nail:
		data[Mesh.ARRAY_TEX_UV2] = plate_ids
	_surface_normals(data,points,normals,edited)
	data[Mesh.ARRAY_BONES] = bones
	data[Mesh.ARRAY_WEIGHTS] = weights
	data[Mesh.ARRAY_VERTEX] = points
	data[Mesh.ARRAY_NORMAL] = normals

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
			Vector2(-0.69,0.004),Vector2(-0.58,0.0025),Vector2(0.58,0.0025),
			Vector2(0.69,0.004),Vector2(0.85,0.004),Vector2(1,0.001),
			Vector2(1,-0.006),Vector2(-1,-0.006)]
		var radius := Vector2(0.039,0.045) if hand==0 else Vector2(0.043,0.049)
		for i in 40:
			for j in profile.size()-1:
				for k: int in [0,1,2,2,1,3]:
					var u := (i+(k%2))/40.0
					var a := TAU*u
					var sample: Vector2 = profile[j+(k>>1)]
					var radial := Vector2(sin(a),cos(a))
					var span := 0.016 if hand==0 else 0.021+0.020*pow(maxf(0,cos(a)),4)
					var q := radial*(radius+Vector2.ONE*sample.y)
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
	return tool.commit_to_arrays()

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
		var thumb := 0.16*polish+0.12*turn+0.34*sweep+0.023*attention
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
			var fold := (0.21*gather+0.87*arch+feel*0.71)*(1.0-sweep)+0.426*curl+0.53*lift_tail[index]
			# Relaxed resting cascade. Raise the base as the last joints bend
			# so that the pad remains supported rather than sliding below the felt.
			var rest: float = [0.042,0.081,0.102,0.147][finger]
			rest *= (1.0-close)*(1.0-caress)*(1.0-sweep)*(1.0-polish)*(1.0-tap)
			lift += 0.57*rest+0.081*lead*curl
			fold += rest
			# Loosen the fan at release, then close the outside fingers in order.
			var relaxed := (1.0-sweep)*(1.0-close)*(1.0-tap)*(1.0-polish)
			var drift := 0.5+0.5*sin(1.59*time-0.57*finger+side)
			var fan := side*(finger-1.4)*(0.010-0.022*curl-relaxed*(0.016+0.006*drift))
			var idle := relaxed*(0.009+0.014*finger)*drift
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
			var follow := 1.0 if elapsed<0.0 or elapsed>0.2 else 1.0-exp(-(26.0-6.0*lead)*elapsed)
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
