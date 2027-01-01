extends Node3D
## DealerHall display pieces. Only the visual components of the two events
## are used. No story solver, random run state or extra camera.
const IVORY := Color("ebd0a0")
const COPPER := Color("ac6335")
const GOLD := Color("e6ac55")
const IRON := Color("43424a")
const MAROON := Color("9c2524")
const OAK := Color("7d4121")
const DARK := Color("322022")
const CENTRES := [Vector3(-2.04,1.097,.93), Vector3(0,1.097,.73), Vector3(2.04,1.097,.93)]
var stands: Array[Node3D]=[]
var pieces: Array[Node3D]=[]
var glints: Array[StandardMaterial3D]=[]
var motes: Array[MultiMeshInstance3D]=[]
var shadows: Array[MeshInstance3D]=[]
var foundry: Node3D
var hearth
var rite
var arrow: Node3D
var hit: Vector3
var hit_age := 5.0
var was_aiming := false
var pennants: Array[Node3D]=[]
var surfaces := SurfaceTool.new()
var rng := RandomNumberGenerator.new()
var castings: StandardMaterial3D
var metalwork

func build() -> void:
	name="CampMiniatures"
	rng.seed=46743
	metalwork=load("res://scripts/event/relic_craft.gd")
	foundry=load("res://scripts/event/ritual_props.gd").new() as Node3D
	add_child(foundry)
	castings=StandardMaterial3D.new()
	castings.cull_mode=BaseMaterial3D.CULL_DISABLED
	castings.vertex_color_use_as_albedo=true
	castings.roughness=.79
	castings.emission_enabled=true
	castings.emission=Color.WHITE
	castings.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
	castings.emission_energy_multiplier=.24
	metalwork.finish(castings,2.3,.50,.89)
	for i in 3:
		var base:=Node3D.new()
		base.name=["Hearth","Practice","Offering"][i]
		add_child(base)
		stands.append(base)
		base.position=CENTRES[i]
		var scene:=Node3D.new()
		base.add_child(scene)
		pieces.append(scene)
		var contact:MeshInstance3D=metalwork.pool(self,base.position-Vector3.UP*.005,Vector2(2.46,1.97))
		shadows.append(contact)
		_plinth(base,i)
		_begin()
		_soil()
		match i:
			0: _pavilion(scene)
			1: _range(scene)
			2: _chapel(scene)
		_commit(scene)
		_sparks(base)
	_missile()
	update_scene(0.,Vector3.ZERO,0.,-1.)

func _begin() -> void:
	surfaces=SurfaceTool.new()
	surfaces.begin(Mesh.PRIMITIVE_TRIANGLES)

func _commit(parent:Node3D) -> void:
	var node:=MeshInstance3D.new()
	node.mesh=surfaces.commit()
	node.material_override=castings
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)

func _tri(a:Vector3,b:Vector3,c:Vector3,col:Color) -> void:
	var n:=(b-a).cross(c-a).normalized()
	if n.y<-.15 or (absf(n.y)<.15 and n.z<0.): n=-n
	surfaces.set_normal(n)
	surfaces.set_color(col)
	for v:Vector3 in [a,b,c]:
		surfaces.set_uv(Vector2(v.x+.33*v.z,v.y+.47*v.z))
		surfaces.add_vertex(v)

func _quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color) -> void:
	_tri(a,b,c,col)
	_tri(a,c,d,col)

func _shaft(a:Vector3,b:Vector3,r:float,col:Color,r2:=-1.,n:=7) -> void:
	var normal:=(b-a).normalized()
	var right:=normal.cross(Vector3.UP if absf(normal.y)<.94 else Vector3.BACK).normalized()
	var up:=normal.cross(right)
	if r2<0.: r2=r
	for i in n:
		var t:=i*TAU/n
		var s:=t+TAU/n
		var u:=right*cos(t)+up*sin(t)
		var v:=right*cos(s)+up*sin(s)
		_quad(a+u*r,a+v*r,b+v*r2,b+u*r2,col.darkened(.068*(i%3)))
		_tri(b,b+u*r2,b+v*r2,col.lightened(.06))
		_tri(a,a+v*r,a+u*r,col)

