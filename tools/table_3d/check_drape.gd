extends SceneTree
func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var b := preload("res://scripts/qa/dealer_body.gd").new()
	root.add_child(b)
	if not b.mount() or not b.check_motion():
		quit(1)
		return
	var rig := b.rig
	if not _crown(rig.get_node("Cowl"),b.mantle_cut=="B"):
		push_error("Hood centreline, trim or crown volume")
		quit(1)
		return
	if not _pins(rig.get_node("Mantlet")):
		push_error("Inconsistent pin or stone binding")
		quit(1)
		return
	rig.set_bone_pose_scale(b.head,Vector3(0.96,1.035,1.11))
	for i in range(2):
		rig.set_bone_pose_position(b.elbows[i],rig.get_bone_rest(b.elbows[i]).origin+Vector3(0,-0.074,-0.10 if i == 0 else 0.025))
		rig.set_bone_pose_position(b.wrists[i],rig.get_bone_rest(b.wrists[i]).origin+Vector3(0,-0.169,-0.14 if i == 0 else 0.035))
	b.pose(0.0,-1,0.0)
	var planted := [rig.get_bone_global_pose(b.wrists[0]),rig.get_bone_global_pose(b.wrists[1])]
	for fps: int in [24,30,60,120]:
		b.hood_last = -INF
		var drift := 0.0
		var sling_peak := 0.0
		var upper := 0.0
		var residual := 0.0
		var peak := 0.0
		var travel := 0.0
		var sep := 0.0
		var start := Time.get_ticks_usec()
		for tick in range(fps*6+1):
			var t := float(tick)/fps
			var pick := 0 if t<3.0 else 1
			var beat := sin(PI*clampf((fmod(t,3.0)-0.6)/1.24,0.0,1.0))
			var yaw := 0.17*signf(sin(5.2*t))
			b.aim(yaw,0.014*sin(t*1.35)+beat*0.085)
			b.pose(t,pick,beat)
			var sling: Vector3 = b.drape.sling
			if not sling.is_finite() or sling.length()>0.0791:
				quit(1)
				return
			sling_peak = maxf(sling_peak,sling.length())
			upper = maxf(upper,absf(sling.x))
			var wrist := rig.get_bone_global_pose(b.wrists[pick])
			drift = maxf(drift,wrist.origin.distance_to(planted[pick].origin))
			residual = maxf(residual,b.contact_residual)
			peak = maxf(peak,maxf(b.contact_need.x,b.contact_need.y))
			for pressure: Vector2 in b.pressure_map:
				sep = maxf(sep,absf(pressure.x-pressure.y))
			for i in [11,14,26,29]:
				travel = maxf(travel,b.drape.delta_bind[i].length())
			if not wrist.is_finite() or not b.drape.delta_bind[11].is_finite():
				quit(1)
				return
		print("DEALER_MOTION fps=",fps," wrist=",drift," residual=",residual," peak=",peak," travel=",travel," folds=",sep," us=",(Time.get_ticks_usec()-start)/(fps*6+1))
		# A repeated pose cannot inject energy. Seeking backwards must
		# clear the moving wrap even at the end of a discard.
		var previous: Vector3 = b.drape.sling
		b.pose(6.0,1,0.0)
		var repeat: float = previous.distance_to(b.drape.sling)
		b.aim(0.0,0.0)
		b.pose(0.0,-1,0.0)
		var jump_error: float = b.drape._last_anchor.distance_to(b.drape._pendant)
		if repeat>0.00001 or jump_error>0.0001 or not b.drape._speed.is_zero_approx() or upper<0.002 or sling_peak<0.01:
			push_error("Wrap inertia, duplicate pose or time discontinuity")
			quit(1)
			return
		print("COSTUME_DRAPE_PASS fps=",fps," peak=",sling_peak," transverse=",upper," repeat=",repeat)
		if drift>0.0001 or residual>0.006 or travel<0.01 or sep<0.01:
			quit(1)
			return
	quit(0)


