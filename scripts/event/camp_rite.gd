extends RefCounted
## Last Camp. The host supplies a cosmetic clock; ActChoice alone handles the run.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const ASH := preload("res://scripts/event/well_ash.gd")
const BONFIRE := preload("res://scripts/event/camp_fire.gd")
const KIT := preload("res://scripts/event/camp_kit.gd")
const SOUND := preload("res://scripts/event/camp_foley.gd")
const BASE := Vector3(0,1.138,-1.78)
const REST := Vector3(-0.951,0.212,0.28)
const HANDLE := Vector3(-1.034,0.064,0)
enum Act { SCAR, HEAL, LOOT, KNIGHT, RANGER, MAGE, LEAVE }
var scene := Node3D.new()
var poker := Node3D.new()
var grip: GRASP
var kit: KIT
var fire: BONFIRE
var ash: ASH
var sound: SOUND
var shadow: MeshInstance3D
var branch := -1
var grip_samples := Vector2i.ZERO
var grip_error := Vector2.ZERO
var tip_samples := 0
var tip_error := 0.0
var contact := 0.0
var peak := 0.0
var cooled := false
var verdict := false

func _init(host: Node3D, hands: GRASP, rescue: bool) -> void:
	grip = hands
	host.add_child(scene)
	scene.position = BASE
	shadow = CRAFT.pool(host,BASE,Vector2(5.89,2.58))
	fire = BONFIRE.new(host,scene)
	kit = KIT.new(host,scene,rescue)
	scene.add_child(poker)
	kit.poker(poker)
	ash = ASH.new(host,scene)
	fire.ignite()
	sound = SOUND.new(host)

func _take(hand: int, target: Vector3, weight: float, curl: float, yaw: float) -> void:
	if weight<=0: return
	var goal := BASE+target
	grip.reach(hand,weight,goal,curl,yaw,0.34)
	if weight>=0.999:
		var gap := grip.pad(hand).distance_to(goal)
		grip_error[hand] = maxf(grip_error[hand],gap)
		grip_samples[hand] += 1
		contact = maxf(contact,1.0-smoothstep(0.026,0.11,gap))

func _stoke(t: float) -> void:
	var scoop := smoothstep(0.177,0.456,t)
	var push := smoothstep(0.456,0.699,t)
	var away := smoothstep(0.699,0.934,t)
	var tip := fire.roll(push)
	var travel := scoop-away
	var raise := sin(PI*travel)
	poker.position = REST.lerp(tip,travel)+Vector3(-0.034,0.305,0.071)*raise
	poker.rotation = Vector3(0,0.11*travel,-0.118-0.196*travel-0.09*raise)
	if t>=0.456 and t<=0.699:
		tip_samples += 1
		tip_error = maxf(tip_error,poker.global_position.distance_to(fire.fuel.to_global(BONFIRE.END)))
	var arrive := smoothstep(0,0.177,t)
	var hold := arrive*(1.0-smoothstep(0.934,1.145,t))
	_take(0,poker.transform*HANDLE+Vector3.UP*0.28*sin(PI*hold),hold,0.89,0.36+0.26*travel)

