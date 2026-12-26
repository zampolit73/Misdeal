extends "res://scripts/event/ritual_props.gd"
## Act I only. All motion is derived from the confirmed button index and
## the actual resolution. No economy calls, RNG draws or travel timers.
const IDS := [
	"moon_seal","echo_crypt","faceless_card","blood_ledger","broken_crown",
]
const SETTLE := 1.12
var encounter: Node
var refused := false
var key := ""
var assembly := Node3D.new()
var mechanism := Node3D.new()
var detail := Node3D.new()
var pieces: Array[Node3D] = []
var handle := Vector3(0.82,0.12,-0.10)
var ivory := _metal("f0c995",0.30)
var patina := _metal("40635c",0.21)
var oxblood := _metal("882b25",0.20)
var leather := _metal("703921",0.14)
var black := _metal("191015",0.04)
var moon := _metal("8bcded",0.85)
var fire := _metal("ff923a",2.0)
var gold := _metal("e9ab55",0.48)
var center := Vector3(0,1.14,-1.34)


func install(id: String, kind: int, available: bool, portrait: Texture2D) -> void:
	key = id
	story = kind
	rescue = available
	grip = GRASP.new(get_parent().body_study)
	ink = ShaderMaterial.new()
	ink.shader = INK
	var original: Texture2D = ART.get_run_card_texture(id)
	ink.set_shader_parameter("painting",_cell(original if original!=null else portrait))
	ink.set_shader_parameter("story",5)
	var veil := PlaneMesh.new()
	veil.size = Vector2(5.42,3.54)
	veil.subdivide_depth = 20
	var print_view := _piece(self,veil,ink,Vector3(0,SURFACE,-2.36))
	print_view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(assembly)
	assembly.add_child(mechanism)
	assembly.add_child(detail)
	parts.append(assembly)
	for material in [black,ivory,leather,oxblood]:
		material.metallic = 0.06
		material.roughness = 0.79
	light = OmniLight3D.new()
	light.omni_range = 1.85
	light.light_energy = 0
	light.light_color = Color("ffc071")
	add_child(light)
	_build()
	for i in 12:
		sparks.append(_bead(self,0.012,fire))


