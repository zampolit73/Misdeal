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


# The pilot has authored prop cues. Other stories keep their existing
# blocking, but B can now dress either kind of pose after the final IK.
var keeper := false
var clothed := false
var linked := false
# Normalized elbow compression and the signed share of forearm rotation.
var sleeve_load: Array[Vector2] = [Vector2.ZERO,Vector2.ZERO]
var _well_time := 0.
var _weight := Vector3.ZERO
var _look := Vector2.ZERO
var _slides: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]


func bind_story(story: String) -> void:
	linked = story in ["candle_seller","debtor_bones","whispering_well"]
	_well_time = 0.
	clothed = linked or (keeper and not story.is_empty())
	_weight = Vector3.ZERO
	_look = Vector2.ZERO
	_slides.fill(Vector3.ZERO)
	sleeve_load.fill(Vector2.ZERO)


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
		head: int, story: String, age: float, after: float, carry: float, action: String) -> void:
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
	# Make room between the brooch and the tie as the pair rises.
	# Leave both wrist targets and the ordinary deal untouched.
	var pitch := .155*press
	if keeper and story=="borrowed_boots" and action=="repair":
		var ease := smoothstep(.028,.384,after)*(1.-smoothstep(.744,1.18,after))
		pitch -= .167*ease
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


# A single seated reach. Work from both final wrist goals in the
# unmodified skeleton. The free shoulder counterbalances a long reach.
# A choice can interrupt a deal at any point: ease the body only, never
# filter the card anchors, handle positions or button clocks.
func _support(rig: Skeleton3D, elbows: Array[int], palms: Array[Transform3D], head: int,
		story: String, age: float, after: float, carry: float, dt: float,
		cards: Vector2, action: String) -> void:
	var chest := rig.get_bone_parent(rig.get_bone_parent(elbows[0]))
	_save(rig,chest)
	_save(rig,head)
	var ready := smoothstep(.07,.67,age)*(1.-smoothstep(.03,.34,after))
	var work := smoothstep(0.,.20,after)*(1.-smoothstep(.94,1.34,after))
	var effort := Vector2.ONE*(.26*ready+.69*work)
	var lead := 0.
	var pull := 0.
	var brace := 0.
	var lift := Vector2.ZERO
	match story:
		"candle_seller":
			if action in ["knight","ranger","mage"]:
				# The right arm crosses the sternum while the left braces the tray.
				var cross := smoothstep(.11,.45,after)*(1.-smoothstep(.64,1.03,after))
				lead = cross*(.46 if action=="mage" else .86)
				effort.y += .29*cross
				lift.y = .68*cross
		"debtor_bones":
			if action.begins_with("gamble"):
				for h in 2:
					var t := after-.027*h
					lift[h] = smoothstep(.19,.41,t)*(1.-smoothstep(.44,.74,t))
				pull = .53*(lift.x+lift.y)
			elif action=="break":
				effort += Vector2.ONE*.29*smoothstep(.34,.6,after)*(1.-smoothstep(.63,.92,after))
		"whispering_well":
			var place := smoothstep(.03,.29,age)*(1.-smoothstep(.64,.99,age))
			var wind := smoothstep(.85,1.24,age)*(1.-smoothstep(1.04,1.37,after))
			effort = Vector2(.80,.80)*place+Vector2(.48,.13)*wind+Vector2(.25,.42)*work
			lead = -.35*wind
			effort += Vector2.ONE*carry
			if keeper:
				# Sink into the handles before taking their weight. Initiate
				# the lift at the clavicles, ahead of the travelling mass.
				brace = smoothstep(2.03,2.30,after)*(1.-smoothstep(2.30,2.59,after))
				pull = smoothstep(2.27,2.75,after)*carry
			else:
				pull = smoothstep(2.37,2.87,after)*carry
			lift = Vector2.ONE*pull
	for h in 2:
		effort[h] = clampf(maxf(effort[h],cards[h]),0.,1.)
	var forward := maxf(effort.x,effort.y)
	var turn := clampf(.77*(effort.y-effort.x)+lead,-1.,1.)
	var sway := .0
	var focus := .0
	var blend := 1.-exp(-14.*maxf(dt,0.))
	for h in 2:
		var shoulder := rig.get_bone_parent(elbows[h])
		var sign_x := 2.*h-1.
		var span := palms[h].origin-rig.get_bone_global_rest(shoulder).origin
		var across := clampf(-sign_x*span.x,-1.,1.)
		var high := smoothstep(-1.17,-.22,span.y)
		var reach := smoothstep(.74,2.18,span.z)
		var slide := Vector3(-sign_x*(.049*across+.044*reach),.111*high-.043,.055+.123*reach)
		slide.y += .079*lift[h]
		slide.z -= .115*lift[h]
		var goal := slide*effort[h]
		if keeper:
			# Protract the working shoulder on a cross-body reach, rotate
			# upward with the arm and let the off side brace the sternum.
			var onto := sign_x*turn
			var active := maxf(0.,onto)
			var retract := maxf(0.,-onto)
			var drive := effort[h]*(.65*reach+.35*high)
			goal.x -= sign_x*(.072*active+.035*drive*across-.032*lift[h])
			goal.y += .083*active-.053*retract+.048*drive+.071*lift[h]-.081*brace
			goal.z += .059*active-.046*retract-.060*lift[h]+.025*brace
			goal = goal.limit_length(.263)
		_slides[h] = _slides[h].lerp(goal,blend)
		rig.set_bone_pose_position(shoulder,rig.get_bone_pose_position(shoulder)+_slides[h])
		focus += clampf(palms[h].origin.x,-1.,1.)*effort[h]
		sway += sign_x*(.44+.43*reach-.24*across)*effort[h]
	# Pitch over the edge of the table from the low chest pivot. Recoil on
	# release and lift the weight through both shoulders on the way back.
	if story=="whispering_well": sway -= .47*pull
	if story=="candle_seller": sway -= .42*lead
	var press := forward-(1.15 if story=="whispering_well" else .59)*pull
	# Leave depth for the snuffer in front of the embroidered collar.
	if story=="candle_seller": press -= .51*lead
	_weight = _weight.lerp(Vector3(clampf(sway,-1.,1.),press,turn),blend)
	var twist := -.161*_weight.z
	var bank := -.063*_weight.x+.043*_weight.z
	if keeper:
		twist *= 1.22
		bank += .042*_weight.z
	var pitch := .152*_weight.y
	var clearance := 0.
	if keeper and story=="whispering_well":
		# Sit back while the tall winch is approaching. The hands stay
		# at the measured handles, the beard and collar behind the drum.
		_well_time += maxf(dt,0.)
		# A slight preparation during the deal preserves elbow flexion.
		# Give the winch its full depth as it materialises and both
		# palms leave the felt, then unload as the spindle turns to ash.
		var ready_depth := .094*smoothstep(1.10,1.70,_well_time)
		var rise := smoothstep(0.,.405,age)
		var held := 1.-smoothstep(2.84,3.46,after)
		var arrival := .093*(1.-smoothstep(.34,.83,age))
		var departure := .136*smoothstep(2.45,2.91,after)
		clearance = held*(ready_depth+(.536+arrival)*rise+departure)
		pitch *= 1.-.53*held*maxf(rise,smoothstep(1.1,2.13,_well_time))
	var rotation := Quaternion(Vector3.UP,twist)*Quaternion(Vector3.BACK,bank)*Quaternion(Vector3.RIGHT,pitch)
	var travel := Vector3(.139*_weight.x,-.080*_weight.y,.105*_weight.y)
	if keeper:
		travel.x *= 1.34
		travel.y -= .024*_weight.y
		travel.z -= clearance
	rig.set_bone_pose_position(chest,rig.get_bone_pose_position(chest)+travel)
	rig.set_bone_pose_rotation(chest,(rotation*rig.get_bone_pose_rotation(chest)).normalized())
	# Look down towards the working hand. Keep the opening on the skull,
	# let the cloth guides follow it in the final garment step.
	_look = _look.lerp(Vector2(.100*clampf(focus,-1.,1.),.066*forward),1.-exp(-10.*maxf(dt,0.)))
	var look := Quaternion(Vector3.UP,_look.x)*Quaternion(Vector3.RIGHT,_look.y)
	var counter := Quaternion.IDENTITY.slerp(rotation.inverse(),.57)
	rig.set_bone_pose_rotation(head,(counter*look*rig.get_bone_pose_rotation(head)).normalized())