# Verify that every vertex of the backing, stone and decorated rim
# follows the exact same cloth triangle on each side of the chest.
func _pins(part: MeshInstance3D) -> bool:
	var refs := {}
	var count := 0
	for s in part.mesh.get_surface_count():
		var label := part.mesh.surface_get_material(s).resource_name
		if label not in ["PatinatedBrassClasp","GarnetClasp","BlackSilver"]:
			continue
		count+=1
		var data := part.mesh.surface_get_arrays(s)
		var p: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var b: PackedInt32Array = data[Mesh.ARRAY_BONES]
		var w: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
		if label=="GarnetClasp":
			var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV2]
			if uv.size()!=p.size() or uv[0].distance_to(uv[2])<0.1:
				return false
		for i in p.size():
			var sign_x := signf(p[i].x)
			var k := i*4
			if not p[i].is_finite() or absf(w[k]+w[k+1]+w[k+2]+w[k+3]-1.0)>0.0001:
				return false
			var entry := [b.slice(k,k+4),w.slice(k,k+4)]
			if entry!=refs.get_or_add(sign_x,entry):
				return false
	return count==3 and refs.size()==2


# The crest and brow binding must line up in the rest frame. For B.1
# also check that the cloth descends to the brow without a second roll.
func _crown(part: MeshInstance3D, thin: bool) -> bool:
	if thin and not _facing(part):
		return false
	var checked := false
	for surface in part.mesh.get_surface_count():
		var data := part.mesh.surface_get_arrays(surface)
		var p: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var tip := p[0]
		for v in p:
			if v.y>tip.y:
				tip = v
		if absf(tip.x)>0.005:
			return false
		if part.mesh.surface_get_material(surface).resource_name!="Midnight":
			continue
		var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
		var span := Vector2.ZERO
		var seam := 0
		var sweep: Array[Vector3] = []
		for i in p.size():
			if is_zero_approx(uv[i].x):
				seam += 1
				if absf(p[i].x)>0.005:
					return false
				if thin and p[i].z>=tip.z:
					sweep.append(p[i])
			if p[i].y>(2.42 if thin else 2.64):
				span.x = minf(span.x,p[i].x)
				span.y = maxf(span.y,p[i].x)
		print("HOOD_CROWN seam=",seam," peak=",tip," span=",span)
		if thin:
			if sweep.size()<12 or span.x< -0.34 or span.y>0.34:
				return false
			sweep.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.z<b.z)
			for j in range(1,sweep.size()):
				if sweep[j].y>sweep[j-1].y+0.0001:
					return false
			var rise := tip.y-sweep[-1].y
			if rise<0.14 or rise>0.19:
				return false
			print("HOOD_SWEEP samples=",sweep.size()," rise=",rise)
		var height_ok := (tip.y>2.56 and tip.y<2.61) if thin else tip.y>2.73
		checked = seam>0 and height_ok and span.x< -0.28 and span.y>0.28 and absf(span.x+span.y)<0.02
	return checked

# A texture change alone cannot pass this check. Measure the folded edge
# across the brow and both temples, then check all four welded strip joins.
func _facing(part: MeshInstance3D) -> bool:
	var surfaces := {}
	var outside := {}
	var inside := {}
	for s in part.mesh.get_surface_count():
		var label := part.mesh.surface_get_material(s).resource_name
		var data := part.mesh.surface_get_arrays(s)
		var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
		var unique := {}
		for i in points.size():
			if not points[i].is_finite():
				return false
			unique[points[i]] = true
			if label=="Oxblood" and absf(uv[i].x)<4.0:
				if uv[i].y==1.0: outside[uv[i].x] = points[i]
				if uv[i].y==0.0: inside[uv[i].x] = points[i]
		surfaces[label] = unique
	if not surfaces.has_all(["Oxblood","Burnished","Midnight","Shadow"]) or inside.size()<60 or inside.size()!=outside.size():
		return false
	for u: float in inside:
		if not outside.has(u):
			return false
		var width: float = inside[u].distance_to(outside[u])
		if width<0.011 or width>0.016:
			return false
	for join in [["Midnight","Burnished",169],["Oxblood","Burnished",507],["Oxblood","Shadow",169],["Midnight","Shadow",169]]:
		var welded := 0
		for vertex: Vector3 in surfaces[join[1]]:
			if surfaces[join[0]].has(vertex):
				welded += 1
		if welded!=join[2]:
			push_error("Open hood seam %s / %s: %d" % [join[0],join[1],welded])
			return false
	print("THIN_HOOD_PASS stations=",inside.size()," width=",inside[0.0].distance_to(outside[0.0]))
	return true
