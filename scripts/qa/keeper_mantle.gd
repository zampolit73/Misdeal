extends RefCounted
## WIZARD 2.4. Instance-local tailoring for the three cuts. All routines
## use the existing skeleton's rest coordinates (X right, Z toward player).
const CUTS := ["A","B","C"]


static func selected() -> String:
	var cut := OS.get_environment("WIZARD_CUT")
	return "B" if cut.is_empty() else (cut if cut in CUTS else "")


# Recut the two leaves, cord and turned lining together. The old hem
# runs horizontally out over the arm. Fold it back into a long lapel.
# Preserve the high neckline sampled by the hood contact solver.
static func lapel(p: Vector3, original: Vector3, cut: String) -> Vector3:
	var x := absf(p.x)
	var side := signf(p.x)
	var fit := 1.-smoothstep(1.37,1.57,p.y)
	var front := smoothstep(.02,.61,p.z)
	var edge := maxf(0.,x-.50)
	var scale := .22 if cut=="A" else (.29 if cut=="B" else .246+.059*side)
	var shrink := edge/(1.+edge*5.2)
	var w := lerpf(shrink*.57+edge*.43,shrink*.69+edge*scale*.60,front)
	var fold := smoothstep(.60,1.13,x)*front
	# Restore a monotone fall along the grain. The old hem curved
	# back up at the front when compressed, leaving little points.
	var hem := .89*(original.y-.42)+.026*(x-.85)
	if cut=="C": hem += .075*side
	var t := x+.17*p.y
	p.x += side*(w-edge)*fit
	p.y = lerpf(p.y,hem,fit*front*smoothstep(.43,.78,x))
	p.z -= (.39 if cut=="A" else .335)*fold*fit
	if cut=="B":
		# Hide the previous lapel seam beneath the outer embroidered leaf.
		var inset := front*smoothstep(.39,.64,x)*(1.-smoothstep(1.23,1.53,p.y))
		p.z -= .15*inset
	if cut=="C":
		p.z += .046*sin(37.*t+1.6*side)*front*fit*smoothstep(.35,.8,x)
	return p


# Keep the clasp rigid across stone, bezel and backplate.
static func seat(data: Array, cut: String) -> void:
	var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	for i in points.size():
		var s := signf(points[i].x)
		var pin := Vector3(.683*s,1.274-.010*s,.946+.009*s)
		var center := Vector3(.614*s,1.267,.973)
		var size := 1.
		if cut=="B":
			# Recess the original backing pins under the new shoulder fabric.
			center.z = .694
			size = .65
		elif cut=="A":
			center = Vector3(.566*s,1.251,.963)
			size = .77
		elif cut=="C":
			center = Vector3(.599*s,1.226+.081*s,.970)
			size = .82
		points[i] = center+(points[i]-pin)*size
	data[Mesh.ARRAY_VERTEX] = points


static func wrap(p: Vector3, u: float, v: float, cut: String) -> Vector3:
	var a := absf(u)
	var free := 1.-smoothstep(.59,.98,a)
	var gather := sin(PI*v)
	if cut=="A":
		# Stand collar and an angular V. Shorten the bib so the stole
		# falls separately on either side of the open centre front.
		var notch := sqrt(u*u+.0036)-.06
		p.y = lerpf(p.y,1.018+.609*notch-v*(.36+.08*a),.92*free)
		p.z -= .058*gather*free
		p.x *= .95
	elif cut=="B":
		# The heavy lower fold is held up at both ends. The diagonal
		# return has its own tucked valley beneath the two garnets.
		p.y -= .082*v*free
		p.z += .068*free*gather*sin(13.*v+1.9*u-.48)
		p.x *= 1.018
	else:
		# Broad cross-body wrap. Keep the hanging tail on screen left.
		var skew := smoothstep(-.83,.63,u)
		var bias := .873+.573*skew-.745*v+.213*v*skew
		var hanging := exp(-pow((u+.42)*3.2,2.))
		bias += .041*sin(u*7.+v*3.)-.192*v*hanging
		bias -= pow(clampf(v,0.,1.),8.)*(.041*sin(49.*u)+.027*cos(88.*u))
		p.y = lerpf(p.y,bias,free*.92)
		p.x -= .147*free*v
		p.z += free*gather*(.035+.053*sin(14.*v-2.7*u+.24*sin(u*11.)))
	return p