func _helmet(t: float) -> void:
	var loot := branch==Act.LOOT
	var up := smoothstep(0.226,0.794,t)
	var set_down := smoothstep(0.794,0.997,t)
	var p := KIT.KIT+Vector3.UP*0.112
	var end := Vector3(2.30,0.022,0.112) if loot else Vector3(1.366,0.014,0.082)
	kit.helm.position = p.lerp(end,up)+Vector3.UP*((0.564 if loot else 0.31)*sin(PI*up)+0.072*(up-set_down))
	kit.helm.rotation = Vector3(0.07,-0.55,-0.541).lerp(Vector3(0.0,1.9 if loot else -0.211,0.0),up)
	var hold := smoothstep(0.01,0.226,t)*(1.0-smoothstep(0.997,1.19,t))
	_take(1,kit.helm.transform*Vector3(0.055,0.555,0.223)+Vector3.UP*0.182*sin(hold*PI),hold,0.63,0.54)
	if branch==Act.SCAR:
		kit.scar.emission_energy_multiplier = 0.23+4.28*smoothstep(0.36,0.63,t)*(1.0-smoothstep(0.88,1.62,t))
		for i in kit.links.size():
			var u := smoothstep(0.358+i*0.048,0.773+i*0.048,t)
			kit.links[i].position.y = 0.058+sin(PI*u)*0.257
			kit.links[i].rotation.z = sin(TAU*u)*0.317
		if t>=0.647: sound.cue("price","cloth-hit",-14,0.56)
	else:
		# Payment goes out to the healer, the salvage comes back to the player.
		for i in kit.coins.size():
			var coin := kit.coins[i]
			var u := smoothstep(0.301+i*0.062,0.788+i*0.071,t)
			var goal := Vector3(1.23+0.26*i,0.029,0.315+0.118*cos(i*4.8))
			var start := Vector3(2.39,0.025,-0.235) if loot else Vector3(2.33,0.025,0.49)
			if not loot: goal = Vector3(1.29+0.12*i,0.025,-0.547-i*0.046)
			coin.visible = u>0.0 and (loot or u<0.997)
			coin.position = start.lerp(goal,u)+Vector3.UP*((0.326 if loot else 0.77)*sin(PI*u))
			coin.rotation = Vector3(PI*2.0*u,i*0.86,0.55*sin(u*PI))
		if t>=0.511: sound.cue("price","coins",-13.0,0.82 if loot else 1.26)
	if t>=0.934: sound.cue("steel","armor-fall",-22.0,0.79)

func _train(t: float) -> void:
	var i := branch-Act.KNIGHT
	var tool := kit.tools[i]
	var up := smoothstep(0.201,0.596,t)
	var down := smoothstep(0.661,0.958,t)
	var lift := up-down
	var rack := KIT.RACK+Vector3(0.066*i,0.065*i,0.22-0.185*i)
	tool.position = rack.lerp(Vector3(1.213,0.806,0.31),lift)+Vector3.UP*0.215*sin(lift*PI)
	tool.rotation = Vector3(0,0.091-0.186*i,1.44+0.069*i).lerp(Vector3(-0.156,0.145,1.849),lift)
	tool.rotate_object_local(Vector3.UP,1.68*sin(PI*smoothstep(0.413,0.87,t)))
	var hold := smoothstep(0,0.201,t)*(1.0-smoothstep(0.958,1.168,t))
	_take(1,tool.position+Vector3.UP*(0.049+0.22*sin(PI*hold)),hold,0.92,0.52+lift*0.29)
	if branch==Act.MAGE: kit.rune.emission_energy_multiplier = 0.18+lift*3.39
	if t>=0.572: sound.cue("temper",["metal","wood-step","warden-bell"][i],-18.0,[1.31,1.19,1.52][i])

func advance(age: float, t: float, choice: int, rescue: bool) -> void:
	if choice>=0 and branch<0: branch = choice if rescue else Act.KNIGHT+choice
	var fill := smoothstep(0.03,0.64,age)*(1.0-smoothstep(2.37,3.08,t))
	scene.visible = fill>0.0
	shadow.visible = scene.visible
	shadow.transparency = 1.0-fill
	ash.draw(scene,fill,t>2.37)
	_stoke(t)
	if branch in [Act.SCAR,Act.HEAL,Act.LOOT]: _helmet(t)
	if branch in [Act.KNIGHT,Act.RANGER,Act.MAGE]: _train(t)
	var depart := branch in [Act.LOOT,Act.LEAVE]
	var fade := smoothstep(0.584,1.28,t) if depart else 0.0
	var burst := smoothstep(0.456,0.606,t)*(1.0-smoothstep(0.69,1.28,t))
	fire.advance(age,t,fill,burst,fade)
	sound.advance(age,t,fire.fire)
	if t>=0.5: peak = maxf(peak,fire.fire)
	if t>=1.28 and fire.fire<0.01 and fire.haze>0.5: cooled = true
	if branch>=0 and t>=0.731 and not verdict:
		verdict = true
		grip.body.react_to(["smirk","respect","contempt","respect","respect","satisfaction","disappointment"][branch])
