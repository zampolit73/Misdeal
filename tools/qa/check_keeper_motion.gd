extends SceneTree
## WIZARD 2.4 B. Exercise the real garment, including the two fasteners
## and the suspended stone. No rendered stage or campaign state required.
const Dealer := preload("res://scripts/qa/dealer_body.gd")


func _initialize() -> void:
	_run.call_deferred()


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
	var chain := trim.mesh.surface_get_arrays(0)
	var bound := PackedInt32Array([0,0,0])
	for k in chain[Mesh.ARRAY_BONES].size():
		var w: float = chain[Mesh.ARRAY_WEIGHTS][k]
		if w<.999: continue
		var joint := trim.skin.get_bind_bone(chain[Mesh.ARRAY_BONES][k])
		var slot := cloth.chain_joints.find(joint)
		if slot>=0: bound[slot] += 1
	if bound.has(0) or skin.get_bind_bone(skin.get_bind_count()-1)!=cloth.joints[20]:
		push_error("Missing trim or shoulder binding")
		quit(1)
		return
	var failures := 0
	# These are shared-pose tests of the 24 story bindings. Prop geometry,
	# keyboard confirmation and receipts are exercised in the live takes.
	for story: String in actor.event_arms.WEIGHT:
		actor.event_arms.bind_story(story)
		if not actor.event_arms.clothed: failures += 1
		for i in 12:
			var t := i/24.
			actor.pose(t,-1,0.)
			var palm := rig.get_bone_global_pose(actor.wrists[1]).origin
			actor.event_arms.solve(rig,actor.elbows,actor.wrists,actor.head,story,1.+t,t,0.,1./24.,Vector2(.23,.82),"knight")
			actor.finish_event_cloth()
			if actor.hood_last!=t or not cloth.gem.is_finite(): failures += 1
			if palm.distance_to(rig.get_bone_global_pose(actor.wrists[1]).origin)>.0001: failures += 1
			actor.event_arms.restore(rig)
		actor.event_arms.bind_story("")
		if actor.event_arms.clothed: failures += 1
	print("KEEPER_BINDINGS ",actor.event_arms.WEIGHT.size()," FAILED ",failures)
	if actor.event_arms.WEIGHT.size()!=24: failures += 1
	for fps: int in [24,30,60,120]:
		var pull: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]
		var frame := Transform3D.IDENTITY
		cloth.advance(rig,frame,pull,-1.)
		var peak := 0.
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
			var delta: float = cloth._gem_anchor.distance_to(cloth._gem_pos)
			peak = maxf(peak,cloth.gem.length())
			loose = maxf(loose,delta)
			if t>=1.: late = maxf(late,delta)
			split = maxf(split,cloth.offset(cloth.pins[1]).y-cloth.offset(cloth.pins[0]).y)
			for side in 2:
				var pin := rig.get_bone_pose_position(cloth.chain_joints[side])
				if pin.distance_to(cloth.offset(cloth.pins[side]))>.00001: failures += 1
			if not cloth.gem.is_finite() or delta>.0921: failures += 1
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