# The stole, side clasp and tied charms are three alternative pieces
# of the same costume. Bake one skinned surface per outfit, no scene
# lights, unlit decals, separate physics bodies or per-frame rebuild.
const GOLD := Color(.54,.273,.074)
const WIRE := Color(.78,.483,.202)
const BRONZE := Color(.30,.122,.041)
const RUBY := Color(.54,.026,.008)
const LINING := Color(.042,.013,.024)
var brush := SurfaceTool.new()
var vertex_count := 0
var spine: int
var pinned := false
var brooch: Array[int] = []


func _vertex(p: Vector3, n: Vector3, dye: Color, metal := 1.) -> void:
	var side := 0 if p.x<0. else 1
	var w := .82*smoothstep(.15,.55,absf(p.x))*smoothstep(.41,1.23,p.y)
	if pinned:
		# Cast the entire aigrette on the left clavicle as one rigid piece.
		side = 0
		w = 1.
	brush.set_bones(PackedInt32Array([spine,brooch[side],0,0]))
	brush.set_weights(PackedFloat32Array([1.-w,w,0.,0.]))
	brush.set_color(Color(dye.r,dye.g,dye.b,metal))
	brush.set_normal(n.normalized())
	brush.add_vertex(p)
	vertex_count += 1


func _cell(k: int, step: int) -> void:
	for i: int in [k-step-1,k-step,k,k-step-1,k,k-1]:
		brush.add_index(i)


func _cord(path: PackedVector3Array, radius: float, tone: Color, facets := 6) -> void:
	var idx := vertex_count
	for j in path.size():
		var axis := (path[mini(j+1,path.size()-1)]-path[maxi(0,j-1)]).normalized()
		var lateral := axis.cross(Vector3.BACK).normalized()
		var up := lateral.cross(axis)
		for k in range(facets+1):
			var n := lateral*cos(TAU*k/facets)+up*sin(TAU*k/facets)
			_vertex(path[j]+n*radius,n,tone)
			if k and j: _cell(idx,facets+1)
			idx += 1


func _inlay(c: Vector3, w: float, h: float, gem: Color) -> void:
	var pts := PackedVector3Array()
	for i in 5:
		var a := PI*i*.5
		pts.append(c+Vector3(w*cos(a),h*sin(a),0.))
	for k in 4:
		var tip := c+Vector3.BACK*w*.58
		var n := (pts[k]-tip).cross(pts[k+1]-tip).normalized()
		var idx := vertex_count
		_vertex(tip,n,gem*1.35)
		_vertex(pts[k],n,gem*.52)
		_vertex(pts[k+1],n,gem*.61)
		for j in 3: brush.add_index(idx+j)
	_cord(pts,minf(.010,w*.185),WIRE,7)


func _stole_point(s: float, t: float, q: float) -> Vector3:
	var x := .565-.17*smoothstep(0.,.77,t)+.024*sin(t*5.)+.093*q*(.27+.73*smoothstep(.00,.09,t))
	var z := 1.008+.015*cos(PI*q)+.030*sin(6.*t)-.124*smoothstep(.3,1.,t)-.076*(1.-smoothstep(.0,.060,t))
	return Vector3(s*x,1.244-1.49*t,z)


func _stole(s: float) -> void:
	var idx := vertex_count
	for j in 48:
		for k in 13:
			var q := k/6.-1.
			var p := _stole_point(s,j/47.,q)
			_vertex(p,Vector3(.51*q*s,.12,1.),LINING if absf(q)<.80 else BRONZE,.07)
			if j and k: _cell(idx,13)
			idx += 1
	for q: float in [-.94,-.66,.66,.94]:
		var rib := PackedVector3Array()
		for j in 41:
			rib.append(_stole_point(s,j/40.,q)+Vector3.BACK*.005)
		_cord(rib,.009 if absf(q)>.7 else .0045,WIRE if absf(q)>.7 else GOLD)
	for j in 7:
		var t := .112+j*.119
		var at := _stole_point(s,t,0.)+Vector3.BACK*.007
		_inlay(at,.044,.079,BRONZE)
		for edge: float in [-1.,1.]:
			var stem := PackedVector3Array()
			for k in 12:
				var u := k/11.
				var q := edge*(.34+.275*sin(PI*u))
				stem.append(_stole_point(s,t-.057+.114*u,q)+Vector3.BACK*.009)
			_cord(stem,.0045,GOLD,4)
		_inlay(at+Vector3.BACK*.026,.016,.034,WIRE if j%2==0 else RUBY)