func solve(rig: Skeleton3D, elbows: Array[int], wrists: Array[int], head := -1,
		story := "", age := 0., after := -1., carry := 0.,
		dt := 0., cards := Vector2.ZERO, action := "") -> void:
	if not _bones.is_empty(): return
	# Cache both grips before moving their shared parent.
	var palms: Array[Transform3D] = []
	for hand in 2:
		var elbow := elbows[hand]
		palms.append(rig.get_bone_global_pose(wrists[hand]))
		_save(rig,rig.get_bone_parent(elbow))
		_save(rig,elbow)
		_save(rig,wrists[hand])
	if linked and head>=0:
		_support(rig,elbows,palms,head,story,age,after,carry,dt,cards,action)
	elif head>=0 and WEIGHT.has(story):
		_load(rig,elbows,palms,head,story,age,after,carry,action)
		if keeper and clothed:
			# Read both planted goals before changing the upper arms.
			# A high or crossing wrist takes up the seam on its own side.
			for h in 2:
				var base := rig.get_bone_parent(elbows[h])
				var span := palms[h].origin-rig.get_bone_global_pose(base).origin
				var side := 2.*h-1.
				var raised := smoothstep(-1.03,-.20,span.y)
				var across := smoothstep(-.40,.64,-side*span.x)
				var reach := smoothstep(1.38,2.29,span.z)
				var extra := Vector3(-side*(.051*across+.025*reach),
					.081*raised+.046*across,.077*reach+.037*across)
				_slides[h] = _slides[h].lerp(extra,1.-exp(-14.*maxf(dt,0.)))
				rig.set_bone_pose_position(base,rig.get_bone_pose_position(base)+_slides[h])
	for hand in 2:
		var elbow := elbows[hand]
		var flare := FLARE
		if linked and story=="candle_seller" and hand==1 and action in ["knight","ranger","mage"]:
			# Open the elbow as the snuffer traverses the chest. The wrist
			# stays planted on the handle while the taper burns down.
			var sweep := smoothstep(.14,.69,after)*(1.-smoothstep(.71,1.16,after))
			flare += sweep*(.54 if action=="knight" else (.31 if action=="ranger" else .15))
		if story=="borrowed_boots" and hand==1:
			# Open the elbow as the tall pair appears. The hanging sleeve
			# needs room above the cuff even when the fingers are clear.
			var ready := smoothstep(.32,.93,age)*(1.-smoothstep(1.21,1.68,after))
			var lift := smoothstep(0.,.321,after)*(1.-smoothstep(.941,1.295,after))
			flare += .33*ready+.61*lift
		_fit(rig,rig.get_bone_parent(elbow),elbow,wrists[hand],hand,palms[hand],flare,dt)


