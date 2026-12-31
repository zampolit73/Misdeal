extends RefCounted
## Additive solve, after DealerBody's ordinary pose. All anchors in world space.
## Keep bone translations, ring seats, shoulder lengths and the seated root intact.
var body: Node3D
var rig: Skeleton3D
var fingers: RefCounted


# Indexed by the two on-screen hands. The action is still owned by each
# individual scene. These are poses for the material under the fingers.
enum Grip { BRACE, PINCH, HOOK, HANDLE, QUILL, PAPER }
const TASKS := {
	"whispering_well": [Grip.HANDLE, Grip.PINCH],
	"lost_purse": [Grip.HOOK, Grip.PINCH],
	"black_altar": [Grip.BRACE, Grip.PINCH],
	"chained_prisoner": [Grip.HANDLE, Grip.PINCH],
	"last_camp": [Grip.BRACE, Grip.HOOK],
	"moon_seal": [Grip.HOOK, Grip.PINCH],
	"echo_crypt": [Grip.HANDLE, Grip.HANDLE],
	"faceless_card": [Grip.PINCH, Grip.PINCH],
	"blood_ledger": [Grip.BRACE, Grip.QUILL],
	"broken_crown": [Grip.HOOK, Grip.HOOK],
	"ash_rest": [Grip.BRACE, Grip.PINCH],
	"jack": [Grip.BRACE, Grip.HOOK],
	"rattling_bridge": [Grip.HANDLE, Grip.HANDLE],
	"banner_seamstress": [Grip.BRACE, Grip.HOOK],
	"borrowed_boots": [Grip.PINCH, Grip.HOOK],
	"gravedigger_shop": [Grip.BRACE, Grip.HOOK],
	"candle_seller": [Grip.HANDLE, Grip.HOOK],
	"curse_forge": [Grip.BRACE, Grip.HANDLE],
	"bone_tax": [Grip.HOOK, Grip.HANDLE],
	"false_weights": [Grip.PINCH, Grip.HANDLE],
	"debtor_bones": [Grip.PINCH, Grip.PINCH],
	"wizard_tithe": [Grip.HOOK, Grip.HANDLE],
	"unsent_letters": [Grip.BRACE, Grip.PINCH],
	"last_signal": [Grip.HOOK, Grip.HOOK],
}
var story := ""
var choice := -1
var since_choice := -1.0
var pile_height: Array[float] = [0.,0.]
var carry_load := 0.0

const PICK_UP := 2.10
const SET_DOWN := 3.25
const MAX_LAG := .033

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


# Approach the work before the actual reach. Both sides prepare, including
# when the player has not decided yet. No clue about a hidden outcome.
# The ordinary dealer pose is rebuilt every tick. No history or delayed input.
func prepare(age: float, after: float, selected: int) -> void:
	choice = selected
	carry_load = 0.0
	since_choice = after
	for h in 2:
		var side := 2.0*h-1.0
		var ready := smoothstep(.19+.055*h,.82+.075*h,age)*(1.0-smoothstep(1.19,1.68,after))
		if ready<=0.0: continue
		var wrist := rig.get_bone_global_pose(body.wrists[h])
		var reach_in := .36 if story in ["broken_crown","whispering_well","echo_crypt"] else .46
		var offset := Vector3(-side*reach_in,.029,-.12-.09*h)*ready
		offset.y += .105*sin(PI*ready)
		var turn := Quaternion(Vector3.UP,-side*.19*ready)*wrist.basis.get_rotation_quaternion()
		_arm(h,wrist.origin+rig.global_transform.basis.inverse()*offset,turn.normalized(),.04*ready)


func _task(h: int) -> int:
	if carry_load>0.: return Grip.HANDLE
	if not TASKS.has(story): return Grip.HOOK
	if story=="blood_ledger" and choice==3: return Grip.HOOK
	if story=="jack" and h==1 and choice==2: return Grip.PINCH
	if story=="banner_seamstress" and choice==1: return Grip.HANDLE
	if story=="rattling_bridge" and choice>0 and h==1: return Grip.PINCH
	if story=="borrowed_boots" and choice!=0: return Grip.HOOK
	if story=="whispering_well" and since_choice<0.0: return Grip.HANDLE
	if story=="curse_forge" and choice==3: return Grip.BRACE
	return TASKS[story][h]