func _keeper() -> void:
	var hub := preload("res://scripts/qa/keeper_pelerine.gd").PIN
	# Interlaced outer bezels, four pierced leaves and a round wax seal.
	_inlay(hub,.126,.161,BRONZE)
	for side in 4:
		var axis := Vector3(cos(PI*.5*side),sin(PI*.5*side),0.)
		var across := Vector3.BACK.cross(axis)
		var leaf := PackedVector3Array()
		for k in 19:
			var a := TAU*k/18.
			var point := hub+axis*(.089+.062*cos(a))+across*(.039*sin(a))
			leaf.append(point+Vector3.BACK*.05)
		_cord(leaf,.011,GOLD,6)
		_inlay(hub+axis*.13+Vector3.BACK*.045,.027,.033,WIRE)
	for ring in 3:
		var path := PackedVector3Array()
		for k in 33:
			var a := TAU*k/32.
			var r: float = [.079,.069,.053][ring]
			var point := Vector3(cos(a),sin(a),0.)*r
			path.append(hub+point+Vector3.BACK*(.069+ring*.012))
		_cord(path,.009,WIRE if ring==0 else (BRONZE if ring==1 else GOLD),6)
	for i in 24:
		var a := TAU*i/24.
		var b := TAU*(i+1)/24.
		var idx := vertex_count
		var n := Vector3(.48*cos(a),.48*sin(a),1.).normalized()
		_vertex(hub+Vector3.BACK*.122,n,RUBY*.84)
		_vertex(hub+Vector3(.055*cos(a),.055*sin(a),.092),n,RUBY*.55)
		_vertex(hub+Vector3(.055*cos(b),.055*sin(b),.092),n,RUBY*.55)
		for j in 3: brush.add_index(idx+j)


func _prophet() -> void:
	# The thongs are unequal and follow the diagonal shoulder wrap.
	for j in 3:
		var loop := PackedVector3Array()
		for k in 24:
			var t := k/23.
			loop.append(Vector3(.602-(.136+j*.081)*t-.046*sin(t*PI),
				1.29-t*(.388+j*.103),.994+.154*sqrt(t)))
		_cord(loop,.012,BRONZE)
		_inlay(loop[-1]+Vector3(0.,-.069,.0),.029,.079,GOLD if j==1 else LINING)


static func trim(actor: Node3D, cut: String) -> void:
	var atelier := new()
	atelier.spine = actor.chest
	for side in 2:
		atelier.brooch.append(actor.drape.joints[side*actor.drape.PANEL+8])
	if cut=="B":
		atelier.pinned = true
		atelier.brooch[0] = actor.drape.chain_joints[0]
	atelier.brush.begin(Mesh.PRIMITIVE_TRIANGLES)
	match cut:
		"A":
			atelier._stole(-1.)
			atelier._stole(1.)
		"B": atelier._keeper()
		"C": atelier._prophet()
	var piece := MeshInstance3D.new()
	piece.name = "KeeperRegalia"
	piece.mesh = atelier.brush.commit()
	piece.skin = actor.rig.create_skin_from_rest_transforms()
	piece.skeleton = NodePath("..")
	piece.layers = actor.portrait.layers
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var satin := ShaderMaterial.new()
	satin.shader = Shader.new()
	satin.shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform bool cast_seal;
varying vec3 rest_position;
void vertex(){rest_position=VERTEX;}
void fragment(){
	vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	float loft=clamp(dot(n,normalize(vec3(-.67,.67,.4))),0.,1.);
	float glint=pow(max(0.,dot(n,normalize(vec3(-.28,.45,.82)))),9.);
	vec3 tint=COLOR.rgb;
	float hammer=dot(rest_position,vec3(41.8,53.7,64.9));
	float wear=.73+.18*sin(hammer)+.11*sin(hammer*3.51);
	float purl=.91+.09*cos(hammer*11.3);
	float metal=COLOR.a;
	float ruby=step(.16,tint.r)*(1.-step(.046,tint.g));
	float flash=pow(max(0.,dot(n,normalize(vec3(-.44,.37,.82)))),26.);
	tint=mix(tint*vec3(.69,.77,.94)*wear*purl,vec3(.56,.024,.012)*(1.+.8*loft),ruby);
	ALBEDO=tint*.35;
	METALLIC=.68*metal;
	ROUGHNESS=.91-.47*metal;
	EMISSION=tint*(.19+.57*loft+.82*glint*metal)+flash*metal*vec3(.25,.185,.126);
	EMISSION+=ruby*vec3(.073,.004,.0)*max(n.x,0.0);
	if(cast_seal){
		EMISSION+=mix(vec3(.51,.29,.096),vec3(.39,.046,.019),ruby)*(.57+.55*loft+.21*glint);
	}
}
"""
	satin.set_shader_parameter("cast_seal",cut=="B")
	piece.material_override = satin
	actor.rig.add_child(piece)
	print("KEEPER_CUT ",cut," ",piece.mesh.get_faces().size()/3," trim triangles")