func _stone(at:Vector3,sz:Vector3,c:Color) -> void:
	var crown:=at+Vector3(.22,.53,.12)*sz
	for j in 6:
		var a:=j*TAU/6.
		var b:=a+TAU/6.
		var p:=Vector3(cos(a),0,sin(a))*sz*.5
		var q:=Vector3(cos(b),0,sin(b))*sz*.5
		var s:=at+p-Vector3.UP*sz.y*.48
		var e:=at+q-Vector3.UP*sz.y*.48
		var t:=at+p*.77+Vector3.UP*sz.y*(.18+.15*sin(7.*j))
		var u:=at+q*.77+Vector3.UP*sz.y*(.18+.15*sin(7.*((j+1)%6)))
		_quad(s,e,u,t,c.darkened(.08*(j%3)))
		_tri(t,u,crown,c.lightened(.035*(j%3)))

func _finish(col:Color,shine:float,emit:float) -> StandardMaterial3D:
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=col
	mat.metallic=shine
	mat.roughness=.49
	mat.emission_enabled=true
	mat.emission=col
	mat.emission_energy_multiplier=emit
	metalwork.finish(mat,1.43,.46,.88)
	return mat

func _plinth(root:Node3D,i:int) -> void:
	var base:=Node3D.new()
	root.add_child(base)
	base.scale.z=.77
	var bronze:=_finish(Color("c88e48"),.69,.15)
	var wood:=_finish(Color("53251b"),.21,.09)
	var glowing:=_finish([Color("ffac3c"),Color("ffda89"),Color("ff6536")][i],.52,.19)
	glints.append(glowing)
	var moss:=_finish(Color("54442c"),.0,.12)
	for row:Array in [[.96,.017,.034,bronze],[.977,.052,.05,wood],[.982,.085,.015,bronze],[.936,.102,.035,moss]]:
		foundry._disc(base,row[0],row[2],row[3],Vector3.UP*row[1],64)
	foundry._rim(base,.951,.019,glowing,Vector3.UP*.105)
	foundry._rim(base,.983,.007,glowing,Vector3.UP*.049)
	_begin()
	for j in 52:
		var a:=j*TAU/52.
		var p:=Vector3(cos(a)*.982,.052,sin(a)*.982)
		var q:=Vector3(-sin(a),0,cos(a))*.026
		var v:=Vector3.UP*(.026 if j%4==0 else .014)
		_quad(p-v,p+q,p+v,p-q,GOLD)
	_commit(base)

func _soil() -> void:
	for j in 138:
		var a:=rng.randf()*TAU
		var r:=sqrt(rng.randf())*.88
		var p:=Vector3(r*cos(a),.12,r*sin(a)*.76)
		var col:=Color("373328").lerp(Color("a09768"),rng.randf())
		if j<93:
			var span:=rng.randf_range(.035,.15)
			_stone(p,Vector3(span,.53*span,span*.76),col)
		else:
			for k in 6:
				var h:=rng.randf_range(.045,.145)
				var tip:=p+Vector3(rng.randf_range(-.06,.06),h,rng.randf_range(-.07,.07))
				var x:=Vector3(.014,0,0)
				_tri(p-x,p+x,tip,Color("41442a").lerp(Color("b09749"),rng.randf()))

func _flag(scene:Node3D,at:Vector3,col:Color) -> void:
	var flag:=Node3D.new()
	flag.position=at
	scene.add_child(flag)
	pennants.append(flag)
	var saved:=surfaces
	_begin()
	for i in 8:
		var f:=i/8.
		var g:=(i+1)/8.
		var p:=Vector3(f*.37,-.056*f,.037*sin(f*7.))
		var q:=Vector3(g*.37,-.056*g,.037*sin(g*7.))
		var drop:=Vector3.DOWN*.142
		_quad(p,q,q+drop*(1.-g),p+drop*(1.-f),col.darkened(.11*sin(i*.89)+.11))
		_shaft(p,q,.005,GOLD)
	_commit(flag)
	surfaces=saved

