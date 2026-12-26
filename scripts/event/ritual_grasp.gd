extends RefCounted
## Additive solve, after DealerBody's ordinary pose. All anchors in world space.
## Keep bone translations, ring seats, shoulder lengths and the seated root intact.
var body: Node3D
var rig: Skeleton3D
var fingers: RefCounted

func _init(dealer: Node3D) -> void:
	body = dealer
	rig = dealer.rig
	fingers = dealer.hands


func pad(hand: int, finger := 0) -> Vector3:
	var i := 4*hand+finger
	if finger == 4:
		return rig.to_global(rig.get_bone_global_pose(fingers.thumbs[hand])*fingers.thumb_pads[hand])
	return rig.to_global(rig.get_bone_global_pose(fingers.tips[i])*fingers.pads[i])


func pinch(hand: int) -> Vector3:
	return pad(hand).lerp(pad(hand,4),0.48)


func _turn(bone: int, rotation: Quaternion, weight: float) -> void:
	var from := rig.get_bone_pose_rotation(bone)
	rig.set_bone_pose_rotation(bone,from.slerp(rotation,weight).normalized())


func reach(hand: int, weight: float, aim: Vector3, close: float, yaw: float, roll := 0.0) -> void:
	if weight <= 0.0:
		return
	var side := hand*2.0-1.0
	for k in 4:
		var i := hand*4+k
		var curl := 0.08+close*0.69 if k==0 else 0.35+0.055*k+0.51*close
		# Give the trailing fingers clearance over the rolling stock.
		if k>0:
			curl += roll*(0.14-0.045*k)
			# Stagger closure on approach and release without moving the index anchor.
			curl *= 0.79+0.21*smoothstep(k*0.064,0.83,weight)
			curl += 0.062*sin(PI*weight)*k/3.0
		var lift := roll*0.084*k+curl*0.52+(0.055 if k>0 else 0.0)
		var fan := side*((0.038-close*0.13) if k==0 else (k-2.0)*0.043)
		_turn(body.digits[i],Quaternion(Vector3.UP,fan)*Quaternion(Vector3.RIGHT,-lift),weight)
		_turn(fingers.middle[i],Quaternion(Vector3.RIGHT,curl),weight)
		_turn(fingers.tips[i],Quaternion(Vector3.RIGHT,curl*(0.55+0.024*k)),weight)
	_turn(fingers.thumbs[hand],Quaternion(Vector3.UP,side*(0.68*close+0.12*roll+0.064*roll*sin(PI*weight)))*Quaternion(Vector3.RIGHT,-0.23*close-0.17*roll),weight)
	var wrist: int = body.wrists[hand]
	var prior := rig.get_bone_global_pose(wrist)
	var angle := Quaternion(Vector3.UP,-side*yaw)*Quaternion(Vector3.BACK,-side*(0.09*close+0.095*roll))
	var turn := prior.basis.get_rotation_quaternion().slerp(angle,weight).normalized()
	var relative := prior.affine_inverse()*rig.global_transform.affine_inverse()
	var goal := prior.origin.lerp(rig.to_local(aim)-angle*(relative*pad(hand)),weight)
	# Roll may put a neighbouring fingertip below the index. Clear the
	# actual fitted pads before solving, including the opposing thumb.
	var floor_y := rig.to_local(Vector3(0,1.108,0)).y
	for finger in 5:
		var offset := turn*(relative*pad(hand,finger))
		goal.y = maxf(goal.y,floor_y-offset.y)
	_arm(hand,goal,turn)


func _arm(hand: int, goal: Vector3, turn: Quaternion) -> void:
	var elbow: int = body.elbows[hand]
	var wrist: int = body.wrists[hand]
	var shoulder := rig.get_bone_parent(elbow)
	var upper := rig.get_bone_pose_position(elbow)
	var lower := rig.get_bone_pose_position(wrist)
	var root := rig.get_bone_global_pose(shoulder).origin
	var axis := (goal-root).normalized()
	var distance := clampf(goal.distance_to(root),absf(upper.length()-lower.length())+0.001,upper.length()+lower.length()-0.001)
	goal = root+axis*distance
	var along := (upper.length_squared()-lower.length_squared()+distance*distance)/(2.0*distance)
	var bend := sqrt(maxf(0.0,upper.length_squared()-along*along))
	var pole := (rig.get_bone_global_pose(elbow).origin-root).slide(axis).normalized()
	var joint := root+axis*along+pole*bend
	var a := Quaternion(upper.normalized(),(joint-root).normalized())
	var b := Quaternion(lower.normalized(),(goal-joint).normalized())
	var parent := rig.get_bone_global_pose(rig.get_bone_parent(shoulder)).basis.get_rotation_quaternion()
	rig.set_bone_pose_rotation(shoulder,(parent.inverse()*a).normalized())
	rig.set_bone_pose_rotation(elbow,(a.inverse()*b).normalized())
	rig.set_bone_pose_rotation(wrist,(b.inverse()*turn).normalized())
