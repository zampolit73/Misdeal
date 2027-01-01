extends RefCounted
## Two shaped panels. Simulate the heavy folds in skeleton space, then skin
## both layers, their piping and the metalwork with the same displacement field.
const Tailor := preload("res://scripts/qa/keeper_tailor.gd")
const WIDTH := 3
const ROWS := 5
const PANEL := WIDTH * ROWS
const COUNT := 2 * PANEL
const STEP := 1.0 / 120.0
var joints := PackedInt32Array()
var rest := PackedVector3Array()
var pos := PackedVector3Array()
var velocity := PackedVector3Array()
var delta_bind := PackedVector3Array()
var previous := PackedVector3Array()
var targets := PackedVector3Array()
var mobility := PackedFloat32Array()
var links: Array[Vector3] = []
# Frame-local force from the fold between the yoke and free hem.
var bend := PackedVector3Array()
var ready := false
var _last_basis := Basis.IDENTITY
var _start := PackedVector3Array()
var _goal := PackedVector3Array()
# Secondary motion of the centre of the folded wrap. The simulated point
# lives in the same inertial frame as the two shoulder panels.
var sling := Vector3.ZERO
var _pendant := Vector3.ZERO
var _speed := Vector3.ZERO
var _last_anchor := Vector3.ZERO
# The B yoke pulls the backing and the embroidered front together.
# Bind the jewellery to the same triangles as the two metal clasps.
var keeper := false
var chain_joints := PackedInt32Array()
var pins: Array[Vector4] = []
var gem := Vector3.ZERO
var _gem_pos := Vector3.ZERO
var _gem_speed := Vector3.ZERO
var _gem_anchor := Vector3.ZERO
const DROP := Vector3(0.,.667,1.185)
const BIAS := Vector3(-0.053,0.811,0.981)

# Across the shoulder from neck to hem. Down the front from back yoke
# to lapel. Near the shoulder the pattern changes direction by 90 degrees.
func _patch(p: Vector3) -> Vector4:
	var x := absf(p.x)
	var row := clampf(1.0+1.97*(p.z-0.19)+1.85*(1.66-p.y)-0.62*(x-0.53),0.0,4.0)
	var col := clampf((x-lerpf(0.38,0.16,smoothstep(2.0,4.0,row)))/lerpf(0.36,0.225,smoothstep(2.0,4.0,row)),0.0,2.0)
	var u := mini(1,int(col))
	var v := mini(3,int(row))
	var start := (0 if p.x<0 else PANEL)+v*WIDTH+u
	col -= u
	row -= v
	if row+col>1.0:
		return Vector4(start+WIDTH+1,-1,1.0-col,1.0-row)
	return Vector4(start,1,col,row)

func offset(patch: Vector4) -> Vector3:
	var i := int(patch.x)
	var stride := int(patch.y)
	return delta_bind[i]*(1.0-patch.z-patch.w)+delta_bind[i+stride]*patch.z+delta_bind[i+stride*WIDTH]*patch.w

func _link(a: int, b: int) -> void:
	links.append(Vector3(a,b,rest[a].distance_to(rest[b])))