func _pavilion(scene:Node3D) -> void:
	var pole:=Vector3(-.24,.12,-.125)
	var cap:=pole+Vector3.UP*1.05
	_shaft(pole,cap+Vector3.UP*.17,.032,OAK,.021)
	_shaft(cap+Vector3.UP*.13,cap+Vector3.UP*.25,.045,GOLD,.001)
	_flag(scene,cap+Vector3.UP*.154,MAROON)
	var mouth:=.32
	for j in 60:
		var a:=(j/60.-.5)*TAU+mouth
		var b:=a+TAU/60.
		var left:=Vector3(sin(a),0,cos(a))
		var right:=Vector3(sin(b),0,cos(b))
		var p:=pole+left*(.59+.021*sin(a*14.))
		var q:=pole+right*(.59+.021*sin(b*14.))
		var h:=pole+Vector3.UP*.61
		var u:=h+left*(.455+.013*sin(a*14.))
		var v:=h+right*(.455+.013*sin(b*14.))
		var y:=cap.lerp(u,.51)-Vector3.UP*.065
		var z:=cap.lerp(v,.51)-Vector3.UP*.065
		var cloth:=Color("bd3022").lerp(Color("6c161a"),(.5+.5*sin(a*12.)))
		_tri(cap,y,z,cloth)
		_quad(y,z,v,u,cloth.darkened(.09))
		var gap:=j>=25 and j<35
		if not gap:
			_quad(p,q,v,u,cloth.darkened(.26))
			_quad(p,q,q+Vector3.UP*.04,p+Vector3.UP*.04,GOLD)
		elif j==25 or j==34:
			var at:=p if j==25 else q
			var edge:=u if j==25 else v
			var seam:=h+Vector3(sin(mouth),0,cos(mouth))*.455
			_tri(seam,at,edge,MAROON)
			_shaft(seam,at,.014,GOLD)
			_shaft(edge,at,.018,COPPER)
		_shaft(u,v,.015,GOLD)
		if j%5==0:
			_shaft(cap,y,.009,GOLD)
			_shaft(y,u,.009,GOLD)
			if not gap:
				var stake:=p+left*.113
				_shaft(stake-Vector3.UP*.03,stake+Vector3.UP*.10,.021,OAK,.012)
				_shaft(stake+Vector3.UP*.064,u,.006,IVORY)
		var tassel:=(u+v)*.5-Vector3.UP*(.055+.043*sin(a*12.))
		tassel+=left*.033
		_tri(u,v,tassel,IVORY if j%5==0 else MAROON)
	var lantern:=pole+Vector3(.285,.38,.391)
	_shaft(lantern-Vector3.UP*.09,lantern+Vector3.UP*.05,.051,Color("ffc866"))
	_shaft(lantern+Vector3.UP*.05,lantern+Vector3.UP*.11,.066,COPPER,.014)
	_shaft(lantern+Vector3.UP*.093,pole+Vector3(.26,.61,.395),.005,IRON)
	for j in 6:
		var p:=Vector3(-.43+j%3*.087,.175+floorf(j/3.)*.084,.43)
		_shaft(p,p+Vector3(-.087,.026,.11),.048,OAK)
		_shaft(p+Vector3(-.087,.026,.11),p+Vector3(-.089,.027,.117),.036,IVORY)
	var coal:=Node3D.new()
	scene.add_child(coal)
	coal.position=Vector3(.349,.164,.31)
	coal.scale=Vector3.ONE*.39
	hearth=load("res://scripts/event/camp_fire.gd").new(foundry,coal)
	hearth.ignite()
	hearth.flare.omni_range=1.10

func _blade(base:Vector3,angle:float,h:float) -> void:
	var lean:=Vector3(sin(angle),cos(angle),0)
	var side:=Vector3(lean.y,-lean.x,.0)
	var mid:=base+lean*(h*.70)
	var point:=base+lean*(h*.56)
	for sign_x:float in [-1,1]:
		var tint:=Color("cbcbd0") if sign_x==1 else Color("8f95a1")
		var offset:=side*.046*sign_x
		_quad(base,point+offset,mid+offset*.78,mid+Vector3(0,0,.016),tint)
	_shaft(mid-side*.128,mid+side*.128,.022,GOLD)
	_shaft(mid,base+lean*h,.023,Color("562b28"))
	for i in 4:
		var knot:=mid+lean*(h*(.05+i*.068))
		_shaft(knot,knot+lean*.014,.026,COPPER)
	_shaft(base+lean*h,base+lean*(h+.073),.043,GOLD,.012)

