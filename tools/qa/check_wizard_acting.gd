extends SceneTree
## Independent of the video driver. Exercise the production actor at four
## refresh rates, including interruption half-way through the signet lift.
const Dealer := preload("res://scripts/qa/dealer_body.gd")

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for fps: int in [24,30,60,120]:
		if not _check(fps):
			push_error("Keeper timing, motion or contact at %d Hz" % fps)
			quit(1)
			return
	print("KEEPER_ACTING_PASS")
	quit()


func _check(fps: int) -> bool:
	var actor := Dealer.new()
	root.add_child(actor)
	if not actor.mount() or not actor.check_motion():
		return false
	var rig := actor.rig
	var rate := 1.0/fps
	rig.set_bone_pose_scale(actor.head,Vector3(0.96,1.035,1.11))
	for i in 2:
		var wrist := actor.wrists[i]
		var elbow := actor.elbows[i]
		rig.set_bone_pose_position(elbow,rig.get_bone_rest(elbow).origin+Vector3(0,-0.074,-0.10 if i==0 else 0.025))
		rig.set_bone_pose_position(wrist,rig.get_bone_rest(wrist).origin+Vector3(0,-0.169,-0.14 if i==0 else 0.035))
	actor.pose(0.0,-1,0.0)
	var left := rig.get_bone_global_pose(actor.wrists[0]).origin
	var rest := rig.get_bone_global_pose(actor.wrists[1]).origin
	var old := rest
	var peak := 0.0
	var drift := 0.0
	var contact := 0.0
	var back := 0.0
	var worst_speed := 0.0
	var eyes_at := -1.0
	var head_at := -1.0
	var dip := 0.0
	var recoil := 0.0
	var cue_roll := 0.0
	var smirk_peak := 0.0
	var arch_at_peak := 0.0
	var rest_error := 0.0
	var neck := 0.0
	var gaze := 0.0
	var acting := actor.acting
	for tick in range(11*fps):
		var t := tick*rate
		if tick==2*fps:
			actor.react_to("smirk")
		if tick==4*fps:
			actor.respond(-1.0)
		if tick==7*fps or tick==9*fps:
			actor.respond(1.0)
		var focus := 1 if t<1.5 else -1
		var choice := t>=9.7
		var p := clampf((t-9.7)/1.24,0.0,1.0) if choice else 1.0
		var turn := 0.17*float(focus>=0)
		neck = lerpf(neck,turn,1.0-exp(-5.5*rate))
		gaze = lerpf(gaze,turn,1.0-exp(-19.0*rate))
		actor.act(rate,focus>=0 or choice,focus>=0)
		acting.focus_on(focus,rate)
		actor.aim(neck,0.012*sin(t),gaze)
		actor.pose(t,1 if choice else -1,maxf(0.0,sin(p*PI)),p)
		# Measure the final lip controls, including any opposing pose
		# from the stage, and the actual arch of the skinned eyebrow.
		if t>=2.45 and t<2.91:
			var lift := actor.mouth_pose.y-actor.mouth_pose.x
			if lift>smirk_peak:
				smirk_peak = lift
				var high := actor.brows[1]
				var low := actor.brows[0]
				arch_at_peak = rig.get_bone_pose_position(high).y-rig.get_bone_rest(high).origin.y
				arch_at_peak -= rig.get_bone_pose_position(low).y-rig.get_bone_rest(low).origin.y
		if (t>=1.82 and t<2.0) or (t>=3.90 and t<4.0):
			rest_error = maxf(rest_error,acting.cheek.length())
		var at := rig.get_bone_global_pose(actor.wrists[1]).origin
		if not at.is_finite() or not actor.expression.is_finite() or not rig.get_bone_global_pose(actor.head).is_finite():
			return false
		contact = maxf(contact,actor.contact_residual)
		if not choice:
			drift = maxf(drift,rig.get_bone_global_pose(actor.wrists[0]).origin.distance_to(left))
		if t<1.5:
			if eyes_at<0.0 and acting.eye_return>0.50:
				eyes_at = t
			if head_at<0.0 and acting.head_return>0.50:
				head_at = t
		elif t<4.0:
			cue_roll = maxf(cue_roll,absf(acting.head.z))
		elif t<7.0:
			if t<4.56:
				recoil = minf(recoil,acting.head.y)
			if t>5.4:
				dip = maxf(dip,acting.head.y)
		elif t<9.0:
			peak = maxf(peak,at.y-rest.y)
		if (t>8.8 and t<9.0) or (choice and p>=0.18):
			back = maxf(back,at.distance_to(rest))
		worst_speed = maxf(worst_speed,at.distance_to(old)/rate)
		old = at
	# Duplicate sampling must not advance the score.
	var previous := rig.get_bone_global_pose(actor.head)
	actor.pose((11*fps-1)*rate,1,0.0,1.0)
	var repeat := rig.get_bone_global_pose(actor.head).origin.distance_to(previous.origin)
	actor.free()
	print("SMIRK_HZ ",fps," delta=",smirk_peak," brow=",arch_at_peak," rest=",rest_error)
	if smirk_peak<0.70 or arch_at_peak<0.024 or rest_error>0.01:
		return false
	print("ACTING_HZ ",fps," eye=",eyes_at," head=",head_at," roll=",cue_roll," recoil=",recoil," dip=",dip," lift=",peak," drift=",drift," return=",back," contact=",contact," speed=",worst_speed," repeat=",repeat)
	return eyes_at>0.5 and head_at-eyes_at>0.13 and head_at<1.29 and cue_roll>0.087 and recoil< -0.055 and dip>0.103 and peak>0.14 and peak<0.30 and drift<0.0001 and back<0.002 and contact<0.006 and worst_speed<2.3 and repeat<0.00001
