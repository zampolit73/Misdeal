extends RefCounted
## Small objects on the existing hall table. All motion uses the deal clock.
## Hands target local fittings on the moving meshes. This layer never rolls
## a second reward or writes campaign state.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const ASH := preload("res://scripts/event/well_ash.gd")
const BASE := Vector3(0,1.144,-1.623)
const SIDES := [-1,1]
const ROLES := ["knight","ranger","mage"]
var host: Node3D
var hands: GRASP
var stage: Node3D
var left: Node3D
var right: Node3D
var key := ""
var outcome := ""
var payment := 0
var ash: ASH
var shadows: Array[MeshInstance3D] = []
var lamp := OmniLight3D.new()
var contact := 0.
var samples := [0,0]
var grip_error := [0.,0.]
var targets := [Vector3.ZERO,Vector3.ZERO]
var holding := [false,false]
var cues := {}
var sparks: Array[Node3D] = []
var glow := .68
var tint := Color("ffbf86")
var light_at := Vector3(-.4,1.36,.93)
var age := 0.
var t := -1.
var fill := 0.
var brass: StandardMaterial3D
var gilt: StandardMaterial3D
var steel: StandardMaterial3D
var iron: StandardMaterial3D
var dark: StandardMaterial3D
var wood: StandardMaterial3D
var hide: StandardMaterial3D
var red: StandardMaterial3D
var flax: StandardMaterial3D
var bone: StandardMaterial3D
var flame: StandardMaterial3D
var ember: StandardMaterial3D
var roles: Array[StandardMaterial3D] = []

func finish(hex: String, metal:=.05, radiance:=.185, pitch:=2.) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(hex)
	mat.metallic = metal
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = radiance
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	CRAFT.finish(mat,pitch,.54,.55 if metal>.5 else .96)
	return mat

func install(parent: Node3D, grip: GRASP, deck: Node3D, a: Node3D, b: Node3D, id: String) -> void:
	host = parent
	hands = grip
	key = id
	stage = deck
	left = a
	right = b
	host.add_child(stage)
	stage.position = BASE
	stage.add_child(left)
	stage.add_child(right)
	stage.add_child(lamp)
	lamp.omni_range = 3.72
	lamp.light_energy = 0.
	brass = finish("ae6a32",.67,.218,1.53)
	gilt = finish("edbc66",.71,.327,1.85)
	steel = finish("b2bcc2",.77,.216,1.63)
	iron = finish("554d50",.69,.174)
	dark = finish("211617",.14,.062)
	wood = finish("76442a",.036,.149)
	wood.uv1_scale = Vector3(.87,4.52,2.13)
	hide = finish("5e2822")
	red = finish("b2231a",.18,.256)
	flax = finish("d39650",.06,.162,2.84)
	bone = finish("e1c596",.058,.227,2.57)
	bone.albedo_texture = CRAFT.vellum
	flame = finish("ffd687",.012,2.6)
	ember = finish("ff661c",.07,1.6)
	for hue in ["509af1","77c571","bf7bfa"]:
		roles.append(finish(hue,.21,.43))
	build()
	ash = ASH.new(host,stage)

func build() -> void:
	pass

func pose() -> void:
	pass

func advance(clock: float,elapsed: float) -> void:
	age = clock
	t = elapsed
	fill = smoothstep(0.,.56,clock)*(1.-smoothstep(2.37,3.043,t))
	stage.visible = fill>0.
	holding.fill(false)
	pose()
	ash.draw(stage,fill,t>2.37)
	lamp.position = light_at
	lamp.light_color = tint
	lamp.light_energy = fill*glow*(.968+.053*sin(age*13.4)+.042*cos(age*21.3))
	for node in shadows:
		node.visible = stage.visible
		node.transparency = 1.-fill

func confirm(action: String, paid: int) -> void:
	if outcome.is_empty():
		outcome = action
		payment = paid

func hold(h: int, part: Node3D, offset: Vector3, curl:=.398, start:=.194, release:=1.06,
		approach:=.18, withdraw:=.174, compact:=false) -> void:
	# Longer free travel for a cross-body reach. Preserve the first and
	# last frame of the grip. Both ends still follow the moving fitting.
	var w := smoothstep(start-approach,start,t)*(1.-smoothstep(release,release+withdraw,t))
	if w<=0.: return
	var goal := part.to_global(offset)
	# Pass around the rim, then settle vertically. A lighter return avoids
	# snapping back to the same high arc before the card pickup.
	var lift := .47 if t<start else .36
	# An exposed handle needs little clearance. reach() already applies w.
	var path := (1.-w) if compact else sin(PI*w)
	var arc := Vector3(.255*(2*h-1),lift,-.09)*path
	hands.reach(h,w,goal+arc,curl,.89,.216)
	if w>.999:
		targets[h] = goal
		holding[h] = true
		contact = maxf(contact,1.-smoothstep(.019,.081,hands.pad(h).distance_to(goal)))

# Sample after the card solver as well as the object solver.
func trace() -> void:
	for h in 2:
		if holding[h]:
			grip_error[h] = maxf(grip_error[h],hands.pad(h).distance_to(targets[h]))
			samples[h] += 1

func cue(marker: String, clip: String, at: float, db: float, pitch: float) -> void:
	if t<at or cues.has(marker): return
	cues[marker] = true
	var sound := host.get_node_or_null("/root/SoundDirector")
	if sound!=null: sound.play_scene_cue(host,clip,db,pitch)