func _arrow(at:Vector3,tail:Vector3) -> void:
	_shaft(at,tail,.012,IVORY,.009)
	var u:=(at-tail).normalized()
	var fletch:=u.cross(Vector3.UP).normalized()
	for side:float in [-1,1]:
		var p:=tail+fletch*.036*side
		_quad(tail,p,p+u*.082,tail+u*.132,MAROON if side==1 else GOLD)

func _range(scene:Node3D) -> void:
	var center:=Vector3(.07,.852,-.046)
	var sight:=Vector3(.07,.31,.948).normalized()
	var tangent:=Vector3.UP.cross(sight).normalized()
	var up:=sight.cross(tangent)
	var hub:=center-sight*.15
	for direction:Vector3 in [Vector3(-.377,0,.31),Vector3(.39,0,.31),Vector3(0,0,-.45)]:
		var foot:=Vector3(hub.x,.10,hub.z)+direction
		_shaft(foot,hub+Vector3.UP*.21,.052,OAK,.033)
		_shaft(foot,foot.lerp(hub,.12),.057,COPPER,.05)
	_shaft(center-sight*.172,center,.468,OAK,.47,40)
	_shaft(center-sight*.087,center+sight*.005,.476,Color("d09d51"),.475,48)
	for j in 83:
		var a:=TAU*j/83.
		var d:=tangent*cos(a)+up*sin(a)
		var p:=center+d*(.47+rng.randf_range(.0,.014))
		_shaft(p-sight*.128,p+sight*.018,.012,IVORY if j%4!=0 else OAK)
	var dyes:=[Color("be854a"),IVORY,MAROON,IVORY,Color("ac1d1b"),GOLD,Color("6a1813")]
	var bands:=[.455,.419,.357,.287,.209,.128,.077]
	for j in 7:
		var r:float=bands[j]
		var tint:Color=dyes[j]
		var at:=center+sight*(.013+.006*j)
		_shaft(at,at+sight*.005,r,tint,r,48)
		for k in 73:
			var a:=TAU*(k+.17*j)/73.
			var axis:=tangent*cos(a)+up*sin(a)
			var p:=at+sight*.006+axis*(r-rng.randf_range(.005,.035))
			var width:=rng.randf_range(.008,.032)
			var tip:=(up*cos(a)-tangent*sin(a))*width
			_tri(p,p+tip,p-axis*.011,tint.darkened(.12+rng.randf()*.28))
	_arrow(center+sight*.055+up*.19,center+up*.34+sight*.41+tangent*.25)
	_arrow(center+sight*.045-tangent*.27,center+sight*.51-tangent*.41+up*.17)
	hit=center+sight*.064
	for j in 4:
		var p:=Vector3(-.82+j*.49,.12,-.24-.093*sin(j*1.36))
		_shaft(p,p+Vector3.UP*.475,.037,OAK,.031)
		_shaft(p+Vector3.UP*.475,p+Vector3.UP*.551,.037,GOLD,.002)
		if j==3: break
		var q:=Vector3(-.82+(j+1)*.49,.12,-.24-.093*sin((j+1)*1.36))
		for h in [.16,.32]:
			_shaft(p+Vector3.UP*h,q+Vector3.UP*h,.03,OAK)
	_blade(Vector3(-.71,.13,.163),.20,.732)
	_blade(Vector3(-.48,.13,.18),-.31,.619)
	_blade(Vector3(.602,.13,.32),.216,.46)
	for j in 5:
		var at:=Vector3(.48+j*.056,.13,-.043)
		_arrow(at,at+Vector3(.038*j,.55+.116*sin(j*.93),.067))
	_shaft(Vector3(.609,.105,-.05),Vector3(.675,.498,.012),.126,Color("723628"),.147)
	_shaft(Vector3(.675,.48,.012),Vector3(.675,.50,.012),.15,COPPER)

func _missile() -> void:
	arrow=Node3D.new()
	pieces[1].add_child(arrow)
	_begin()
	_arrow(Vector3.ZERO,Vector3(.34,.09,.622))
	_commit(arrow)
	arrow.position=hit


func _arch_path(side:float,u:float) -> Vector3:
	var a:=u*PI*.5
	return Vector3(side*.481*(1.-pow(1.-cos(a),1.08)),.855+.414*sin(a)+.155*u*u,-.308)

