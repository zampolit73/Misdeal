extends RefCounted
## Display only. The outcome is the one already saved by FinalFiveEvents.
const KIT := preload("res://scripts/event/boots_kit.gd")
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const ASH := preload("res://scripts/event/well_ash.gd")
const BASE := Vector3(0,1.142,-1.806)
var host: Node3D
var hands: GRASP
var scene: Node3D
var kit: KIT
var ash: ASH
var shadows: Array[MeshInstance3D] = []
var lowest := INF
var peak := 0.
var outcome := ""
var contact := 0.
var samples := [0,0]
var grip_error := [0.,0.]
var targets := [Vector3.ZERO,Vector3.ZERO]
var holding := [false,false]
var cues := {}

func _init(parent: Node3D, grip: GRASP, stage: Node3D, light: Node3D, heavy: Node3D) -> void:
	host = parent
	hands = grip
	scene = stage
	host.add_child(scene)
	scene.position = BASE
	kit = KIT.new(host,stage,light,heavy)
	ash = ASH.new(host,scene)
	for k in 2:
		shadows.append(CRAFT.pool(host,BASE,Vector2(2.26,1.63)))

func _cue(key: String, clip: String, db: float, pitch: float) -> void:
	if cues.has(key): return
	cues[key] = true
	var sound := host.get_node_or_null("/root/SoundDirector")
	if sound!=null: sound.play_scene_cue(host,clip,db,pitch)

func _reach(h: int, goal: Vector3, t: float, start:=.192, release:=1.053, curl:=.421, purse:=false) -> void:
	var approach := start if h==1 else .177
	var withdraw := .252 if purse else (.24 if h==1 else .177)
	var w := smoothstep(start-approach,start,t)*(1.-smoothstep(release,release+withdraw,t))
	if w<=0.: return
	var arc: Vector3
	if purse:
		# reach() multiplies the offset by w. Round the toe side of the
		# shaft with w*(1-w), so the pad joins the rising purse from below.
		arc = Vector3(.24,1.33,1.20)*(1.-w)
	elif h==1:
		# For the tall pair cross the cuff from above on the way to the tie.
		arc = Vector3(.78,1.41,1.36)*(1.-w)
	else:
		arc = Vector3(-.673,.686,0.)*sin(w*PI)
	hands.reach(h,w,goal+arc,curl,.89,.213)
	if w>.999:
		targets[h] = goal
		holding[h] = true
		contact = maxf(contact,1.-smoothstep(.019,.081,hands.pad(h).distance_to(goal)))

# Measured after both the prop and Tarot poses have been applied.
func trace() -> void:
	for h in 2:
		if holding[h]:
			grip_error[h] = maxf(grip_error[h],hands.pad(h).distance_to(targets[h]))
			samples[h] += 1

# Both heels and hobnails are sampled in pair space. Roll the pair
# about the lowest point and add the lift after compensating that roll.
func _pose(k: int, offset: Vector3, pitch: float, turn: float, tension: float, fill: float) -> void:
	var pair := kit.pairs[k]
	var side := 2.*k-1.
	pair.rotation = Vector3(pitch,turn,0.)
	var bottom := INF
	for point in kit.soles[k]:
		bottom = minf(bottom,(pair.basis*point).y)
	# Set the tall pair back so the resting thumb clears its steel toe.
	pair.position = Vector3(side*1.205,-bottom,-.213-.18*k)+offset
	lowest = minf(lowest,pair.position.y+bottom)
	kit.ties[k].scale.y = 1.+tension
	shadows[k].position = BASE+Vector3(pair.position.x,.001+.001*k,pair.position.z+.175)
	shadows[k].visible = scene.visible
	shadows[k].transparency = 1.-fill*(1.-clampf(offset.y*1.62,0.,.72))

func _take(k: int,t: float) -> void:
	_reach(k,kit.ties[k].to_global(Vector3.UP*.137),t,.196+.047*k,1.063,.46)