func bind(part: MeshInstance3D, rig: Skeleton3D, chest: int, head: int) -> void:
	bend.resize(COUNT)
	var skin := part.skin.duplicate() as Skin
	var base := skin.get_bind_count()
	var head_slot := -1
	for j in range(base):
		if skin.get_bind_name(j)==&"Head" or (skin.get_bind_name(j)==&"" and skin.get_bind_bone(j)==head):
			head_slot = j
	if head_slot<0:
		return
	var inverse := rig.get_bone_global_rest(chest).affine_inverse()
	var rails := [Vector3(0.35,1.77,-0.28),Vector3(0.39,1.85,0.19),
		Vector3(0.39,1.69,0.58),Vector3(0.30,1.21,0.64),Vector3(0.16,0.53,0.60)]
	var hems := [Vector3(1.03,1.26,-0.38),Vector3(1.12,1.28,0.22),
		Vector3(1.04,1.18,0.65),Vector3(0.78,0.94,0.78),Vector3(0.58,0.47,0.69)]
	for i in range(COUNT):
		var row := floori(float(i%PANEL)/WIDTH)
		var t := float(i%WIDTH)/2.0
		var v: Vector3 = rails[row].lerp(hems[row],t)
		if i%WIDTH==1:
			v.y += 0.15 if row<3 else 0.04
			v.z += 0.05
		if i<PANEL:
			v.x = -v.x
		rest.append(v)
		mobility.append(0.0 if row<2 or (row==2 and i%WIDTH==0) else 0.48+0.26*t+0.13*(row-2))
		if row>0:
			_link(i-WIDTH,i)
		if i%WIDTH!=0:
			_link(i-1,i)
			if row>0:
				_link(i-WIDTH,i-1)
				# Bias cut. Check shear in both directions when an arm lifts.
				if keeper and row>=2:
					_link(i-WIDTH-1,i)
		var joint := rig.add_bone("MantleFold%d" % i)
		rig.set_bone_parent(joint,chest)
		rig.set_bone_rest(joint,Transform3D.IDENTITY)
		rig.reset_bone_pose(joint)
		skin.add_bind(joint,inverse)
		joints.append(joint)
	if keeper:
		for label in ["PinL","PinR","Drop"]:
			var extra := rig.add_bone("Keeper"+label)
			rig.set_bone_parent(extra,chest)
			rig.set_bone_rest(extra,Transform3D.IDENTITY)
			rig.reset_bone_pose(extra)
			chain_joints.append(extra)
		for hand in 2:
			pins.append(_patch(Vector3(.614*(2.*hand-1.),1.267,.973)))
	for buffer in [pos,velocity,delta_bind,previous,targets,_start,_goal]:
		buffer.resize(COUNT)
	var source := part.mesh as ArrayMesh
	var shaped := ArrayMesh.new()
	for surface in range(source.get_surface_count()):
		var data := source.surface_get_arrays(surface)
		var rigid := source.surface_get_material(surface).resource_name in Tailor.METAL
		var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
		for i in range(points.size()):
			var k := i*4
			var share := 0.0
			for j in range(k,k+4):
				if bones[j]==head_slot:
					share += weights[j]
			# Both panels meet on the back seam. Pin its lower join.
			if absf(points[i].x)<0.05:
				continue
			# All metal surfaces on one side share the same triangle and
			# barycentric weights. The pin follows the cloth without flexing.
			var sample := points[i]
			if rigid:
				sample = Vector3(0.683*signf(sample.x),1.274,0.99)
			var patch := pins[0 if sample.x<0. else 1] if keeper and rigid else _patch(sample)
			var index := base+int(patch.x)
			var stride := int(patch.y)
			bones[k] = index
			bones[k+1] = index+stride
			bones[k+2] = index+WIDTH*stride
			bones[k+3] = head_slot
			weights[k] = (1.0-share)*maxf(0.0,1.0-patch.z-patch.w)
			weights[k+1] = (1.0-share)*patch.z
			weights[k+2] = (1.0-share)*patch.w
			weights[k+3] = share
		data[Mesh.ARRAY_BONES] = bones
		data[Mesh.ARRAY_WEIGHTS] = weights
		shaped.add_surface_from_arrays(source.surface_get_primitive_type(surface),data)
		shaped.surface_set_material(surface,source.surface_get_material(surface))
		shaped.surface_set_name(surface,source.surface_get_name(surface))
	part.skin = skin
	part.mesh = shaped

