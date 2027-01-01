extends SceneTree
## Lord of Fates. The one visible brooch is rigid. Both backing pins and
## the suspended cloth centre must move the embroidered layers.
const Dealer := preload("res://scripts/qa/dealer_body.gd")


func _initialize() -> void:
	_run.call_deferred()


# Check both sides of the actual fitted body at the table edge and ribs.
# Monitor the cap on each articulated sleeve separately from the backing.
func _envelope(piece: MeshInstance3D, low: float, high: float) -> Vector2:
	var width := Vector2.ZERO
	var points: PackedVector3Array = piece.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for p in points:
		if p.y>=low and p.y<=high:
			width = width.max(Vector2(-p.x,p.x))
	return width


# Sample one transverse section of the pinned GLB by its V coordinate.
# The duplicated UV seam is included in both the old and new measurements.
func _radius(sleeve: MeshInstance3D, v: float) -> float:
	var data := sleeve.mesh.surface_get_arrays(0)
	var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
	var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var row := PackedVector3Array()
	var center := Vector3.ZERO
	for i in uv.size():
		if absf(uv[i].y-v)<.001:
			row.append(points[i])
			center += points[i]
	if row.size()!=65: return -1.
	center /= row.size()
	var radius := 0.
	for p in row: radius += center.distance_to(p)
	return radius/row.size()


