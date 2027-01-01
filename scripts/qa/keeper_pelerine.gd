extends RefCounted
## Lord of Fates. The bias cut is a set of overlapping rolled leaves.
## Stations travel from the tucked left shoulder through the clasp to
## the long free edge. X runs across the rig, +Y is up, +Z faces the deal.
const VELVET = preload("res://scripts/qa/keeper_pelerine.gdshader")
const PIN := Vector3(-.614,1.29,1.117)
const ROWS := 20
const SPAN := 12
# Two rails per pattern. Outermost velvet, two returns, then the short fan.
const CUTS := [
	[
		[Vector3(-.68,1.41,.87),Vector3(-.49,1.52,.79),Vector3(-.26,1.30,.71),Vector3(.01,1.12,.74),Vector3(.38,1.37,.80),Vector3(.787,1.64,.45),Vector3(1.04,1.547,.14),Vector3(1.28,1.255,-.036),Vector3(1.38,.875,-.123)],
		[Vector3(-.66,1.27,1.00),Vector3(-.45,1.17,1.10),Vector3(-.19,1.01,1.125),Vector3(.16,.931,1.103),Vector3(.53,.901,1.107),Vector3(.84,.971,.973),Vector3(1.15,1.06,.823),Vector3(1.401,.956,.745),Vector3(1.482,.765,.319)]
	],[
		[Vector3(-.67,1.36,.91),Vector3(-.40,1.26,.87),Vector3(-.15,1.13,.79),Vector3(.1,1.08,.87),Vector3(.48,1.13,.78),Vector3(.76,1.43,.51),Vector3(.90,1.37,.26)],
		[Vector3(-.66,1.20,1.01),Vector3(-.47,1.035,1.07),Vector3(-.23,.877,1.099),Vector3(.085,.738,1.105),Vector3(.395,.699,1.053),Vector3(.741,.821,.997),Vector3(.98,1.065,.698)]
	],[
		[Vector3(-.7,1.29,.84),Vector3(-.48,1.18,.85),Vector3(-.27,1.02,.88),Vector3(.045,.92,.903),Vector3(.36,.90,.85),Vector3(.59,1.10,.611)],
		[Vector3(-.69,1.20,.96),Vector3(-.52,.93,1.018),Vector3(-.27,.696,1.066),Vector3(.013,.535,1.045),Vector3(.296,.49,.993),Vector3(.616,.747,.969)]
	],[
		[Vector3(-.57,1.49,.68),Vector3(-.734,1.659,.55),Vector3(-1.01,1.54,.145),Vector3(-1.216,1.28,-.068),Vector3(-1.36,1.06,-.16)],
		[Vector3(-.57,1.287,1.044),Vector3(-.793,1.24,.978),Vector3(-1.035,1.16,.814),Vector3(-1.28,1.07,.784),Vector3(-1.417,.907,.344)]
	]
]

static func _curve(rail: Array, t: float) -> Vector3:
	var end := rail.size()-1
	var i := clampi(int(t),0,end-1)
	return (rail[i] as Vector3).cubic_interpolate(rail[i+1],rail[maxi(0,i-1)],rail[mini(end,i+2)],t-i)


static func _cut(top: Vector3, hem: Vector3, layer: int, u: float, v: float) -> Vector3:
	var p := top.lerp(hem,v)
	var side := -1. if layer==3 else 1.
	var crown := smoothstep(.58,1.25,absf(hem.x))
	var fall := 1.-smoothstep(.19,.38,absf(p.x))
	var roll := sin(PI*v)
	var skew := v+.069*roll*sin(6.4*u+.4*layer)+.038*roll*sin(14.*u-2.*v)
	var ripple := sin((4.25 if layer==0 or layer==3 else 2.1)*PI*skew+.69*u)
	var spread := smoothstep(.32,1.06,absf(hem.x))
	var loft := (.068*ripple+.084)*roll
	var dart := sin(24.*v+3.1*sin(6.3*u+3.*v))
	loft += .018*dart*roll*smoothstep(.26,.80,absf(p.x))
	# Roll over the sleeve, then turn the last centimetre under. Taper
	# the top of the front pleat to pass behind the beard when he nods.
	p.x += side*crown*roll*(.052+.53*loft)
	p.y += .76*spread*loft+(.033*sin(PI*u*2.4)-.024)*roll
	p.y += .032*roll*sin(PI*u*3.+v*4.)*spread
	p.z += loft*(1.-.49*crown)-.055*fall*(1.-smoothstep(.58,.93,v))
	p.z += .051*spread*roll+.025*exp(-pow((v-.94)*27.,2.))-.021*pow(v,18.)
	return p