# Ease from the pinch to the rim while the hand is in the air.
# Choices that only use the cups start in the handle pose.
func _rim_weight(hand: int) -> float:
	if choice==0: return smoothstep(.366+.027*hand,.701,since_choice)
	if choice==2: return smoothstep(.653,.927,since_choice)
	return 1.


# The proximal joint lifts slightly to clear the page. For a pinch, fold
# the two distal links back towards the thumb instead of closing a flat fan.
func _fingers(hand: int, task: int, w: float, pressure: float, roll: float, side: float, blend := 1.0) -> void:
	var precision := task==Grip.QUILL or task==Grip.PINCH
	var broad := task==Grip.BRACE or task==Grip.PAPER
	var loaded := task==Grip.HANDLE
	var opening := sin(PI*w)
	for k in 4:
		var i := hand*4+k
		var late := float(k)/3.0
		var load := w if k==0 else smoothstep(.06*late,.77+.21*late,w)
		var curl := .49+.29*late+.41*pressure
		var base := -.23-.045*late
		var spread := side*(k-1.5)*(.057+.05*opening)
		if k==0:
			if precision:
				curl = (.94 if task==Grip.QUILL else .76)+.24*pressure
				base = .04+.065*pressure
				spread = -side*.158
			elif broad:
				curl = .10+.26*pressure
				base = -.022-.073*pressure
			else:
				curl = .41+.51*pressure
				base = -.068 if loaded else -.105
		elif broad:
			curl = .20+.18*late+.30*pressure
			base = -.16-.091*late-.062*roll
			if task==Grip.PAPER:
				curl += .32*roll+.08*late
				base -= .14*roll
		elif precision:
			curl += .14+.065*late
			base = -.109 if k==1 else -.069-.07*late
			spread *= .58
		elif loaded:
			curl += .17
			base = -.063-.085*late
			spread *= .43
		base -= opening*(.08+.13*late)
		_turn(body.digits[i],Quaternion(Vector3.UP,spread)*Quaternion(Vector3.RIGHT,base),load*blend)
		_turn(fingers.middle[i],Quaternion(Vector3.RIGHT,curl),load*blend)
		_turn(fingers.tips[i],Quaternion(Vector3.RIGHT,curl*(.62+.06*late)),load*blend)
	var thumb: int = fingers.thumbs[hand]
	var oppose := Quaternion(Vector3.UP,side*(.16+.45*pressure+.16*roll))*Quaternion(Vector3.RIGHT,-.17*pressure)
	if precision or loaded:
		var wrist := rig.get_bone_global_pose(body.wrists[hand])
		var target := wrist.affine_inverse()*rig.to_local(pad(hand))
		var axis: Vector3 = fingers.thumb_pads[hand]
		var direction := target-rig.get_bone_pose_position(thumb)
		var delta := Quaternion(axis.normalized(),direction.normalized())
		var limit := 1.12 if precision else .73
		oppose = Quaternion.IDENTITY.slerp(delta,minf(1.0,limit/maxf(delta.get_angle(),.001)))
	_turn(thumb,oppose,smoothstep(0.,.87,w)*blend)


func collecting(t: float) -> bool:
	return t>PICK_UP and t<SET_DOWN+MAX_LAG


# Both hands return to the handles after collecting the two loose cards.
# The well tips left, so its right hand is free first. The altar stays
# level. Keep both contacts through the solid part of the ash front.
func carry_away(hand: int, t: float, handle: Vector3, pressure: float, yaw: float, roll: float) -> float:
	var well := story=="whispering_well"
	var lag := MAX_LAG*(1-hand) if well else .021*hand
	var let_go := (2.88 if well else 2.82)+lag
	var ease := smoothstep(let_go,SET_DOWN+lag,t)
	var brace := smoothstep(PICK_UP+.025*hand,2.45,t)
	var grip := brace*(1.-ease)
	if grip<=0.: return 0.
	carry_load = maxf(carry_load,grip)
	# Blend towards the actual paper height, not the felt beneath it.
	if ease>0.: rest_on_paper(hand,pile_height[hand])
	# Relax the thumb before the palm opens. The paper solver still
	# controls the departing card and sets the floor on the way back.
	reach(hand,grip,handle,pressure*(1.-smoothstep(0.,.74,ease)),yaw,roll)
	return grip