func _chapel(scene:Node3D) -> void:
	# Reuse the carved altar and its ceramic vessels. Event input, grasp
	# targets, payments and cinematics stay entirely outside the vignette.
	rite=load("res://scripts/event/altar_rite.gd").new(foundry,null)
	rite.altar.reparent(scene,false)
	rite.altar.position=Vector3(0,.131,.213)
	rite.altar.scale=Vector3.ONE*.46
	rite.shadow.hide()
	rite.pile.hide()
	rite.ash.ash.hide()
	rite.light.reparent(scene,false)
	rite.light.position=Vector3(0,.81,.35)
	rite.light.light_color=Color("ff5132")
	rite.light.omni_range=1.16
	rite.liquid.set_shader_parameter("branch",0)
	rite.carved.set_shader_parameter("branch",0)
	for lamp:Node3D in rite.lamps:
		var wick:=lamp.get_child(0) as OmniLight3D
		wick.visible=false
	var limestone:=Color("796b64")
	for side:float in [-1.,1.]:
		var foot:=Vector3(side*.481,.13,-.308)
		for i in 6:
			var h:=i*.122
			_shaft(foot+Vector3.UP*h,foot+Vector3.UP*(h+.117),.108,limestone.darkened(.05*(i%3)),.103,8)
		for h:float in [.0,.092,.612,.692]:
			_shaft(foot+Vector3.UP*h,foot+Vector3.UP*(h+.044),.144,COPPER if h==.092 or h==.612 else limestone,.132,8)
		for f:float in [-.046,.046]:
			var column:=foot+Vector3(f,.11,.10)
			_shaft(column,column+Vector3.UP*.51,.02,GOLD)
		for k in 13:
			var t:=k/13.
			var p:=_arch_path(side,t)
			var q:=_arch_path(side,t+.075)
			_shaft(p,q,.107,limestone.lightened(.026*(k%3)),.104,8)
			_shaft(p+Vector3.BACK*.101,q+Vector3.BACK*.101,.016,GOLD)
			var outward:=Vector3(side*cos(.5*PI*t),sin(.5*PI*t),0)
			_shaft(p+outward*.096,q+outward*.096,.012,IRON)
			if k%3==1:
				_shaft(p+outward*.105,p+outward*.175,.033,COPPER,.001)
		# Two tattered, forked silk flags behind the stone piers.
		var top:=Vector3(.626*side,.947,-.291)
		_shaft(top+Vector3.LEFT*.121,top+Vector3.RIGHT*.121,.012,GOLD)
		for k in 8:
			var p:=top+Vector3(side*(k*.024-.072),0,.024*sin(k*1.99))
			var q:=top+Vector3(side*((k+1)*.024-.072),0,.024*sin((k+1)*1.99))
			var len:=.408+.203*absf((k-3.5)*.25)
			_quad(p,q,q+Vector3.DOWN*len,p+Vector3.DOWN*len,MAROON.darkened(.076*(k%4)))
		_shaft(top+Vector3(.001,-.07,.03),top+Vector3(.001,-.357,.03),.008,GOLD)
		var base:=Vector3(side*.733,.12,-.135)
		for i in 4:
			_stone(base+Vector3.UP*(.107*i),Vector3(.224,.158,.218),limestone.darkened(.09*(i%3)))
		_shaft(base+Vector3.UP*.395,base+Vector3.UP*.671,.095,COPPER,.006)
	# Star-shaped suspended reliquary framed by the pointed arch.
	var seal:=Vector3(.0,.987,-.256)
	_shaft(seal,Vector3(0,1.431,-.31),.011,COPPER)
	for i in 12:
		var a:=i*TAU/12.
		var d:=Vector3(cos(a),sin(a),0)
		var p:=seal+d*.184
		var q:=seal+Vector3(cos(a+TAU/12.),sin(a+TAU/12.),0)*.184
		_shaft(p,q,.013,GOLD)
		_shaft(seal,seal+d*(.245 if i%3==0 else .142),.021,GOLD,.004)
	_shaft(seal-Vector3.BACK*.032,seal+Vector3.BACK*.063,.079,Color("de231d"),.041,6)
	for i in 3:
		var stone:=Vector3(0,.132-i*.021,.463+i*.067)
		foundry._cut(scene,stone,Vector3(.721-i*.064,.074,.136),_finish(limestone,.01,.12))

