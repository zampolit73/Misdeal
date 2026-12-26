extends "res://scripts/event/ritual_props.gd"
## Act I only. All motion is derived from the confirmed button index and
## the actual resolution. No economy calls, RNG draws or travel timers.
const IDS := [
	"moon_seal","echo_crypt","faceless_card","blood_ledger","broken_crown",
	"ash_rest","jack","rattling_bridge","banner_seamstress","borrowed_boots",
	"gravedigger_shop","candle_seller","curse_forge","bone_tax","false_weights",
	"debtor_bones","wizard_tithe","unsent_letters","last_signal",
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
var flint := _metal("615851",0.08)
var oak := _metal("976340",0.14)
var trim := _metal("d4aa66",0.27)
var wine := _metal("751327",0.13)
var loose: Array[Node3D] = []
var _surfaces: Array[StandardMaterial3D] = []
var _last_fade := -1.0
var foot: MeshInstance3D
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
	CRAFT.finish(ivory,1.45,0.23,1.0)
	CRAFT.finish(leather,1.7,0.59,1.0,Vector3(1.4,0.8,0.9))
	CRAFT.finish(oak,1.1,0.7,1.0,Vector3(0.34,2.5,2.2))
	oak.metallic = 0.03
	CRAFT.finish(oxblood,1.9,0.55,1.0)
	CRAFT.finish(flint,1.38,0.95,1.0)
	flint.metallic = 0.09
	ivory.emission_energy_multiplier = 0.052
	gold.emission_energy_multiplier = 0.17
	ruby.emission_energy_multiplier = 0.062
	foot = CRAFT.pool(self,center,Vector2(2.43,1.68))
	light = OmniLight3D.new()
	light.omni_range = 1.85
	light.light_energy = 0
	light.light_color = Color("ffc071")
	add_child(light)
	_build()
	for child in assembly.find_children("*","MeshInstance3D",true,false):
		var mat := (child as MeshInstance3D).material_override as StandardMaterial3D
		if mat!=null and not _surfaces.has(mat):
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_HASH
			_surfaces.append(mat)
	for i in 12:
		sparks.append(_bead(self,0.012,fire))


func _block(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var small := minf(size.x,minf(size.y,size.z))
	if small>=0.036:
		var bevel := minf(0.043,small*0.24)
		return _piece(parent,CRAFT.block(size,bevel),mat,pos)
	var thin := BoxMesh.new()
	thin.size = size
	return _piece(parent,thin,mat,pos)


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
				for layer in 4:
					var leaf := _block(assembly,Vector3(0.89+0.018*sin(layer),0.012,1.052),Vector3(side*0.46,0.124+layer*0.011,0),ivory if layer%2 else trim)
					leaf.rotation.z = side*0.037
					leaf.rotation.y = 0.009*sin(layer*4.0)
				for d: int in [-1,1]:
					_block(assembly,Vector3(0.18,0.033,0.124),Vector3(0.898*side,0.127,0.503*d),brass)
					_stone(assembly,Vector3(side*0.954,0.146,0.532*d),0.022,gold)
				for k in 10:
					_block(assembly,Vector3(0.013,0.01,0.062),Vector3(side*0.939,0.121,(k-4.5)*0.086),trim)
				_page(assembly,Vector3(side*0.46,0.179,0),0.88,1.025).rotation.z = 0.047*side
			_bar(assembly,Vector3(0,0.15,-0.56),Vector3(0,0.15,0.56),0.041,brass)
			_medal(assembly,Vector3(-0.48,0.236,0.17),0.18,oxblood)
			_bar(mechanism,Vector3.ZERO,Vector3(0.55,0.56,-0.25),0.022,brass)
			for k in 17:
				var t := k/16.0
				var p := Vector3(0.21,0.214,-0.096)+Vector3(0.34,0.346,-0.154)*t
				var width := 0.113*pow(sin(t*3.10)+0.03,0.65)
				_bar(mechanism,p,p+Vector3(-0.7,1.0,0.25)*width,0.015,ivory if k%5 else trim)
				_bar(mechanism,p,p+Vector3(1.0,-0.29,-0.07)*width*0.77,0.013,iron)
			for k in 12:
				var bit := _stone(detail,Vector3(k*0.042,0.0,sin(k*2.2)*0.033),0.027,wine)
				bit.scale = Vector3(1.16,0.26,1.24+sin(k))
			for k in 6:
				_rim(assembly,0.051,0.012,trim,Vector3(0,0.16,0.16*(k-2.5))).rotation.x = PI/2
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
					_block(joint,Vector3(0.256,0.117,0.015),Vector3(0,0.137,0.023),coal)
					for d: int in [-1,1]:
						_bar(joint,Vector3(0,0.1,0.043),Vector3(d*0.123,0.181,0.043),0.012,trim)
						_stone(joint,Vector3(d*0.112,0.075,0.037),0.016,ivory)
					_stone(joint,Vector3(0,0.14,0.037),0.031,trim)
					if k%2==0:
						var tooth := _block(joint,Vector3(0.196,0.196,0.055),Vector3.UP*0.249,gold)
						tooth.rotation.z = PI*0.25
						_rim(joint,0.075,0.015,brass,Vector3(0,0.235,0.052)).rotation.x = PI/2.0
						_stone(joint,Vector3(0,0.235,0.064),0.064,ruby).scale.z = 0.63
						for d: int in [-1,1]:
							_bar(joint,Vector3(d*0.112,0.245,0),Vector3(0,0.413,0),0.019,trim)
					else:
						_stone(joint,Vector3.UP*0.268,0.036,trim)
					if k%2==0:
						_stone(joint,Vector3.UP*0.42,0.041,ivory)
			for k in 12:
				var fleck := _stone(assembly,Vector3.ZERO,0.014+0.005*(k%4),ruby if k%4==0 else trim)
				loose.append(fleck)
			handle = Vector3(0.65,0.27,0.13)
		"ash_rest", "last_signal":
			_brazier(key=="last_signal")
			light.light_color = Color("ff7538")
		"jack":
			# Stitched leather collar with a removable brass paw tag.
			for i in 28:
				var a := i*TAU/28.0
				var stud := _pivot(assembly,Vector3(0.74*sin(a),0.143,0.55*cos(a)))
				stud.rotation.y = a
				_block(stud,Vector3(0.18,0.24,0.044),Vector3.ZERO,leather)
				for k: int in [-1,1]:
					_block(stud,Vector3(0.126,0.009,0.015),Vector3(0,k*0.085,0.026),ivory)
				if i%2==0: _stone(stud,Vector3(0,0,0.031),0.031,gold)
			_rim(assembly,0.14,0.031,brass,Vector3(-0.74,0.164,0)).rotation.z = PI*0.5
			mechanism.position = Vector3(0,0.25,0.54)
			var tag := _medal(mechanism,Vector3.ZERO,0.243,brass)
			tag.rotation.x = 0.79
			_stone(tag,Vector3(0,0.058,0.038),0.064,coal).scale = Vector3(1.13,0.28,1)
			for k in 3:
				_stone(tag,Vector3(0.077*(k-1),0.057,-0.068+0.026*absf(k-1)),0.028,coal)
			handle = Vector3(-0.74,0.28,0)
		"rattling_bridge":
			for s: int in [-1,1]:
				for d: int in [-1,1]:
					var post := Vector3(1.02*s,0.283,0.345*d)
					_disc(assembly,0.048,0.56,leather,post,8)
					_rim(assembly,0.054,0.02,brass,post+Vector3.UP*0.226)
			for i in 11:
				var board := _pivot(assembly,Vector3((i-5)*0.196,0.211,0))
				pieces.append(board)
				_block(board,Vector3(0.178,0.072,0.78+0.036*sin(i*3)),Vector3.ZERO,leather if i%2 else coal)
				for d: int in [-1,1]:
					_stone(board,Vector3(0,0.036,d*0.295),0.019,brass)
					if i%2==0: _bar(board,Vector3(0,0,d*0.32),Vector3(0,0.272,d*0.32),0.012,ivory)
					if i<10: _bar(board,Vector3(0,0.272,d*0.32),Vector3(0.213,0.272+0.03*(i-4.5)/5.0,d*0.32),0.018,ivory)
			handle = Vector3(1.021,0.563,-0.345)
		"banner_seamstress":
			_bar(assembly,Vector3(-1.07,0.145,-0.39),Vector3(1.07,0.145,-0.39),0.058,leather)
			for k: int in [-1,1]: _stone(assembly,Vector3(k*1.07,0.145,-0.39),0.092,brass)
			for i in 13:
				var fold := _pivot(mechanism,Vector3((i-6)*0.136,0.137,-0.4))
				pieces.append(fold)
				var length := 1.01-absf(i-6)*0.04+0.053*sin(i*2.7)
				_block(fold,Vector3(0.142,0.034,length),Vector3(0,0,length*0.5),oxblood if i%2 else leather)
				_block(fold,Vector3(0.14,0.012,0.05),Vector3(0,0.024,length-0.108),gold)
				if i>=2 and i<=10:
					_block(fold,Vector3(0.14,0.012,0.087),Vector3(0,0.027,0.27+absf(i-6)*0.08),ivory)
			_bar(detail,Vector3(-0.39,0.03,0),Vector3(0.39,0.03,0),0.019,iron)
			_rim(detail,0.05,0.011,brass,Vector3(0.39,0.03,0))
			handle = Vector3(-1.07,0.237,-0.39)
		"borrowed_boots":
			for side: int in [-1,1]:
				var boot := _pivot(assembly,Vector3(side*0.39,0,-0.17))
				pieces.append(boot)
				boot.rotation.y = side*0.29
				var hide_mat := leather if side<0 else coal
				_disc(boot,0.24,0.12,black,Vector3(0,0.078,0.24),16).scale.z = 1.92
				_stone(boot,Vector3(0,0.166,0.29),0.23,hide_mat).scale = Vector3(0.99,0.71,1.73)
				_disc(boot,0.216,0.51,hide_mat,Vector3.UP*0.372,16)
				_disc(boot,0.243,0.13,hide_mat,Vector3.UP*0.585,16)
				_disc(boot,0.2,0.013,black,Vector3.UP*0.652,16)
				for j in 3:
					var band := _rim(boot,0.221,0.027,brass if j==2 else black,Vector3.UP*(0.30+0.11*j))
					_block(band,Vector3(0.103,0.069,0.024),Vector3(0,0,0.236),gold)
				for j in 5: _stone(boot,Vector3(sin(j*0.57-1.14)*0.235,0.086,0.24+cos(j*0.57-1.14)*0.45),0.021,iron)
			handle = Vector3(0.57,0.65,-0.17)
		"gravedigger_shop":
			_coffer(false)
		"candle_seller":
			_disc(assembly,0.84,0.092,brass,Vector3.UP*0.05,16).scale.z = 0.62
			_disc(assembly,0.79,0.033,coal,Vector3.UP*0.104,16).scale.z = 0.61
			for i in 3:
				var stick := _pivot(assembly,Vector3((i-1)*0.46,0.123,0.09 if i!=1 else -0.07))
				pieces.append(stick)
				var height := 0.56 if i==1 else 0.39
				var tint := _metal(["3e7ec9","6a9c62","9561bd"][i],0.49)
				tint.metallic = 0.0
				_disc(stick,0.153,height,tint,Vector3.UP*height*0.5)
				_rim(stick,0.166,0.031,gold,Vector3.UP*0.045)
				for k in 6:
					var taper := _stone(stick,Vector3(0.137*cos(k),height-0.08,0.137*sin(k)),0.028,tint)
					taper.scale.y = 3.0+1.67*sin(k*3.1+i)
				_disc(stick,0.011,0.096,black,Vector3.UP*(height+0.026))
				var wick := _stone(stick,Vector3.UP*(height+0.118),0.042,fire)
				wick.name = "Flame"
			handle = Vector3(0.74,0.103,0)
		"curse_forge":
			_disc(assembly,0.555,0.16,coal,Vector3.UP*0.08,8)
			_block(assembly,Vector3(0.59,0.29,0.42),Vector3.UP*0.25,iron)
			_block(assembly,Vector3(1.09,0.19,0.54),Vector3.UP*0.409,iron)
			for k in 6:
				_block(assembly,Vector3(0.078,0.163-0.022*k,0.511-0.077*k),Vector3(-0.57-0.067*k,0.423+0.011*k,0),iron)
			_rim(assembly,0.50,0.027,brass,Vector3.UP*0.12)
			_block(assembly,Vector3(0.66,0.046,0.447),Vector3.UP*0.207,brass)
			_block(assembly,Vector3(1.09,0.026,0.55),Vector3.UP*0.455,coal)
			for k in 5:
				_stone(assembly,Vector3((k-2)*0.224,0.376,0.271),0.023,brass)
			_block(assembly,Vector3(0.73,0.051,0.141),Vector3(0.013,0.53,0),ruby)
			_bar(mechanism,Vector3(0,0,0),Vector3(1.24,0,-0.08),0.052,leather)
			_block(mechanism,Vector3(0.32,0.38,0.31),Vector3.ZERO,iron)
			_block(mechanism,Vector3(0.34,0.087,0.33),Vector3.ZERO,brass)
			light.light_color = Color("ff5128")
		"bone_tax","false_weights":
			_balance(key=="bone_tax")
		"debtor_bones":
			_disc(assembly,0.84,0.084,coal,Vector3.UP*0.044,12)
			_rim(assembly,0.78,0.027,gold,Vector3.UP*0.092)
			_satchel(mechanism)
			_rim(assembly,0.711,0.012,trim,Vector3.UP*0.091)
			for j in 24:
				var angle := TAU*j/24
				_stone(assembly,Vector3(cos(angle)*0.745,0.096,sin(angle)*0.745),0.016,gold)
			for i in 2:
				var die := _pivot(assembly,Vector3.ZERO)
				pieces.append(die)
				_block(die,Vector3(0.384,0.384,0.384),Vector3.ZERO,ivory)
				for face in 6:
					var plate := _pivot(die,Vector3.ZERO)
					if face<4: plate.rotation.y = PI*face*0.5
					else: plate.rotation.x = PI*(0.5 if face==4 else -0.5)
					for d: int in [-1,1]:
						_block(plate,Vector3(0.282,0.007,0.003),Vector3(0,d*0.14,0.192),trim)
						_block(plate,Vector3(0.007,0.282,0.003),Vector3(d*0.14,0,0.192),trim)
					var count: int = [1,2,6,5,4,3][face]
					for pip in count:
						var u := 0.0
						var v := 0.0
						if pip<2 or count%2==0 or pip<count-1:
							u = 0.094 if pip%2 else -0.094
							v = u if pip<2 else (-u if pip<4 else 0.0)
						if count==1: u=0.0
						if count==1: v=0.0
						_disc(plate,0.041,0.005,brass,Vector3(u,v,0.193),14).rotation.x = PI/2
						_stone(plate,Vector3(u,v,0.195),0.034,oxblood if count==1 else black).scale.z = 0.19
			handle = Vector3(0.766,0.119,0)
		"wizard_tithe":
			_disc(assembly,0.395,0.056,brass,Vector3.UP*0.039)
			_disc(assembly,0.082,0.39,gold,Vector3.UP*0.225,10)
			_stone(assembly,Vector3.UP*0.26,0.118,ruby)
			for i in 5:
				_disc(assembly,0.22+0.048*i,0.061,brass if i%2 else leather,Vector3.UP*(0.396+0.05*i),16)
			_disc(assembly,0.40,0.014,black,Vector3.UP*0.635)
			_rim(assembly,0.411,0.033,gold,Vector3.UP*0.626)
			_rim(assembly,0.153,0.036,brass,Vector3(0.435,0.464,0)).rotation.x = PI*0.5
			_disc(detail,0.373,0.011,ruby,Vector3.UP*0.645)
			var coin := _coin()
			coin.reparent(mechanism,false)
			handle = Vector3(0.445,0.62,0)
		"unsent_letters":
			for i in 4:
				var letter := _page(assembly,Vector3(-0.15+0.09*i,0.045+i*0.042,0),1.32,0.81)
				letter.rotation.y = 0.24*sin(4*i)
			_block(mechanism,Vector3(1.38,0.039,0.848),Vector3.ZERO,ivory)
			for d: int in [-1,1]:
				_bar(mechanism,Vector3(0,0.028,0.095),Vector3(d*0.67,0.028,-0.41),0.009,leather)
			_block(mechanism,Vector3(0.085,0.012,0.83),Vector3(0,0.03,0),oxblood)
			_medal(mechanism,Vector3(0,0.053,0.095),0.162,oxblood)
			handle = Vector3(-0.59,0.246,-0.17)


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
			if key=="gravedigger_shop" and choice in [0,1,2] and not refused:
				var chosen_scroll := detail.get_child(choice) as Node3D
				chosen_scroll.position.y = 0.38+0.19*x
				chosen_scroll.position.z = 0.49*x
				chosen_scroll.rotation.x = PI*0.5+0.32*pulse
			elif not refused:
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
			var pen := Vector3(0.19+0.51*x,0.212+0.094*(1.0-smoothstep(0.0,0.13,after))+0.095*smoothstep(0.61,0.76,after)+0.012*cos(x*31.4),(0.27 if choice!=2 else -0.07)+0.044*sin(31.4*x))
			mechanism.position = pen
			mechanism.rotation.z = 0.16*sin(x*24.0)
			handle = mechanism.transform*Vector3(0.31,0.32,-0.14)
			detail.visible = not refused and x>0.0
			detail.position = Vector3(0.19,0.229,0.27 if choice!=2 else -0.07)
			for mark in detail.get_children(): mark.visible = mark.position.x<=0.51*x
			if choice==0: wine.albedo_color = gold.albedo_color
		"broken_crown":
			for i in 2:
				var side := 2.0*i-1.0
				var split := smoothstep(0.235,0.52,after) if choice==1 else 0.0
				var settle := sin(PI*smoothstep(0.47,0.69,after))
				if choice==1: split += settle*0.08
				pieces[i].position = Vector3(side*split*0.49,0.04*split+0.19*pulse+0.052*settle*split,0)
				pieces[i].rotation.z = -side*split*(0.24*pulse+0.03)
				if choice==2: pieces[i].scale.y = maxf(0.025,1.0-x)
				if choice==0: pieces[i].rotation.y = x*1.1
			for k in loose.size():
				var u := smoothstep(0.26,0.78+0.09*sin(k),after)
				loose[k].visible = choice==1 and u>0
				loose[k].position = Vector3(sin(k*10.9)*u*0.79,0.037+0.23*(1.0-u)+0.38*absf(sin(u*PI*1.88))*(1.0-u),0.65+0.31*cos(k*1.5)*u)
			handle = pieces[1].transform*Vector3(0.65,0.27,0.13)
		"ash_rest", "last_signal":
			var fade := (1.0-x) if choice==2 or refused else 1.0+1.48*pulse
			for i in pieces.size():
				var h := (1.63+0.65*sin(age*12+i*1.6)+0.4*cos(age*21+i))*fade
				pieces[i].scale = Vector3(0.9,maxf(0.01,h),0.86)
				pieces[i].rotation.z = 0.19*sin(age*6.4+i)
			ruby.emission_energy_multiplier = 0.12+fade
			if key=="last_signal" and choice==1:
				mechanism.position.y = 0.32+0.17*pulse
				mechanism.position.x = -0.5*x
				handle = mechanism.position+Vector3(-0.76,0.20,0)
			elif choice==0: mechanism.rotation.y = 0.17*pulse
		"jack":
			mechanism.rotation.z = 0.14*sin(age*3.1)*(1.0-x)
			mechanism.position = Vector3(0.61*x if choice==2 else 0.0,0.25+0.235*pulse,0.54+0.22*x)
			if choice==0: assembly.rotation.x = -0.23*pulse
			if choice==1: mechanism.rotation.x = -0.74*x
		"rattling_bridge":
			for i in pieces.size():
				var sag := sin(PI*i/10.0)
				var wave := sin(PI*clampf(x*2.1-i*0.11,0,1))
				var shock := 0.0 if choice==2 else wave*0.104
				pieces[i].position.y = 0.21-sag*(0.087+shock)+0.011*sin(age*5.0+i)
				pieces[i].rotation.z = 0.06*(i-5)/5.0+shock*2.1
				if encounter!=null and encounter.presentation_roll_success==false:
					pieces[i].rotation.x = x*sag*0.59
		"banner_seamstress":
			for i in pieces.size():
				pieces[i].rotation.x = -0.09-0.046*sin(i*1.7+age*2)-0.25*pulse
				if choice==0: pieces[i].position.x = (i-6)*(0.136+0.035*x)
			detail.position = Vector3(-0.41+0.91*x,0.29+0.14*pulse,0.12)
			detail.rotation.y = 0.5+0.35*sin(x*PI*4.0)
			if choice==1: mechanism.rotation.x = -0.22*x
		"borrowed_boots":
			if choice in [0,1]:
				var boot := pieces[choice]
				boot.position.z = -0.17+0.57*x
				boot.position.y = 0.16*pulse
				boot.rotation.x = -0.28*pulse
				if choice==1: handle = boot.transform*Vector3(0.18,0.65,0)
		"candle_seller":
			for i in 3:
				var flame := pieces[i].get_node("Flame") as Node3D
				flame.scale.y = 2.26+0.38*sin(age*14.1+i*3)
				flame.rotation.z = 0.25*cos(age*7.9+i)
				pieces[i].scale.y = 1.0-x*(0.94 if choice==i else 0.0)
				flame.visible = not (choice==i and x>0.85)
			if choice in [0,1,2]: light.light_color = [Color("549bff"),Color("7ee79a"),Color("ce88ff")][choice]
		"curse_forge":
			var strike := smoothstep(0.2,0.38,after)
			var kick := sin(PI*smoothstep(0.38,0.74,after))
			var swing := sin(PI*smoothstep(-0.01,0.38,after))
			if refused: swing = 0.0
			mechanism.position = Vector3(-0.08,0.75+0.24*swing+0.12*kick-0.01*strike,0.0)
			mechanism.rotation.z = -0.34-0.23*swing
			handle = mechanism.transform*Vector3(1.04,0.052,-0.067)
			if not refused:
				ruby.emission_energy_multiplier = 0.74+kick*4.0
				if choice in [0,1,2]: ruby.albedo_color = [Color("f9792f"),Color("68d895"),Color("bf85ff")][choice]
		"bone_tax","false_weights":
			var tilt: float = [-0.16,0.17,0.0][choice] if choice in [0,1,2] else 0.0
			mechanism.rotation.z = lerpf(0.098,tilt,x)+0.026*sin(age*4.9)+0.069*pulse*sin(x*11.0)
			for pan in pieces: pan.rotation.z = -mechanism.rotation.z
			handle.x = 0.004
		"debtor_bones":
			var tip := smoothstep(0.29,0.67,age)
			var stow := smoothstep(0.57,1.07,age)
			mechanism.position = Vector3(0.27+0.57*stow,0.35+0.221*sin(tip*PI)-0.09*stow,-0.37-0.1*stow)
			mechanism.rotation.z = 1.93*tip-1.66*stow+0.032*sin(8*age)
			mechanism.rotation.x = 0.69*(tip-stow)
			handle = mechanism.transform*Vector3(0.164,0.34,0)
			var luck: bool = encounter!=null and encounter.presentation_roll_success==true
			for i in 2:
				var die := pieces[i]
				var side := 2.0*i-1.0
				var roll := smoothstep(0.024*i,0.79+0.024*i,after) if choice==0 else 0.0
				var fall := clampf((age-0.43-i*0.072)/0.49,0,1)
				var cast := clampf((after-0.024*i)/0.79,0,1) if choice==0 else 0.0
				var bounce := _skip(cast,0.35+0.06*i)+_skip(fall,0.14)
				var spread := smoothstep(0,0.93,fall)
				die.visible = fall>0.0
				die.rotation = Vector3(roll*PI*(2.5 if luck else -2.5)+side*PI*1.37*(1.0-spread),side*(0.22+roll*PI*2.0),side*PI*roll)
				var n := die.basis.inverse()*Vector3.UP
				var support := 0.149*(absf(n.x)+absf(n.y)+absf(n.z))+0.043
				die.position = Vector3(side*(0.24+0.19*pulse),0.087+support+bounce+0.21*(1.0-spread),side*0.195*cos(PI*roll)-0.32*(1.0-spread))
				if choice==2:
					die.position.x += side*x*0.41
					die.scale.y = maxf(0.1,1.0-x)
				if choice==1: die.position.z -= x*0.27
		"wizard_tithe":
			mechanism.visible = choice==0
			mechanism.position = Vector3(0.37*(1.0-x),0.76+0.18*pulse-0.31*x,0)
			mechanism.rotation.z = PI*1.5*x
			detail.visible = choice==1 and x>0.0
			detail.scale.x = maxf(0.01,x)
			detail.scale.z = detail.scale.x
			if choice==2:
				assembly.rotation.z = -0.48*pulse
				assembly.position.y += 0.165*pulse
				light.light_color = Color("b153e9")
		"unsent_letters":
			mechanism.position = Vector3(-0.29*x,0.219+0.28*pulse,0.31*x)
			mechanism.rotation.y = -0.29*x
			if choice==0: mechanism.scale = Vector3.ONE*maxf(0.01,1.0-x*x)
			if choice==1: mechanism.rotation.z = PI*x
			if choice==2: mechanism.position = Vector3(0,0.219,0)
			handle = mechanism.transform*Vector3(-0.59,0.023,-0.17)


func advance(t: float, elapsed: float, selected: int, _payment: int, _dt: float) -> void:
	age = t
	after = minf(elapsed,t-SETTLE) if selected>=0 else -1.0
	choice = selected if after>=0.0 else -1
	var enter := smoothstep(0.0,0.72,t)
	var lift := smoothstep(0.69,1.26,after)
	var release_weight := smoothstep(1.08,1.32,after)
	var x := smoothstep(0.0,0.73,after)
	var pulse := sin(PI*x)
	var hand := 0 if key in ["echo_crypt","faceless_card","ash_rest","jack","banner_seamstress","gravedigger_shop","unsent_letters","last_signal"] else 1
	var side := 2.0*hand-1.0
	var intent := -1.0 if refused else (0.65 if choice==1 else 1.0)
	var carry := 1.0-enter+lift
	var mass := 0.56 if key in ["echo_crypt","gravedigger_shop","curse_forge","broken_crown","blood_ledger"] else 1.0
	var pos := center+Vector3(side*(0.71*carry+0.09*sin(PI*lift)),0.15*carry+mass*0.095*sin(PI*carry),-1.06*carry+0.09*pulse*intent)
	foot.position = Vector3(pos.x,SURFACE+0.006,pos.z)
	foot.scale = Vector3.ONE*maxf(0.001,(1.0-carry*0.77)*smoothstep(0.0,0.18,t)*(1.0-smoothstep(1.02,1.26,after)))
	assembly.position = pos
	assembly.rotation.y = side*(0.18*(1.0-enter)-0.24*lift+0.065*pulse*intent)
	assembly.scale = Vector3.ONE
	# Dither behind the hand at the edge of the throw. Never shrink the prop.
	var fade := maxf(1.0-smoothstep(0.0,0.16,t),smoothstep(1.09,1.26,after))
	if fade!=_last_fade:
		for surface in _surfaces: surface.albedo_color.a = 1.0-fade
		_last_fade = fade
	assembly.visible = after<1.26
	_respond(x,pulse)
	var goal := assembly.to_global(handle)+Vector3.UP*0.011
	var reach := smoothstep(0.0,0.29,t)*(1.0-release_weight)
	var tension := 0.20+0.22*pulse+0.16*carry+0.025*sin(t*3.2)
	grip.reach(hand,reach,goal,tension,0.71+0.13*side*pulse,0.13*carry)
	var diff := grip.pad(hand)-goal
	# Correct for the actual wrist limit, not a second animated hand.
	if t>=0.29 and after<1.08:
		assembly.position += diff.limit_length(0.12)
		var gap := grip.pad(hand).distance_to(assembly.to_global(handle))
		if gap<0.036 and after>=0.0:
			contact = maxf(contact,1.0-gap)
	_support(hand,reach,pulse,carry)
	ink.set_shader_parameter("age",age)
	ink.set_shader_parameter("after",after)
	ink.set_shader_parameter("choice",choice)
	ink.set_shader_parameter("captive",false)
	ink.set_shader_parameter("story",5)
	var intensity := 0.21+0.03*sin(t*5.2)
	if not refused: intensity += pulse*0.81
	_glow(pos+Vector3(0,0.27,0.19),intensity*enter*(1.0-lift))
	get_parent().call("_update_contact")


func _support(hand: int, reach: float, pulse: float, carry: float) -> void:
	var hold := Vector3.ZERO
	match key:
		"broken_crown": hold = pieces[0].transform*Vector3(-0.65,0.27,0.13)
		"blood_ledger": hold = Vector3(-0.83,0.208,-0.14+0.24*pulse)
		"debtor_bones": hold = Vector3(-0.77,0.137,-0.16)
		_: return
	grip.reach(1-hand,reach*smoothstep(0.05,0.34,age),assembly.to_global(hold)+Vector3.UP*0.012,0.28+0.22*carry+0.19*pulse,0.58+0.09*carry,0.09*pulse)


func _skip(clock: float, height: float) -> float:
	for duration: float in [0.58,0.26,0.16]:
		if clock<duration:
			var u := clock/duration
			return 4.0*height*u*(1.0-u)
		clock -= duration
		height *= 0.22
	return 0.0


func _satchel(parent: Node3D) -> void:
	_stone(parent,Vector3.ZERO,0.248,leather).scale = Vector3(1.1,1.07,0.87)
	_disc(parent,0.123,0.14,leather,Vector3.UP*0.245)
	_disc(parent,0.156,0.01,black,Vector3.UP*0.327)
	for k in 16:
		var a := k*TAU/16
		var v := Vector3(cos(a),0,sin(a))
		var end := v*0.158+Vector3.UP*(0.321+0.021*sin(k*3.2))
		_bar(parent,v*0.09+Vector3.UP*0.208,end,0.037,leather)
		_bar(parent,v*0.105+Vector3.UP*0.206,v*Vector3(0.226,0,0.18)+Vector3.UP*0.113,0.023,leather)
	for k in 2:
		_rim(parent,0.142,0.016,trim,Vector3.UP*(0.225+k*0.03))
		_bar(parent,Vector3(0,0.228,0.143),Vector3(0.117*(k*2-1),0.01,0.239),0.012,trim)