# Signed axial roll on the working hand. Use the existing prop clock and
# release cues. The two throws have different start times, while the two
# handles on the well take weight together. Leave the coin pinch intact.
func _wrist_roll(hand: int, paper: bool, roll: float) -> float:
	var t := since_choice
	if paper:
		# The paper's arch vanishes at both grounded ends of the stroke.
		return .26*roll*roll
	match story:
		"candle_seller":
			if hand==0 or choice==3: return .085*smoothstep(.0,.33,t)
			var cross := smoothstep(.15,.47,t)*(1.-smoothstep(.70,1.055,t))
			var tip := smoothstep(.37,.59,t)*(1.-smoothstep(.65,.88,t))
			return -.095+.46*cross-.19*tip
		"debtor_bones":
			if choice==0:
				var throw_time := t-.027*hand
				var cock := smoothstep(.01,.23,throw_time)
				var flick := smoothstep(.22,.455,throw_time)
				var rim := smoothstep(.46,.74,throw_time)
				return -.12*cock+.52*flick-.31*rim
			if choice==2: return .18*smoothstep(.39,.71,t)*(1.-smoothstep(.72,.96,t))
			return .14*smoothstep(.16,.47,t)*(1.-smoothstep(.51,.95,t))
		"whispering_well":
			if carry_load>0.:
				var lift := smoothstep(2.36,2.88,t)
				return .12+.22*lift
			if hand==0:
				# Follow the crank through its descent and reversal.
				return .13+.29*clampf((roll-.76)/.20,-1.,1.)
	return 0.


func reach(hand: int, weight: float, aim: Vector3, close: float, yaw: float, roll := 0.0, paper := false) -> void:
	if weight<=0.0: return
	var side := hand*2.0-1.0
	var task := Grip.PAPER if paper else _task(hand)
	var pressure := clampf(close,0.,1.)
	var arc := sin(PI*weight)
	# The same solver deals and collects Tarot before and after the prop.
	var wrap := _rim_weight(hand) if not paper and story=="debtor_bones" else 0.
	if wrap>=1.: task = Grip.HANDLE
	_fingers(hand,task,weight,pressure,roll,side)
	if wrap>0. and wrap<1.:
		# Interpolate the finger rotations, not the index target.
		_fingers(hand,Grip.HANDLE,weight,pressure,roll,side,wrap)
	var wrist: int = body.wrists[hand]
	var prior := rig.get_bone_global_pose(wrist)
	var bank := .11+.09*roll
	var pitch := .087
	if task==Grip.QUILL:
		bank = .36
		pitch = .26
	elif task==Grip.PINCH:
		bank = lerpf(.225,.197+.067*pressure,wrap)
		pitch = lerpf(.17,.126,wrap)
	elif task==Grip.HANDLE:
		bank = .197+.067*pressure
		pitch = .126
	elif task==Grip.PAPER:
		bank = .049+.243*roll
		pitch = .054+.18*roll
	elif task==Grip.BRACE:
		bank = .042
		pitch = .06
	# Open the elbow first and roll through the wrist. The contact itself
	# is evaluated from the fitted index pad, even during a pen stroke.
	var angle := Quaternion(Vector3.UP,-side*yaw)*Quaternion(Vector3.RIGHT,pitch-.16*arc)*Quaternion(Vector3.BACK,side*bank)
	var relative := prior.affine_inverse()*rig.global_transform.affine_inverse()
	var fingertip := relative*pad(hand)
	var target := rig.to_local(aim)
	angle = _align(hand,target,fingertip,angle)
	var turn := prior.basis.get_rotation_quaternion().slerp(angle,weight).normalized()
	var goal := prior.origin.lerp(target-angle*fingertip,weight)
	goal += Vector3(side*.076,.051,-.087)*arc
	# Roll may put a neighbouring fingertip below the index. Clear the
	# actual fitted pads before solving, including the opposing thumb.
	var floor_y := rig.to_local(Vector3(0,1.108,0)).y
	for finger in 5:
		var offset := turn*(relative*pad(hand,finger))
		goal.y = maxf(goal.y,floor_y-offset.y)
	if body.event_arms.linked:
		var spin := side*weight*_wrist_roll(hand,paper,roll)
		if absf(spin)>.00001:
			# Rotate about the line through wrist and index. Neither end
			# translates. Limit rotation instead of raising a planted hand
			# when a second pad would graze the tabletop.
			var axis := fingertip.normalized()
			var fraction := 1.
			for finger in range(1,5):
				var pad_local := relative*pad(hand,finger)
				var before := goal.y+(turn*pad_local).y
				var limit := minf(floor_y,before)
				var height := goal.y+(turn*(Quaternion(axis,spin*fraction)*pad_local)).y
				if height<limit:
					var low := 0.
					var high := fraction
					for step in 9:
						var mid := .5*(low+high)
						if goal.y+(turn*(Quaternion(axis,spin*mid)*pad_local)).y<limit:
							high = mid
						else:
							low = mid
					fraction = low
			turn = (turn*Quaternion(axis,spin*fraction)).normalized()
	_arm(hand,goal,turn,weight*(.08+.12*arc))