func beat(begin: float, peak: float, end: float) -> float:
	return smoothstep(begin,peak,t)*(1.-smoothstep(peak,end,t))

func shadow(x: float,z: float,width: float,depth: float) -> void:
	shadows.append(CRAFT.pool(host,BASE+Vector3(x,.0004*shadows.size(),z),Vector2(width,depth)))

func joint(parent: Node3D, at: Vector3) -> Node3D:
	return host._pivot(parent,at)

func box(parent: Node3D, center: Vector3, size: Vector3, mat: Material) -> Node3D:
	return host._block(parent,size,center,mat)

func rod(parent: Node3D, a: Vector3, b: Vector3, r: float, mat: Material) -> Node3D:
	return host._bar(parent,a,b,r,mat)

func gem(parent: Node3D, center: Vector3, radius: float, mat: Material) -> Node3D:
	return host._stone(parent,center,radius,mat)

func disk(parent: Node3D, center: Vector3, radius: float, height: float, mat: Material, n:=24) -> Node3D:
	return host._disc(parent,radius,height,mat,center,n)

func rim(parent: Node3D, center: Vector3, radius: float, gauge: float, mat: Material) -> Node3D:
	return host._rim(parent,radius,gauge,mat,center)

func turn(parent: Node3D, center: Vector3, profile: Array, mat: Material, folds:=0, depth:=0.) -> Node3D:
	var section := PackedVector2Array()
	for i in range(0,profile.size(),2):
		section.append(Vector2(profile[i],profile[i+1]))
	return host._piece(parent,CRAFT.turn(section,folds,depth),mat,center)

# Cut an irregular silhouette from sheet metal or paper. Points in XY.
func plate(parent: Node3D, center: Vector3, polygon: PackedVector2Array, thickness: float, mat: Material) -> Node3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var face := Geometry2D.triangulate_polygon(polygon)
	for side: int in SIDES:
		for index in face:
			var p := polygon[index]
			st.set_normal(Vector3.BACK*side)
			st.add_vertex(Vector3(p.x,p.y,side*thickness*.5))
	for i in polygon.size():
		var a := polygon[i]
		var b := polygon[(i+1)%polygon.size()]
		var normal := Vector3(b.y-a.y,a.x-b.x,0.).normalized()
		for j in [0,1,2,0,2,3]:
			var p := a if j==0 or j==3 else b
			st.set_normal(normal)
			st.add_vertex(Vector3(p.x,p.y,thickness*(.5 if j<2 else -.5)))
	return host._piece(parent,st.commit(),mat,center)

func seal(parent: Node3D, center: Vector3, r: float, wax: Material) -> Node3D:
	var mark := disk(parent,center,r,.044,wax,13)
	rim(mark,Vector3.UP*.024,r*.76,.012,gilt)
	for side: int in SIDES:
		rod(mark,Vector3(-r*.32,.028,r*.39*side),Vector3(r*.32,.028,-r*.39*side),.011,gilt)
	return mark

func coin(parent: Node3D, center: Vector3, radius:=.126) -> Node3D:
	var token := disk(parent,center,radius,.036,gilt,15)
	rim(token,Vector3.UP*.019,radius*.753,.008,brass)
	box(token,Vector3.UP*.021,Vector3(.044,.008,.084),brass).rotation.y = .648
	return token

func embers(count:=18) -> void:
	for i in count:
		var fleck := gem(stage,Vector3.ZERO,.012+.003*(i%4),flame if i%2 else ember)
		fleck.hide()
		sparks.append(fleck)

func burst(origin: Vector3, at: float, spread:=1.) -> void:
	for i in sparks.size():
		var fleck := sparks[i]
		var phase := (t-at-i*.003)/(.41+.04*(i%5))
		fleck.visible = phase>=0. and phase<1.
		if not fleck.visible: continue
		var dir := Vector3(cos(i*2.4),0.,sin(i*2.4)*.47)
		fleck.position = origin+dir*(spread*phase*(.62+.22*(i%4)))
		fleck.position.y += phase*(2.42+.28*sin(i*8.))-3.*phase*phase
		if fleck.position.y<.03: fleck.hide()
		fleck.scale = Vector3(1.,1.67,1.)*(1.-phase)
		fleck.rotation.z = i*2.4+.47*phase

# Bone ornaments with paired condyles. Local X runs along the shaft.
func tibia(parent: Node3D, from: Vector3, to: Vector3, r: float) -> Node3D:
	var piece := joint(parent,from)
	piece.quaternion = Quaternion(Vector3.RIGHT,from.direction_to(to))
	var span := from.distance_to(to)
	rod(piece,Vector3.ZERO,Vector3.RIGHT*span,r,bone)
	for x: float in [0.,span]:
		for side: int in SIDES:
			gem(piece,Vector3(x,r*.62*side,.0),r*1.16,bone).scale = Vector3(1.32,1.,.92)
	return piece

func plinth(parent: Node3D, width: float, depth: float) -> void:
	box(parent,Vector3.UP*.057,Vector3(width,.105,depth),dark)
	box(parent,Vector3.UP*.126,Vector3(width-.104,.065,depth-.075),wood)
	box(parent,Vector3(0,.094,depth*.5),Vector3(width-.13,.019,.018),brass)
	for s: int in SIDES:
		box(parent,Vector3((width*.5-.143)*s,.124,0),Vector3(.097,.076,depth-.07),brass)
		gem(parent,Vector3((width*.5-.143)*s,.087,depth*.5),.034,gilt)
