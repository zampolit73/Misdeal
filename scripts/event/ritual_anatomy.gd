extends RefCounted
## Final event pose. The seated actor has a non-uniform parent scale.
## Solve both links in table space and convert the pivots back to bone
## space. Keep the original wrist transform so rings, cards and prop
## attachments still match the pads that drove them this tick.

# Model units in the hall, equal for both arms. A little bend remains at
# the farthest card. The elbow stays outside, below the shoulder line.
const UPPER := 1.58
const FOREARM := 1.36
const FLARE := 0.56
const MIN_SPAN := 0.84
const MAX_SPAN := UPPER + FOREARM - 0.022

var _bones: Array[int] = []
var _positions: Array[Vector3] = []
var _rotations: Array[Quaternion] = []


# Restore the unmodified input before the next base animation, including
# frames which skip the event or return to the ordinary table.
func restore(rig: Skeleton3D) -> void:
	for k in _bones.size():
		# Avoid repeated transform decomposition. Tiny round-off errors
		# in scale would accumulate over a long decision screen.
		rig.set_bone_pose_position(_bones[k],_positions[k])
		rig.set_bone_pose_rotation(_bones[k],_rotations[k])
	_bones.clear()
	_positions.clear()
	_rotations.clear()


func solve(rig: Skeleton3D, elbows: Array[int], wrists: Array[int]) -> void:
	if not _bones.is_empty(): return
	for hand in 2:
		var elbow := elbows[hand]
		var wrist := wrists[hand]
		var shoulder := rig.get_bone_parent(elbow)
		for bone: int in [shoulder,elbow,wrist]:
			_bones.append(bone)
			_positions.append(rig.get_bone_pose_position(bone))
			_rotations.append(rig.get_bone_pose_rotation(bone))
		_fit(rig,shoulder,elbow,wrist,2.0*hand-1.0)


func _fit(rig: Skeleton3D, shoulder: int, elbow: int, wrist: int, side: float) -> void:
	var chest := rig.get_bone_global_pose(rig.get_bone_parent(shoulder))
	var root := rig.to_global(rig.get_bone_global_pose(shoulder).origin)
	var palm := rig.get_bone_global_pose(wrist)
	var end := rig.to_global(palm.origin)
	var span := end-root
	var d := span.length()
	var axis := span/d if d>0.00001 else Vector3.BACK
	# For a tight fold or a long reach, let the shoulder give slightly
	# instead of lengthening the forearm or displacing a gripping hand.
	var length := clampf(d,MIN_SPAN,MAX_SPAN)
	if length!=d:
		root = end-axis*length
		rig.set_bone_pose_position(shoulder,chest.affine_inverse()*rig.to_local(root))

	# Rotate one anatomical bend plane along the reach. Re-projecting the
	# previous elbow onto the plane can reverse it near a folded pose.
	var outside := Vector3(side*sin(FLARE),-cos(FLARE),0.0)
	var pole := Quaternion(Vector3.BACK,axis)*outside
	pole = pole.slide(axis).normalized()
	var along := (UPPER*UPPER-FOREARM*FOREARM+length*length)/(2.0*length)
	var height := sqrt(maxf(0.0,UPPER*UPPER-along*along))
	var joint := rig.to_local(root+along*axis+height*pole)
	var arm := joint-rig.to_local(root)
	var fore := palm.origin-joint
	var upper_bind := rig.get_bone_pose_position(elbow).normalized()
	var lower_bind := rig.get_bone_pose_position(wrist).normalized()
	var a := Quaternion(upper_bind,arm.normalized())
	var b := Quaternion(lower_bind,fore.normalized())
	rig.set_bone_pose_rotation(shoulder,(chest.basis.get_rotation_quaternion().inverse()*a).normalized())
	rig.set_bone_pose_position(elbow,a.inverse()*arm)
	rig.set_bone_pose_rotation(elbow,(a.inverse()*b).normalized())
	rig.set_bone_pose_position(wrist,b.inverse()*fore)
	rig.set_bone_pose_rotation(wrist,(b.inverse()*palm.basis.get_rotation_quaternion()).normalized())