func _block(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _piece(parent,mesh,mat,pos)


func _bar(parent: Node3D, a: Vector3, b: Vector3, r: float, mat: Material) -> Node3D:
	var line := _disc(parent,r,a.distance_to(b),mat,(a+b)*0.5,10)
	line.quaternion = Quaternion(Vector3.UP,a.direction_to(b))
	return line


func _stone(parent: Node3D, p: Vector3, r: float, mat: Material) -> Node3D:
	var bead := _bead(parent,r,mat)
	bead.position = p
	return bead


func _pivot(parent: Node3D, p: Vector3) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	node.position = p
	return node


func _medal(parent: Node3D, p: Vector3, r: float, enamel: Material) -> Node3D:
	var face := _disc(parent,r,0.061,brass,p,32)
	_disc(face,r*0.88,0.022,enamel,Vector3.UP*0.036,32)
	_rim(face,r*0.89,0.014,gold,Vector3.UP*0.049)
	for i in 12:
		var theta := TAU*i/12.0
		_stone(face,Vector3(r*0.73*cos(theta),0.05,r*0.73*sin(theta)),r*0.043,ivory)
	return face


func _page(parent: Node3D, p: Vector3, width: float, depth: float) -> Node3D:
	var page := _block(parent,Vector3(width,0.037,depth),p,ivory)
	for i in 6:
		var line := width*(0.62+0.12*sin(2.4*i))
		_block(page,Vector3(line,0.005,0.013),Vector3(-width*0.39+line*0.5,0.02,depth*(i-2.7)*0.115),leather)
	return page


func _coffer(tomb: bool) -> void:
	var mat := patina if tomb else leather
	_block(assembly,Vector3(1.69,0.32,0.77),Vector3(0,0.18,0),mat)
	_block(assembly,Vector3(1.54,0.04,0.66),Vector3(0,0.343,0),black)
	_block(assembly,Vector3(1.77,0.08,0.86),Vector3(0,0.04,0),coal)
	mechanism.position = Vector3(0,0.36,-0.38)
	_block(mechanism,Vector3(1.71,0.085,0.80),Vector3(0,0.04,0.39),mat)
	for x: float in [-0.73,-0.53,0.53,0.73]:
		_block(assembly,Vector3(0.055,0.34,0.80),Vector3(x,0.19,0),brass)
		_block(mechanism,Vector3(0.061,0.11,0.82),Vector3(x,0.045,0.39),brass)
		_stone(assembly,Vector3(x,0.22,0.405),0.024,gold)
	_medal(assembly,Vector3(0,0.24,0.414),0.145,oxblood).rotation.x = PI/2.0
	if tomb:
		_block(mechanism,Vector3(0.75,0.035,0.067),Vector3(0,0.11,0.39),gold)
		_block(mechanism,Vector3(0.07,0.033,0.45),Vector3(-0.15,0.11,0.39),gold)
		for i in 8:
			_disc(detail,0.104,0.03,gold,Vector3((i-3.5)*0.15,0.373,0.16*sin(i*1.6)),12)
	else:
		for i in 3:
			var scroll := _disc(detail,0.086,0.51,ivory,Vector3((i-1)*0.39,0.38,0))
			scroll.rotation.x = PI*0.5
			_rim(scroll,0.088,0.02,oxblood,Vector3.ZERO)
	handle = Vector3(-0.70,0.455,-0.19)


func _balance(tax: bool) -> void:
	_disc(assembly,0.46,0.08,coal,Vector3.UP*0.04,8)
	_rim(assembly,0.38,0.025,gold,Vector3.UP*0.08)
	_disc(assembly,0.061,0.73,brass,Vector3.UP*0.405)
	mechanism.position = Vector3.UP*0.71
	_bar(mechanism,Vector3.LEFT*0.87,Vector3.RIGHT*0.87,0.034,gold)
	_stone(mechanism,Vector3.ZERO,0.093,ruby)
	for side: int in [-1,1]:
		var pan := _pivot(mechanism,Vector3(side*0.71,0,0))
		pieces.append(pan)
		for k in 3:
			var a := TAU*k/3.0
			_bar(pan,Vector3.ZERO,Vector3(0.32*cos(a),-0.44,0.32*sin(a)),0.012,brass)
		_disc(pan,0.345,0.048,brass,Vector3.DOWN*0.45)
		_rim(pan,0.33,0.022,gold,Vector3.DOWN*0.416)
		if side<0 and tax:
			_bar(pan,Vector3(-0.21,-0.367,0),Vector3(0.21,-0.367,0),0.052,ivory)
			for j: int in [-1,1]:
				for d: int in [-1,1]:
					_stone(pan,Vector3(j*0.21,-0.37,d*0.055),0.064,ivory)
		elif side<0:
			_stone(pan,Vector3.DOWN*0.33,0.198,iron).scale = Vector3(1.19,0.56,0.91)
		else:
			for j in 4:
				_disc(pan,0.15,0.041,gold,Vector3(0.021*sin(j*4),-0.396+0.043*j,0),12)
	handle = Vector3(0.0,0.79,0)


func _brazier(tall: bool) -> void:
	var base := 0.32 if tall else 0.05
	_disc(assembly,0.57,0.076,coal,Vector3.UP*0.04,12)
	if tall:
		_disc(assembly,0.16,0.32,brass,Vector3.UP*0.18,8)
		_rim(assembly,0.24,0.036,gold,Vector3.UP*0.28)
	mechanism.position.y = base
	for k in 4:
		_disc(mechanism,0.42+0.063*k,0.065,iron if k==2 else coal,Vector3.UP*(k*0.052),12)
	_rim(mechanism,0.61,0.034,brass,Vector3.UP*0.19)
	for k in 13:
		var a := k*2.39
		var r := sqrt(k/13.0)*0.47
		_stone(mechanism,Vector3(r*cos(a),0.227,r*sin(a)),0.095,coal if k%3==0 else ruby)
	for k in 5:
		pieces.append(_stone(mechanism,Vector3((k-2)*0.137,0.29,0.07*sin(k*2)),0.052,fire))
	for side: int in [-1,1]:
		_rim(mechanism,0.13,0.026,brass,Vector3(side*0.68,0.178,0))
	handle = Vector3(-0.76,base+0.20,0)


func _build() -> void:
	match key:
		"moon_seal":
			_disc(assembly,0.84,0.074,patina,Vector3.UP*0.044,16)
			_rim(assembly,0.79,0.03,brass,Vector3.UP*0.086)
			var disk := _medal(mechanism,Vector3.ZERO,0.458,black)
			mechanism.position.y = 0.39
			_disc(disk,0.247,0.025,moon,Vector3.UP*0.059,32)
			_disc(disk,0.215,0.026,black,Vector3(0.095,0.07,0.034),32)
			_stone(disk,Vector3(0.108,0.093,-0.064),0.047,gold)
			light.light_color = Color("7dc9f4")
			handle = Vector3(0.74,0.105,0)
		"echo_crypt":
			_coffer(true)
			light.light_color = Color("8fe2cd")
		"faceless_card":
			_block(assembly,Vector3(1.59,0.093,0.9),Vector3.UP*0.05,coal)
			_block(assembly,Vector3(1.53,0.026,0.855),Vector3.UP*0.105,gold)
			mechanism.position.y = 0.14
			_block(mechanism,Vector3(1.48,0.041,0.8),Vector3.ZERO,black)
			for k: int in [-1,1]:
				_block(mechanism,Vector3(1.37,0.01,0.016),Vector3(0,0.023,0.343*k),gold)
				_block(mechanism,Vector3(0.016,0.01,0.68),Vector3(0.68*k,0.023,0),gold)
			_medal(mechanism,Vector3.DOWN*0.056,0.27,ruby).rotation.x = PI
			_stone(mechanism,Vector3.UP*0.048,0.235,ivory).scale = Vector3(0.73,0.35,1.22)
			light.light_color = Color("b886e2")
			handle = Vector3(-0.74,0.122,0)
		"blood_ledger":
			_block(assembly,Vector3(1.98,0.12,1.14),Vector3.UP*0.063,oxblood)
			for side: int in [-1,1]:
				_page(assembly,Vector3(side*0.46,0.16,0),0.88,1.025).rotation.z = 0.047*side
			_bar(assembly,Vector3(0,0.15,-0.56),Vector3(0,0.15,0.56),0.041,brass)
			_medal(assembly,Vector3(-0.48,0.22,0.17),0.18,oxblood)
			_bar(mechanism,Vector3.ZERO,Vector3(0.55,0.56,-0.25),0.022,brass)
			for k in 9:
				var p := Vector3(0.16,0.17,-0.08)+Vector3(0.047,0.047,-0.021)*k
				_bar(mechanism,p,p+Vector3(-0.084,0.123,0),0.032,iron)
			_block(detail,Vector3(0.57,0.018,0.055),Vector3.ZERO,ruby)
			handle = Vector3(0.51,0.54,-0.23)
		"broken_crown":
			for side: int in [-1,1]:
				var half := _pivot(assembly,Vector3.ZERO)
				pieces.append(half)
				for k in 8:
					var a := PI*(k+0.5)/8.0
					var joint := _pivot(half,Vector3(side*0.675*sin(a),0,0.675*cos(a)))
					joint.rotation.y = side*a
					_block(joint,Vector3(0.27,0.247,0.044),Vector3.UP*0.135,brass)
					for h: float in [0.048,0.232]:
						_block(joint,Vector3(0.272,0.029,0.064),Vector3.UP*h,gold)
					if k%2==0:
						var tooth := _block(joint,Vector3(0.196,0.196,0.055),Vector3.UP*0.249,gold)
						tooth.rotation.z = PI*0.25
						_stone(joint,Vector3(0,0.235,0.041),0.067,ruby)
						_stone(joint,Vector3.UP*0.42,0.041,ivory)
			handle = Vector3(0.65,0.27,0.13)


func _respond(x: float, pulse: float) -> void:
	match key:
		"moon_seal":
			mechanism.rotation.x = 0.83+0.04*sin(age*2.7)-0.58*x
			mechanism.rotation.y = (TAU if choice==1 else 0.63)*x
			mechanism.position.y = 0.39+0.15*pulse-0.15*x
			if choice==2: moon.emission_energy_multiplier = 0.85+4.0*pulse
			if choice in [0,1,2]: mechanism.scale = Vector3.ONE*maxf(0.01,1.0-x*0.98)
		"echo_crypt", "gravedigger_shop":
			var open := 0.18+0.03*sin(age*2.0)
			if not refused: open += x*(1.07 if choice!=2 else 0.52)
			else: open *= 1.0-x
			mechanism.rotation.x = -open
			if not refused:
				detail.position = Vector3(0,0.105*x,0.36*x)
				if key=="echo_crypt" and choice==2: detail.position.z = 0.0
		"faceless_card":
			mechanism.rotation.x = PI*x if choice==0 else 0.48*pulse
			mechanism.position.y = 0.14+0.46*pulse
			if choice==2:
				light.light_color = Color("f74213")
				mechanism.scale = Vector3.ONE*maxf(0.01,1.0-x)
			if choice==1: mechanism.rotation.y = 0.67*x
		"blood_ledger":
			var pen := Vector3(0.19+0.51*x,0.207+0.025*cos(x*31.4),0.27 if choice!=2 else -0.07)
			mechanism.position = pen
			mechanism.rotation.z = 0.16*sin(x*24.0)
			handle = mechanism.transform*Vector3(0.31,0.32,-0.14)
			detail.visible = not refused and x>0.0
			detail.scale.x = maxf(0.001,x)
			detail.position = Vector3(0.19+0.26*x,0.217,pen.z)
			if choice==0: ruby.albedo_color = gold.albedo_color
		"broken_crown":
			for i in 2:
				var side := 2.0*i-1.0
				var split := smoothstep(0.22,0.63,after) if choice==1 else 0.0
				pieces[i].position = Vector3(side*split*0.49,0.1*split+0.25*pulse,0)
				pieces[i].rotation.z = -side*split*0.31
				if choice==2: pieces[i].scale.y = maxf(0.025,1.0-x)
				if choice==0: pieces[i].rotation.y = x*1.1
			handle = pieces[1].transform*Vector3(0.65,0.27,0.13)


func advance(t: float, elapsed: float, selected: int, _payment: int, _dt: float) -> void:
	age = t
	after = minf(elapsed,t-SETTLE) if selected>=0 else -1.0
	choice = selected if after>=0.0 else -1
	var enter := smoothstep(0.0,0.72,t)
	var lift := smoothstep(0.69,1.26,after)
	var release_weight := smoothstep(1.08,1.32,after)
	var x := smoothstep(0.0,0.73,after)
	var pulse := sin(PI*x)
	var hand := 0 if handle.x<0.0 else 1
	var side := 2.0*hand-1.0
	var intent := -1.0 if refused else (0.65 if choice==1 else 1.0)
	var pos := center+Vector3(side*(0.82*(1.0-enter)+0.76*lift),0.065*sin(PI*enter)+0.055*pulse,-0.48*(1.0-enter)-0.58*lift+0.21*pulse*intent)
	assembly.position = pos
	assembly.rotation.y = side*(0.18*(1.0-enter)-0.24*lift+0.065*pulse*intent)
	assembly.scale = Vector3.ONE*maxf(0.001,smoothstep(0.0,0.28,t)*(1.0-smoothstep(0.93,1.26,after)))
	assembly.visible = after<1.26
	_respond(x,pulse)
	var goal := assembly.to_global(handle)+Vector3.UP*0.011
	var reach := smoothstep(0.0,0.29,t)*(1.0-release_weight)
	grip.reach(hand,reach,goal,0.23+0.22*pulse+0.18*lift,0.71+0.13*side*pulse)
	var diff := grip.pad(hand)-goal
	# Correct for the actual wrist limit, not a second animated hand.
	if t>=0.29 and after<1.08:
		assembly.position += diff.limit_length(0.12)
		var gap := grip.pad(hand).distance_to(assembly.to_global(handle))
		if gap<0.036 and after>=0.0:
			contact = maxf(contact,1.0-gap)
	ink.set_shader_parameter("age",age)
	ink.set_shader_parameter("after",after)
	ink.set_shader_parameter("choice",choice)
	ink.set_shader_parameter("captive",false)
	ink.set_shader_parameter("story",5)
	var intensity := 0.21+0.03*sin(t*5.2)
	if not refused: intensity += pulse*0.81
	_glow(pos+Vector3(0,0.27,0.19),intensity*enter*(1.0-lift))
	get_parent().call("_update_contact")
