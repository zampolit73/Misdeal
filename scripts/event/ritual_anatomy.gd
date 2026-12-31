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

# Signed weight at the first contact and at the transfer, then effort.
# Negative is screen left. Small tools are worked from the wrist. The
# balanced props press down on both shoulders instead of alternating.
const WEIGHT := {
	"whispering_well": Vector3(-.70,.61,.62),
	"lost_purse": Vector3(-.42,.52,.66),
	"black_altar": Vector3(-.74,-.32,.80),
	"chained_prisoner": Vector3(.18,-.46,.81),
	"last_camp": Vector3(-.51,.31,.83),
	"moon_seal": Vector3(-.25,.73,.87),
	"echo_crypt": Vector3(.0,.0,.88),
	"faceless_card": Vector3(-.12,.34,.68),
	"blood_ledger": Vector3(.78,.35,.96),
	"broken_crown": Vector3(.06,-.14,.81),
	"ash_rest": Vector3(-.65,.25,.76),
	"jack": Vector3(-.62,.71,.78),
	"rattling_bridge": Vector3(.69,-.39,.85),
	"banner_seamstress": Vector3(-.26,.78,.68),
	"borrowed_boots": Vector3(-.35,.44,.35),
	"gravedigger_shop": Vector3(-.34,.93,.59),
	"candle_seller": Vector3(.31,-.18,.53),
	"curse_forge": Vector3(.83,-.48,.73),
	"bone_tax": Vector3(.08,.48,.78),
	"false_weights": Vector3(-.65,.29,.68),
	"debtor_bones": Vector3(-.21,.29,.48),
	"wizard_tithe": Vector3(.32,-.47,.57),
	"unsent_letters": Vector3(-.43,.93,.79),
	"last_signal": Vector3(-.24,.99,.73),
}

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


func _save(rig: Skeleton3D, bone: int) -> void:
	_bones.append(bone)
	_positions.append(rig.get_bone_pose_position(bone))
	_rotations.append(rig.get_bone_pose_rotation(bone))


# Work from the prop clock. Waiting for a choice must not play an outcome
# or accumulate a drift. The torso settles first and releases last.
func _load(rig: Skeleton3D, elbows: Array[int], palms: Array[Transform3D],
		head: int, story: String, age: float, after: float, carry: float) -> void:
	var cue: Vector3 = WEIGHT[story]
	var settle := smoothstep(.12,.96,age)
	var attack := smoothstep(.0,.34,after)
	var pass_over := smoothstep(.36,.96,after)
	var follow := 1.0-smoothstep(.99,1.67,after)
	var load_amount := (.22*settle+.78*attack)*follow + carry
	if load_amount<=0.: return
	var chest := rig.get_bone_parent(rig.get_bone_parent(elbows[0]))
	_save(rig,chest)
	_save(rig,head)
	var lean := cue.z*load_amount
	var side := lerpf(cue.x,cue.y,pass_over)*load_amount
	var press := lean*(1.0-.34*pass_over)
	if carry>0.:
		# Brace forward, then draw the load back with the shoulders.
		# A level altar has no twist. The well travels to screen left.
		var lift := smoothstep(2.45,3.10,after)
		side = -.21*lift*carry if story=="whispering_well" else 0.
		press = lean*lerpf(.87,-.28,lift)
	var pitch := .155*press
	var twist := -.148*side
	var bank := -.082*side
	var turn := Quaternion(Vector3.UP,twist)*Quaternion(Vector3.BACK,bank)*Quaternion(Vector3.RIGHT,pitch)
	rig.set_bone_pose_position(chest,rig.get_bone_pose_position(chest)+Vector3(.106*side,-.061*press,.045*lean))
	rig.set_bone_pose_rotation(chest,(turn*rig.get_bone_pose_rotation(chest)).normalized())
	# Keep watching the work as the breastbone turns under the hood.
	var counter := Quaternion.IDENTITY.slerp(turn.inverse(),.51)
	rig.set_bone_pose_rotation(head,(counter*rig.get_bone_pose_rotation(head)).normalized())

	for hand in 2:
		var shoulder := rig.get_bone_parent(elbows[hand])
		var sign_x := 2.0*hand-1.
		var hand_pos := rig.to_global(palms[hand].origin)
		var pivot := rig.to_global(rig.get_bone_global_pose(shoulder).origin)
		var span := hand_pos-pivot
		# The clavicle raises with a lifted hand and slides forward on
		# a reach. Retract it for a close grip so the cuff clears the chest.
		var up := smoothstep(-1.56,-.12,span.y)
		var forward := smoothstep(.77,1.96,span.z)
		var drive := load_amount*(.51+.49*up)+.23*sign_x*side
		var slide := Vector3(.038*clampf(span.x,-1.,1.),.112*up-.024,.123*forward-.051)
		rig.set_bone_pose_position(shoulder,rig.get_bone_pose_position(shoulder)+slide*drive)


func solve(rig: Skeleton3D, elbows: Array[int], wrists: Array[int], head := -1,
		story := "", age := 0., after := -1., carry := 0.) -> void:
	if not _bones.is_empty(): return
	# Cache both grips before moving their shared parent.
	var palms: Array[Transform3D] = []
	for hand in 2:
		var elbow := elbows[hand]
		palms.append(rig.get_bone_global_pose(wrists[hand]))
		_save(rig,rig.get_bone_parent(elbow))
		_save(rig,elbow)
		_save(rig,wrists[hand])
	if head>=0 and WEIGHT.has(story):
		_load(rig,elbows,palms,head,story,age,after,carry)
	for hand in 2:
		var elbow := elbows[hand]
		var flare := FLARE
		if story=="borrowed_boots" and hand==1:
			# Open the elbow as the tall pair appears. The hanging sleeve
			# needs room above the cuff even when the fingers are clear.
			var ready := smoothstep(.32,.93,age)*(1.-smoothstep(1.21,1.68,after))
			var lift := smoothstep(0.,.321,after)*(1.-smoothstep(.941,1.295,after))
			flare += .33*ready+.61*lift
		_fit(rig,rig.get_bone_parent(elbow),elbow,wrists[hand],2.0*hand-1.0,palms[hand],flare)


func _fit(rig: Skeleton3D, shoulder: int, elbow: int, wrist: int, side: float, palm: Transform3D, flare: float) -> void:
	var chest := rig.get_bone_global_pose(rig.get_bone_parent(shoulder))
	var root := rig.to_global(rig.get_bone_global_pose(shoulder).origin)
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
	var outside := Vector3(side*sin(flare),-cos(flare),0.0)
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