# Only the outer shoulder of the under-robe shares the yoke motion.
# Leave the breastbone, tucked edges and seated hem on their old skin.
func fit_backing(part: MeshInstance3D, rig: Skeleton3D, chest: int) -> void:
	var skin := part.skin.duplicate() as Skin
	var first := skin.get_bind_count()
	for side in 2:
		skin.add_bind(joints[side*PANEL+5],rig.get_bone_global_rest(chest).affine_inverse())
	var source := part.mesh as ArrayMesh
	var fitted := ArrayMesh.new()
	for s in source.get_surface_count():
		var data := source.surface_get_arrays(s)
		var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = data[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
		for k in points.size():
			var p := points[k]
			var load := .91*smoothstep(.31,.82,absf(p.x))*smoothstep(.42,1.26,p.y)
			if load==0. or weights[k*4]<.9999: continue
			indices[k*4+1] = first+(0 if p.x<0. else 1)
			weights[k*4] = 1.-load
			weights[k*4+1] = load
		data[Mesh.ARRAY_BONES] = indices
		data[Mesh.ARRAY_WEIGHTS] = weights
		fitted.add_surface_from_arrays(source.surface_get_primitive_type(s),data)
		fitted.surface_set_material(s,source.surface_get_material(s))
		fitted.surface_set_name(s,source.surface_get_name(s))
	part.skin = skin
	part.mesh = fitted


func _suspend(rig: Skeleton3D, frame: Transform3D, dt: float, reset: bool) -> void:
	var left := offset(pins[0])
	var right := offset(pins[1])
	rig.set_bone_pose_position(chain_joints[0],left)
	rig.set_bone_pose_position(chain_joints[1],right)
	# If the shoulders close, the catenary deepens. A slack chain can
	# swing tangentially but must stay outside the moving central fold.
	var seat := .5*(left+right)
	seat.y += clampf(.41*(right.x-left.x),-.053,.053)
	seat.z = maxf(seat.z,sling.z)
	var anchor := frame*(DROP+seat)
	if reset:
		_gem_pos = anchor
		_gem_speed = Vector3.ZERO
	elif dt>0.:
		var steps := maxi(1,ceili(dt/STEP-.00001))
		var h := dt/steps
		for i in steps:
			var target := _gem_anchor.lerp(anchor,float(i+1)/steps)
			var err := target-_gem_pos
			var accel := err*77.+frame.basis.y*err.dot(frame.basis.y)*193.
			_gem_speed = (_gem_speed+(accel-11.2*_gem_speed)*h).limit_length(1.7)
			_gem_pos += h*_gem_speed
			var local := frame.basis.transposed()*(_gem_pos-target)
			local.y = clampf(local.y,-.034,.034)
			if local.z<-.019:
				local.z = -.019
				_gem_speed -= frame.basis.z*minf(0.,frame.basis.z.dot(_gem_speed))
			_gem_pos = target+frame.basis*local.limit_length(.092)
	_gem_anchor = anchor
	gem = frame.affine_inverse()*_gem_pos-DROP
	rig.set_bone_pose_position(chain_joints[2],gem)


# Three-point bending springs resist changes to the tailored curvature.
# When the warp shortens, drive the fold outwards instead of through
# the ribcage. Evaluate all columns before advancing any mass.
func _bend_forces(basis: Basis) -> void:
	for side in [0,PANEL]:
		for col in range(WIDTH):
			var mid: int = side+3*WIDTH+col
			var a := mid-WIDTH
			var b := mid+WIDTH
			var chord := pos[b]-pos[a]
			var span := basis*(rest[b]-rest[a])
			var loss := clampf(span.length()-chord.length(),0.0,0.085)
			var roll := basis*Vector3(0.24*signf(rest[mid].x),0.0,1.0)
			var curve := basis*(rest[mid]-0.5*(rest[b]+rest[a]))
			var error := 0.5*(pos[b]+pos[a])+curve-pos[mid]
			var rate := (velocity[a]+velocity[b])*0.5-velocity[mid]
			var force := error*84.0+rate*4.2+roll*loss*(72.0 if col==1 else 38.0)
			bend[mid] = force
			bend[a] = -0.5*force
			bend[b] = -0.5*force

		# Resist transverse kinks when the arm closes. Only the outer two
		# rows are free. This lifts a soft ridge along a compressed weft.
		for row in [3,4]:
			var left: int = side+row*WIDTH
			var middle := left+1
			var right := middle+1
			var line := pos[right]-pos[left]
			var expected := rest[right]-rest[left]
			var buckle := clampf(expected.length()-line.length(),0.0,0.073)
			var bow := rest[middle]-0.5*(rest[right]+rest[left])
			bow.z += buckle*0.62
			var shift := 0.5*(pos[left]+pos[right])-pos[middle]+basis*bow
			var differential := 0.5*(velocity[left]+velocity[right])-velocity[middle]
			var reaction := shift*61.0+differential*3.45
			bend[middle] += reaction
			bend[left] -= reaction*0.5
			bend[right] -= reaction*0.5


func _advance_sling(frame: Transform3D, dt: float, reset: bool) -> void:
	# Use the two loaded shoulders as supports. Gravity is already present
	# in the static catenary. The centre follows their moving midpoint.
	var anchor := frame*BIAS
	anchor += 0.31*((pos[10]-frame*rest[10])+(pos[PANEL+10]-frame*rest[PANEL+10]))
	if reset:
		_pendant = anchor
		_speed = Vector3.ZERO
	elif dt>0.0:
		var steps := maxi(1,ceili(dt/STEP-0.00001))
		var h := dt/steps
		for i in steps:
			var target := _last_anchor.lerp(anchor,float(i+1)/steps)
			var delta := target-_pendant
			var force := delta*91.0+frame.basis.y*delta.dot(frame.basis.y)*75.0
			_speed = (_speed+(force-_speed*12.4)*h).limit_length(1.35)
			_pendant += _speed*h
			_pendant = target+(_pendant-target).limit_length(0.074)
	_last_anchor = anchor
	sling = frame.basis.transposed()*(_pendant-frame*BIAS)
	sling = sling.limit_length(0.079)


func advance(rig: Skeleton3D, frame: Transform3D, shoulders: Array[Vector3], dt: float) -> void:
	if joints.size()!=COUNT:
		return
	var reset := not ready or dt<0.0 or dt>0.25
	for i in range(COUNT):
		var side := 0 if i<PANEL else 1
		var row := floori(float(i%PANEL)/WIDTH)
		var pull := float(i%WIDTH)*0.5
		var shift := shoulders[side]*pull*(1.0-smoothstep(2.0,4.5,row))
		if keeper:
			# The broad velvet yoke takes tension along the bias. The
			# motion falls away below the pin, freeing the hanging edge.
			var seam := lerpf(.10,.99,pow(pull,.61))
			var share := seam*(1.-.84*smoothstep(2.42,4.32,row))
			shift = shoulders[side]*share
			shift.z += maxf(0.,shift.y)*.32*float(row==3)
		targets[i] = frame*(rest[i]+shift)
		if reset:
			pos[i] = targets[i]
			velocity[i] = Vector3.ZERO
	if not reset and dt>0.0:
		var steps := maxi(1,ceili(dt/STEP-0.00001))
		var h := dt/steps
		# The embroidered edge resists abrupt changes more than the yoke.
		# Integrate drag in seconds, including split steps on slow frames.
		var yoke_drag := exp(-7.6*h)
		var hem_drag := exp((-6.9 if keeper else -8.9)*h)
		# Work in the rotating chest frame of the substep. Damping sees
		# the velocity of a moving pin, even though its inverse mass is zero.
		for tick in range(steps):
			var alpha := float(tick+1)/steps
			var basis := _last_basis.slerp(frame.basis,alpha) if keeper else frame.basis
			for i in COUNT:
				_start[i] = pos[i]
				_goal[i] = previous[i].lerp(targets[i],alpha)
				if keeper and mobility[i]==0.0:
					velocity[i] = (_goal[i]-pos[i])/h
			_bend_forces(basis)
			for i in COUNT:
				var free := mobility[i]
				if free==0.0:
					pos[i] = _goal[i]
					continue
				var stiffness := lerpf(302.0,56.0,free)
				var force := (_goal[i]-pos[i])*stiffness+Vector3.DOWN*lerpf(3.7,4.6,free)
				force += bend[i]*free
				var drag := lerpf(yoke_drag,hem_drag,free)
				if keeper:
					# The lining carries the upper arm. The loose velvet below
					# the clasp rolls forward and comes to rest more slowly.
					var apron := smoothstep(.60,1.,free)
					var surface_speed := (targets[i]-previous[i])/dt
					force += surface_speed*(3.2-2.6*apron)
					force += basis.z*(3.4*apron+maxf(0.,surface_speed.y)*2.1)
					drag = lerpf(yoke_drag,hem_drag,apron)
				pos[i] += velocity[i]*h*drag+force*h*h
			# Unilateral stretch constraints allow the warp to buckle.
			for iteration in range(2):
				for edge in links:
					var a := int(edge.x)
					var b := int(edge.y)
					var mass := mobility[a]+mobility[b]
					if mass==0.0:
						continue
					var d := pos[b]-pos[a]
					var length := d.length()
					if length>edge.z*1.012:
						var correction := d*((length-edge.z*1.012)/length/mass)
						pos[a] += correction*mobility[a]
						pos[b] -= correction*mobility[b]
			for i in range(COUNT):
				if mobility[i]==0.0:
					continue
				var local := basis.transposed()*(pos[i]-_goal[i])
				# Backed by the moving shoulder above, ribcage below.
				var normal := Vector3(0.28*signf(rest[i].x),0.74 if i%PANEL<9 else 0.0,1.0).normalized()
				local += normal*maxf(0.0,-0.009-local.dot(normal))
				var travel := .098
				if keeper:
					travel += .051*smoothstep(.70,1.,mobility[i])
				pos[i] = _goal[i]+basis*local.limit_length(travel)
				velocity[i] = ((pos[i]-_start[i])/h).limit_length(1.5)
	_last_basis = frame.basis
	_advance_sling(frame,dt,reset)
	ready = true
	var inverse := frame.affine_inverse()
	for i in range(COUNT):
		previous[i] = targets[i]
		delta_bind[i] = inverse*pos[i]-rest[i]
		rig.set_bone_pose_position(joints[i],delta_bind[i])
	if keeper: _suspend(rig,frame,dt,reset)