func _run() -> void:
	var actor := Dealer.new()
	root.add_child(actor)
	actor.position = Vector3(0,1.02,-2.91)
	actor.scale = Vector3(1.52*1.065,1.32,1.)
	if not actor.mount() or not actor.check_motion() or not actor.drape.keeper:
		push_error("Expected a complete B rig")
		quit(1)
		return
	var ink := ShaderMaterial.new()
	ink.shader = Shader.new()
	ink.shader.code = "shader_type spatial; uniform sampler2D portrait;"
	actor.reveal_head(ink)
	var rig := actor.rig
	var backing: MeshInstance3D = rig.get_node("Mantle")
	var skin := backing.skin
	var cloth := actor.drape
	var trim: MeshInstance3D = rig.get_node("KeeperRegalia")
	var cloak: MeshInstance3D = rig.get_node("ShoulderWrap")
	var bound := PackedInt32Array([0,0,0])
	var layers := PackedInt32Array([0,0,0,0])
	for piece: MeshInstance3D in [trim,cloak]:
		var data := piece.mesh.surface_get_arrays(0)
		var positions: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
		var markers: PackedVector2Array = data[Mesh.ARRAY_TEX_UV2] if piece==cloak else PackedVector2Array()
		var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
		for i in positions.size():
			var total := 0.
			for k in range(i*4,i*4+4):
				var w := weights[k]
				if w<=0.: continue
				total += w
				var bone := piece.skin.get_bind_bone(bones[k])
				var slot := cloth.chain_joints.find(bone)
				if piece==trim and (slot!=0 or w<.999 or positions[i].x>=0.):
					push_error("Seal slipped from the left shoulder")
					quit(1)
					return
				if piece==cloak and slot>=0 and w>=.999:
					bound[slot] += 1
			# Four normalized 16-bit weights can each lose one unit.
			if not positions[i].is_finite() or absf(total-1.)>4.0/65535.0:
				push_error("Invalid shoulder vertex or skin weights")
				quit(1)
				return
			if piece==cloak:
				var marker := markers[i]
				layers[roundi(marker.x)] += 1
	print("KEEPER_PELERINE leaves=",layers," supports=",bound)
	if layers.has(0) or bound.has(0) or skin.get_bind_bone(skin.get_bind_count()-1)!=cloth.joints[20]:
		push_error("Missing cloth layers or shoulder binding")
		quit(1)
		return
	var failures := 0
	var waist := _envelope(backing,.06,.38)
	var ribs := _envelope(backing,.83,1.05)
	var caps := Vector2(_envelope(rig.get_node("SleeveL"),1.19,1.40).x,
		_envelope(rig.get_node("SleeveR"),1.19,1.40).y)
	print("KEEPER_PROFILE waist=",waist," ribs=",ribs," caps=",caps)
	for side in 2:
		if waist[side]<.72 or waist[side]>.77 or ribs[side]-waist[side]<.13:
			failures += 1
		if ribs[side]<.88 or ribs[side]>.92 or caps[side]<1.22 or caps[side]>1.43:
			failures += 1
		var sleeve := rig.get_node("SleeveL" if side==0 else "SleeveR") as MeshInstance3D
		var elbow := _radius(sleeve,.174603)
		var cuff := _radius(sleeve,-.365079)
		print("KEEPER_SLEEVE ",sleeve.name," elbow=",elbow," cuff=",cuff)
		if not is_finite(elbow) or elbow<.270 or elbow>.288: failures += 1
		if not is_finite(cuff) or cuff<.202 or cuff>.209: failures += 1
	# These are shared-pose tests of the 24 story bindings. Prop geometry,
	# keyboard confirmation and receipts are exercised in the live takes.
	for story: String in actor.event_arms.WEIGHT:
		actor.event_arms.bind_story(story)
		if not actor.event_arms.clothed: failures += 1
		var compression := 0.
		for i in 12:
			var t := i/24.
			actor.pose(t,-1,0.)
			var palm := rig.get_bone_global_pose(actor.wrists[1]).origin
			actor.event_arms.solve(rig,actor.elbows,actor.wrists,actor.head,story,1.+t,t,0.,1./24.,Vector2(.23,.82),"knight")
			actor.finish_event_cloth()
			for load_pair: Vector2 in actor.event_arms.sleeve_load:
				if not load_pair.is_finite() or absf(load_pair.y)>.631: failures += 1
				compression = maxf(compression,load_pair.x)
			if actor.hood_last!=t or not cloth.gem.is_finite(): failures += 1
			if palm.distance_to(rig.get_bone_global_pose(actor.wrists[1]).origin)>.0001: failures += 1
			actor.event_arms.restore(rig)
		if compression<=.01:
			print("No velvet response in ",story)
			failures += 1
		actor.event_arms.bind_story("")
		if actor.event_arms.clothed: failures += 1
	print("KEEPER_BINDINGS ",actor.event_arms.WEIGHT.size()," FAILED ",failures)
	if actor.event_arms.WEIGHT.size()!=24: failures += 1
	for fps: int in [24,30,60,120]:
		var pull: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]
		var frame := Transform3D.IDENTITY
		cloth.advance(rig,frame,pull,-1.)
		var peak := 0.
		var lag_z := 0.
		var overshoot := 0.
		var free_edge := 0.
		var drift := 0.
		var anchor := Vector3.ZERO
		var lag := actor._velvet_step(1,-1.,anchor)
		var loose := 0.
		var split := 0.
		var late := 0.
		for tick in range(fps*3+1):
			var t := float(tick)/fps
			var reach := smoothstep(.1,.42,t)*(1.-smoothstep(.59,.98,t))
			pull[1] = Vector3(-.109,.158,.146)*reach
			pull[0] = Vector3(-.013,-.024,-.033)*reach
			frame.basis = Basis(Vector3.UP,-.13*reach)
			frame.origin = Vector3(-.076,.045,.02)*reach
			cloth.advance(rig,frame,pull,1./fps)
			anchor = Vector3(-.18,.29,.31)*reach
			lag = actor._velvet_step(1,t,anchor)
			if not lag.is_finite() or lag.length()>.1181: failures += 1
			if t<.42: lag_z = maxf(lag_z,-lag.z)
			if t>=.98: overshoot = maxf(overshoot,-lag.z)
			for j in cloth.COUNT:
				var travel := cloth.pos[j].distance_to(cloth.targets[j])
				if not is_finite(travel) or travel>.1491: failures += 1
				if cloth.mobility[j]==0.: drift = maxf(drift,travel)
				if j==29: free_edge = maxf(free_edge,travel)
			var delta: float = cloth._gem_anchor.distance_to(cloth._gem_pos)
			peak = maxf(peak,cloth.gem.length())
			loose = maxf(loose,delta)
			if t>=1.: late = maxf(late,delta)
			split = maxf(split,cloth.offset(cloth.pins[1]).y-cloth.offset(cloth.pins[0]).y)
			for side in 2:
				var pin := rig.get_bone_pose_position(cloth.chain_joints[side])
				if pin.distance_to(cloth.offset(cloth.pins[side]))>.00001: failures += 1
			if not cloth.gem.is_finite() or delta>.0921: failures += 1
		# A frozen frame, a backward seek and a gap start no new swing.
		var repeated := actor._velvet_step(1,3.,anchor)
		if lag.distance_to(repeated)>.00001 or lag.length()>.0001: failures += 1
		if lag_z<.018 or overshoot<.008 or drift>.00001 or free_edge<.02: failures += 1
		if not actor._velvet_step(1,0.,Vector3.BACK).is_zero_approx(): failures += 1
		if not actor._velvet_step(1,.4,Vector3.LEFT).is_zero_approx(): failures += 1
		if not actor._cloth_speed[1].is_zero_approx(): failures += 1
		print("KEEPER_VELVET fps=",fps," lag_z=",lag_z," return=",overshoot," hem=",free_edge," pin=",drift," rest=",lag.length())
		var settled := cloth._gem_speed.length()
		var same := cloth.gem
		cloth.advance(rig,frame,pull,0.)
		if same.distance_to(cloth.gem)>.00001: failures += 1
		pull[0] = Vector3(.075,.16,.07)
		cloth.advance(rig,frame,pull,.41)
		if not cloth._gem_speed.is_zero_approx() or cloth._gem_anchor!=cloth._gem_pos: failures += 1
		if peak<.03 or loose<.01 or split<.05 or late<.005 or settled>.001: failures += 1
		print("KEEPER_DROP fps=",fps," split=",split," lag=",loose," release=",late," settled=",settled)
	print("KEEPER_FAILURES ",failures)
	quit(1 if failures else 0)
