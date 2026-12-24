extends SceneTree
# Offline playback at independent time steps. No capture camera or save data.
func _initialize() -> void:
	call_deferred("_run")

# Reusable normalized dealer cues. Keep the original 12-second baseline.
const CUES = {
	"deal":[0.0,0.0], "lift":[0.0,0.0], "drum":[5.0,0.0],
	"stone":[8.55,0.0], "fury":[0.0,-1.0], "smirk":[0.0,1.0]
}

static func apply_cue(dealer, cue: String, t: float) -> void:
	var action := CUES.keys().find(cue)
	assert(action>=0)
	dealer.hands.deal(t-0.25 if cue=="deal" else -2.0,cue=="deal")
	dealer.idle_age = CUES[cue][0]+t
	dealer._hand_cue = CUES[cue][1]
	dealer._reaction_age = t
	dealer.pose(20+action*3+t,1 if cue=="lift" else -1,sin(t*PI*0.5) if cue=="lift" else 0.0,t*0.5)

func _run() -> void:
	var report := {}
	for rate: int in [30,60,120]:
		var dealer = preload("res://scripts/qa/dealer_body.gd").new()
		root.add_child(dealer)
		dealer.scale = Vector3(1.52*1.065,1.32,1)
		dealer.position = Vector3(0,1.02,-2.91)
		if not dealer.mount() or not dealer.check_motion():
			quit(2)
			return
		var rig: Skeleton3D = dealer.rig
		for i in 2:
			for link in [dealer.elbows[i],dealer.wrists[i]]:
				var offset := Vector3(0,-0.074,-0.10 if i==0 else 0.025)
				if link==dealer.wrists[i]:
					offset=Vector3(0,-0.169,-0.14 if i==0 else 0.035)
				rig.set_bone_pose_position(link,rig.get_bone_rest(link).origin+offset)
		var hand = dealer.hands
		var low := INF
		var step := 0.0
		var accel := 0.0
		var gap := INF
		var curl := 0.0
		for cue: String in CUES:
			var previous := PackedVector3Array()
			var velocity := PackedVector3Array()
			velocity.resize(8)
			for i in range(2*rate):
				var t := float(i)/rate
				apply_cue(dealer,cue,t)
				rig.force_update_all_bone_transforms()
				for joint in [dealer.chest,dealer.head,dealer.wrists[0],dealer.wrists[1]]:
					if not rig.get_bone_global_pose(joint).is_finite():
						quit(4)
						return
				var now := PackedVector3Array()
				for k in 8:
					var v: Vector3 = rig.to_global(rig.get_bone_global_pose(hand.tips[k])*hand.pads[k])
					if not v.is_finite():
						quit(3)
						return
					low=minf(low,v.y)
					curl=maxf(curl,rig.get_bone_pose_rotation(hand.middle[k]).get_angle())
					if k%4!=0:
						gap=minf(gap,now[k-1].distance_to(v))
					if i>0:
						var delta: Vector3=v-previous[k]
						step=maxf(step,delta.length())
						if i>1:
							accel=maxf(accel,(delta-velocity[k]).length()*rate*rate)
						velocity[k]=delta
					now.append(v)
				previous=now
		report[str(rate)]={"frames":rate*12,"lowest":low,"min_pad_distance":gap,
			"max_step":step,"peak_acceleration":accel,"max_curl":curl}
		dealer.free()
	print("DF5_MOTION ",JSON.stringify(report))
	quit()