func _fit(rig: Skeleton3D, shoulder: int, elbow: int, wrist: int, hand: int, palm: Transform3D, flare: float, dt: float) -> void:
	var side := 2.*hand-1.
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
	if clothed:
		# Every dressed pose compresses the velvet, including stories
		# without authored torso cues. The sine stays continuous at q/-q.
		var delta := b.inverse()*palm.basis.get_rotation_quaternion()
		var axial := 2.*delta.w*Vector3(delta.x,delta.y,delta.z).dot(lower_bind)
		var flex := (rig.to_global(joint)-root).angle_to(end-rig.to_global(joint))
		var target := Vector2(smoothstep(.74,2.45,flex),.63*axial)
		sleeve_load[hand] = sleeve_load[hand].lerp(target,1.-exp(-22.*maxf(0.,dt)))
		# Keep physical forearm rotation exclusive to the three linked
		# performances. Elsewhere only the material follows the wrist.
		if linked:
			b = (b*Quaternion(lower_bind,sleeve_load[hand].y)).normalized()
	rig.set_bone_pose_rotation(shoulder,(chest.basis.get_rotation_quaternion().inverse()*a).normalized())
	rig.set_bone_pose_position(elbow,a.inverse()*arm)
	rig.set_bone_pose_rotation(elbow,(a.inverse()*b).normalized())
	rig.set_bone_pose_position(wrist,b.inverse()*fore)
	rig.set_bone_pose_rotation(wrist,(b.inverse()*palm.basis.get_rotation_quaternion()).normalized())