static func _skin(brush: SurfaceTool, actor: Node3D, p: Vector3, v: float) -> void:
	# The yoke follows the shoulder and the upper arm. The free centre
	# uses the inertial drop guide formerly carrying the chain pendant.
	var anchors: PackedInt32Array = actor.drape.chain_joints
	var side := int(p.x>0.)
	var arm: int = actor.rig.get_bone_parent(actor.elbows[side])
	var joint: int = actor.drape.joints[8+side*actor.drape.PANEL]
	var span := smoothstep(.69,1.34,absf(p.x))
	var arm_share := span*(.24+.53*v)
	var loose := smoothstep(.08,.63,v)*(1.-smoothstep(.27,.58,absf(p.x)))
	var across := smoothstep(-.39,.44,p.x)
	if span>0.:
		brush.set_bones(PackedInt32Array([anchors[side],joint,arm,actor.chest]))
		brush.set_weights(PackedFloat32Array([1.-span,span-arm_share,arm_share,0.]))
	else:
		brush.set_bones(PackedInt32Array([anchors[0],anchors[1],anchors[2],actor.chest]))
		brush.set_weights(PackedFloat32Array([(1.-loose)*(1.-across),(1.-loose)*across,loose,0.]))


static func build(actor: Node3D) -> ShaderMaterial:
	var brush := SurfaceTool.new()
	brush.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base := 0
	for layer in CUTS.size():
		var n: int = SPAN*(CUTS[layer][0].size()-1)
		var arc := 0.
		var last := Vector3.ZERO
		for col in n+1:
			var u := float(col)/n
			var top := _curve(CUTS[layer][0],float(col)/SPAN)
			var hem := _curve(CUTS[layer][1],float(col)/SPAN)
			if col: arc += last.distance_to(hem)
			last = hem
			for j in ROWS+1:
				var v := float(j)/ROWS
				var p := _cut(top,hem,layer,u,v)
				var index := base+col*(ROWS+1)+j
				_skin(brush,actor,p,v)
				brush.set_uv(Vector2(arc,v))
				brush.set_uv2(Vector2(float(layer),u))
				brush.add_vertex(p)
				if j and col:
					var prev := index-ROWS-1
					var order := [prev-1,index-1,index,prev-1,index,prev]
					if layer==3: order.reverse()
					for k: int in order: brush.add_index(k)
		base += (n+1)*(ROWS+1)
	brush.generate_normals()
	var cloth := MeshInstance3D.new()
	cloth.name = "ShoulderWrap"
	cloth.mesh = brush.commit()
	cloth.skin = actor.rig.create_skin_from_rest_transforms()
	cloth.skeleton = NodePath("..")
	cloth.layers = actor.portrait.layers
	cloth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var velvet := ShaderMaterial.new()
	velvet.shader = VELVET
	velvet.set_shader_parameter("sunrise",actor.morning_sun)
	var lining := actor.rig.get_node("Mantlet") as MeshInstance3D
	for i in lining.mesh.get_surface_count():
		var mat := lining.mesh.surface_get_material(i) as StandardMaterial3D
		if mat != null and mat.resource_name=="Aubergine" and mat.albedo_texture!=null:
			velvet.set_shader_parameter("brocade",mat.albedo_texture)
			break
	cloth.material_override = velvet
	actor.rig.add_child(cloth)
	return velvet