func _pay(t: float) -> void:
	# Come around the inside of the tall shaft before moving forward.
	# Keep the wrist above its rim while the mouth is over the table.
	var bag := kit.purse
	var out := smoothstep(.22,.441,t)*(1.-smoothstep(.834,1.057,t))
	var high := smoothstep(.158,.351,t)*(1.-smoothstep(.906,1.126,t))
	var pour := smoothstep(.39,.486,t)*(1.-smoothstep(.786,.862,t))
	# Unfold from the grip and tuck away before the fingers let go.
	var show_bag := smoothstep(.218,.324,t)*(1.-smoothstep(.948,1.054,t))
	bag.visible = show_bag>0.
	bag.scale = Vector3.ONE*maxf(.001,show_bag)
	# Approach from the inside, in front of the shoulder. The old path
	# took the wrist behind the shoulder as the hand crossed the boot.
	bag.position = Vector3(lerpf(.55,.114,out),.99+.369*high+.016*(1.-bag.scale.y),lerpf(.16,.02,out))
	bag.rotation.z = .135*pour*sin(31.*t)
	kit.mouth.scale.x = .61+.47*pour
	kit.mouth.scale.z = .61+.47*pour
	_reach(1,bag.to_global(Vector3.UP*.016),t,.218,1.054,.476,true)
	# Six landing spots. Each coin follows the mouth up to release, then a
	# ballistic path to its own stack. Absolute time keeps late frames safe.
	for i in kit.coins.size():
		var coin := kit.coins[i]
		var release := .461+.018*i
		coin.visible = t>=release
		if not coin.visible: continue
		var flight := clampf((t-release)/.223,0.,1.)
		var twist := .135*sin(31.*release)
		var start := Vector3(.114+.54*sin(twist),1.359-.54*cos(twist),.02)
		var dest := Vector3(-.129+.263*(i%3),.016+.035*floorf(i/6.),-.102+.321*(i%2))
		dest.x += .011*cos(i*4.32)
		dest.z += .015*sin(i*4.32)
		coin.position = start.lerp(dest,flight)
		coin.position.y = lerpf(start.y,dest.y,flight*flight)
		coin.rotation.x = PI*flight*(1. if i%2==0 else -1.)
		coin.rotation.y = i*2.37
	if t>.677: _cue("count","coins",-15.,1.04)
	if t>.866: _cue("loose","coins",-20.,1.27)

func advance(age: float,t: float) -> void:
	holding.fill(false)
	# Start the ash after releasing the ties and paying the last coin.
	# Clear the steel toes before the first Tarot press at 1.49 s.
	var fill := smoothstep(0.,.56,age)*(1.-smoothstep(1.10,1.48,t))
	scene.visible = fill>0.
	ash.draw(scene,fill,t>1.10)
	var pass_to_player := smoothstep(.275,.995,t)
	var up := smoothstep(.244,.547,t)*(1.-smoothstep(.713,1.021,t))
	match outcome:
		"repair":
			_pose(0,Vector3(.225*pass_to_player,.394*up,.332*pass_to_player+.45*up),-.31*up,-.26+.18*pass_to_player,.28*up,fill)
			_pose(1,Vector3.ZERO,0.,.182,0.,fill)
			_take(0,t)
			_pay(t)
			if t>.99: _cue("soft","wood-step",-21.,1.13)
		"hobnails":
			peak = maxf(peak,up)
			_pose(0,Vector3(-.24,0.,-.121)*pass_to_player,0.,-.26-.17*pass_to_player,0.,fill)
			# Bring the soles forward as they tilt, keeping the handle in front
			# of the elbow. Set the weight down before releasing the tie.
			var tilt := smoothstep(.244,.532,t)*(1.-smoothstep(.625,1.021,t))
			_pose(1,Vector3(-.445*pass_to_player,.244*tilt,.268*pass_to_player+.55*tilt),-.988*tilt,.182-.217*pass_to_player,.17*tilt,fill)
			for k in 2: _take(k,t)
			if t>.311: _cue("buckle","metal",-19.,.87)
			if t>1.012: _cue("weight","wood-step",-11.,.671)
		"passed":
			for k in 2:
				var pull := smoothstep(.252,.534,t-.114*k)
				var draw := smoothstep(.437,.946,t-.061*k)
				var side := 2.*k-1.
				# Leave the pairs beside the spread, clear of the mantle.
				_pose(k,Vector3(.356*side,0.,.168)*draw,0.,side*lerpf(.26-.078*k,.091,draw),pull*(.684-.976*draw),fill)
				_take(k,t)
				if t>.41+.14*k: _cue("cinch"+str(k),"paper",-14.,.691+.106*k)
		_:
			_pose(0,Vector3.ZERO,0.,-.26,0.,fill)
			_pose(1,Vector3.ZERO,0.,.182,0.,fill)
	kit.lamp.position.x = -.22-.28*up if outcome=="repair" else -.22+.897*up
	kit.lamp.light_energy = fill*(.553+.038*sin(13.1*age)+.022*cos(19.*age))