func _sparks(base:Node3D) -> void:
	var node:=MultiMeshInstance3D.new()
	var mote:=BoxMesh.new()
	mote.size=Vector3(.010,.023,.010)
	var light:=StandardMaterial3D.new()
	light.vertex_color_use_as_albedo=true
	light.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mote.material=light
	var points:=MultiMesh.new()
	points.transform_format=MultiMesh.TRANSFORM_3D
	points.use_colors=true
	points.mesh=mote
	points.instance_count=43
	node.multimesh=points
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	base.add_child(node)
	motes.append(node)

func _animate_sparks(i:int,t:float,weight:float,fill:float,burst:float) -> void:
	var cloud:=motes[i].multimesh
	var light:=Color("ff9749") if i!=2 else Color("ff402a")
	for j in cloud.instance_count:
		var a:=j*2.39996+i*5.3+.37*t
		var lift:=fposmod(t*(.355+.058*sin(j*2.192))+j*.6173,1.)
		var r:=(.64+.31*sin(j*4.4))*(1.-.58*lift)
		var pos:=Vector3(r*cos(a),.13+.97*lift,.75*r*sin(a))
		var shine:=sin(PI*lift)*(.073+.85*weight+burst*.97+sin(PI*fill))
		var basis:=Basis.from_euler(Vector3(0,a,.28*sin(t+j))).scaled(Vector3.ONE*maxf(shine,.001))
		cloud.set_instance_transform(j,Transform3D(basis,pos))
		cloud.set_instance_color(j,light.lerp(Color("ffe39a"),.46+.42*cos(2.394*j+t)))

func update_scene(t:float,heat:Vector3,reveal:float,since:float) -> void:
	var confirm:=smoothstep(.0,.14,since)*(1.-smoothstep(.14,.71,since))
	var aiming:=heat.y>.57
	if aiming and not was_aiming: hit_age=t
	was_aiming=aiming
	var flight:=t-hit_age if aiming else 2.
	var delay:=1.-smoothstep(.0,.182,flight)
	arrow.position=hit+Vector3(.314,.114,.55)*delay
	arrow.rotation.z=.23*sin(flight*72.)*exp(-12.*maxf(.0,flight-.18))*(1.-delay)
	for i in 3:
		var open:=smoothstep(.113*i,.774+.113*i,reveal)
		var weight:=clampf(heat[i],0.,1.)
		var pulse:=weight*confirm
		var up:=1.-pow(1.-open,3.)+sin(open*PI)*.039
		var step:=maxf(.001,up)
		stands[i].visible=open>.0001
		shadows[i].visible=open>.0001
		shadows[i].transparency=1.-open
		stands[i].scale=Vector3(step,step,step)
		var lift:=smoothstep(.04,.96,open)+.11*sin(open*PI)
		pieces[i].scale.y=maxf(.006,lift)*(1.+.034*weight)
		pieces[i].position.y=.017*weight*open
		glints[i].emission_energy_multiplier=.11+weight*(.79+.11*sin(t*4.9))+pulse*.89+sin(PI*open)
		_animate_sparks(i,t,weight,open,pulse)
	for flag:Node3D in pennants:
		flag.rotation.y=.22*sin(t*3.8)+.11*sin(t*6.3)
		flag.rotation.z=.057*sin(t*4.06+.4)
	hearth.advance(t,since if heat.x>.5 else -1.,smoothstep(.0,.52,reveal),heat.x*.36+.52*confirm*heat.x,0.)
	hearth.flare.light_energy*=.62
	var ritual:=heat.z
	var moment:=since if since>=0. and ritual>.5 else .54*ritual
	rite.liquid.set_shader_parameter("age",t)
	rite.liquid.set_shader_parameter("moment",moment)
	rite.carved.set_shader_parameter("ignition",moment)
	rite.gem.emission_energy_multiplier=.43+1.48*ritual+confirm*ritual
	rite.light.light_energy=(.24+.768*ritual+.16*confirm*ritual)*(.94+.082*sin(t*8.8))
	for i in rite.lamps.size():
		var lamp:Node3D=rite.lamps[i]
		lamp.rotation.z=.11*cos(t*9.71+i)
		lamp.scale.y=.88+.13*sin(t*11.4+i)+.24*ritual