# Long reaches: turn the palm towards the object before the elbow locks.
# The shoulder, wrist and index form a triangle. Only rotate the minimum
# arc needed to keep the wrist inside the arm's reach, with some slack.
func _align(h: int, point: Vector3, tip: Vector3, angle: Quaternion) -> Quaternion:
	var elbow: int = body.elbows[h]
	var upper := rig.get_bone_pose_position(elbow).length()
	var lower := rig.get_bone_pose_position(body.wrists[h]).length()
	var axis := point-rig.get_bone_global_pose(rig.get_bone_parent(elbow)).origin
	var distance := axis.length()
	var length := tip.length()
	var radius := upper+lower-.034
	if distance+length<=radius or distance*length<.00001: return angle
	var reach := (distance*distance+length*length-radius*radius)/(2.*distance*length)
	var forward := angle*tip
	var bend := forward.angle_to(axis)
	var trim := bend-acos(clampf(reach,-1.,1.))
	if trim<=-.09 or bend<.001: return angle
	# Continuous slope through the limit avoids a snap when the arm extends.
	if trim<.09: trim = (trim+.09)*(trim+.09)/.36
	var align := Quaternion(forward.normalized(),axis.normalized())
	return (Quaternion.IDENTITY.slerp(align,clampf(trim/bend,0.,1.))*angle).normalized()


# A collected stack stays on the table until the scene changes. Translate
# the relaxed palm to the top card without changing the finger rotations.
func rest_on_paper(hand: int, surface_y: float) -> void:
	var low := pad(hand).y
	for finger in range(1,5):
		low = minf(low,pad(hand,finger).y)
	if low>=surface_y: return
	var wrist := rig.get_bone_global_pose(body.wrists[hand])
	var rise := rig.global_transform.basis.inverse()*Vector3.UP*(surface_y-low)
	_arm(hand,wrist.origin+rise,wrist.basis.get_rotation_quaternion(),0.)


func _arm(hand: int, goal: Vector3, turn: Quaternion, flare: float) -> void:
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
	var outside := Vector3(2.0*hand-1.0,.35,-.15)
	var pole := (rig.get_bone_global_pose(elbow).origin-root+outside*flare).slide(axis)
	if pole.length_squared()<0.000001: pole = outside.slide(axis)
	pole = pole.normalized()
	var joint := root+axis*along+pole*bend
	var a := Quaternion(upper.normalized(),(joint-root).normalized())
	var b := Quaternion(lower.normalized(),(goal-joint).normalized())
	var parent := rig.get_bone_global_pose(rig.get_bone_parent(shoulder)).basis.get_rotation_quaternion()
	rig.set_bone_pose_rotation(shoulder,(parent.inverse()*a).normalized())
	rig.set_bone_pose_rotation(elbow,(a.inverse()*b).normalized())
	rig.set_bone_pose_rotation(wrist,(b.inverse()*turn).normalized())
