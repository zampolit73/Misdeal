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
	rig.set_bone_pose_scale(b.head,Vector3(0.96,1.035,1.11))
	for i in range(2):
		rig.set_bone_pose_position(b.elbows[i],rig.get_bone_rest(b.elbows[i]).origin+Vector3(0,-0.074,-0.10 if i == 0 else 0.025))
		rig.set_bone_pose_position(b.wrists[i],rig.get_bone_rest(b.wrists[i]).origin+Vector3(0,-0.169,-0.14 if i == 0 else 0.035))
	b.pose(0.0,-1,0.0)
	var planted := [rig.get_bone_global_pose(b.wrists[0]),rig.get_bone_global_pose(b.wrists[1])]
	for fps: int in [24,30,60,120]:
		b.hood_last = -INF
		var drift := 0.0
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
		if drift>0.0001 or residual>0.006 or travel<0.01 or sep<0.01:
			quit(1)
			return
	quit(0)
