extends Node3D
## Animated dealer shared by the player hall and the isolated study.
const MantleStudy := preload("res://scripts/qa/keeper_mantle.gd")
const Armhole := preload("res://scripts/qa/keeper_armhole.gd")
var mantle_cut := MantleStudy.selected()
var rig: Skeleton3D
var elbows: Array[int] = []
var wrists: Array[int] = []
var event_arms := preload("res://scripts/event/ritual_anatomy.gd").new()
var chest: int
var head: int
var beard: int
var eyes: Array[int] = []
var lids: Array[int] = []
var irises: Array[int] = []
var brows: Array[int] = []
var glance := 0.0
var head_follow := 0.0
var _beard_clock := -INF
var _beard_root := Vector2.ZERO
var _beard_tip := Vector2.ZERO
var morning_sun := Vector3.ZERO
var face_layers: Array[ShaderMaterial] = []
var sleeves: Array[ShaderMaterial] = []
# Two independent fabric masses follow the solved forearm in rig space.
# Only their residual motion reaches the material. The bones stay authoritative.
var _arm_support: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]
var _cloth_pos: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]
var _cloth_speed: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]
var _cloth_clock: Array[float] = [-INF,-INF]
var mouth_pose := Vector3.ZERO
var expression := Vector4.ZERO
var digits: Array[int] = []
var hands := preload("res://scripts/qa/dealer_hands.gd").new()
var portrait: MeshInstance3D
const KeeperActing := preload("res://scripts/qa/keeper_acting.gd")
var acting := KeeperActing.new()
var _signet_lift := Vector3.ZERO
var _signet_turn := 0.0
var performance := preload("res://scripts/qa/keeper_face.gd").new()

# Runtime glTF images may arrive without a mip chain. Generate it once per
# shared source texture so the material on each lock samples the same levels.
func _filter_maps(meshes: Array[Node]) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var filtered := {}
	for child: Node in meshes:
		var part := child as MeshInstance3D
		for index: int in range(part.mesh.get_surface_count()):
			var mat := part.mesh.surface_get_material(index) as StandardMaterial3D
			if mat == null:
				continue
			# COLOR_0 stores four visibility masks, including when the raw
			# geometry is viewed without the costume study enabled.
			mat.vertex_color_use_as_albedo = false
			if mat.albedo_texture == null:
				continue
			var source := mat.albedo_texture
			if not filtered.has(source):
				filtered[source] = source
				var img := source.get_image()
				if img != null and not img.is_empty() and not img.has_mipmaps() and not img.is_compressed():
					if img.generate_mipmaps() == OK:
						var texture := ImageTexture.create_from_image(img)
						filtered[source] = texture
						filtered[texture] = texture
			mat.albedo_texture = filtered[source]

# Match the seven-sided sweeps in dealer_body.py by bind position.
# The export may reorder vertices or split normals between triangles.
const Tailor := preload("res://scripts/qa/keeper_tailor.gd")
const Groom := preload("res://scripts/qa/keeper_groom.gd")


func _lock_station(guide: int, station: int) -> Vector3:
	var u := guide/22.0
	var t := station/15.0
	var start := 1.68+0.285*u*u+0.006*cos(guide*4)
	var end := 1.082+0.196*pow(absf(u),1.85)+0.037*sin(7*guide)+0.023*cos(1.7*guide)
	var curl := 0.023*sin(t*10+u*4)+0.009*sin(14*t+guide*0.67)
	var x := 0.294*u*(1.0-0.43*pow(t,2.25))+curl*t+0.011*sin(PI*t)*u+0.008*sin(11*t+3*u)
	var z := 0.849-0.167*u*u+0.057*t+0.018*cos(7*t+guide)+0.020*sin(PI*t*1.3+u*5)
	return Vector3(x,lerpf(start,end,t),z-0.062*pow(maxf(0,1-t*7),2))

func _shape_locks() -> void:
	var source := portrait.mesh as ArrayMesh
	if source == null or source.get_blend_shape_count()!=0:
		return
	var shaped := ArrayMesh.new()
	var rings := 0
	for surface: int in range(source.get_surface_count()):
		var data := source.surface_get_arrays(surface)
		var finish := source.surface_get_material(surface)
		if finish != null and finish.resource_name in ["IronGrey","Charcoal","Silver"]:
			rings += _taper_rings(data)
		if finish != null and finish.resource_name in ["IronGrey","Charcoal","Silver","Filament"]:
			Groom.fit(data,head,beard,brows,finish.resource_name=="Filament")
		shaped.add_surface_from_arrays(source.surface_get_primitive_type(surface),data)
		shaped.surface_set_material(surface,finish)
		shaped.surface_set_name(surface,source.surface_get_name(surface))
	# Leave substitute heads untouched if their topology differs.
	if rings == 41*4:
		portrait.mesh = shaped
		print("DEALER_LOCKS_FIT ",rings)
	else:
		push_warning("Dealer lock fit skipped, matched %d rings" % rings)

func _taper_rings(data: Array) -> int:
	var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var lookup := {}
	for i: int in range(points.size()):
		var p := points[i]
		if p.y<1.48 or p.y>1.96 or p.z<0.54:
			continue
		var key := Vector3i((p*10000.0).round())
		if not lookup.has(key):
			lookup[key] = []
		lookup[key].append(i)
	var count := 0
	for guide: int in range(-20,21):
		for station: int in range(4):
			var center := _lock_station(guide,station)
			var axis := _lock_station(guide,station+1)-_lock_station(guide,maxi(0,station-1))
			var across := Vector3(-axis.y,axis.x,0).normalized()
			var t := station/15.0
			var radius := 0.027*(1.0-pow(t,1.89))*minf(1,0.48+7*t)+0.00032
			var indices: Array[int] = []
			for corner: int in range(7):
				var a := TAU*corner/7.0
				var ref := center+radius*(across*cos(a)+Vector3.BACK*0.70*sin(a))
				var key := Vector3i((ref*10000.0).round())
				# Include neighbours at a quantization boundary.
				var found := false
				for offset in [Vector3i.ZERO,Vector3i.UP,Vector3i.DOWN,Vector3i.LEFT,Vector3i.RIGHT,Vector3i.BACK,Vector3i.FORWARD]:
					for index: int in lookup.get(key+offset,[]):
						if points[index].distance_squared_to(ref)<1e-10:
							indices.append(index)
							found = true
					if found:
						break
				if not found:
					indices.clear()
					break
			if indices.is_empty():
				continue
			var f := station/4.0
			var taper := 0.085+0.915*smoothstep(-0.09,1.0,f)
			var inset := Vector3(0.009*sin(guide*3.7),0.010+0.006*cos(guide*4.2),-0.032)
			for index: int in indices:
				points[index] = center+(points[index]-center)*taper+inset*(1.0-f)*(1.0-f)
			count += 1
	data[Mesh.ARRAY_VERTEX] = points
	return count

# Shape every panel in the same rest frame, including the folded
# return, so split material boundaries still share their positions.
func _hood_cut(p: Vector3) -> Vector3:
	if p.y<=1.52:
		return p
	# Keep the face binding and the back seam on the same centreline.
	# Apply the same cut to the shell, its inner return and the piping.
	var hood := smoothstep(1.86,2.235,p.y)
	var crown := smoothstep(2.18,2.63,p.y)
	var forward := smoothstep(0.48,1.0,p.z)
	var spine := exp(-pow(p.x*4.7,2.0))
	var arch := p
	var side := smoothstep(0.14,0.54,absf(p.x))
	# Round the cap over the skull. Carry the lip forward independently
	# of the cheek returns, keeping the edge clear of the moving brows.
	var visor := forward*smoothstep(1.96,2.28,p.y)
	arch.x -= signf(p.x)*side*(0.027+0.018*crown)
	arch.y += (0.032+0.012*spine)*crown+0.024*p.x*(1.0-hood)
	var sweep := exp(-pow((absf(p.x)-0.123)*8.0,2.0))
	arch.y += visor*(0.052-0.037*spine+0.021*sweep)-forward*0.008
	arch.z += forward*(0.084+0.044*spine)+visor*(0.033+0.040*spine)-0.026*crown
	var q := arch if hood>=1.0 else _collar_cut(p).lerp(arch,hood)
	var binding := smoothstep(0.65,0.87,p.z)*smoothstep(1.52,1.74,p.y)
	var taper := exp(-pow((p.y-1.766)*5.65,2.0))
	# Release the bias below the temples into a bell above the collar.
	# Keep the neck seam and the shoulder contact field undisturbed.
	var flare := smoothstep(1.52,1.81,p.y)*(1.0-smoothstep(1.88,2.27,p.y))
	q.x += signf(p.x)*side*(0.078*binding*flare+0.048*forward*hood)
	q.z += 0.016*taper*binding
	# Fold running diagonally behind the band, fading into the crown.
	var fall := p.y+0.48*p.z+0.10*p.x
	var crest := exp(-pow((fall-2.626)*9.0,2.0))
	var valley := exp(-pow((fall-2.486)*10.0,2.0))
	var gather := (0.014*crest-0.012*valley)*smoothstep(0.16,0.40,absf(p.x))
	gather *= smoothstep(1.88,2.12,p.y)*smoothstep(0.16,0.51,p.z)*(1.0-smoothstep(0.72,0.98,p.z))
	q += Vector3(signf(p.x),0.36,0.64)*gather
	# A seam pulls the bias-cut side panel from the temple into the collar.
	# Work in the same field on facing, binding and shell, away from the lip.
	var tension := smoothstep(0.17,0.43,absf(p.x))*smoothstep(1.74,1.98,p.y)
	tension *= (1.0-smoothstep(2.36,2.57,p.y))*smoothstep(0.04,0.27,p.z)*(1.0-binding)
	var dart := p.y+0.43*p.z+0.085*p.x-2.351
	var tuck := 0.031*exp(-pow(dart*13.0,2.0))-0.019*exp(-pow((dart-0.102)*18.0,2.0))
	q += tension*tuck*Vector3(signf(p.x),-0.24,0.51)
	# Soften the pointed ridgeline without narrowing the face aperture.
	q.y -= 0.020*spine*crown*exp(-pow(p.x*8.0,2.0))
	q.z += 0.016*crown*cos(p.x*9.0)*spine
	# Compress the far panel into the seam, leaving the brow opening clear.
	var pull_line := p.y+0.31*p.z+0.26*absf(p.x)-2.64+0.052*p.x
	var tension_fold := exp(-pow(pull_line*6.9,2.0))-0.74*exp(-pow((pull_line+0.133)*9.0,2.0))
	var drape_mask := smoothstep(0.13,0.39,absf(p.x))*smoothstep(1.99,2.22,p.y)*(1.0-binding)
	q += Vector3(signf(p.x),0.65,0.62)*drape_mask*(0.016*tension_fold-0.012)
	return q

func _collar_cut(p: Vector3) -> Vector3:
	var weight := smoothstep(1.52,1.92,p.y)*smoothstep(-0.50,0.16,p.z)
	var lip := smoothstep(0.52,0.99,p.z)
	# Broad diagonal tension folds trail back from either temple.
	var flank := smoothstep(0.24,0.50,absf(p.x))
	var seam := p.y+0.45*p.z+0.13*p.x
	var roll := 0.047*exp(-pow((seam-2.41)*8.5,2.0))-0.033*exp(-pow((seam-2.25)*11.0,2.0))
	roll += 0.032*exp(-pow((seam-2.07)*9.0,2.0))
	roll *= flank*smoothstep(-0.07,0.47,p.z)*(1.0-0.65*lip)
	var q := p+weight*Vector3(signf(p.x)*roll,0.30*roll,0.57*roll)
	# Pull the bell in behind the binding. Keep the brow opening clear.
	var flank_fit := smoothstep(0.30,0.71,absf(q.x))*smoothstep(1.53,2.02,q.y)
	var bias := 0.014*sin(11.0*q.z+3.0*q.y+2.0*q.x)
	q.x -= signf(q.x)*flank_fit*(0.105+bias)
	q.y -= 0.061*flank_fit
	q.z -= 0.022*flank_fit
	return q

# Lower the double mantle over the armhole. Apply the same map to
# the shaped edges and garnet settings before material overrides.
func _garment_cut(p: Vector3, mantle: bool) -> Vector3:
	if not mantle:
		return _hood_cut(p)
	var span := smoothstep(0.37,1.13,absf(p.x))
	var cap := smoothstep(1.11,1.79,p.y)
	var drop := span*cap
	var fall := smoothstep(0.60,1.23,absf(p.x))*smoothstep(0.52,1.39,p.y)
	var lapel := smoothstep(0.18,0.68,p.z)*smoothstep(0.21,0.48,absf(p.x))
	var line := absf(p.x)-0.29*p.y+0.052*signf(p.x)
	var pleat := 0.024*sin(16.0*line+0.47)*lapel*(1.0-smoothstep(1.27,1.78,p.y))
	# Let the lapel roll over the collarbone instead of flaring at the corner.
	var roll := smoothstep(0.41,0.84,absf(p.x))*smoothstep(0.85,1.48,p.y)
	roll *= smoothstep(0.14,0.66,p.z)
	var bias := 0.80+0.20*signf(p.x)
	pleat += roll*(0.035-0.066*smoothstep(0.62,0.95,absf(p.x)))
	# Draw the two layers into the pin and fan them over the sleeve.
	# Work below the collar samples so the shoulder contact stays intact.
	var hem := smoothstep(0.61,1.08,absf(p.x))*(1.0-smoothstep(1.31,1.57,p.y))
	hem *= smoothstep(0.17,0.57,p.z)*smoothstep(0.30,0.96,p.y)
	var run := absf(p.x)+0.42*p.y+0.024*signf(p.x)
	var ridge := 0.058*exp(-pow((run-1.32)*12.0,2.0))-0.029*exp(-pow((run-1.44)*19.0,2.0))
	pleat += hem*(0.046+ridge)
	# Rake two folds back into the fastening, then let the hanging layer relax.
	var strain := absf(p.x)+0.26*p.y-1.156+0.041*p.x
	var slack := exp(-pow((p.y-0.91)*3.7,2.0))
	pleat += hem*slack*(0.039*exp(-pow(13.0*strain,2.0))-0.026*exp(-pow(19.0*(strain+0.076),2.0)))
	# Both cape leaves, settings and bindings roll together over the deltoid.
	# Draw the front down from the brooch, with the rear yoke still seated.
	var apron := smoothstep(0.55,1.05,absf(p.x))*smoothstep(-0.12,0.54,p.z)
	apron *= smoothstep(0.48,1.07,p.y)*(1.0-smoothstep(1.51,1.76,p.y))
	var welt := absf(p.x)+0.56*p.y-1.68+0.045*p.x
	var sweep := exp(-pow(welt*9.4,2.0))-0.52*exp(-pow((welt-0.12)*12.0,2.0))
	pleat += apron*(0.082+0.067*sweep)
	# Front and back of the mantle share a compression field anchored
	# below the pinned shoulder. The two ridges converge at the clasp.
	var falloff := smoothstep(0.39,0.93,p.y)*(1.0-smoothstep(1.3,1.56,p.y))
	var fan := absf(p.x)-0.83+0.37*(p.y-1.10)+0.042*p.x
	var ridge_width := 0.095+0.072*maxf(0.0,1.32-p.y)
	var crease := 0.077*exp(-pow(fan/ridge_width,2.0))
	crease -= 0.048*exp(-pow((fan+1.27*ridge_width)/(0.71*ridge_width),2.0))
	pleat += falloff*lapel*crease
	var spread := 0.043*hem-0.046*drop-0.091*fall-0.04*roll+0.082*apron
	return p+Vector3(signf(p.x)*spread,-0.166*drop-0.174*fall-0.093*roll*bias-0.061*hem-apron*(0.119+0.026*p.x),0.034*drop-0.057*fall+pleat)

# A continuous field across seam duplicates keeps the woven cuff attached.
func _sleeve_cut(p: Vector3) -> Vector3:
	var x := absf(p.x)
	var sign_x := signf(p.x)
	var upper := smoothstep(0.53,1.04,x)*(1.0-smoothstep(0.96,1.54,x))
	var arm := smoothstep(0.96,1.52,x)
	var wrist := smoothstep(0.76,1.32,p.z)
	var center := 1.36+0.36*clampf(p.z,0.0,1.04)
	var gather := 0.016*sin(18.0*p.z+4.0*x+sign_x)*arm*(1.0-wrist)
	var take_in := (x-center)*arm*(0.14+0.09*wrist)
	var height := (p.y-0.46)*arm*(0.15+0.08*wrist)
	var slope := upper*(0.052+0.16*smoothstep(0.78,1.54,p.y))
	var fitted := p+Vector3(-sign_x*(take_in+0.036*upper),-height-slope+gather,-0.044*upper)
	# Both strips, their folded returns and the two sewn cords share
	# the same spatial map. Seat them on a sloping oval, leaving the
	# innermost liner free. Preserve the thickness of the turned edge.
	var seat := smoothstep(1.015,1.233,p.z)
	if seat>0.0:
		var along := clampf((p.z-1.19)/0.255,0.0,1.0)
		var offset := Vector2(x-1.679-0.034*along,p.y-0.469+0.030*along)
		var oval := Vector2(1.0,0.84 if offset.y>=0.0 else 0.67)
		var radius := (offset/oval).length()
		if radius>0.001:
			var ease := 0.48*seat*smoothstep(0.125,0.194,radius)
			var delta := 0.115*tanh((0.263-0.050*along-radius)/0.115)*ease
			var roll := offset*(delta/radius)
			fitted += Vector3(sign_x*roll.x,roll.y,0.0)
	# Remove bulk from the upper arm and let the gathered velvet
	# flare just before the cuff. Keep the underside clear of the book.
	var bell := smoothstep(0.36,0.80,p.z)*(1.0-smoothstep(0.92,1.19,p.z))
	fitted.y -= 0.048*upper*smoothstep(0.79,1.32,p.y)
	fitted.y += 0.023*bell*smoothstep(0.47,0.84,p.y)
	if mantle_cut=="B":
		# Carry the cuff's rear welt up the forearm. Its front edge and
		# turned lining stay at the hand. The same field tapers the velvet
		# and its separate sewn cords without cutting the original skin.
		var reach := smoothstep(0.39,1.11,p.z)*(1.0-smoothstep(1.17,1.37,p.z))
		var taper := smoothstep(0.27,0.73,p.z)*(1.0-smoothstep(1.01,1.28,p.z))
		var axis := 1.25+0.37*p.z
		fitted.x -= sign_x*(0.102*reach+0.18*(x-axis)*taper)
		fitted.y += 0.084*reach-0.14*(p.y-0.55)*taper
		fitted.z -= 0.185*reach
	return fitted

func _cut_piece(p: Vector3, mantle: bool, sleeve: bool) -> Vector3:
	return _sleeve_cut(p) if sleeve else _garment_cut(p,mantle)

# The GLB has 64 yarns and one duplicate at the UV cut. Fit a soft
# section to each ring about its original centre. Keep one displacement
# per bind position so the separate gold piping never opens a crack.
func _tailor_rings(source: ArrayMesh) -> Dictionary:
	if source.get_surface_count()!=3:
		return {}
	var moved := {}
	var anchors := PackedVector3Array()
	for surface: int in range(2):
		var data := source.surface_get_arrays(surface)
		var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
		var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		# The cuff's V is arc length measured per yarn. Match by rank
		# down each warp, not by V across the non-planar binding.
		var columns := {}
		for i: int in range(uv.size()):
			var u := uv[i].x
			if not columns.has(u):
				columns[u] = {}
			columns[u][uv[i].y] = i
		var warp := columns.keys()
		warp.sort()
		if warp.size()!=65:
			return {}
		var stations := 52 if surface==0 else 12
		var rows: Array[PackedInt32Array] = []
		for j in range(stations):
			rows.append(PackedInt32Array())
		for u: float in warp:
			var order: Array = columns[u].keys()
			if order.size()!=stations:
				return {}
			order.sort()
			for j in range(stations):
				rows[j].append(columns[u][order[j]])
		for station in range(stations):
			var row := rows[station]
			if surface==1 and (station==0 or station==stations-1):
				for j in range(64):
					anchors.append(points[row[j]])
			var centre := Vector3.ZERO
			for j in range(64):
				centre += points[row[j]]/64.0
			var ease := smoothstep(0.41,0.91,absf(centre.x))
			# Firm interlining in the turned cuff. The hanging sleeve
			# retains more of the asymmetric settled section.
			var cuff := smoothstep(0.92,1.20,centre.z)
			var mix_weight := ease*(0.68+0.21*cuff)
			# Ascending V runs from the wrist back to the shoulder. Trim
			# only the free sleeve. The sewn edge and all cap rings stay put.
			var take_in := 0.0
			if mantle_cut=="B" and surface==0:
				take_in = .115*smoothstep(8.,16.,station)*(1.-smoothstep(32.,40.,station))
			for j in range(64):
				var p := points[row[j]]
				var avg := p*7.0
				for k in range(1,7):
					var l: int = row[(j+64-k)%64]
					var r: int = row[(j+k)%64]
					avg += (points[l]+points[r])*(7-k)
				# Compensate for the kernel's attenuation of the fundamental.
				var q := centre+(avg/49.0-centre)*1.03947
				var fit := p.lerp(q,mix_weight).lerp(centre,take_in)
				moved[p] = fit
				if j==0:
					moved[points[row[64]]] = fit
	# The six-sided cords have no usable UVs. Their two centrelines
	# are exactly the edge yarns of the jacquard (radii .007 and .008).
	var gold: PackedVector3Array = source.surface_get_arrays(2)[Mesh.ARRAY_VERTEX]
	for p in gold:
		if moved.has(p):
			continue
		var best := 0.009*0.009
		var delta := Vector3.ZERO
		for anchor in anchors:
			var distance := anchor.distance_squared_to(p)
			if distance<best:
				best = distance
				delta = moved[anchor]-anchor
		moved[p] = p+delta
	return moved

# Rebuild the fit normals from area-weighted faces across UV cuts and
# material splits. Retain the source orientation even on folded returns.
func _sleeve_normals(pieces: Array[Array]) -> void:
	var totals := {}
	for data: Array in pieces:
		var v: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = data[Mesh.ARRAY_INDEX]
		for j in range(0,idx.size(),3):
			var a := v[idx[j]]
			var b := v[idx[j+1]]
			var c := v[idx[j+2]]
			var n := (b-a).cross(c-a)
			totals[a] = totals.get(a,Vector3.ZERO)+n
			totals[b] = totals.get(b,Vector3.ZERO)+n
			totals[c] = totals.get(c,Vector3.ZERO)+n
	for data: Array in pieces:
		var v: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
		for j in range(v.size()):
			var n: Vector3 = totals.get(v[j],Vector3.ZERO)
			if n.length_squared()>1.0e-14:
				if n.dot(normals[j])<0.0:
					n = -n
				normals[j] = n.normalized()
		data[Mesh.ARRAY_NORMAL] = normals

# The first 44 warp stations end at the brass cuff seam. Filter along
# each yarn, keeping the radial shape, UV seam and cuff endpoints intact.
func _ease_sleeve(data: Array) -> void:
	var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
	var grid := {}
	var rows := {}
	for i: int in range(uv.size()):
		var key := Vector2i(roundi(uv[i].x*2048),roundi((1.0-uv[i].y)*2048))
		grid[key] = i
		rows[key.y] = true
	var order := rows.keys()
	order.sort()
	if order.size()<44:
		push_warning("Missing sleeve stations")
		return
	var relaxed := points.duplicate()
	var softened := normals.duplicate()
	var changed := 0
	for i: int in range(uv.size()):
		var row := order.bsearch(roundi((1.0-uv[i].y)*2048))
		if row<4 or row>39:
			continue
		var u := roundi(uv[i].x*2048)
		var pos := Vector3.ZERO
		var axis := Vector3.ZERO
		var total := 0.0
		for j: int in range(-4,5):
			var sample_id: int = grid.get(Vector2i(u,order[row+j]),-1)
			if sample_id<0:
				continue
			var w := float(5-absi(j))
			pos += points[sample_id]*w
			axis += normals[sample_id]*w
			total += w
		if total<24.9 or axis.length_squared()<0.001:
			continue
		var ease := smoothstep(4,11,row)*(1.0-smoothstep(35,40,row))
		relaxed[i] = points[i].lerp(pos/total,0.83*ease)
		softened[i] = normals[i].lerp(axis.normalized(),0.84*ease).normalized()
		changed += 1
	data[Mesh.ARRAY_VERTEX] = relaxed
	data[Mesh.ARRAY_NORMAL] = softened
	print("DEALER_SLEEVE_EASE ",changed)

func _fit_garment(part: MeshInstance3D, mantle: bool, sleeve: bool = false) -> void:
	var source := part.mesh as ArrayMesh
	if source==null or source.get_blend_shape_count()>0:
		return
	var shaped := ArrayMesh.new()
	var rings := _tailor_rings(source) if sleeve else {}
	var pieces: Array[Array] = []
	for surface: int in range(source.get_surface_count()):
		var data := source.surface_get_arrays(surface)
		var label := source.surface_get_material(surface).resource_name
		if mantle and label in Tailor.METAL:
			Tailor.seat_pin(data)
			if not mantle_cut.is_empty(): MantleStudy.seat(data,mantle_cut)
			pieces.append(data)
			continue
		if sleeve:
			var raw: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
			for i in range(raw.size()):
				raw[i] = rings.get(raw[i],raw[i])
			data[Mesh.ARRAY_VERTEX] = raw
			if surface==0:
				_ease_sleeve(data)
		var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var original := points.duplicate() if mantle and not mantle_cut.is_empty() else PackedVector3Array()
		var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
		for i: int in range(points.size()):
			var p := points[i]
			if not mantle and not sleeve and p.y<=1.52:
				continue
			var q := _cut_piece(p,mantle,sleeve)
			var basis := Basis(_cut_piece(p+Vector3.RIGHT*0.001,mantle,sleeve)-q,
				_cut_piece(p+Vector3.UP*0.001,mantle,sleeve)-q,_cut_piece(p+Vector3.BACK*0.001,mantle,sleeve)-q)
			basis = basis.scaled(Vector3.ONE*1000.0)
			if basis.determinant()<0.12:
				push_warning("Garment deformation skipped: compressed fold")
				return
			normals[i] = (basis.inverse().transposed()*normals[i]).normalized()
			points[i] = q
		data[Mesh.ARRAY_VERTEX] = points
		data[Mesh.ARRAY_NORMAL] = normals
		if mantle:
			for j in points.size():
				points[j] = Tailor.panel(points[j])
				if not mantle_cut.is_empty(): points[j] = MantleStudy.lapel(points[j],original[j],mantle_cut)
			data[Mesh.ARRAY_VERTEX] = points
			Tailor._normals(data)
		elif label=="Midnight":
			Tailor.shape_shell(data)
		pieces.append(data)
	if sleeve:
		_sleeve_normals(pieces)
		print("DEALER_TAILOR ",part.name," ",rings.size())
	elif not mantle and mantle_cut=="B":
		Tailor.thin_hood(pieces,source)
	for surface: int in range(pieces.size()):
		shaped.add_surface_from_arrays(source.surface_get_primitive_type(surface),pieces[surface])
		shaped.surface_set_material(surface,source.surface_get_material(surface))
		shaped.surface_set_name(surface,source.surface_get_name(surface))
	part.mesh = shaped
	print("DEALER_FIT ",part.name," ",shaped.get_surface_count())

# Three damped cloth guides share the head pivot, but rotate relative to
# Chest. The scalp stays on Head and the lower return rests on the mantle.
var collar_material: ShaderMaterial
var hood_guides: Array[int] = []
var hood_target := Vector2.ZERO
var hood_last := -INF
var _garment_time := -INF
var hood_angles := [Vector2.ZERO,Vector2.ZERO,Vector2.ZERO]
var hood_speed := [Vector2.ZERO,Vector2.ZERO,Vector2.ZERO]

# Sample the top of the tailored mantle in bind space, including its
# fractional Head weight. The folded return below the seam stays tucked.
var contact_joints: Array[int] = []
var contact_points: Array[Vector4] = []
var shoulder_caps: Array[Vector4] = []
var compression := Vector2.ZERO
var contact_need := Vector2.ZERO
var front_folds: Array[int] = []
var pressure_map: Array[Vector2] = [Vector2.ZERO,Vector2.ZERO]
var contact_residual := 0.0

func _freedom(p: Vector3) -> float:
	return smoothstep(1.47,1.89,p.y)*smoothstep(-0.25,0.60,p.z)

func _front_share(p: Vector3) -> float:
	return smoothstep(0.36,0.59,p.z)*smoothstep(1.78,1.83,p.y)

# Signed crosswind, unpaused road time and gust strength. Only the
# pavilion supplies a load. Hall rigs keep their original zero input.
var road_air := Vector3.ZERO
var drape := preload("res://scripts/qa/dealer_drape.gd").new()
var cap_patches: Array[Vector4] = []
var shoulder_shift: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]
var torso := Vector3.ZERO
var torso_speed := Vector3.ZERO
var shoulder_lag := Vector2.ZERO
var shoulder_speed := Vector2.ZERO

# The eyes lead, the trunk follows. Integrate the weight shift before the
# cloth step. Time jumps are camera cuts, not impulses.
func _carry(time: float, breath: float, selected: int, beat: float) -> void:
	var dt := time-hood_last
	var drive := head_follow+0.31*window_glance+0.14*sin(idle_age*0.63)*smoothstep(2.0,4.5,idle_age)
	var goal := Vector3(0.044*drive,0.013*breath-0.025*beat,0.029*breath+0.056*absf(drive)+0.098*beat)
	goal.z += (0.042*vigil+0.049*scrutiny-0.026*mood)*(1.0-beat)
	goal.y -= 0.011*scrutiny
	# The player owns the card as soon as a choice is committed. The
	# existing cloth integrator settles the old weight over the new pose.
	var attend := 1.0 if selected<0 else 0.0
	goal += attend*(acting.body+Vector3(0.090*acting.inclination,-0.025*acting.study,0.102*acting.study+0.078*acting.challenge))
	goal.y += 0.013*breath
	goal.z += 0.027*breath+0.018*acting.speech_accent
	var rest_weight := smoothstep(1.7,4.9,idle_age)*(1.0-beat)
	goal.x += rest_weight*(0.016*sin(time*0.423)+0.009*sin(time*0.217+0.64))
	goal.z += 0.012*_residue.z-0.009*_residue.w+rest_weight*0.009*cos(time*0.311)
	var reach := Vector2(beat if selected==1 else 0.0,beat if selected==0 else 0.0)
	var lift := reach*0.072+Vector2(-1.0,1.0)*drive*0.034+Vector2.ONE*breath*0.033
	if drape.keeper:
		lift += .050*reach-.021*Vector2(reach.y,reach.x)
	var counter := 0.030*acting.inclination+acting.shoulders
	lift += Vector2(-counter,counter+_signet_lift.y*0.34)*attend
	lift += Vector2(-1.0,1.0)*rest_weight*0.008*sin(0.49*time+0.51)
	if dt<0.0 or dt>0.25:
		torso = goal
		torso_speed = Vector3.ZERO
		shoulder_lag = lift
		shoulder_speed = Vector2.ZERO
	elif dt>0.0:
		var steps := maxi(1,ceili(dt*120.0-0.00001))
		var h := dt/steps
		for tick in range(steps):
			torso_speed += ((goal-torso)*118.0-torso_speed*17.0)*h
			torso += torso_speed*h
			shoulder_speed += ((lift-shoulder_lag)*196.0-shoulder_speed*19.5)*h
			shoulder_lag += shoulder_speed*h
	var roll := -0.33*torso.x
	var twist := 0.72*torso.x+0.055*(reach.x-reach.y)
	var turn := Quaternion(Vector3.UP,twist)*Quaternion(Vector3.BACK,roll)*Quaternion(Vector3.RIGHT,0.42*torso.z)
	rig.set_bone_pose_rotation(chest,turn)
	_offset(chest,torso*Vector3(0.61,1.0,0.28))
	for i in range(2):
		var side := -1.0 if i==0 else 1.0
		shoulder_shift[i] = Vector3(side*breath*0.009,shoulder_lag[i],0.48*shoulder_lag[i]+0.046*reach[i])
		if drape.keeper:
			shoulder_shift[i] += Vector3(-side*.039,0.,.057)*reach[i]
		_offset(rig.get_bone_parent(elbows[i]),shoulder_shift[i])


func _drape_step(dt: float) -> void:
	var frame := rig.get_bone_pose(chest)*rig.get_bone_rest(chest).affine_inverse()
	# Feed pressure into the free rows before the stretch and contact
	# constraints. The backing, chain and clasp then share the solved pose.
	if road_air.x!=0.0 and drape.ready and dt>0.0 and dt<=0.25:
		var push := clampf(road_air.x,-1.5,1.5)
		var impulse := Vector3(4.6*push,1.6*absf(push),2.2*absf(push))*minf(dt,0.10)
		for i in drape.COUNT:
			var free: float = drape.mobility[i]
			if free>0.0:
				var shelter := clampf(0.78-0.25*drape.rest[i].x*push,0.45,1.0)
				drape.velocity[i] += impulse*(free*free*shelter)
	drape.advance(rig,frame,shoulder_shift,dt)
	if collar_material!=null:
		collar_material.set_shader_parameter("sling_motion",frame.basis*drape.sling if drape.keeper else drape.sling)
		if drape.keeper:
			var differential := drape.offset(drape.pins[1])-drape.offset(drape.pins[0])
			collar_material.set_shader_parameter("gather",frame.basis*differential)


# In a linked ritual the final elbow, wrist and collar all change after
# pose(). Use those supports exactly once, including on two-card returns.
func finish_event_cloth() -> void:
	if not is_finite(_garment_time): return
	var time := _garment_time
	_garment_time = -INF
	for h in 2:
		var joint := rig.get_bone_parent(elbows[h])
		shoulder_shift[h] = (rig.get_bone_pose_position(joint)-rig.get_bone_rest(joint).origin).limit_length(.22)
		if drape.keeper:
			# Carry the seam with the outer third of the deltoid. Measure
			# its rotation in the chest frame, without applying torso roll
			# twice. Do not feed this garment offset back into the arms.
			var bind := rig.get_bone_rest(elbows[h]).origin.normalized()
			var arm := rig.get_bone_pose_rotation(joint)*rig.get_bone_pose_position(elbows[h]).normalized()
			var roll := ((arm-bind)*Vector3(.158,.21,.115)).limit_length(.104)
			shoulder_shift[h] = (shoulder_shift[h]+roll).limit_length(.27)
			if sleeves.size()==2:
				var seam := shoulder_shift[h]
				sleeves[h].set_shader_parameter("strain",Vector2(
					clampf(3.2*seam.z+1.6*seam.y,0.,1.16),clampf(4.5*seam.y,-.68,1.)))
		if sleeves.size()==2:
			var bend := rig.get_bone_global_pose(elbows[h]).origin
			sleeves[h].set_shader_parameter("sleeve_load",event_arms.sleeve_load[h])
			_dress_arm(h,time,bend,rig.get_bone_global_pose(wrists[h]).origin)
	_drape_step(time-hood_last)
	var rest_aim := hood_target
	var angles := rig.get_bone_pose_rotation(head).get_euler(EULER_ORDER_YXZ)
	hood_target = Vector2(angles.y,angles.x)
	_settle_hood(time,angles.z)
	hood_target = rest_aim


func deal_corner(age: float) -> Vector3:
	# Track the fitted left wrist until release, then use the same fully
	# extended IK goal even while the forearm is already retracting.
	var wrist := rig.get_bone_global_pose(wrists[0]).origin
	var shoulder := rig.get_bone_parent(elbows[0])
	var goal := rig.get_bone_global_rest(shoulder).origin+rig.get_bone_pose_position(elbows[0])
	goal += rig.get_bone_pose_position(wrists[0])+hands.PASS_OFFSET
	var anchor := wrist.lerp(goal,smoothstep(0.19,0.212,age))
	return rig.to_global(anchor)+Vector3(0.14696,0.01156,0.669)

# Solve shoulder and elbow against the same fitted targets as the card.
func _brace(i: int, sweep: float, time: float) -> void:
	var shoulder := rig.get_bone_parent(elbows[i])
	var upper := rig.get_bone_pose_position(elbows[i])
	var lower := rig.get_bone_pose_position(wrists[i])
	var inward := 1.0 if i==0 else -1.0
	var swing := Quaternion(Vector3.UP,inward*0.14*sweep)*Quaternion(Vector3.RIGHT,-0.19*sweep)
	var wrist_turn := Quaternion(Vector3.RIGHT,0.115*sweep)*Quaternion(Vector3.BACK,inward*0.12*sweep)
	var anchor := rig.get_bone_global_rest(shoulder).origin
	var target := anchor+upper+swing*lower
	if i==0:
		target += hands.PASS_OFFSET*hands.carry
	var caress := maxf(hands.outcome,0.0)*(1.0-sweep)*(1.0-hands.hush)
	if i==1:
		target += Vector3(-0.062,0.0,0.035)*caress*sin(hands.stroke*TAU)
		target += _signet_lift
		wrist_turn = wrist_turn*Quaternion(Vector3.BACK,-_signet_turn)*Quaternion(Vector3.RIGHT,-0.55*_signet_turn)
	var root := rig.get_bone_pose(chest)*rig.get_bone_pose_position(shoulder)
	var axis := target-root
	var distance := maxf(0.001,axis.length())
	axis /= distance
	var along := (upper.length_squared()-lower.length_squared()+distance*distance)/(2.0*distance)
	var bend := sqrt(maxf(0.0,upper.length_squared()-along*along))
	var pole := (anchor+upper-root).slide(axis).normalized()
	var elbow := root+axis*along+pole*bend
	var a := _arc(upper.normalized(),(elbow-root).normalized())
	var b := _arc((swing*lower).normalized(),(target-elbow).normalized())*swing
	var parent := rig.get_bone_pose_rotation(chest)
	rig.set_bone_pose_rotation(shoulder,(parent.inverse()*a).normalized())
	rig.set_bone_pose_rotation(elbows[i],(a.inverse()*b).normalized())
	rig.set_bone_pose_rotation(wrists[i],(b.inverse()*swing*wrist_turn).normalized())
	if sleeves.size()==2 and not event_arms.clothed:
		_dress_arm(i,time,elbow,target)


# Locate the weight of the hanging sleeve below the solved forearm.
# The lining supports part of its weight along a steeply tilted arm.
func _dress_arm(i: int, time: float, elbow: Vector3, wrist: Vector3) -> void:
	var support := elbow.lerp(wrist,.54)
	var drop := Vector3.ZERO
	if drape.keeper:
		drop = Vector3.DOWN*.042+Vector3.DOWN.slide(elbow.direction_to(wrist))*.081
	else:
		support.z = 0.
	var lag := _velvet_step(i,time,support+drop)
	sleeves[i].set_shader_parameter("velvet_motion",Vector3(lag.x,lag.y,1.))
	if drape.keeper:
		sleeves[i].set_shader_parameter("sleeve_fall",drop+lag)

# Interpolate the moving support at physics substeps. A repeated render
# at the same clock is not another integration step. Reset on camera cuts.
func _velvet_step(i: int, time: float, support: Vector3) -> Vector3:
	var elapsed := time-_cloth_clock[i]
	if elapsed<0.0 or elapsed>0.25:
		_cloth_pos[i] = support
		_cloth_speed[i] = Vector3.ZERO
	elif elapsed>0.0:
		var count := maxi(1,ceili(elapsed*120.0-0.00001))
		var h := elapsed/count
		var carry := (support-_arm_support[i])/elapsed
		for k in range(count):
			var anchor := _arm_support[i].lerp(support,float(k+1)/count)
			var stretch := _cloth_pos[i]-anchor
			if drape.keeper:
				# Relative drag from the lining, air drag and a finite
				# amount of cloth. Remove only outward relative velocity.
				_cloth_speed[i] += (-stretch*127.-_cloth_speed[i]*14.6+carry*8.8)*h
				var next := stretch+_cloth_speed[i]*h
				if next.length_squared()>.118*.118:
					var normal := next.normalized()
					next = normal*.118
					_cloth_speed[i] -= normal*maxf(0.,normal.dot(_cloth_speed[i]-carry))
				_cloth_pos[i] = anchor+next
			else:
				_cloth_speed[i] += (-stretch*154.-_cloth_speed[i]*16.8)*h
				_cloth_pos[i] += _cloth_speed[i]*h
	if elapsed!=0.0:
		_arm_support[i] = support
		_cloth_clock[i] = time
	return (_cloth_pos[i]-_arm_support[i]).limit_length(.118 if drape.keeper else .062)

# Avoid the two-vector constructor snapping tiny arm corrections to identity.
func _arc(a: Vector3, b: Vector3) -> Quaternion:
	var axis := a.cross(b)
	return Quaternion(axis.x,axis.y,axis.z,1.0+a.dot(b)).normalized()

func _fold_mix(p: Vector3) -> float:
	var shoulder := smoothstep(0.44,0.54,absf(p.x))*smoothstep(1.55,1.82,p.y)
	shoulder *= (1.0-smoothstep(1.98,2.25,p.y))*smoothstep(0.05,0.33,p.z)
	var warp := p.y+0.43*p.z+0.12*p.x
	return shoulder*(0.83+0.15*cos(23.0*(warp-2.10)))

func _sample_shoulders(mantle: MeshInstance3D) -> void:
	var peaks := {}
	for surface: int in range(mantle.mesh.get_surface_count()):
		var data := mantle.mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
		for i: int in range(vertices.size()):
			var p := vertices[i]
			if p.y<1.57 or absf(p.x)<0.37 or absf(p.x)>0.84 or p.z<0.14 or p.z>0.76:
				continue
			var cell := Vector2i(roundi(p.x/0.065),roundi(p.z/0.065))
			if peaks.has(cell) and peaks[cell].y>=p.y:
				continue
			var share := 0.0
			for k: int in range(i*4,i*4+4):
				var slot := bones[k]
				if mantle.skin.get_bind_name(slot)==&"Head" or (mantle.skin.get_bind_name(slot)==&"" and mantle.skin.get_bind_bone(slot)==head):
					share += weights[k]
			peaks[cell] = Vector4(p.x,p.y,p.z,share)
	shoulder_caps.assign(peaks.values())
	# Use only the exposed fold nearest the top in each longitudinal strip.
	var samples := {}
	for point: Vector4 in contact_points:
		var height := _support(Vector3(point.x,point.y,point.z),shoulder_caps)
		var gap := point.y-height
		if gap<0.0 or gap>0.075:
			continue
		var strip := Vector2i(signi(roundi(point.x*10)),roundi(point.z/0.05))
		if not samples.has(strip) or gap<samples[strip].w:
			samples[strip] = Vector4(point.x,point.y,point.z,gap)
	contact_points.assign(samples.values())
	print("DEALER_COLLAR ",shoulder_caps.size()," samples ",contact_points.size())

# Rounded caps under the sampled surface. A paraboloid avoids sharp
# changes of the contact normal as a fold slides across a grid cell.
func _support(p: Vector3, caps: Array[Vector4]) -> float:
	var top := -1.0
	for cap: Vector4 in caps:
		var dx := p.x-cap.x
		var dz := p.z-cap.z
		top = maxf(top,cap.y-5.5*(dx*dx+dz*dz))
	return top

func _contact_hood(dt: float) -> void:
	if contact_joints.size()!=2:
		return
	var chest_rest := rig.get_bone_rest(chest)
	var inverse := rig.get_bone_global_rest(head).affine_inverse()
	var skull := chest_rest*rig.get_bone_pose(head)*inverse
	var caps: Array[Vector4] = []
	for cap: Vector4 in shoulder_caps:
		var p := Vector3(cap.x,cap.y,cap.z)
		var q := (p+drape.offset(cap_patches[caps.size()])).lerp(skull*p,cap.w)
		caps.append(Vector4(q.x,q.y,q.z,0.0))
	contact_need = Vector2.ZERO
	contact_residual = 0.0
	for i: int in range(2):
		var guide := rig.get_bone_pose(hood_guides[i+1])
		var moving := chest_rest*guide*inverse
		var side := -1.0 if i==0 else 1.0
		# Solve separate front and rear pleats. Release stored compression
		# before projecting the two controls back above the moving garment.
		var force := pressure_map[i]
		force *= exp(-12.0*dt) if dt>=0.0 and dt<=0.25 else 0.0
		var contacts: Array[Vector3] = []
		for point: Vector4 in contact_points:
			if point.x*side<0.0:
				continue
			var p := Vector3(point.x,point.y,point.z)
			var weight := 0.84*_freedom(p)
			var q := (skull*p).lerp(moving*p,weight)
			var depth := _support(q,caps)+0.006-q.y
			var front := _front_share(p)
			var blend := Vector2(1.0-front,front)*weight*_fold_mix(p)
			var gap := depth-blend.dot(force)
			if gap>0.0:
				force += blend*(gap/maxf(0.001,blend.length_squared()))
			contacts.append(Vector3(blend.x,blend.y,depth))
		contact_need[i] = maxf(force.x,force.y)
		force = force.clamp(Vector2.ZERO,Vector2.ONE*0.22)
		# Bound the gradient across the clasp without relaxing contact.
		compression[i] = maxf(force.x,force.y)
		force = force.max(Vector2.ONE*(compression[i]-0.095))
		pressure_map[i] = force
		for c: Vector3 in contacts:
			contact_residual = maxf(contact_residual,c.z-c.x*force.x-c.y*force.y)
		var front_pose := guide
		guide.origin.y += force.x
		front_pose.origin.y += force.y
		rig.set_bone_pose(contact_joints[i],guide)
		rig.set_bone_pose(front_folds[i],front_pose)

func _bind_hood(part: MeshInstance3D) -> void:
	var cloth := part.skin.duplicate() as Skin
	var slot := -1
	for i: int in range(cloth.get_bind_count()):
		if cloth.get_bind_name(i)==&"Head" or (cloth.get_bind_name(i)==&"" and cloth.get_bind_bone(i)==head):
			slot = i
			break
	if slot<0:
		push_warning("Cowl has no head binding")
		return
	var base := cloth.get_bind_count()
	for label: String in ["HoodRim","HoodLeft","HoodRight","FoldLeft","FoldRight","FoldFrontL","FoldFrontR"]:
		var joint := rig.add_bone(label)
		rig.set_bone_parent(joint,chest)
		rig.set_bone_rest(joint,rig.get_bone_rest(head))
		rig.reset_bone_pose(joint)
		if hood_guides.size()<3:
			hood_guides.append(joint)
		elif contact_joints.size()<2:
			contact_joints.append(joint)
		else:
			front_folds.append(joint)
		cloth.add_bind(joint,cloth.get_bind_pose(slot))
	var source := part.mesh as ArrayMesh
	var shaped := ArrayMesh.new()
	for surface: int in range(source.get_surface_count()):
		var data := source.surface_get_arrays(surface)
		var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
		for i: int in range(points.size()):
			var k := i*4
			var p := points[i]
			var share := 0.0
			var anchor := -1
			for j: int in range(k,k+4):
				if bones[j]==slot:
					share += weights[j]
				elif weights[j]>0.0:
					anchor = bones[j]
			if share<=0.0:
				continue
			var side := smoothstep(0.15,0.44,absf(p.x))*(1.0-smoothstep(2.11,2.43,p.y))
			# Finish the transfer from the neck seam before the contact
			# band. This leaves a fourth influence for the forward pleat.
			share = lerpf(share,1.0,smoothstep(1.65,1.78,p.y))
			var free := _freedom(p)
			var rim := free*(1.0-side)*0.55
			var flap := free*side*0.84
			bones[k] = slot
			bones[k+1] = base
			bones[k+2] = base+(1 if p.x<0 else 2)
			bones[k+3] = maxi(0,anchor)
			weights[k] = share*(1.0-rim-flap)
			weights[k+1] = share*rim
			weights[k+2] = share*flap
			weights[k+3] = maxf(0.0,1.0-share)
			var fold := _fold_mix(p)
			if fold>0.0 and rim==0.0:
				bones[k+1] = base+(3 if p.x<0 else 4)
				weights[k+1] = share*flap*fold
				weights[k+2] -= weights[k+1]
				if share>0.99999:
					bones[k+3] = base+(5 if p.x<0 else 6)
					weights[k+3] = weights[k+1]*_front_share(p)
					weights[k+1] -= weights[k+3]
					if fold>0.56 and p.z>0.26 and p.z<0.68:
						contact_points.append(Vector4(p.x,p.y,p.z,share))
		data[Mesh.ARRAY_BONES] = bones
		data[Mesh.ARRAY_WEIGHTS] = weights
		shaped.add_surface_from_arrays(source.surface_get_primitive_type(surface),data)
		shaped.surface_set_material(surface,source.surface_get_material(surface))
		shaped.surface_set_name(surface,source.surface_get_name(surface))
	part.skin = cloth
	part.mesh = shaped
	print("DEALER_HOOD_GUIDES ",hood_guides.size()," surfaces ",shaped.get_surface_count())

func _settle_hood(time: float, roll: float = 0.0) -> void:
	var dt := time-hood_last
	hood_last = time
	for i: int in range(hood_guides.size()):
		var side := 0.0 if i==0 else (-1.0 if i==1 else 1.0)
		var goal := hood_target*(0.92 if i==0 else 0.60)
		# The lower lobes ride the shoulders. The crown stays close to the skull.
		var carry := 0.30 if i==0 else 0.77
		goal -= Vector2(torso_speed.x,torso_speed.z)*carry*0.31
		if i>0:
			goal.y -= shoulder_shift[i-1].y*0.38
			# The lifted sleeve pulls the back pleat before the return
			# brushes the cheek. The opening remains on the head weights.
			goal.x += side*shoulder_shift[i-1].z*0.42
			# Wind catches the loose side before the sheltered return.
			# The centre guide, brow line and skull retain the acted pose.
			if road_air.x!=0.0:
				var pressure := road_air.x*(0.061+0.016*road_air.z)
				goal.x += pressure*(0.91-0.21*side*road_air.x)
				goal.y -= absf(pressure)*0.38
		# Let the shoulder folds settle a little later than the crown.
		var freq := 19.0 if i==0 else 10.1+side*0.71
		var angle: Vector2 = hood_angles[i]
		var speed: Vector2 = hood_speed[i]
		if dt<0.0 or dt>0.25:
			angle = goal
			speed = Vector2.ZERO
		elif dt>0.0:
			# Analytic underdamped response. Preserve momentum on a reversal.
			var decay_rate := freq*(0.82 if i==0 else 0.66)
			var omega := sqrt(freq*freq-decay_rate*decay_rate)
			var decay := exp(-decay_rate*dt)
			var offset := angle-goal
			var c := cos(omega*dt)
			var s := sin(omega*dt)/omega
			angle = goal+decay*(offset*c+(speed+offset*decay_rate)*s)
			speed = decay*(speed*c-(speed*decay_rate+offset*freq*freq)*s)
		hood_angles[i] = angle
		hood_speed[i] = speed
		var drag := (angle-hood_target).limit_length(0.083 if i==0 else 0.135)
		var turn := hood_target+drag
		var joint := hood_guides[i]
		var sag := 0.012 if i==0 else 0.024
		var lift := clampf(side*drag.x*0.21,-0.024,0.024)
		if i>0:
			lift += 0.52*shoulder_shift[i-1].y
		rig.set_bone_pose_position(joint,rig.get_bone_pose_position(head)+Vector3(0,lift-sag,0.014))
		rig.set_bone_pose_scale(joint,rig.get_bone_pose_scale(head))
		# The crown tips with the skull. Leave the two ends on the
		# shoulders and let the existing contact pass seat the hem.
		var follow_roll := Quaternion(Vector3.BACK,roll*(0.97 if i==0 else 0.49))
		rig.set_bone_pose_rotation(joint,Quaternion(Vector3.UP,turn.x)*Quaternion(Vector3.RIGHT,turn.y)*follow_roll)

	_contact_hood(dt)

func mount() -> bool:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var body_path := "res://assets/table_3d/runtime/body.glb"
	# The standalone rig test contains only the original tool-side model.
	if not FileAccess.file_exists(body_path) and FileAccess.file_exists("res://tools/table_3d/body.glb"):
		body_path = "res://tools/table_3d/body.glb"
	if doc.append_from_file(body_path, state) != OK:
		return false
	var model := doc.generate_scene(state)
	if model == null:
		return false
	add_child(model)
	rig = model.find_child("Skeleton3D", true, false) as Skeleton3D
	if rig == null:
		return false
	beard = rig.find_bone("Beard")
	chest = rig.find_bone("Chest")
	head = rig.find_bone("Head")
	portrait = model.find_child("Visage", true, false) as MeshInstance3D
	if head < 0 or portrait == null:
		return false
	for suffix: String in ["L", "R"]:
		lids.append(rig.find_bone("Lid"+suffix))
		irises.append(rig.find_bone("Iris"+suffix))
		brows.append(rig.find_bone("Brow"+suffix))
		eyes.append(rig.find_bone("Blink"+suffix))
		for finger: int in range(4):
			digits.append(rig.find_bone("Digit"+suffix+str(finger)))
		elbows.append(rig.find_bone("Elbow"+suffix))
		wrists.append(rig.find_bone("Wrist"+suffix))
	if lids.has(-1) or irises.has(-1) or brows.has(-1) or beard < 0 or eyes.has(-1) or digits.has(-1) or chest < 0 or elbows.has(-1) or wrists.has(-1):
		return false
	_shape_locks()
	hands.bind(rig,digits,wrists)
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	_filter_maps(meshes)
	var skin := ShaderMaterial.new()
	skin.shader = Shader.new()
	skin.shader.code = """
shader_type spatial;
render_mode diffuse_burley;
uniform vec4 complexion : source_color;
uniform vec3 sunrise;
uniform vec4 effort;
uniform vec4 bearing;
uniform float awakening;
uniform float handed;
uniform float flame;
// UV follows the cast. The alpha channel keeps the dorsal normal in
// rest space, so turning the wrist never paints veins on the palm.
float dorsal_weight(float mask){
	return smoothstep(0.23,0.84,(0.76-mask)/0.21);
}
float soft_band(float offset,float width,float pixel){
	float radius=width+0.43*pixel;
	float q=offset/radius;
	return exp(-q*q)*width/radius;
}
// The extensor fan starts at the wrist, widening into the four heads
// of the metacarpals. The centres track the high points of keeper_cast.
float extensor_at(vec2 uv){
	float fan=smoothstep(0.10,0.47,uv.y);
	float pitch=mix(0.050,0.096,fan);
	float centre=0.322+0.072*fan+0.004*sin(22.0*uv.y);
	return (uv.x-centre)/pitch;
}
float dorsal_vein(float y){
	return 0.348+0.46*(y-0.22)+0.036*handed+0.013*sin(44.0*y+handed)+0.004*sin(91.0*y);
}
void vertex(){
	float step_x=0.091+0.025*clamp((UV.y-0.438)*3.54,0.0,1.0);
	float shaft=(UV.x-0.394)/step_x;
	float index_f=clamp(floor(shaft)+2.0,0.0,3.0);
	float span_f=index_f<0.5 ? 0.419 : (index_f<1.5 ? 0.454 : (index_f<2.5 ? 0.409 : 0.328));
	float t=(UV.y-0.438)/span_f;
	float dorsal=dorsal_weight(COLOR.a)*smoothstep(0.156,0.224,UV.x);
	float fan_x=extensor_at(UV);
	float centre=fract(fan_x)-0.5;
	float run=smoothstep(0.095,0.236,UV.y)*(1.0-smoothstep(0.38,0.46,UV.y));
	run*=1.0-smoothstep(1.68,2.08,abs(fan_x));
	float cord=soft_band(centre,0.21,0.0)*run;
	float head=soft_band(centre,0.33,0.0)*soft_band(UV.y-0.416,0.047,0.0);
	float hinge=soft_band(t-0.476,0.069,0.0)*soft_band(fract(shaft)-0.50,0.31,0.0);
	float vessel=soft_band(UV.x-dorsal_vein(UV.y),0.012,0.0)*run;
	int slot=int(index_f);
	float tension=effort[slot];
	// Displace only the upper surface. Leave the seats of the bezel,
	// band and nails unchanged, as well as the table-facing pads.
	float crest=(0.010+0.005*tension)*cord+0.011*head+0.004*vessel;
	crest*=1.0-smoothstep(0.455,0.483,UV.y);
	float knuckle=0.006*hinge*smoothstep(0.39,0.45,t)*(1.0-smoothstep(0.52,0.64,t));
	VERTEX+=NORMAL*dorsal*(crest+knuckle);
	// Flatten the dependent pad progressively. Only the underside of the
	// distal segment participates. The table-facing surface can only rise.
	float contact_pad=(1.0-smoothstep(0.304,0.339,VERTEX.y))*smoothstep(0.69,0.96,t);
	// The stage supplies distance-to-felt weights from the fitted pads.
	float pressure=contact_pad*bearing[slot]*smoothstep(0.17,0.23,UV.x);
	pressure*=1.0-smoothstep(0.961,0.999,t);
	VERTEX.y+=0.0034*pressure*(1.0-smoothstep(-0.85,-0.26,NORMAL.y));
	VERTEX.x+=0.0045*pressure*NORMAL.x;
}
float freckle(vec2 cell) {
	vec3 p=fract(cell.xyx*vec3(0.1031,0.0934,0.0973));
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
float skin_grain(vec2 uv) {
	vec2 coord=floor(uv);
	vec2 w=smoothstep(vec2(0.0),vec2(1.0),fract(uv));
	return mix(mix(freckle(coord),freckle(coord+vec2(1,0)),w.x),
		mix(freckle(coord+vec2(0,1)),freckle(coord+vec2(1)),w.x),w.y);
}
// Pigment islands vary from hand to hand and soften with distance.
float sun_mark(vec2 offset,vec2 radius,vec2 pixel){
	vec2 span=radius+0.48*pixel;
	vec2 q=offset/span;
	return exp(-dot(q,q))*(radius.x*radius.y)/(span.x*span.y);
}
void fragment() {
	// Rest-space staining follows the digits as the dealer drums on the table.
	float y = UV.y;
	float spacing = 0.091+0.025*clamp((y-0.438)*3.54,0.0,1.0);
	float ridge = 0.5-0.5*cos(6.283185*(UV.x-0.394)/spacing);
	float joint = exp(-pow(abs(y-0.432)*20.0,2.0))*ridge;
	// Sample the crease pairs at the actual proximal and distal joints.
	float finger = clamp(floor((UV.x-0.394)/spacing)+2.0,0.0,3.0);
	float span = finger < 0.5 ? 0.419 : (finger < 1.5 ? 0.454 : (finger < 2.5 ? 0.409 : 0.328));
	float along = (y-0.438)/span+0.043*(1.0-ridge);
	float digits_mask = smoothstep(0.175,0.235,UV.x);
	// Band-limit the pores before the knuckles recede to a few pixels.
	vec2 grain_uv = mat2(vec2(0.84,0.54),vec2(-0.54,0.84))*UV;
	float detail = 1.0-smoothstep(0.38,1.25,length(fwidth(UV))*162.0);
	float pores = mix(0.5,skin_grain(grain_uv*vec2(295.0,354.0)),detail);
	float patina = skin_grain(grain_uv*vec2(56.0,84.0));
	float pigment = 0.89+0.112*pores+0.094*patina;
	// Cluster pigment in the exposed back of the hand, away from the nails.
	float freckled=smoothstep(0.14,0.28,y)*(1.0-smoothstep(0.43,0.64,y));
	float speck=skin_grain(grain_uv*vec2(128.0,142.0));
	float stain=freckled*smoothstep(0.66,0.91,speck+0.21*(patina-0.5));
	pigment*=1.0-0.18*stain*detail;
	along+=0.004*sin(173.0*UV.x+21.0*y)+0.002*sin(332.0*UV.x-17.0*y);
	float fold = min(abs(along-0.476),abs(along-0.752));
	float aa = clamp(fwidth(along),0.012,0.125);
	float bend = digits_mask*(1.0-smoothstep(0.007,0.015+aa*0.51,fold))*min(1.0,0.038/aa);
	float split=abs(fold-0.051-0.011*sin(196.0*UV.x+along*17.0));
	float fine_bend=digits_mask*(1.0-smoothstep(0.002,0.008+aa*0.43,split))*detail;
	float crown = exp(-pow(abs(along-0.455)*11.0,2.0));
	// UV2 follows the actual Blender nail margin rather than a stripe
	// at a fixed distance from the joint. Fade the detail at table scale.
	float nail_aa=min(0.6,fwidth(UV2.x));
	float wall=(1.0-smoothstep(0.65,0.99,UV2.y))*smoothstep(-0.25,0.05,UV2.y);
	float cuticle=wall*(1.0-smoothstep(0.025,0.16+nail_aa,abs(UV2.x)))*detail;
	float roll=wall*(1.0-smoothstep(0.04,0.20+nail_aa,abs(UV2.x-0.24)))*detail;
	float tendon = smoothstep(0.19,0.40,y)*(1.0-smoothstep(0.44,0.70,y))*ridge;
	vec3 base = complexion.rgb*mix(0.64,1.0,smoothstep(0.11,0.34,y));
	// Dark valleys between the tendons, warm knuckle pads, cool worn tips.
	float occlusion = 1.0-0.29*(1.0-ridge)*smoothstep(0.27,0.42,y)*digits_mask;
	float edge = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),2.0);
	float pad = exp(-pow(abs(along-0.735)*22.0,2.0))*digits_mask;
	float worn = digits_mask*(1.0-smoothstep(0.001,0.006+aa*0.60,abs(fold-0.032)));
	float tone = 0.93+0.075*tendon+0.08*crown+0.07*pad-0.14*bend-0.15*cuticle-0.088*worn*detail;
	// A shallow cool vein crosses the back of the hand. Rest UVs keep it fixed
	// during wrist turns, and the footprint broadens it at gameplay distance.
	float dorsal=dorsal_weight(COLOR.a);
	float axis=dorsal_vein(y);
	float split_y=0.291+0.018*handed;
	float fork=dorsal_vein(split_y)-0.79*(y-split_y)+0.012*sin((y-split_y)*51.0);
	vec2 pixel=fwidth(UV);
	float vein=soft_band(UV.x-axis,0.010,pixel.x)*(1.0-smoothstep(0.388,0.461,y));
	vein+=0.85*soft_band(UV.x-fork,0.007,pixel.x)*smoothstep(split_y-0.012,split_y+0.015,y);
	vein*=dorsal*smoothstep(0.11,0.18,y)*(1.0-smoothstep(0.425,0.48,y));
	float age=smoothstep(0.71,0.95,skin_grain(grain_uv*vec2(88.0,124.0)));
	float thumb=1.0-smoothstep(0.14,0.177,UV.x);
	float axis_thumb=y-0.50-0.48*(UV.x-0.097)+0.004*sin(UV.x*86.0);
	float thumb_joint=thumb*exp(-pow(abs(axis_thumb)*21.0,2.0));
	float thumb_fold=thumb_joint*(1.0-smoothstep(0.001,0.004+fwidth(y),min(abs(axis_thumb),abs(axis_thumb-0.013))));
	float creases=0.11*bend+0.085*fine_bend+0.10*worn*detail+0.22*age+0.47*thumb_fold;
	base*=1.0+0.08*thumb_joint-0.11*thumb_fold;
	base*=vec3(1.0)-vec3(0.19,0.39,0.42)*creases;
	// Flatten the dorsal tendons into the knuckle fan, then warm the pads.
	float fan=digits_mask*smoothstep(0.20,0.33,y)*(1.0-smoothstep(0.45,0.59,y));
	float tendon_core=fan*pow(ridge,3.0)*dorsal;
	float crease_pair=exp(-pow(abs(fold-0.024)/(0.009+aa*0.33),2.0))*digits_mask;
	base*=vec3(1.0)+tendon_core*vec3(0.14,0.13,0.12)-crease_pair*detail*vec3(0.08,0.13,0.16);
	base*=mix(vec3(1.0),vec3(1.05,0.88,0.83),0.61*pad+0.52*joint);
	float joint_rim=digits_mask*exp(-pow(abs(fold-0.068)/(0.028+aa*0.4),2.0));
	base*=vec3(1.0)+vec3(0.12,0.065,0.041)*joint_rim-vec3(0.07,0.09,0.11)*bend;
	// Flattened extensor cords, branches of the dorsal venous arch and
	// folds follow the unposed hand rather than the viewing direction.
	float arch_x=UV.x-0.389;
	float shaft=(UV.x-0.394)/spacing;
	float dx=fract(shaft)-0.5;
	float back=dorsal*smoothstep(0.138,0.215,y)*(1.0-smoothstep(0.466,0.57,y))*digits_mask;
	float branch_y=0.341+0.13*arch_x+0.031*cos(31.0*arch_x+handed)+0.006*sin(81.0*arch_x);
	float arch=soft_band(y-branch_y,0.006,pixel.y)*back*soft_band(arch_x,0.155,0.0);
	float spur_x=0.447-0.45*(y-0.27)+0.010*sin(39.0*y+handed);
	float spur=soft_band(UV.x-spur_x,0.007,pixel.x)*back*soft_band(y-0.232,0.082,0.0);
	float blood=clamp(0.90*vein+0.59*arch+0.74*spur,0.0,1.0);
	float fan_x=extensor_at(UV);
	float taper=back*(1.0-smoothstep(1.72,2.04,abs(fan_x)))*(1.0-smoothstep(0.393,0.488,y));
	float sinew=taper*soft_band(fract(fan_x)-0.50,0.22,fwidth(fan_x));
	float groove=taper*soft_band(fract(fan_x)-0.18,0.18,fwidth(fan_x));
	// Broken ochre patches at the thumb web and over the outer knuckles.
	vec2 skin_site=UV+vec2(0.029*handed,0.018*handed)+0.003*vec2(patina,speck);
	float sunspots=sun_mark(skin_site-vec2(0.290,0.395),vec2(0.012,0.014),pixel)
		+0.71*sun_mark(skin_site-vec2(0.310,0.409),vec2(0.006,0.007),pixel)
		+0.78*sun_mark(skin_site-vec2(0.454,0.367),vec2(0.014,0.008),pixel)
		+0.84*sun_mark(skin_site-vec2(0.393,0.276),vec2(0.008,0.012),pixel)
		+0.67*sun_mark(skin_site-vec2(0.467,0.450),vec2(0.009,0.008),pixel);
	float age_patch=clamp(1.21*sunspots+0.54*smoothstep(0.59,0.85,skin_grain(skin_site*vec2(39.0,52.0))),0.0,1.0)*back;
	float hinge=min(abs(along-0.461),abs(along-0.749));
	float buckle=along+0.018*sin(6.1*dx+1.76*finger)+0.038*dx*dx+0.018*(patina-0.5);
	float furrow=abs(fract((27.0+1.93*finger)*buckle)-0.5);
	float short_fold=(1.0-smoothstep(0.025,0.119,hinge))*(1.0-smoothstep(0.16,0.45,abs(dx)));
	float wrinkles=(0.19+0.73*patina)*short_fold*(1.0-smoothstep(0.022,0.182+0.34*fwidth(furrow),furrow))*digits_mask*detail;
	float fold_line=buckle-(along<0.61 ? 0.468 : 0.751);
	float gathered=soft_band(fold_line,0.015,aa)+0.64*soft_band(fold_line-0.047,0.011,aa);
	float knuckle_top=digits_mask*dorsal*(1.0-smoothstep(0.26,0.48,abs(dx)));
	wrinkles+=gathered*knuckle_top*(0.86+0.31*effort[int(finger)]);
	float bone_cap=knuckle_top*soft_band(hinge,0.096,aa);
	float metacarpal=back*soft_band(y-0.416+0.018*dx,0.046,pixel.y)*ridge;
	float relief=0.13*roll-0.085*cuticle+0.18*sinew+0.26*blood-0.19*wrinkles+0.13*joint_rim+0.23*tendon_core-0.075*crease_pair+0.228*vein+0.15*pores-0.13*bend-0.12*worn+0.25*tendon-0.33*thumb_fold-0.14*fine_bend;
	// Two crossing families of oblique lines, interrupted by the joints.
	// Filter against the pixel footprint before shrinking to table scale.
	vec2 skin_uv=UV+vec2(0.009*patina,0.006*speck);
	vec2 grain=vec2(dot(skin_uv,vec2(61.0,87.0)),dot(skin_uv,vec2(-96.0,54.0)));
	vec2 lines=abs(fract(grain)-0.5);
	vec2 incisions=(vec2(1.0)-smoothstep(vec2(0.016),vec2(0.138),lines))*
		(vec2(1.0)-smoothstep(vec2(0.19),vec2(0.69),fwidth(grain)));
	float lattice=dot(incisions,vec2(patina,1.0-patina))*(0.32+0.68*back);
	relief+=0.26*sinew-0.14*groove+0.30*metacarpal+0.19*bone_cap-0.18*wrinkles-0.085*lattice;
	// Take the surface gradient in view space. Projecting onto the
	// tangent plane avoids painted-looking highlights at grazing angles.
	vec3 dpdx=dFdx(VERTEX);
	vec3 dpdy=dFdy(VERTEX);
	vec3 rx=cross(dpdy,NORMAL);
	vec3 ry=cross(NORMAL,dpdx);
	float det=dot(dpdx,rx);
	vec3 slope=sign(det)*(dFdx(relief)*rx+dFdy(relief)*ry)/max(abs(det),0.0000001);
	NORMAL=normalize(NORMAL-0.00136*slope*detail);
	// The inter-finger and ring shadows travel with the hand. Sample
	// world light with the current skinned normal during a dismissal.
	vec3 n = normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	float contact = 0.36+0.64*COLOR.r;
	float candle = max(0.0,dot(n,normalize(vec3(-0.76,0.51,0.81))))*COLOR.g;
	float window = pow(max(0.0,dot(n,normalize(vec3(0.88,0.51,-0.21)))),2.0)*COLOR.b;
	float warm = (0.45+0.55*COLOR.a)*smoothstep(0.25,0.76,y);
	vec3 flesh = base*vec3(0.91,0.95,1.03)*(1.0-0.18*lattice)*tone*occlusion*pigment;
	flesh*=vec3(0.95,1.0,0.98);
	flesh*=vec3(1.0)-age_patch*vec3(0.40,0.54,0.52);
	flesh*=1.0-0.35*wrinkles-0.13*groove;
	flesh+=vec3(0.045,0.026,0.017)*(metacarpal+0.74*bone_cap);
	flesh=mix(flesh,flesh*vec3(0.49,0.86,1.07),blood);
	flesh+=sinew*vec3(0.042,0.032,0.028);
	// The pads catch grazing light across the ridges of the print.
	float pattern=length(vec2(1.04*(UV.x-0.073),0.82*(y-0.59)));
	float whorl=pattern*3020.0+1.92*sin(93.0*y);
	float thumb_pad=thumb*smoothstep(0.49,0.59,y);
	float fingerprint=sin(whorl)*thumb_pad*(1.0-smoothstep(1.18,3.10,fwidth(whorl)));
	flesh*=1.0+0.042*fingerprint-0.21*thumb_pad*edge;
	flesh*=vec3(1.0+0.028*thumb_pad,1.0-0.057*thumb_pad,1.0-0.054*thumb_pad);
	float vascular=clamp(0.62*joint+0.51*pad+0.46*crown+0.23*thumb_joint,0.0,1.0);
	flesh*=vec3(1.0+0.027*vascular,1.0-0.071*vascular,1.0-0.036*vascular);
	flesh+=joint*vec3(0.013,0.006,0.006);
	flesh+=contact*vec3(0.037,0.022,0.014)*tendon_core*(0.71+0.29*detail);
	flesh*=1.0-0.1*detail*fine_bend;
	// The keeper wears silver on his right little finger and the seal
	// on his left index. Only those two shafts carry a cast shadow.
	float band=handed<0.0 ? step(2.5,finger) : 1.0-step(0.5,finger);
	float shank=exp(-pow(abs(along-0.284)/(handed<0.0 ? 0.065 : 0.104),4.0))*digits_mask*band;
	flesh*=1.0-0.47*shank;
	// Healed diagonal seam across the right metacarpals. A narrow shadow
	// and broken raised edges keep the scar embedded in the skin.
	float scar_line=y-0.355-0.55*arch_x-0.008*sin(41.0*UV.x)-0.0016*cos(131.0*arch_x);
	float scar_end=(1.0-smoothstep(0.146,0.207,abs(arch_x)))*(1.0-step(0.0,handed));
	float sw=0.0076+0.33*fwidth(scar_line);
	float healed=exp(-pow(abs(scar_line)/(sw*2.48),2.0))*scar_end*detail;
	float stitch=0.5+0.5*sin(168.0*arch_x+1.8*patina+scar_line*43.0);
	flesh*=vec3(1.0)-healed*vec3(0.14,0.34,0.26)*(0.60+0.40*stitch);
	float scar=exp(-pow(abs(scar_line)/sw,2.0))*scar_end*0.0076/sw;
	float lip=exp(-pow(abs(scar_line-0.011)/sw,2.0))*scar_end*0.0076/sw;
	float dark_tip=digits_mask*smoothstep(0.73,0.98,along);
	float spots=smoothstep(0.67,0.92,skin_grain(UV*vec2(23.0,32.0)+handed*3.0))*back;
	flesh*=vec3(1.0)-vec3(0.22,0.29,0.21)*dark_tip-vec3(0.25,0.42,0.44)*spots;
	flesh=mix(flesh*(1.0-0.37*lip),vec3(0.415,0.205,0.173)*(0.72+0.36*patina+0.23*stitch),scar);
	float tissue=scar*(1.0+0.38*sin(201.0*arch_x))-0.46*lip;
	NORMAL=normalize(NORMAL+vec3(-dFdx(tissue),dFdy(tissue),0.0)*0.44);
	// Wrist folds follow the hand under the cuff. A thin branching
	// trace is visible only while the seal is awake.
	float crease_axis=y+0.009*sin(UV.x*31.0)+0.0025*patina;
	float wrist_fold=min(abs(crease_axis-0.048),abs(crease_axis-0.098));
	float crease=(1.0-smoothstep(0.002,0.006+fwidth(y),wrist_fold))*detail;
	float strain=dot(effort,vec4(0.25));
	flesh*=1.0-crease*(0.23+0.19*strain);
	float network=max(vein,max(spur,arch))*smoothstep(0.10,0.35,y)*awakening;
	flesh=mix(flesh,vec3(0.049,0.014,0.021),0.72*clamp(network,0.0,1.0));
	flesh+=roll*vec3(0.033,0.013,0.012);
	flesh*=vec3(1.0)-vec3(0.025,0.087,0.064)*cuticle;
	flesh+=effort[int(finger)]*(0.64*joint+tendon_core)*vec3(0.042,0.036,0.030);
	ALBEDO = flesh*contact*(1.0-0.34*edge);
	EMISSION = (vec3(0.061,0.042,0.031)*candle*(0.46+edge)
		+vec3(0.143,0.194,0.285)*window*(0.22+edge)
		+flesh*vec3(0.135,0.115,0.118)*warm)*contact;
	// The raised knuckle catches the high window. Let the much softer
	// candle bounce reach the turning edge of a finger without filling the gaps.
	vec3 view_n=normalize(mat3(INV_VIEW_MATRIX)*VIEW);
	vec3 halfway=normalize(view_n+normalize(vec3(0.53,0.93,-0.52)));
	float sheen=pow(clamp(dot(n,halfway),0.0,1.0),18.0);
	float thin=smoothstep(0.48,0.84,y)*(1.0-smoothstep(0.89,0.96,y));
	EMISSION+=contact*occlusion*(vec3(0.063,0.084,0.113)*sheen*(0.25+0.75*COLOR.b)
		+vec3(0.10,0.038,0.021)*(thin+0.40*joint)*edge*(0.44+0.56*COLOR.a));
	vec3 world_p=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz;
	vec3 lamp=normalize(vec3(3.59,1.94,-0.41)-world_p);
	float transmission=pow(max(0.0,dot(-n,lamp)),1.6)*edge*(thin+thumb_pad);
	float wrap=pow(clamp(dot(-view_n,normalize(lamp+n*0.32)),0.0,1.0),3.0);
	EMISSION+=vec3(0.33,0.065,0.031)*(transmission+wrap*thin*0.28)*flame*contact;
	EMISSION+=vec3(0.094,0.015,0.006)*network*contact;
	if(sunrise.x>0.0){
		float sunward=smoothstep(-0.24,0.79,dot(n,sunrise));
		EMISSION=contact*(flesh*(0.16+0.14*warm)+occlusion*(
			vec3(0.057,0.062,0.076)*candle+vec3(0.21,0.131,0.072)*sunward*(0.33+edge)
			+vec3(0.099,0.083,0.063)*sheen+vec3(0.063,0.028,0.015)*thin*edge));
	}
	// Keep diffuse sky return inside the same folds at play distance.
	EMISSION*=1.0-0.36*age_patch-0.22*wrinkles-0.18*blood;
	EMISSION+=contact*vec3(0.024,0.018,0.014)*(sinew+metacarpal+0.76*bone_cap);
	ROUGHNESS=clamp(0.71-0.08*joint-0.061*crown+0.073*pores+0.11*bend-0.065*sinew,0.44,0.84);
	SPECULAR=0.165;
}
"""
	skin.set_shader_parameter("sunrise",morning_sun)
	skin.set_shader_parameter("complexion", Color("806053"))
	var nail := ShaderMaterial.new()
	nail.shader = Shader.new()
	nail.shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform float flame;
void fragment(){
	// Subsurface rose at the fold, ivory free margin and cloudy lunula.
	float x=2.0*UV.x-1.0;
	float y=UV.y;
	float w=max(fwidth(y),0.016);
	float side=abs(x);
	float seed=1.72*UV2.x+2.83*UV2.y;
	float digit=UV2.x;
	float thumb=1.0-step(0.5,digit);
	float working=(1.0-step(0.5,abs(digit-1.0)))*(1.0-step(0.0,UV2.y));
	float root=y+0.056*x*x;
	float bed=smoothstep(-0.02,0.15+w,root)*(1.0-smoothstep(0.79,1.04,side));
	float arch=0.18+0.065*thumb+0.029*cos(seed);
	float moon=1.0-smoothstep(arch-0.055-w,arch+0.035+w,y+0.19*x*x);
	float ridge=sin(57.0*x+1.6*sin(9.0*x+seed)+y*0.81)*(1.0-smoothstep(0.028,0.104,fwidth(x)));
	float edge_y=y+0.027*sin(6.7*x+seed)+0.011*sin(21.0*x+2.6*seed)+0.051*x*x;
	float lip=smoothstep(0.855-0.37*w,0.956+0.37*w,edge_y-0.041*working);
	float sidewall=smoothstep(0.38,1.06,x*sin(seed));
	float split=1.0-smoothstep(0.0,0.04+w,abs(x+0.48-(y-0.93)*0.27));
	float stain=smoothstep(0.72,1.13,edge_y+0.20*sidewall+0.038*sin(seed));
	float dirt=stain*(0.13+0.07*cos(seed)+0.18*sidewall+0.25*split*working);
	vec3 rose=mix(vec3(0.235,0.122,0.090),vec3(0.395,0.217,0.178),bed);
	rose*=0.96+0.064*sin(seed)+0.024*ridge;
	rose+=vec3(0.074,0.104,0.108)*moon*bed;
	// Opaque, straw-coloured keratin toward the free edge. Retain
	// the living bed near the cuticle and vary wear for each digit.
	float wear=smoothstep(0.03,0.86,y+0.08*side+0.04*sin(seed));
	float grain=sin(18.0*x+seed+0.88*sin(x*7.0)+0.35*y);
	grain*=1.0-smoothstep(0.055,0.21,fwidth(x));
	rose=mix(rose,vec3(0.42,0.306,0.171),0.51*wear+0.09*side);
	rose*=0.93+0.034*grain+0.066*ridge;
	vec3 horn=mix(rose,vec3(0.50,0.394,0.228),lip);
	ALBEDO=mix(horn,vec3(0.045,0.021,0.028),dirt);
	NORMAL=normalize(NORMAL+0.012*vec3(-dFdx(ridge),dFdy(ridge),0.0));
	vec3 r=normalize(mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL));
	float cool=pow(max(0.0,dot(r,normalize(vec3(0.64,0.62,0.44)))),19.0);
	float arc=pow(max(0.0,dot(r,normalize(vec3(-0.54,0.74,0.43)))),16.0);
	float gloss=(0.22+0.78*bed)*(1.0-0.49*lip);
	EMISSION=vec3(0.046,0.026,0.012)*(bed+0.15*wear)*(1.0-dirt);
	EMISSION+=gloss*(vec3(0.087,0.061,0.039)*arc*(0.54+flame)+vec3(0.052,0.068,0.09)*cool);
	SPECULAR=0.15+0.12*gloss;
	ROUGHNESS=0.52-0.132*gloss+ridge*0.021+0.094*lip+0.06*dirt;
}
"""
	clasp_ruby = ShaderMaterial.new()
	clasp_ruby.shader = Shader.new()
	clasp_ruby.shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec3 hearth;
uniform vec2 seal;
void fragment(){
	vec2 p=(UV2-vec2(0.5))*2.0;
	float radius=length(p);
	float angle=atan(p.y,p.x+0.00001);
	float wedge=floor((angle+3.141593)*1.909859);
	float ray=cos((wedge+0.5)*0.523599+2.2*VIEW.x-1.7*VIEW.y);
	float cut=smoothstep(0.33,0.41,radius)*(1.0-smoothstep(0.84,0.98,radius));
	float facet=ray*ray*cut;
	// Flat crown facets over the existing convex stone.
	vec3 plane=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
	if(dot(plane,NORMAL)<0.0){plane=-plane;}
	NORMAL=normalize(mix(NORMAL,plane,0.85*cut));
	vec3 r=normalize(mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL));
	float fire=pow(max(0.0,dot(r,normalize(vec3(-0.56,0.73,0.41)))),20.0);
	float window=pow(max(0.0,dot(r,normalize(vec3(0.85,0.48,-0.24)))),24.0);
	float inner=1.0-smoothstep(0.12,0.94,length(p-vec2(0.17,0.20)));
	float girdle=exp(-pow(abs(radius-0.74)*20.0,2.0))*cut;
	ALBEDO=vec3(0.21,0.008,0.022)*(0.38+inner+0.71*facet);
	EMISSION=vec3(0.52,0.016,0.038)*(0.046+0.47*inner+0.54*facet+0.28*girdle+0.39*seal.x)
		+vec3(1.23,0.89,0.61)*fire*(0.45+0.55*hearth.x)*(1.0-seal.y)
		+vec3(0.47,0.55,0.69)*window;
	EMISSION+=vec3(0.94,0.078,0.015)*seal.x*(0.60*inner+0.54*girdle+facet);
	// Internal facets under the table of the garnet. A small light
	// return grazes the opposite bevel as the wearer moves.
	float spoke=6.0*angle+0.39+0.42*radius;
	float star=pow(abs(cos(spoke)),5.0)*(1.0-smoothstep(0.06,0.33,fwidth(radius)));
	float pavilion=(1.0-smoothstep(0.39,0.74,radius))*(0.25+0.75*star);
	float rim_cut=exp(-pow(abs(radius-0.62)*15.0,2.0))*smoothstep(-0.43,0.25,p.x-p.y);
	float chip=length((p-vec2(-0.23,0.31)-0.17*VIEW.xy)*vec2(0.75,1.23));
	float face_glint=1.0-smoothstep(0.028,0.11+0.33*fwidth(chip),chip);
	EMISSION*=0.74+0.26*facet;
	EMISSION+=vec3(0.49,0.031,0.016)*(pavilion+0.68*rim_cut)*(0.48+0.52*hearth.x);
	EMISSION+=vec3(0.83,0.67,0.47)*face_glint*(0.44+0.34*fire)*(1.0-seal.y);
	SPECULAR=0.42;
	ROUGHNESS=0.17+0.095*cut;
	METALLIC=0.045;
}
"""
	var onyx := ShaderMaterial.new()
	hands.nails = nail
	hands.stone = onyx
	onyx.shader = Shader.new()
	onyx.shader.code = """
shader_type spatial;
uniform vec3 hearth;
uniform vec2 seal;
void fragment(){
	// Physical XIII, serifs and lozenges. UV.x selects the actual inlay.
	float mark=step(0.5,UV.x);
	vec3 r=normalize(mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL));
	float high=pow(max(0.0,dot(r,normalize(vec3(0.81,0.54,-0.11)))),22.0);
	float wear=0.5+0.5*sin(UV.y*32.0);
	vec3 gold=mix(vec3(0.63,0.312,0.086),vec3(0.94,0.61,0.20),wear);
	ALBEDO=mix(vec3(0.017,0.010,0.016),gold,mark);
	METALLIC=0.14+mark*0.59;
	ROUGHNESS=0.26-0.076*mark+0.082*wear;
	EMISSION=gold*mark*(0.46+0.17*hearth.x)+vec3(0.17,0.19,0.21)*high;
	EMISSION+=vec3(1.0,0.12,0.02)*seal.x*(0.074+1.76*mark);
}
"""
	var metal := ShaderMaterial.new()
	signet_light = metal
	metal.shader = Shader.new()
	metal.shader.code = """
shader_type spatial;
uniform vec3 hearth;
uniform vec2 reflected_wick;
void fragment(){
	bool rim=UV.x>2.5;
	float v=abs(UV.y);
	float t=fract(UV.x)*20.0;
	float diamond=abs(fract(t)-0.5)+0.56*v;
	float aa=clamp(fwidth(t)*0.35,0.02,0.5);
	float cut=(1.0-smoothstep(0.024,0.076+aa,abs(diamond-0.37)))*(1.0-smoothstep(0.18,0.47,aa));
	float trim=rim ? step(3.5,UV.x) : smoothstep(0.52,0.73,v);
	float recess=rim ? 0.0 : cut;
	float patina=sin(UV.x*136.0+v*12.0)*sin(UV.x*47.0-v*4.2);
	vec3 r=normalize(mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL));
	float hit=pow(max(0.0,dot(r,normalize(vec3(-0.66,0.68,0.34)))),15.0);
	float sky=pow(max(0.0,dot(r,normalize(vec3(0.87,0.45,0.19)))),17.0);
	float strip=pow(max(0.0,1.0-abs(r.y-0.57)),7.0);
	vec3 alloy=mix(vec3(0.23,0.206,0.173),vec3(0.64,0.55,0.38),trim)*(0.93+0.07*patina);
	if(rim){
		alloy=mix(vec3(0.31,0.105,0.036),vec3(0.91,0.47,0.125),trim)*(0.95+0.05*patina);
	}
	ALBEDO=alloy*(1.0-0.84*recess)*COLOR.r;
	ROUGHNESS=0.37+recess*0.25-trim*0.11;
	METALLIC=0.79-0.44*recess;
	EMISSION=(alloy*(0.29*COLOR.a+0.61*strip*COLOR.r)+vec3(1.0,0.71,0.37)*hit*COLOR.g*(0.59+0.4*hearth.x)
		+vec3(0.58,0.63,0.71)*sky*COLOR.b)*(1.0-0.95*recess);
	if(reflected_wick.x>0.0){
		vec3 point=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz;
		vec3 source=vec3(3.59+0.09*reflected_wick.y,1.94,-0.41)-point;
		float spec=pow(max(0.0,dot(r,normalize(source))),13.0);
		float band=exp(-46.0*pow(abs(r.x-0.53-0.14*reflected_wick.y),2.0));
		EMISSION+=vec3(1.0,0.52,0.13)*(2.0*spec+0.79*band+0.08)*(1.0-recess)*reflected_wick.x/(0.7+0.26*dot(source,source));
	}
}
"""
	# The tiny interlocked links have a broader response than the signets.
	var filigree := ShaderMaterial.new()
	filigree.shader = Shader.new()
	filigree.shader.code = """
shader_type spatial;
render_mode cull_disabled;
varying vec3 pin_rest;
void vertex(){ pin_rest=VERTEX; }
void fragment(){
	vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	float key=max(0.0,dot(n,normalize(vec3(-0.68,0.53,0.48))));
	float rim=max(0.0,dot(n,normalize(vec3(0.83,0.34,0.13))));
	// Wear depends on the casting, independent of the viewing direction.
	float spot=0.5+0.27*sin(dot(pin_rest,vec3(48.0,73.0,19.0)))+0.23*cos(dot(pin_rest,vec3(121.0,-56.0,35.0)));
	float tarnish=smoothstep(0.32,0.90,spot+0.47*(1.0-COLOR.r));
	ALBEDO=mix(vec3(0.50,0.301,0.135),vec3(0.087,0.103,0.079),tarnish)*(0.53+0.47*COLOR.r);
	ROUGHNESS=mix(0.36,0.78,tarnish);
	METALLIC=mix(0.69,0.24,tarnish);
	SPECULAR=0.20;
	vec3 r=normalize(mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL));
	float glint=pow(max(0.0,dot(r,normalize(vec3(-0.81,0.57,0.22)))),8.0);
	EMISSION=vec3(0.391,0.245,0.12)*(0.118+0.89*key*COLOR.g+0.22*COLOR.a)
		+vec3(0.30,0.26,0.205)*rim*COLOR.b+vec3(1.10,0.82,0.48)*glint*COLOR.g;
	EMISSION*=1.0-0.66*tarnish;
	EMISSION+=vec3(0.175,0.081,0.028)*(0.49+0.51*key)*(1.0-0.55*tarnish);
	// Thin polish scars disappear at play distance. Leave the recessed
	// channel oxidized even when the outer edge faces the key.
	float tool=dot(pin_rest,vec3(131.0,59.0,73.0))+0.63*spot;
	float burnish=sin(tool*6.283185)*(1.0-smoothstep(0.12,0.48,fwidth(tool)));
	float lip=smoothstep(0.54,0.91,COLOR.r)*(1.0-0.73*tarnish);
	ROUGHNESS=clamp(ROUGHNESS+0.12*burnish-0.11*lip,0.22,0.88);
	EMISSION*=0.88+0.26*lip+0.15*burnish;
	EMISSION+=vec3(0.071,0.113,0.106)*tarnish*rim;
}
"""
	for mesh: MeshInstance3D in meshes:
		if mesh.name in [&"SleeveL",&"SleeveR"]:
			_fit_garment(mesh as MeshInstance3D,false,true)
		if not mantle_cut.is_empty():
			Armhole.fit(mesh,mantle_cut)
		if mesh.name == &"Mantlet":
			_fit_garment(mesh as MeshInstance3D,true)
		if String(mesh.name).begins_with("Signets") or mesh.name == &"Mantlet":
			for j: int in range(mesh.mesh.get_surface_count()):
				var finish := mesh.mesh.surface_get_material(j) as StandardMaterial3D
				if finish == null:
					continue
				if finish.resource_name.begins_with("PatinatedBrass"):
					mesh.set_surface_override_material(j,filigree if mesh.name == &"Mantlet" else metal)
				elif finish.resource_name.begins_with("Horn"):
					mesh.set_surface_override_material(j,nail)
				elif finish.resource_name.begins_with("Garnet"):
					mesh.set_surface_override_material(j,clasp_ruby if mesh.name == &"Mantlet" else onyx)
		if String(mesh.name).begins_with("Hand"):
			var palm := skin.duplicate() as ShaderMaterial
			var index := 0 if mesh.name==&"HandL" else 1
			palm.set_shader_parameter("handed",float(index*2-1))
			hands.palms[index] = palm
			mesh.material_override = palm
		if mesh.name in [&"Cowl", &"SleeveL", &"SleeveR", &"Mantlet"]:
			for i: int in range(mesh.mesh.get_surface_count()):
				var seam := mesh.mesh.surface_get_material(i) as StandardMaterial3D
				if seam != null and seam.resource_name in ["OldGold","Burnished"]:
					seam.albedo_color = Color("2d1211")
					seam.metallic = 0.36
					seam.roughness = 0.68
		if mesh.skin == null:
			return false
		if mesh.name in [&"Visage", &"Mantlet", &"Cowl"]:
			mesh.hide()
			# The hood lining is occluded from the hall. Prevent the blue
			# environment reflection from outlining the cheeks.
			if mesh.name == &"Cowl":
				_fit_garment(mesh as MeshInstance3D,false)
				_bind_hood(mesh as MeshInstance3D)
				for i: int in range(mesh.mesh.get_surface_count()):
					var mat := mesh.mesh.surface_get_material(i)
					if mat != null and mat.resource_name == "Shadow":
						var lining := ShaderMaterial.new()
						lining.shader = Shader.new()
						lining.shader.code = """
shader_type spatial;
render_mode cull_disabled, unshaded;
varying vec3 rest;
void vertex(){ rest=VERTEX; }
void fragment(){
	float edge=smoothstep(0.36,0.86,rest.z);
	float grazing=1.0-abs(dot(NORMAL,VIEW));
	float bias_weave=sin(123.0*rest.y+41.0*rest.x+2.1*sin(rest.x*13.0));
	float roll=0.63+0.37*grazing+0.047*bias_weave*(1.0-smoothstep(0.004,0.015,fwidth(rest.y)));
	ROUGHNESS=0.68-0.15*grazing;
	vec3 silk=mix(vec3(0.100,0.024,0.019),vec3(0.045,0.019,0.047),smoothstep(-0.3,0.3,rest.x));
	ALBEDO=vec3(0.003,0.0015,0.003)+silk*edge*roll;
}
"""
						mesh.set_surface_override_material(i, lining)
	var mantle := model.find_child("Mantlet",true,false) as MeshInstance3D
	_sample_shoulders(mantle)
	event_arms.keeper = mantle_cut=="B"
	drape.keeper = event_arms.keeper
	drape.bind(mantle,rig,chest,head)
	if drape.joints.size()!=drape.COUNT:
		return false
	if drape.keeper:
		drape.fit_backing(model.find_child("Mantle",true,false),rig,chest)
	for cap: Vector4 in shoulder_caps:
		cap_patches.append(drape._patch(Vector3(cap.x,cap.y,cap.z)))
	return meshes.size() == 10 and performance.fit(rig,head,portrait)

# Bind-space UV2 is shared by the skin, moustache, beard and guard hair.
# Paired corner lifts, corrugator tension and lower-lid pressure use the same
# offsets on both layers, including at the join above the lip.
const FACE_MOTION := """
uniform vec4 muscle;
// Zero in the hall. The sides of the opening illuminate the skin and
// the individual beard hairs together without changing the pupil response.
uniform vec3 road_west;
uniform vec3 road_east;
uniform vec3 road_air;
vec3 road_bounce(float x, float facing){
	return mix(road_west,road_east,smoothstep(-0.23,0.23,x+0.105*facing));
}
uniform vec3 sunrise;
uniform vec3 mouth;
uniform float gaze_shift;
uniform vec2 phoneme;
uniform vec3 hearth;
uniform float head_turn;
uniform vec2 appraisal;
uniform float eye_shell;
uniform float socket_skin;
uniform float hair_weight;
uniform vec2 follow_through;
uniform float cornea;
float pad_at(vec2 offset) {
	return exp(-dot(offset,offset));
}
void vertex(){
	float x=UV2.x-0.5;
	float y=3.0*(1.0-UV2.y);
	float ax=abs(x);
	// Recess the temporal edge behind the lid, even at full lateral gaze.
	VERTEX.z-=eye_shell*(0.002+0.026*smoothstep(0.170,0.209,ax));
	// Round the temporal rim without moving the cornea, iris or lash.
	float rim_x=(ax-0.207)*46.0;
	float rim_y=(y-2.026-0.32*(ax-0.20))*46.0;
	float rim_pad=socket_skin*smoothstep(0.56,0.65,VERTEX.z)*exp(-rim_x*rim_x-rim_y*rim_y);
	VERTEX.z+=0.012*rim_pad;
	VERTEX.y+=0.003*rim_pad;
	float side=mix(muscle.x,muscle.y,smoothstep(-0.036,0.036,x));
	float cheek=exp(-pow(abs((ax-0.162)*10.5),2.0)-pow(abs((y-1.94)*13.0),2.0));
	float corner=exp(-pow(abs((ax-0.093)*13.3),2.0)-pow(abs((y-1.746)*13.7),2.0));
	float nose=exp(-pow(abs((ax-0.057)*28.0),2.0)-pow(abs((y-1.847)*25.0),2.0));
	float lower=exp(-pow(abs((ax-0.137)*15.0),2.0)-pow(abs((y-2.011)*56.0),2.0));
	float jaw=exp(-pow(abs(x*6.1),2.0)-pow(abs((y-1.675)*16.0),2.0));
	float front=smoothstep(0.42,0.65,VERTEX.z);
	// Bind-space sculpt. Keep the orbital opening fixed and carry the jaw
	// into the sideburn roots. Correct the cheek normal with the pad slope.
	vec2 zygoma=vec2((ax-0.196)*13.0,(y-1.962+0.008*x)*20.0);
	float malar=pad_at(zygoma);
	float hollow_plane=pad_at(vec2((ax-0.212)*15.0,(y-1.86+0.039*x)*13.0));
	float temple_pad=pad_at(vec2((ax-0.257)*22.0,(y-2.101)*12.0));
	float mandible=pad_at(vec2((ax-0.165)*11.0,(y-1.697)*14.0));
	float skin_weight=front*socket_skin;
	float alar=pad_at(vec2((ax-0.061)*43.0,(y-1.879)*45.0));
	float septum=pad_at(vec2(x*35.0,(y-1.887)*21.0));
	// A long, straight dorsum meets the inner cheek. Move the cheek
	// apex medially and carry some of that mass into the lower face.
	vec2 spine=vec2(x*23.0,(y-1.967)*11.2);
	float dorsum=pad_at(spine);
	vec2 plane=vec2((ax-0.142)*13.0,(y-1.926-0.29*(ax-0.14))*17.0);
	float inner_plane=pad_at(plane);
	VERTEX.x+=skin_weight*(0.001*septum+sign(x)*(0.002*alar-0.005*malar+0.006*hollow_plane)+x*0.11*dorsum);
	VERTEX.y+=skin_weight*(0.010*x*malar-0.003*hollow_plane-0.012*septum-0.004*alar);
	VERTEX.z+=skin_weight*(0.019*dorsum+0.023*inner_plane+0.005*malar-0.004*hollow_plane+0.004*alar-0.007*temple_pad);
	vec2 slope=vec2(0.82,0.38)*spine*dorsum+vec2(0.54,0.69)*plane*inner_plane;
	NORMAL=normalize(NORMAL+skin_weight*vec3(slope.x*sign(x),slope.y,0.0));
	// Cheek apex above a softer hollow. Raise the outer lower lid
	// during a smile and keep the transition under the eye continuous.
	float lower_shelf=pad_at(vec2((ax-0.157)*14.5,(y-1.986-0.14*(ax-0.14))*34.0));
	float cheek_slope=pad_at(vec2((ax-0.196)*13.2,(y-1.915+0.25*(ax-0.19))*18.0));
	float lift_pad=skin_weight*lower_shelf*(0.38+0.62*side);
	VERTEX.z+=0.009*lift_pad-0.009*skin_weight*cheek_slope;
	VERTEX.y+=0.006*lift_pad;
	NORMAL=normalize(NORMAL+vec3(0.035*sign(x),-0.13,0.0)*skin_weight*cheek_slope);
	VERTEX.z+=front*(socket_skin+hair_weight)*0.006*mandible;
	NORMAL=normalize(NORMAL+skin_weight*vec3(sign(x)*zygoma.x,zygoma.y,0.0)*malar*0.28);
	// Cap the iris with the original lens triangles. The dark pupil shell
	// shares their optics, otherwise the fixed opaque disk hides dilation.
	vec2 polar=vec2((ax-0.135)/0.019,(y-2.043)/0.018);
	// Extend the iris radially on the globe. Its vertical component
	// follows eye compression so the closed lid still covers the lens.
	VERTEX.xy+=cornea*vec2(sign(x)*polar.x*0.0054,polar.y*0.0048*(1.0-muscle.w));
	VERTEX.z+=cornea*(0.004*max(0.0,1.0-dot(polar,polar))-0.0016);

	float crease=exp(-pow(abs(x*14.0),2.0)-pow(abs((y-2.112)*23.0),2.0))*muscle.z;
	// Lift the paired brow ridges around a recessed nasal root.
	float bridge=socket_skin*front*exp(-pow(ax*22.0,2.0)-pow(abs(y-2.056)*21.0,2.0));
	float ridge_pair=socket_skin*front*exp(-pow(abs(ax-0.047)*29.0,2.0)-pow(abs(y-2.099)*18.0,2.0));
	VERTEX.z+=ridge_pair*(0.009+0.008*muscle.z)-0.007*bridge;
	VERTEX.x-=sign(x)*smoothstep(0.0,0.025,ax)*ridge_pair*0.005*muscle.z;
	// Set the blunt outer cores back behind the tapered filaments.
	float tail=hair_weight*smoothstep(0.116,0.229,ax)*smoothstep(2.058,2.094,y);
	VERTEX.z-=0.021*tail;
	VERTEX.y-=0.010*tail;
	// Inner brow compression and an alar lift on the side of the sneer.
	float twitch=mix(appraisal.x,appraisal.y,smoothstep(-0.025,0.025,x));
	VERTEX.y+=twitch*(0.008*ridge_pair+0.006*nose*front);
	VERTEX.x+=sign(x)*twitch*front*0.004*nose;
	float lift=side*(0.024*corner+0.020*cheek+0.010*nose);
	// Carry the zygomatic lift into the lower lid. The near brow
	// gathers above the crease before the cheek reaches full height.
	float ledge=pad_at(vec2((ax-0.133)*12.0,(y-2.108-0.18*(ax-0.12))*22.0));
	VERTEX.y+=skin_weight*(0.016*twitch-0.008*muscle.z)*ledge;
	VERTEX.z+=skin_weight*(0.004+0.006*muscle.z)*ledge;
	// Re-seat the original brow sweeps and fine guard hairs on the new
	// supraorbital plane. Protect the lash arc on the moving lid.
	float root_band=hair_weight*smoothstep(2.056,2.069,y)*(1.0-smoothstep(0.221,0.267,ax));
	float brow_front=0.018*exp(-pow(abs((ax-0.108)*10.0),2.0));
	VERTEX.z+=root_band*(0.013+brow_front+0.006*muscle.z+0.003*abs(twitch));
	// Weight the inner brow down, keep the crest above the open lid.
	float brow_angle=smoothstep(0.055,0.16,ax);
	VERTEX.y+=root_band*(-0.006+0.013*brow_angle+0.002*sign(x)+0.012*twitch*brow_angle);
	// Press, pull one corner and release the lower lip. Use a single
	// displacement field across skin, vermilion, moustache and beard.
	float mid=1.7471+0.0026*exp(-pow(abs((ax-0.043)*45.0),2.0))-0.005*smoothstep(0.055,0.096,ax);
	float line=y-mid;
	float lip=front*(1.0-smoothstep(0.079,0.133,ax))*(1.0-smoothstep(0.018,0.062,abs(line)));
	float upper_roll=smoothstep(-0.009,0.010,line);
	float roll=exp(-pow(abs((line+0.013-0.024*upper_roll)*70.0),2.0));
	float bow=exp(-pow(abs((ax-0.031)*45.0),2.0));
	float grin=mix(mouth.x,mouth.y,smoothstep(-0.045,0.045,x));
	// Gather the cheek above the pulled corner. Use the same rest-space
	// arc for the raised plane and its shadow on the skin.
	float gather=front*(0.18+0.82*grin);
	float ridge=ax-(0.077+0.52*(1.86-y)+0.009*sin(y*28.0)-0.005*side);
	float reach=exp(-pow(abs((y-1.854)*12.0),2.0));
	float pad=reach*exp(-pow(abs((ridge-0.034)*21.0),2.0));
	float fold=reach*exp(-pow(abs(ridge*58.0),2.0));
	float arch=exp(-pow(abs((ax-0.158)*13.0),2.0)-pow(abs((y-1.965)*19.0),2.0));
	VERTEX.y+=gather*(0.015*pad+0.012*arch+0.004*lower);
	VERTEX.z+=gather*(0.019*pad-0.006*fold+0.014*arch);
	VERTEX.x+=gather*sign(x)*smoothstep(0.0,0.06,ax)*(0.008*pad+0.005*arch);
	// Tighten the outer third without parting the centre of the lips.
	float curl=grin*corner*front;
	float hook=smoothstep(0.32,0.97,grin)*corner*front*smoothstep(0.015,0.10,ax);
	VERTEX.xy+=vec2(0.010*sign(x),0.014)*hook;
	VERTEX.x+=sign(x)*0.010*curl;
	VERTEX.y+=0.041*curl+lip*(0.003*bow*upper_roll+mouth.z*(0.006-0.011*upper_roll));
	VERTEX.z+=lip*(0.004*roll+0.003*bow*upper_roll-0.004*mouth.z)-0.006*curl;
	// Recess the old hard root line behind the new curved bundles.
	float tuck=front*hair_weight*(1.0-smoothstep(0.105,0.166,ax))
		*smoothstep(1.598,1.684,y)*(1.0-smoothstep(1.696,1.723,y));
	VERTEX.z-=(0.018+0.009*phoneme.x)*tuck;
	VERTEX.y-=(0.008+0.007*phoneme.x)*tuck;
	// Open along the actual lip split. Upper moustache roots stay pinned.
	float hinge=front*(1.0-smoothstep(0.045,0.19,ax))*(1.0-smoothstep(-0.013,0.005,line));
	float drop=hinge*smoothstep(1.32,1.65,y)*phoneme.x;
	// Jaw skinning moves the chin and lower arcade. Only the soft
	// tissues roll out. The guard hairs follow their own beard joint.
	float gate=1.0-smoothstep(0.045,0.118,ax);
	float reveal=front*gate*pad_at(vec2(0.0,(line-0.014)*35.0))*upper_roll;
	VERTEX.y+=0.007*reveal*phoneme.x-0.011*hair_weight*drop;
	VERTEX.z+=0.007*drop+0.016*lip*phoneme.y;
	VERTEX.y+=0.004*lip*phoneme.y*(1.0-2.0*upper_roll);
	VERTEX.x+=0.010*sign(x)*lip*phoneme.x*(1.0-phoneme.y);
	VERTEX.x-=lip*x*0.19*phoneme.y;
	VERTEX.y+=front*(0.004*cheek+0.006*nose)*phoneme.x;
	VERTEX.y+=hair_weight*lip*upper_roll*0.006*phoneme.y;
	float squeeze=(0.003*side+0.004*muscle.w+0.0015*max(grin,0.0))*lower;
	// Give the moving lower rim clearance, fading before the canthi.
	VERTEX.y-=skin_weight*lower*(0.006+0.003*max(0.0,grin))*(1.0-muscle.w);
	// Bend the free ends only. Both the opaque locks and the fine
	// filaments use the same bind coordinates and deformation.
	// Tuck the inner moustache guides under the nose. Keep the
	// centre of the upper lip free, including during compression.
	float part=hair_weight*front*(1.0-smoothstep(0.008,0.072,ax))
		*smoothstep(1.759,1.825,y)*(1.0-smoothstep(1.868,1.924,y));
	VERTEX.z-=0.037*part;
	VERTEX.y-=0.018*part;
	// The lip corners carry the moustache, with less travel at the return.
	float sweep=smoothstep(0.035,0.12,ax)*(1.0-smoothstep(0.171,0.23,ax))
		*smoothstep(1.55,1.69,y)*(1.0-smoothstep(1.78,1.83,y));
	VERTEX.y+=hair_weight*sweep*(-0.002+0.004*grin-0.004*mouth.z);
	float free_end=hair_weight*(1.0-smoothstep(1.10,1.69,y));
	// A longer fall to the left carries more inertia. The return to the
	// collar damps the shorter tips, including during an abrupt discard.
	float wing=smoothstep(-0.097,0.054,x+0.017*sin(10.1*y-0.31));
	float group=sin(31.0*x+4.8*y);
	float lag=free_end*(0.60+0.40*free_end)*(1.28-0.58*wing+0.13*group);
	// Fan out the loose ends just before the centre lock catches up.
	VERTEX.z-=free_end*follow_through.x*0.28*group;
	VERTEX.y+=free_end*abs(follow_through.x)*(0.16+0.22*wing);
	VERTEX.x+=lag*follow_through.x;
	VERTEX.z+=lag*(follow_through.y+0.006*group*phoneme.x);
	VERTEX.y-=lag*follow_through.y*(0.62-0.91*wing);
	if(road_west.r>0.0 && free_end>0.0){
		// Work in shared bind coordinates so the wisps stay on their
		// opaque locks. A bend travels down the hair, lifting the tips.
		float slack=free_end*(0.70+0.30*free_end);
		float eddy=sin(6.4*road_air.y-4.7*free_end+9.0*x);
		float tip_wave=sin(8.7*road_air.y-3.2*free_end+26.0*x);
		float air_load=road_air.x*(0.066+0.017*road_air.z);
		float bend=slack*(air_load*(1.06-0.21*wing)+abs(air_load)*(0.19*eddy+0.09*tip_wave));
		VERTEX.x+=bend;
		VERTEX.y+=bend*bend+slack*abs(air_load)*(0.14+0.08*eddy);
		VERTEX.z+=slack*abs(air_load)*(0.21+0.12*tip_wave);
		NORMAL=normalize(NORMAL+vec3(0.0,1.62*bend*NORMAL.x,0.0));
	}
	// Soft wrap proxy derived from the raised diagonal edge of _wrap_point.
	// Project only trailing tips near the clavicle. Keep the roots anchored.
	float clearance=0.722+0.171*smoothstep(0.021,0.226,abs(VERTEX.x));
	float edge_y=1.082+0.139*VERTEX.x+0.74*abs(VERTEX.x);
	float touch=free_end*(1.0-smoothstep(edge_y-0.042,edge_y+0.078,VERTEX.y));
	VERTEX.z+=touch*clamp(clearance-VERTEX.z,0.0,0.046);
	VERTEX.x+=free_end*0.006*group*phoneme.x;
	VERTEX.z+=hair_weight*upper_roll*lip*0.006*phoneme.y;

	VERTEX.y+=front*(lift+squeeze-0.008*crease-0.009*jaw*muscle.z);
	VERTEX.x+=front*smoothstep(0.0,0.036,ax)*sign(x)*(side*(0.010*corner+0.006*nose)-0.005*crease);
	VERTEX.z+=front*(side*(0.013*cheek+0.004*nose)+0.005*crease+0.52*squeeze);
}
"""

# Small curved bundles bridge the skin and the existing chin locks.
# Built once per mounted dealer. The first station follows the jaw, the
# last follows Beard. All coordinates are in the rig's bind space.
func _chin_bundles() -> ArrayMesh:
	var brush := SurfaceTool.new()
	brush.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 61187
	const CHIN_COUNT := 144
	for strand: int in range(CHIN_COUNT):
		var u := (strand+rng.randf())/72.0-1.0
		var side := absf(u)
		var turn := rng.randf_range(-0.009,0.009)
		var start := 1.696-0.011*side+0.015*pow(side,4.0)+rng.randf_range(-0.007,0.006)
		var length := rng.randf_range(0.097,0.224)-0.031*side
		var width := rng.randf_range(0.00065,0.0019)
		var arc := rng.randf_range(0.0,TAU)
		var tone := rng.randf_range(0.04,0.85)
		var depth := rng.randf_range(-0.008,0.010)
		for station: int in range(10):
			var t := station/9.0
			var x := u*(0.118+0.026*t)+turn*t+0.004*t*sin(arc+7.0*t)+0.021*sin(t*PI)*u+0.009*t*t*sin(8.0*u)
			var y := start-length*t-0.011*(1.0-side)*cos(9.0*u)
			var z := 0.785-0.032*side*side+0.116*sin(1.83*t)+depth+0.006*sin(arc+5.0*t)
			var radius := width*(0.075+0.925*smoothstep(0.0,0.31,t))*(1.0-0.97*t*t)
			var follow := smoothstep(0.04,0.66,t)
			for edge: int in [-1,1]:
				var point := Vector3(x+radius*edge,y,z+radius*edge*cos(arc+3.0*t))
				brush.set_bones(PackedInt32Array([head,beard,0,0]))
				brush.set_weights(PackedFloat32Array([1.0-follow,follow,0.0,0.0]))
				brush.set_normal(Vector3(u*0.47,-0.16,1.0).normalized())
				brush.set_uv(Vector2(tone,t))
				brush.set_uv2(Vector2(0.5+point.x,1.0-point.y/3.0))
				brush.add_vertex(Groom.fall(point))
			if station>0:
				var a := strand*20+(station-1)*2
				for offset: int in [0,2,1,1,2,3]:
					brush.add_index(a+offset)
	var next := _sweep_whiskers(brush,rng,CHIN_COUNT*20)
	_feather_roots(brush,rng,next)
	return brush.commit()

func _add_hair_vertex(brush: SurfaceTool, point: Vector3, normal: Vector3, joint: int, tone: float, t: float) -> void:
	brush.set_bones(PackedInt32Array([joint,0,0,0]))
	brush.set_weights(PackedFloat32Array([1,0,0,0]))
	brush.set_normal(normal.normalized())
	brush.set_uv(Vector2(tone,t))
	brush.set_uv2(Vector2(0.5+point.x,1.0-point.y/3.0))
	if joint==head:
		brush.add_vertex(Groom.whisker(point))
	elif joint==beard:
		brush.add_vertex(Groom.fall(point))
	else:
		brush.add_vertex(Groom.arch(point))

# Follow the moustache guides in tools/table_3d/dealer_body.py. Keep
# these on Head like their opaque cores, including during the discard.
func _sweep_whiskers(brush: SurfaceTool, rng: RandomNumberGenerator, first: int) -> int:
	for side: int in [-1,1]:
		for strand: int in range(96):
			var u := (strand+rng.randf())/96.0
			var guide := roundi(u*16.0)
			var phase := rng.randf_range(0.0,TAU)
			var width := rng.randf_range(0.00065,0.00162)
			var tone := rng.randf_range(0.08,0.90)
			var depth := rng.randf_range(0.004,0.018)
			var finish := rng.randf_range(0.84,1.015)
			for station: int in range(15):
				var f := station/14.0
				# Start some fibres closer to the parting and let the
				# lowest guides fan across the recess beside the lip.
				var t := lerpf(0.085+0.07*sin(phase),finish,f)
				var x := 0.002+0.186*pow(t,0.76)+0.019*u*t+0.007*sin(3*u+6*t)
				var y := 1.841-0.074*u-0.032*t-0.151*pow(t,2.8)+0.009*cos(7*t+2*u)
				y += 0.005*side+0.006*sin(5*guide+5*t)+0.005*sin(phase+7*t)
				var fringe := smoothstep(0.67,1.0,u)*smoothstep(0.28,0.56,t)*(1.0-smoothstep(0.70,0.94,t))
				y -= fringe*(0.008+0.008*sin(phase))
				y += 0.018*smoothstep(0.83,1.03,t)*(0.45+0.55*cos(phase))
				x += 0.009*sin(phase+4.1*f)*f*f+0.012*f*f*f
				var z := 0.827+0.037*sin(t*PI)-0.051*t+0.014*u+0.009*cos(guide*3)+0.044*pow(t,4)
				z += depth+0.004*sin(phase+9*t)
				var radius := width*smoothstep(-0.05,0.19,f)*(1.0-0.97*f*f)
				# Rotate the ribbon across the bend from horizontal to vertical.
				var across := Vector3(side*(0.032+0.423*pow(t,1.8)),0.141*pow(t,-0.24)+0.019*u,0).normalized()
				for edge: int in [-1,1]:
					var point := Vector3(side*x,y,z)+across*(edge*radius)
					_add_hair_vertex(brush,point,Vector3(side*t*0.48,0.12,1.0),head,tone,f)
				if station>0:
					for offset: int in [0,2,1,1,2,3]:
						brush.add_index(first-2+offset)
				first += 2

	return first

# Break up the straight first rings of the beard sweeps. Match the
# original guide centres and Beard weights without changing the GLB.
func _feather_roots(brush: SurfaceTool, rng: RandomNumberGenerator, first: int) -> void:
	for guide: int in range(-20,21):
		var u := guide/22.0
		var start := 1.68+0.285*u*u+0.006*cos(guide*4)
		var end := 1.082+0.196*pow(absf(u),1.85)+0.037*sin(7*guide)+0.023*cos(1.7*guide)
		for strand: int in range(9):
			var offset := rng.randf_range(-0.014,0.014)
			var root := rng.randf_range(-0.024,0.012)
			var length := rng.randf_range(0.14,0.31)
			# Keep the authored 9 x 9 root strips per guide. Let three
			# cross the next lock at mid-length without new vertices.
			var flowing := strand%3==1 or strand==8
			if flowing:
				length = 0.71+0.16*cos(guide*3.7+strand)
				root = 0.025+0.021*sin(guide*2.6+strand)
			var tone := rng.randf_range(0.02,0.75)
			var width := rng.randf_range(0.0007,0.0018)
			var depth := rng.randf_range(0.008,0.025)
			for station: int in range(9):
				var f := station/8.0
				var t := lerpf(root,length,f)
				var curl := 0.023*sin(t*10+u*4)+0.009*sin(14*t+guide*0.67)
				var x := 0.294*u*(1.0-0.43*pow(maxf(0,t),2.25))+curl*t+0.011*sin(PI*t)*u+0.008*sin(11*t+3*u)
				x += offset*(0.56+0.6*sin(f*PI))+0.003*sin(8*f+strand)
				var y := lerpf(start,end,t)
				var z := 0.849-0.167*u*u+0.057*t+0.018*cos(7*t+guide)+0.020*sin(PI*t*1.3+u*5)
				z += depth-0.048*pow(maxf(0,1-t*7),2)
				if flowing:
					x += 0.014*sin(guide*0.68)*sin(PI*f)+0.004*sin(8.0*f+strand)
					z += 0.021*sin(PI*f)
				# Shorter chin sweeps bridge the cheek and the side of the mouth.
				# Bury the roots under the moustache and follow the beard joint.
				if absi(guide)>=6 and absi(guide)<=12 and not flowing:
					var rank := (absi(guide)-6+strand/9.0)/7.0
					var side := signf(u)
					var fall := 0.188+0.032*cos(strand+guide)
					x = side*(0.084+0.075*rank+0.023*f+0.009*sin(5.6*f+rank))+offset*0.27
					y = 1.778-0.021*rank-fall*f+root*0.29
					z = 0.789+0.080*f+depth-0.033*rank+0.019*sin(PI*f)
					width = 0.0026+0.0009*cos(guide+strand)
					if station==0:
						tone *= 0.57
				var radius := width*(0.12+0.88*smoothstep(0,0.31,f))*(1.0-0.97*f*f)
				for edge: int in [-1,1]:
					var point := Vector3(x+edge*radius,y,z)
					_add_hair_vertex(brush,point,Vector3(u*0.6,-0.13,1),beard,tone,f)
				if station>0:
					for index: int in [0,2,1,1,2,3]:
						brush.add_index(first-2+index)
				first += 2

	_feather_ends(brush,rng,first)

# Start inside the lower guide rings. Each tuft shares a bend, with one
# longer, finer escape hair. Append to the same skinned surface.
func _feather_ends(brush: SurfaceTool, rng: RandomNumberGenerator, first: int) -> void:
	for guide: int in [-22,-21,-19,-16,-14,-11,-8,-6,-3,0,2,5,7,10,13,16,18,20,21,22]:
		var u := guide/22.0
		var start := 1.68+0.285*u*u+0.006*cos(guide*4)
		var end := 1.082+0.196*pow(absf(u),1.85)+0.037*sin(7*guide)+0.023*cos(1.7*guide)
		var bend := rng.randf_range(-0.026,0.026)+0.022*u
		var reach := rng.randf_range(0.017,0.046)
		for strand: int in range(7):
			var loose := strand==0
			var spread := rng.randf_range(-0.014,0.014)
			var length := reach+rng.randf_range(-0.018,0.012)+(0.029 if loose else 0.0)
			var width := 0.00105 if loose else rng.randf_range(0.0014,0.0028)
			var tone := rng.randf_range(0.16,0.77)
			var plume := exp(-pow((u+0.42)*6.5,2.0))+0.73*exp(-pow((u-0.57)*8.1,2.0))
			tone = lerpf(tone,0.96,plume*0.58)
			length += 0.024*plume
			if (guide*7+strand)%9 == 0:
				tone = 0.93
				bend *= 0.91
			var root := rng.randf_range(0.40,0.64)
			for station: int in range(12):
				var f := station/11.0
				var t := lerpf(root,1.0,f)
				var curl := 0.023*sin(t*10+u*4)+0.009*sin(14*t+guide*0.67)
				var x := 0.294*u*(1.0-0.43*pow(t,2.25))+curl*t+0.011*sin(PI*t)*u+0.008*sin(11*t+3*u)
				# Separate hanging bundles near the tips without moving their roots.
				x += f*f*(0.013*sin(guide*2.3)+0.006*sin(7.0*f+strand))
				x += bend*f+spread*(0.5+sin(PI*f))+0.017*u*sin(PI*f)
				if loose:
					x += 0.026*sin(PI*f)*signf(u)
				var y := lerpf(start,end,t)-length*f*f
				var z := 0.849-0.167*u*u+0.057*t+0.018*cos(7*t+guide)+0.020*sin(PI*t*1.3+u*5)
				z += 0.016*sin(PI*f)+spread*f
				x += sin(PI*f)*(0.006*sin(23.0*f+guide)+0.011*signf(u)*f)
				z += 0.012*sin(PI*f)*sin(2.7*strand+guide)
				# The free strands break away from a common guide late.
				var spring := smoothstep(0.42,0.98,f)
				x += spring*(0.012*sin(5.0*f+guide*2.4)+0.006*spread*strand)
				z += 0.013*spring*cos(7.0*f+guide*1.2)
				# Split the clump at its free end, with individual curling tips.
				var fan := (strand-3.0)/3.0
				x += spring*fan*(0.014+0.009*sin(guide*1.31+f*9.0))
				z += 0.009*fan*sin(PI*f)+0.008*spring*cos(guide+strand*1.84)
				var radius := width*(1.0-0.96*f*f)
				for edge: int in [-1,1]:
					_add_hair_vertex(brush,Vector3(x+edge*radius,y,z),Vector3(u*0.6,-0.13,1),beard,tone,f)
				if station>0:
					for index: int in [0,2,1,1,2,3]:
						brush.add_index(first-2+index)
				first += 2

# Follow the same brow arc as dealer_body.py. Short upright hairs
# at the bridge gradually turn into swept, tapered temple hairs.
func _brow_fibres() -> ArrayMesh:
	var brush := SurfaceTool.new()
	brush.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 69018
	var first := 0
	for i: int in range(2):
		var side := -1.0 if i==0 else 1.0
		for strand: int in range(118):
			var root := 0.037+0.171*pow((strand+rng.randf())/118.0,1.19)
			var turn := smoothstep(0.032,0.11,root)
			var span := rng.randf_range(0.027,0.064)*(0.63+0.37*turn)
			var height := rng.randf_range(-0.014,0.016)
			var bend := rng.randf_range(-0.003,0.009)
			var tone := rng.randf_range(0.05,0.81) if strand%9 else 0.98
			var width := rng.randf_range(0.00071,0.00163)
			var depth := rng.randf_range(0.003,0.011)
			for j: int in range(8):
				var f := j/7.0
				var x := root+span*f*(0.62+0.38*(turn+(1.0-turn)*f))
				var q := (x-0.043)/0.208
				var y := 2.079+height+0.031*sin(q*2.65)-0.019*q*q+side*0.004
				y += bend*sin(PI*f)+(0.017-0.023*turn)*(f-0.45)
				# Sparse wiry guard hairs emerge above the swept brow.
				if strand%9==0:
					y += 0.016*sin(PI*f*0.83)-0.009*turn*f*f
					x += 0.009*f*turn
				var z := 0.789-0.135*q*q+0.026*sin(PI*q)-0.025*q+depth+0.005*sin(PI*f)
				var w := width*(0.16+0.84*smoothstep(0,0.25,f))*(1.0-0.94*f*f)
				for edge: int in [-1,1]:
					var point := Vector3(side*(x-edge*w*(1.0-turn)*(1.0-f)),y+w*edge,z)
					_add_hair_vertex(brush,point,Vector3(side*q,0.2,1),brows[i],tone,f)
				if j>0:
					for index: int in [0,2,1,1,2,3]:
						brush.add_index(first-2+index)
				first += 2
		# Short upper lashes share the lid arc and its weighted attachment.
		# Co-locate the root with the glTF sweep, not the moving iris.
		for strand: int in range(31):
			var t := 0.075+0.86*(strand+rng.randf())/31.0
			var arc := sin(PI*t)
			var length := rng.randf_range(0.005,0.011)*arc
			var base := Vector3(side*(0.075+t*0.126),2.041+0.004*t+0.017*arc+0.002*side,0.695+0.021*arc+0.010*(0.50-t))
			var weight := sin(PI*clampf((absf(base.x)-0.071)/0.142,0.0,1.0))
			for station: int in range(4):
				var f := station/3.0
				var center := base+length*Vector3(side*f*(0.89*t-0.14),f*(0.64*f-0.35),1.05*f)
				for edge: int in [-1,1]:
					var point := center+Vector3.RIGHT*edge*0.00077*(1.0-0.91*f)
					brush.set_bones(PackedInt32Array([lids[i],head,0,0]))
					brush.set_weights(PackedFloat32Array([weight,1.0-weight,0.0,0.0]))
					brush.set_normal(Vector3.BACK)
					brush.set_uv(Vector2(0.015,f))
					brush.set_uv2(Vector2(0.5+point.x,1.0-point.y/3.0))
					brush.add_vertex(point)
				if station>0:
					for index: int in [0,2,1,1,2,3]:
						brush.add_index(first-2+index)
				first += 2
	return brush.commit()

func _fit_chin(wisps: ShaderMaterial) -> void:
	var patch := rig.get_node_or_null("ChinBundles") as MeshInstance3D
	if patch == null:
		patch = MeshInstance3D.new()
		patch.name = "ChinBundles"
		patch.mesh = _chin_bundles()
		patch.skin = rig.create_skin_from_rest_transforms()
		patch.skeleton = NodePath("..")
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig.add_child(patch)
	patch.material_override = wisps
	var fibres := rig.get_node_or_null("BrowFibres") as MeshInstance3D
	if fibres == null:
		fibres = MeshInstance3D.new()
		fibres.name = "BrowFibres"
		fibres.mesh = _brow_fibres()
		fibres.skin = patch.skin
		fibres.skeleton = NodePath("..")
		fibres.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rig.add_child(fibres)
	fibres.material_override = wisps

# A bias-cut shoulder wrap. The top edge returns under the beard and
# the ends tuck under the mantle. All folds share one continuous surface.
func _wrap_point(u: float, v: float) -> Vector3:
	var a := absf(u)
	var arc := sqrt(u*u+0.065)-0.255
	var fall := 1.0-smoothstep(0.49,1.0,a)
	var bias := 0.139*u+0.036*sin(5.2*u+0.41)
	# The near fold slumps under the beard. The other end pulls up towards
	# the right clasp. Preserve the rolled edge on the same continuous mesh.
	var y := 1.105+0.73*arc+bias-v*(0.49+0.18*fall+0.07*u)
	# The cloth hangs lower away from both pins. Carry the diagonal
	# through the middle fold while leaving the lip under the jaw fitted.
	var sling := exp(-pow((u+0.19-0.17*v)*2.05,2.0))
	y -= sling*smoothstep(0.04,0.84,v)*0.174
	# Bias cut. Carry the left return across the chest before letting
	# it roll under the higher, weight-bearing fold on the right.
	y += (0.044-0.127*v)*sin(3.6*u+0.84)*fall
	y -= 0.072*exp(-pow((u-0.48)*3.7,2.0))*(1.0-v)
	y -= 0.042*exp(-pow((u-0.59)*4.9,2.0))*sin(PI*v)
	y += 0.016*sin(6.0*u-1.3*v)*sin(PI*v)*fall
	var bias_pull := sin(PI*v)*exp(-pow((u+0.42-0.22*v)*3.4,2.0))
	y -= 0.074*bias_pull
	y -= 0.071*exp(-pow((u+0.30)*3.5,2.0))*(1.0-v)
	# Deeper crossed return. Keep the centre clear of the longest lock.
	var lapel := smoothstep(0.14,0.45,a)*(1.0-smoothstep(0.70,1.0,a))
	y += lapel*(0.068+0.033*u)*(1.0-smoothstep(0.12,0.77,v))
	var x := u*(0.70+0.13*v)+0.048*(1.0-a*a)*v
	var t := v+0.101*sin(4.3*u+1.97*v)*sin(PI*v)+0.052*u*sin(PI*v)
	var folds := 0.087*exp(-pow((t-0.18-0.06*u)/0.113,2.0))
	folds += (0.038+0.081*sling)*exp(-pow((t-0.49)/0.122,2.0))
	# One side of the lower fold tucks into the clasp. The valley
	# narrows gently towards the far shoulder instead of repeating a roll.
	var pinch := 0.66+0.098*u
	folds -= 0.044*exp(-pow((t-pinch)/0.072,2.0))*fall
	folds += 0.053*exp(-pow((t-0.82-0.07*u)/0.118,2.0))
	var z := 0.933-0.040*v-0.68*smoothstep(0.64,0.98,a)
	z -= 0.238*(1.0-smoothstep(0.06,0.34,a))*(1.0-smoothstep(0.28,0.57,v))
	z += 0.046*bias_pull-0.022*sin(PI*v)*exp(-pow((u-0.38+0.31*v)*6.2,2.0))
	z += lapel*0.041*exp(-pow((v-0.21+0.068*u)/0.13,2.0))
	z += folds*(0.56+0.44*fall)-0.108*exp(-v*35.0)-0.092*exp((v-1.0)*34.0)
	z += 0.012*sin(16*u+5*v)*sin(PI*v)+0.008*sin(28*u-9*v)
	var point := Vector3(x,y,z)
	return point if mantle_cut.is_empty() else MantleStudy.wrap(point,u,v,mantle_cut)

func _fit_wrap() -> void:
	if rig.get_node_or_null("ShoulderWrap")!=null:
		return
	if mantle_cut=="B":
		collar_material = preload("res://scripts/qa/keeper_pelerine.gd").build(self)
		MantleStudy.trim(self,mantle_cut)
		return
	var brush := SurfaceTool.new()
	brush.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j: int in range(41):
		var v := j/40.0
		for i: int in range(97):
			var u := i/48.0-1.0
			var p := _wrap_point(u,v)
			var du := _wrap_point(u+0.001,v)-_wrap_point(u-0.001,v)
			var dv := _wrap_point(u,v+0.001)-_wrap_point(u,v-0.001)
			var pull := 0.15*smoothstep(0.08,0.43,absf(u))*(1.0-v)
			# Transfer the tucked ends to the adjacent mantle panel. The
			# central throat stays pinned even when the two hems reverse.
			var panel := 0 if u<0 else drape.PANEL
			var follow := 0.64*smoothstep(0.32,0.90,absf(u))
			# Pass only the low fold to the hanging guides. Fade before
			# the centre seam so the left and right weights meet at zero.
			follow += 0.36*smoothstep(0.20,0.96,v)*smoothstep(0.0,0.27,absf(u))*(1.0-follow)
			if drape.keeper:
				follow += .21*smoothstep(.22,.74,absf(u))*(1.-follow)
			var upper := panel+2*drape.WIDTH+1
			brush.set_bones(PackedInt32Array([chest,hood_guides[1 if u<0 else 2],drape.joints[upper],drape.joints[upper+drape.WIDTH]]))
			brush.set_weights(PackedFloat32Array([1.0-pull-follow,pull,follow*(1.0-v),follow*v]))
			brush.set_uv(Vector2(0.5+0.5*u,v))
			brush.set_normal(dv.cross(du).normalized())
			brush.add_vertex(p)
			if i>0 and j>0:
				var k := j*97+i
				for index: int in [k-98,k-97,k,k-98,k,k-1]:
					brush.add_index(index)
	var wrap := MeshInstance3D.new()
	wrap.name = "ShoulderWrap"
	wrap.mesh = brush.commit()
	wrap.skin = rig.create_skin_from_rest_transforms()
	wrap.skeleton = NodePath("..")
	wrap.layers = portrait.layers
	wrap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var velvet := ShaderMaterial.new()
	velvet.shader = Shader.new()
	velvet.shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D goldwork : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D jacquard_map : source_color,hint_default_black,filter_linear_mipmap,repeat_enable;
uniform vec3 sunrise;
uniform vec3 sling_motion;
uniform vec3 gather;
uniform int mantle_pattern;
void vertex(){
	// Only the free span below the beard can swing. Both clasp seats
	// and the rolled neckline remain attached to their weighted bones.
	float bias=UV.x*2.0-1.0;
	float free_span=(1.0-smoothstep(0.43,0.93,abs(bias)))*smoothstep(0.095,0.68,UV.y);
	float underfold=sin(3.141593*UV.y);
	VERTEX+=free_span*sling_motion;
	if(mantle_pattern==2){
		// Diagonal tension breaks up the deep lower fold. Fade at the
		// throat and either end where the panel already drives the wrap.
		float takeup=free_span*bias*underfold;
		VERTEX+=gather*(0.62*takeup);
		VERTEX.z+=0.19*free_span*sin(UV.y*12.7+bias*1.6)*abs(gather.y);
	}
	VERTEX.z+=free_span*underfold*(sling_motion.y*0.81-0.49*sling_motion.x*bias);
}
void fragment(){
	vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	float amber=max(0.0,dot(n,normalize(vec3(-0.82,0.83,0.45))));
	float sky=max(0.0,dot(n,normalize(vec3(0.66,0.73,0.25))));
	float velvet=pow(1.0-clamp(abs(dot(NORMAL,VIEW)),0.0,1.0),2.0);
	float hem=abs(UV.y-0.91);
	float footprint=max(0.001,fwidth(UV.y));
	float thread=(1.0-smoothstep(0.002,0.008+footprint,hem))*min(1.0,0.012/footprint);
	float selvage=1.0-smoothstep(0.028,0.041+footprint,hem);
	float shade=0.48+0.52*smoothstep(0.0,0.24,abs(UV.x-0.5)+0.21*UV.y);
	float fold=UV.y+(0.101*sin(4.3*(UV.x*2.0-1.0)+1.97*UV.y)+0.052*(UV.x*2.0-1.0))*sin(3.141593*UV.y);
	float valley=0.66+0.098*(2.0*UV.x-1.0);
	shade*=0.48+0.52*smoothstep(0.0,0.20,min(abs(fold-0.30),abs(fold-valley)));
	float yarn=sin(920.0*UV.x+5.0*sin(11.0*UV.y))*(1.0-smoothstep(0.001,0.006,fwidth(UV.x)));
	vec3 dye=mix(vec3(0.046,0.040,0.082),vec3(0.13,0.023,0.022),selvage);
	vec3 light=vec3(0.16,0.083,0.045)*amber+vec3(0.064,0.087,0.138)*sky;
	if(sunrise.x>0.0){
		light=vec3(0.072,0.083,0.109)*amber+vec3(0.19,0.114,0.067)*smoothstep(-0.56,0.65,dot(n,sunrise));
	}
	vec2 st=UV*vec2(3.6,1.16);
	vec3 weave=texture(jacquard_map,st).rgb;
	// The brushed warp changes direction across the bias. Filter small
	// tufts against their projected footprint before they become noise.
	vec2 warp=vec2(st.x*48.0+fold*6.8,st.y*24.0+sin(st.x*4.0));
	vec2 cell=floor(warp);
	vec2 f=smoothstep(vec2(0.0),vec2(1.0),fract(warp));
	vec4 seeds=dot(cell,vec2(0.06711,0.00584))+vec4(0.0,0.06711,0.00584,0.07295);
	vec4 tuft=fract(52.982*fract(seeds));
	float fiber=mix(mix(tuft.x,tuft.y,f.x),mix(tuft.z,tuft.w,f.x),f.y)-0.5;
	fiber*=1.0-smoothstep(0.37,1.18,length(fwidth(warp)));
	float nap=0.76+0.26*fiber+0.29*smoothstep(0.025,0.18,weave.r);
	float edge=1.0-smoothstep(0.002,0.012+footprint,abs(UV.y-0.073));
	ALBEDO=(dye+weave*0.11)*shade*(0.85+0.06*yarn)*nap;
	EMISSION=shade*(dye*0.41+light*(0.81+0.45*velvet)+thread*vec3(0.34,0.18,0.075)*(0.42+amber));
	EMISSION=EMISSION*nap+shade*(0.085*weave+vec3(0.014,0.011,0.016)+edge*vec3(0.185,0.086,0.037)*(0.51+amber));
	// Short slanted stitches and worn pile follow the pinned bias cut.
	float pitch=UV.x*83.0+0.21*sin(UV.x*38.0)+11.0*(UV.y-0.079);
	float width=max(0.001,fwidth(pitch));
	float stitch=mix(0.46,1.0-smoothstep(0.15,0.31,abs(fract(pitch)-0.5)),1.0-smoothstep(0.17,0.55,width));
	float lip=(1.0-smoothstep(0.003,0.008+footprint,abs(UV.y-0.091)))*min(1.0,0.011/footprint);
	float worn=1.0-smoothstep(0.019,0.105,min(abs(fold-0.17),abs(fold-0.49)));
	worn*=shade*(0.6+0.23*sin(UV.x*35.0)+0.17*cos(53.0*UV.x+fold));
	// A folded wine silk return between two fine, couched cords.
	// Average the interlaced stitches on the distant player camera.
	float hem_phase=UV.x*47.0+0.28*sin(UV.x*27.0);
	float filter_size=fwidth(hem_phase);
	float wave=sin(6.283185*hem_phase);
	float strand=abs(hem-0.013*wave);
	float resolve=1.0-smoothstep(0.21,0.58,filter_size);
	float braid=mix(0.43*selvage,1.0-smoothstep(0.002,0.008+footprint,strand),resolve);
	float cord=(1.0-smoothstep(0.002,0.008+footprint,abs(hem-0.031)))*min(1.0,0.012/footprint);
	EMISSION+=worn*vec3(0.063,0.052,0.049)+lip*stitch*vec3(0.235,0.131,0.078)*shade;
	EMISSION+=shade*selvage*vec3(0.139,0.020,0.018)*(0.65+0.55*amber);
	EMISSION+=shade*(cord+0.64*braid)*vec3(0.36,0.185,0.067)*(0.42+0.49*amber+0.32*sky);
	float grazing=smoothstep(0.014,0.58,velvet);
	vec3 sheen=vec3(0.14,0.073,0.040)*amber+vec3(0.079,0.133,0.219)*sky;
	if(sunrise.x>0.0){
		sheen=vec3(0.089,0.11,0.13)*amber+vec3(0.22,0.14,0.078)*sky;
	}
	EMISSION+=shade*(1.0-selvage)*sheen*nap*(0.22+0.69*grazing+0.37*worn);
	float crown=exp(-pow(abs(fold-0.18-0.06*(2.0*UV.x-1.0))/0.107,2.0));
	float satin_rim=1.0-smoothstep(0.003,0.012+footprint,abs(UV.y-0.049));
	float facing=1.0-smoothstep(0.036,0.071+footprint,UV.y);
	vec3 wine=vec3(0.156,0.031,0.039)*(0.64+0.41*amber+0.32*sky);
	EMISSION=mix(EMISSION*vec3(0.86,0.97,1.08),wine*nap*shade,facing);
	EMISSION+=shade*(0.38*crown*sheen+vec3(0.29,0.156,0.077)*satin_rim*(0.29+0.54*amber+0.33*sky));
	// Doubled couching along the rolled edge, integrated at distance.
	float margin_uv=UV.y-0.071;
	float piping=(1.0-smoothstep(0.003,0.010+footprint,abs(margin_uv)))*min(1.0,0.012/footprint);
	float stitch_phase=UV.x*86.0+margin_uv*3.2;
	float stitch_lod=1.0-smoothstep(0.19,0.54,fwidth(stitch_phase));
	float glimmer=0.73+0.20*stitch_lod*cos(6.283185*stitch_phase);
	vec3 gilt=mix(vec3(0.115,0.037,0.013),vec3(0.31,0.162,0.069),glimmer);
	float plush=smoothstep(0.05,0.78,velvet)*(1.0-selvage);
	ALBEDO=mix(ALBEDO*vec3(0.89,0.85,0.98),gilt*shade,0.40*piping);
	EMISSION+=shade*(gilt*glimmer*piping*(0.20+0.61*amber+0.36*sky)+plush*sheen*0.76);
	// Wine silk shows between the two wraps. A narrow pair of broken
	// cords is sewn into its turned edge. It follows the moving UVs.
	float reveal=1.0-smoothstep(0.182,0.206+footprint,UV.y);
	float braid_line=1.0-smoothstep(0.001,0.007+footprint,abs(UV.y-0.168));
	// Thirteen repeats along the original wrap. Use the derivative of
	// the whole strip across each repeat to keep the mip choice stable.
	float run=13.0*UV.x;
	float silk_v=clamp((UV.y-0.123)/0.106,-0.53,0.53);
	vec2 panel=vec2(256.0*run,96.0*(UV.y-0.123)/0.106)/vec2(1024.0,768.0);
	vec2 at=vec2(16.0+256.0*fract(run),704.0+96.0*silk_v)/vec2(1024.0,768.0);
	vec3 sprig=textureGrad(goldwork,at,dFdx(panel),dFdy(panel)).rgb;
	sprig*=1.0-smoothstep(0.047,0.061,abs(UV.y-0.123));
	float gold_mask=clamp(braid_line*min(1.0,0.013/footprint)+sprig.r,0.0,1.0);
	float oxblood=smoothstep(0.047,0.11,UV.y)*reveal;
	float rib_phase=2.0*abs(fract(UV.x*24.0)-0.5)*2.9+fold*39.0;
	float fine_twill=sin(6.283185*rib_phase)*(1.0-smoothstep(0.17,0.57,139.2*fwidth(UV.x)+39.0*fwidth(fold)));
	float velvet_gain=1.0+0.17*fine_twill+0.26*fiber;
	float relief=gold_mask-0.55*sprig.b;
	vec2 tilt=clamp(vec2(-dFdx(relief),dFdy(relief)),vec2(-0.5),vec2(0.5));
	NORMAL=normalize(NORMAL+vec3(tilt*0.32,0.0));
	vec3 bullion=gold_mask*vec3(0.56,0.308,0.107)+vec3(0.26,0.24,0.189)*sprig.g;
	float flash=(0.39+0.51*amber+0.37*sky)*(0.83+0.35*tilt.y+0.60*fiber);
	ALBEDO=mix(ALBEDO,vec3(0.21,0.023,0.036)*nap*shade,0.77*oxblood);
	ALBEDO=ALBEDO*velvet_gain+0.40*shade*bullion;
	EMISSION*=vec3(0.85,0.89,1.04)*velvet_gain*(1.0-0.54*oxblood)*(1.0-0.54*sprig.b);
	EMISSION+=shade*(wine*0.84*oxblood+bullion*flash);
	EMISSION+=sheen*shade*(0.08+0.36*crown+0.32*worn)*velvet_gain*(1.0-oxblood);
	ROUGHNESS=clamp(0.88-0.14*worn-0.085*fiber-0.16*piping-0.32*gold_mask,0.37,1.0);
	SPECULAR=0.085;
	if(mantle_pattern==1){
		float seam=abs(UV.y-0.836);
		float piping_gold=(1.0-smoothstep(0.013,0.023+footprint,abs(seam-0.064)))*min(1.0,0.033/footprint);
		vec3 midnight=vec3(0.55,0.83,0.96);
		EMISSION*=midnight;
		ALBEDO*=midnight;
		EMISSION+=piping_gold*shade*vec3(0.33,0.175,0.076)*(0.47+amber*0.47+sky*0.38);
	}
	if(mantle_pattern==2){
		// Catch the two actual bias folds below the chain. Keep the
		// embroidery at the neck and the hem outside the brushed pile.
		float middle=smoothstep(0.17,0.27,UV.y)*(1.0-smoothstep(0.81,0.89,UV.y));
		float crown_a=(fold-0.427+0.046*(UV.x-0.5))/0.074;
		float crown_b=(fold-valley-0.104)/0.067;
		float ridge=exp(-crown_a*crown_a)+0.79*exp(-crown_b*crown_b);
		float channel=(fold-valley)/0.052;
		float pile=(ridge-0.81*exp(-channel*channel))*middle;
		vec2 roll=clamp(vec2(-dFdx(pile),dFdy(pile)),vec2(-0.29),vec2(0.29));
		NORMAL=normalize(NORMAL+vec3(0.64*roll,0.0));
		float grain=1.0+middle*(0.31*fiber+0.16*fine_twill);
		ALBEDO*=vec3(1.10,0.88,1.14)*grain*(1.0+0.29*pile);
		EMISSION*=vec3(1.03,0.88,1.12)*grain*(0.89+0.53*pile);
		EMISSION+=sheen*shade*max(0.0,pile)*(0.45+0.21*velvet);
	}
	if(mantle_pattern==3){
		float fray=sin(237.0*UV.x+2.7*sin(179.0*UV.x));
		float worn_edge=smoothstep(.86,.99,UV.y+.049*fray);
		float stains=clamp(0.80+0.13*nap+0.078*sin(48.0*UV.x+17.0*UV.y)*sin(11.0*UV.y)+.22*fiber,0.68,1.0);
		vec3 wine_dye=vec3(1.18,.81,.65)*stains;
		ALBEDO*=wine_dye;
		EMISSION=EMISSION*wine_dye+shade*vec3(.065,.032,.016)*worn_edge;
		EMISSION=EMISSION*vec3(.89,.94,.96)+vec3(.048,.014,.006)*stains*(.49+.44*amber+.71*sky);
		ROUGHNESS=.94;
	}
}
"""
	var mantle := rig.get_node("Mantlet") as MeshInstance3D
	for i: int in range(mantle.mesh.get_surface_count()):
		var cloth := mantle.mesh.surface_get_material(i) as StandardMaterial3D
		if cloth!=null and cloth.resource_name=="Aubergine" and cloth.albedo_texture!=null:
			velvet.set_shader_parameter("jacquard_map",cloth.albedo_texture)
			break
	velvet.set_shader_parameter("sunrise",morning_sun)
	velvet.set_shader_parameter("mantle_pattern",MantleStudy.CUTS.find(mantle_cut)+1)
	velvet.set_shader_parameter("goldwork",preload("res://assets/table_3d/keeper_goldwork.svg"))
	collar_material = velvet
	wrap.material_override = velvet
	rig.add_child(wrap)
	if not mantle_cut.is_empty(): MantleStudy.trim(self,mantle_cut)

func reveal_head(ink: Material) -> void:
	# Preserve the modeled eyes, skin, lips and hair as distinct lit surfaces.
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec4 pigment : source_color;
uniform float shine;
uniform sampler2D sculpt : source_color, filter_linear_mipmap, repeat_disable;
uniform float painted;
uniform float locks;
uniform float flesh;
uniform float vermilion;

""" + FACE_MOTION + """
// Sample a band of real skin below the painted eye. The original
// glTF maps several rows to the same texel to avoid the painted iris.
vec2 lower_lid_uv(float x,float y){
	float curve=0.95*(abs(x)-0.139)*(abs(x)-0.139);
	float row=488.0+950.0*(2.026-min(y,2.044)+curve);
	return vec2(0.5+1.26*x,row/1536.0);
}
float feature(vec2 delta){
	return exp(-dot(delta,delta));
}
float wrinkle(float d,float width){
	float w=width+0.49*min(0.026,fwidth(d));
	return exp(-d*d/(w*w))*width/w;
}
// A thin furrow and the short bank that catches the key beside it.
// Keep both in neutral facial coordinates and filter as a single pair.
float incision(float d,float w){
	return wrinkle(d,w)-0.54*wrinkle(d-1.52*w,1.07*w);
}
float lentigo(vec2 uv,vec2 center,vec2 axes){
	vec2 delta=(uv-center)/axes;
	return exp(-dot(delta,delta))*(1.0-smoothstep(0.62,1.72,length(fwidth(delta))));
}
void fragment(){
	float x = UV2.x-0.5;
	float y = (1.0-UV2.y)*3.0;
	// Rest-space coordinates stay on the face through turns. Only the
	// occlusion is baked. Direct and grazing light follow the animated pose.
	float center=1.0-smoothstep(0.14,0.32,abs(x));
	// Project the hood lip in bind space and bias its penumbra
	// by the skull turn rather than the faster pupil movement.
	float brim=y+0.91*x*x+0.024*x-0.13*x*head_turn;
	float hood=1.0-0.81*smoothstep(2.064,2.234,brim);
	float orbit=length(vec2((abs(x)-0.13)*9.2,(y-2.047)*17.0));
	float socket=1.0-smoothstep(0.19,1.19,orbit);
	float nose=exp(-pow(abs(x)*24.0,2.0)-pow(abs(y-1.94)*11.0,2.0));
	float cheek=exp(-pow(abs(abs(x)-0.17)*11.0,2.0)-pow(abs(y-1.95)*17.0,2.0));
	vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	// At small projected widths, average whisker normals over the beard
	// volume. Preserve more of the modeled relief on the inspection camera.
	// Pixel footprint in world units. A screen derivative across a thin
	// triangle depends on its angle and can pulse during a head turn.
	float footprint=2.0*abs(VERTEX.z)/(VIEWPORT_SIZE.y*abs(PROJECTION_MATRIX[1][1]));
	float far_field=smoothstep(0.0031,0.0077,footprint);
	vec3 jaw=normalize(vec3(x*2.65,-0.16,1.0));
	n=normalize(mix(n,jaw,locks*(0.69+0.16*far_field)));
	NORMAL=normalize(mat3(VIEW_MATRIX)*n);
	float key=clamp(0.21+0.79*dot(n,normalize(vec3(-0.76,0.51,0.81))),0.0,1.0);
	float sky=max(0.0,dot(n,normalize(vec3(0.88,0.51,-0.21))));
	float table=clamp(0.26+0.74*dot(n,normalize(vec3(-0.31,-0.32,1.0))),0.0,1.0);
	float ao=0.36+0.64*COLOR.r;
	float warm=key*(0.14+0.86*COLOR.g);
	float bounce=table*(0.24+0.76*COLOR.a);
	float cool=sky*sky*(0.17+0.83*COLOR.b);
	// Use unclamped projections over the moustache and side locks. The
	// inherited atlas collapses to a single row near their attachment.
	vec2 growth=vec2(0.5+x*1.03,0.640+(1.68-y)*0.557+0.138*abs(x));
	vec2 lip_hair=vec2(0.5+x*1.28,0.506+(1.809-y)*0.58-0.29*abs(x));
	float upper=smoothstep(1.685,1.765,y)*(1.0-smoothstep(0.12,0.206,abs(x)));
	vec2 tile=mix(growth,lip_hair,upper);
	float coarse=(1.0-smoothstep(1.955,2.035,y))*locks;
	float replace_uv=coarse*max(smoothstep(1.53,1.686,y),smoothstep(0.15,0.231,abs(x)));
	vec2 mapped=mix(UV,tile,replace_uv);
	vec3 texel=texture(sculpt,mapped,-0.16+0.86*locks*far_field).rgb;
	if(locks>0.5){
		// Retain dark channels between locks while rolling off single
		// bright hairs. Mip levels cover the painted texture, not the silhouette.
		vec3 clump=texture(sculpt,mapped,1.82+0.55*far_field).rgb;
		texel=mix(texel,clump,0.64+0.14*far_field);
		texel=texel*1.11/(vec3(1.0)+0.55*texel);
	}
	float rim_side=smoothstep(0.050,0.085,abs(x))*(1.0-smoothstep(0.216,0.248,abs(x)));
	float lid_skin=rim_side*smoothstep(1.982,2.010,y)*(1.0-smoothstep(2.034,2.044,y));
	float temple=feature(vec2((abs(x)-0.205)*37.0,(y-2.024-0.36*(abs(x)-0.20))*43.0));
	float repair=max(lid_skin,temple);
	vec3 lid_sample=texel;
	if(flesh>0.5 || eye_shell>0.5){
		lid_sample=texture(sculpt,lower_lid_uv(x,y),0.35).rgb;
	}
	texel=mix(texel,lid_sample,repair*flesh);
	// Follow the curved upper rim with a mirrored strip of orbital skin below
	// the painted eye. Avoid the single clamped atlas row under the brow.
	float lid_u=(abs(x)-0.137)/0.064;
	float lid_arc=2.044+0.017*max(0.0,1.0-lid_u*lid_u)+0.002*lid_u+0.002*sign(x);
	float lid_dist=y-lid_arc;
	float cap_mask=rim_side*smoothstep(2.041,2.054,y)*(1.0-smoothstep(2.068,2.095,y));
	vec2 cap_uv=vec2(0.5+1.26*x,(485.0+680.0*clamp(lid_dist,-0.014,0.048))/1536.0);
	vec3 cap_skin=texture(sculpt,cap_uv,0.48).rgb;
	float cap_fold=wrinkle(lid_dist-0.013,0.004);
	cap_skin*=0.73+0.21*wrinkle(lid_dist-0.006,0.006)-0.23*cap_fold;
	texel=mix(texel,cap_skin,cap_mask*flesh);
	// Ease the printed eyebrow above the animated roots.
	float brow_band=feature(vec2((abs(x)-0.144)*11.0,(y-2.111)*40.0));
	// Remove the straight painted strip beneath the moving hairs.
	float brow_skin=flesh*smoothstep(0.039,0.087,abs(x))*(1.0-smoothstep(0.222,0.264,abs(x)))
		*smoothstep(2.072,2.094,y)*(1.0-smoothstep(2.126,2.153,y));
	vec3 brow_base=texture(sculpt,vec2(0.5+x*1.26,0.187+0.70*(2.111-y)),0.45).rgb;
	texel=mix(texel,brow_base*(1.0-0.31*brow_band),0.94*brow_skin);
	vec3 grey=vec3(dot(texel,vec3(0.23,0.64,0.13)));
	// The existing face map supplies pigmentation and fine height. Let
	// the animated compression change the shape of the wrinkle shadows.
	float ax=abs(x);
	float lift=mix(muscle.x,muscle.y,smoothstep(-0.038,0.038,x));
	float draw_side=mix(mouth.x,mouth.y,smoothstep(-0.045,0.045,x));
	float bag=y-2.005+0.004*draw_side-1.96*(ax-0.13)*(ax-0.13);
	float orbital=feature(vec2((ax-0.142)*13.0,(y-2.00)*24.0));
	float fan=feature(vec2((ax-0.217)*23.0,(y-2.023)*29.0));
	float track=0.077+0.52*(1.86-y)+0.009*sin(y*28.0)-0.005*lift;
	float nasolabial=feature(vec2((ax-track)*31.0,(y-1.831)*14.0));
	float roll_plane=feature(vec2((ax-track-0.032)*23.0,(y-1.854)*12.0));
	float hollow=feature(vec2((ax-track)*68.0,(y-1.854)*12.0));
	float crease=wrinkle(ax-track,0.0058)*nasolabial*(0.44+0.38*lift+0.42*draw_side);
	float outer=y-2.033+0.095*(ax-0.194);
	crease+=(wrinkle(outer+0.34*(ax-0.19),0.0023)+wrinkle(outer-0.37*(ax-0.19),0.0020))
		*fan*(0.23+0.51*lift+0.26*muscle.w+0.53*draw_side);
	crease+=orbital*(wrinkle(bag,0.0034)+0.61*wrinkle(bag+0.014,0.0027))*(0.35+0.45*muscle.w);
	float reaction=mix(appraisal.x,appraisal.y,smoothstep(-0.025,0.025,x));
	float pinch=ax-0.020-0.16*(y-2.096)-0.003*sin(73.0*y);
	crease+=wrinkle(pinch,0.0042)*feature(vec2(x*10.0,(y-2.132)*17.0))*(0.36+0.58*muscle.z+0.41*reaction);
	vec3 skin=mix(texel,grey,0.33)*vec3(0.93,1.018,1.106);
	skin*=1.0+(0.28+0.72*draw_side)*(0.19*roll_plane-0.21*hollow);
	float nasal_root=feature(vec2(x*25.0,(y-2.053)*31.0));
	float brow_plane=feature(vec2((ax-0.045)*30.0,(y-2.098)*19.0));
	skin*=1.0+0.14*brow_plane-0.18*nasal_root;
	float flush=0.81*cheek+0.86*nose+0.28*nasolabial;
	skin*=vec3(1.0+0.047*flush,1.0-0.043*flush,1.0-0.042*flush);
	skin*=vec3(1.0)-vec3(0.12,0.21,0.22)*crease;
	skin*=mix(vec3(1.0),vec3(0.93,0.93,1.036),orbital);
	// Retain broad skin colour while softening high frequency atlas grain.
	vec3 base_skin=texture(sculpt,mapped,1.55).rgb;
	float plane=flesh*(1.0-socket)*smoothstep(1.79,1.94,y)*(1.0-brow_band);
	skin+=0.25*plane*(base_skin-texel);
	// Diffuse the low-frequency red component across the cheek;
	// leave the original pore relief and lip border intact.
	float tissue=plane*cheek*0.64+flesh*nose*0.27;
	vec3 dermis=texture(sculpt,mapped,2.75).rgb;
	skin+=tissue*vec3(0.46,0.24,0.15)*(dermis-base_skin);
	skin*=1.0+vec3(0.09,-0.018,-0.026)*tissue*(0.52+0.48*draw_side);
	float grain=1.0-smoothstep(0.0021,0.0064,footprint);
	// Broken capillaries and age marks follow the cheek through a turn.
	vec2 pore_uv=vec2(x,y)*79.0;
	vec2 cell=floor(pore_uv);
	vec2 jitter=fract(sin(vec2(dot(cell,vec2(73.1,29.7)),dot(cell,vec2(51.3,101.9))))*748.9);
	float mark=feature((fract(pore_uv)-0.32-jitter*0.36)*6.2)*smoothstep(0.82,0.98,jitter.x);
	float spots=cheek*mark*(0.21+0.79*grain);
	float at_eye=smoothstep(0.163,0.205,ax)*(1.0-smoothstep(0.226,0.274,ax));
	float furrow=y-2.026+0.26*(ax-0.2)+0.002*sin(123.0*ax);
	float tracks=at_eye*(wrinkle(furrow,0.0026)+0.69*wrinkle(furrow+0.013+0.17*(ax-0.2),0.0021));
	skin*=vec3(1.0)-vec3(0.19,0.33,0.38)*spots-vec3(0.16,0.22,0.24)*tracks;
	// Grouped pores from the atlas, filtered out at playing distance.
	float fine=texture(sculpt,mapped,-0.55).g-texture(sculpt,mapped,1.13).g;
	float pores=clamp(fine*3.6,-0.22,0.22)*plane*grain;
	float ala=feature(vec2((ax-0.057)*47.0,(y-1.86-0.14*x)*77.0));
	float socket_tint=orbital*feature(vec2((ax-0.127)*11.0,(y-2.006)*34.0));
	skin*=vec3(1.0)+pores*0.33-vec3(0.32,0.48,0.52)*ala-vec3(0.11,0.18,0.09)*socket_tint;
	// Nasolabial fold rolls over the cheek. Break the reflected edge
	// into shorter runs where the beard grows through the cheek.
	float fold_height=clamp((1.89-y)*5.65,0.0,1.0);
	float fold_path=0.063+0.108*fold_height-0.037*fold_height*fold_height;
	float groove=ax-fold_path-0.004*sin(y*43.0+3.0*x)-0.008*x;
	float midface=flesh*(1.0-smoothstep(1.876,1.908,y))*smoothstep(1.722,1.80,y);
	float fold_line=midface*wrinkle(groove,0.0065);
	float bank=midface*wrinkle(groove-0.017,0.013);
	// Band-limited, object-space pore pits. Offset and vary each cell
	// independently. The slope affects highlights as well as pigmentation.
	vec2 pit_uv=vec2(x*141.0+y*32.0,y*122.0-x*28.0);
	vec2 seed=fract(floor(pit_uv)*mat2(vec2(0.31831,0.75488),vec2(0.56984,0.41421)));
	seed=fract((seed+0.17)*(seed.yx+0.33)*39.61);
	vec2 pore_center=fract(pit_uv)-0.5-(seed-0.5)*0.48;
	float radius2=dot(pore_center,pore_center*vec2(1.0,0.68));
	float pit=exp(-radius2*(61.0+57.0*seed.y))*grain*plane*(0.38+0.62*seed.x);
	float weather=plane*cheek*(0.46+0.54*sin(88.0*x+sin(93.0*y)))*grain;
	skin*=vec3(1.0)+vec3(0.02,-0.035,-0.044)*weather-0.118*pit
		-vec3(0.19,0.245,0.26)*fold_line+vec3(0.103,0.077,0.062)*bank;
	// A broken lower orbit, a fan opening from the outer canthus
	// and a short ridge as the cheek turns into the nose. Vary their
	// lengths on each side and let the actor bunch the lower lid.
	float furrows=0.0;
	float pigment_spots=0.0;
	if(flesh>0.5){
		float bias=0.0032*sign(x);
		float eye_dx=ax-0.176;
		float swept=y-2.031+0.004*lift-0.006*draw_side+0.002*sin(69.0*x);
		float spray=smoothstep(0.159,0.199,ax)*(1.0-smoothstep(0.223,0.274+bias,ax));
		float crease_fan=incision(swept-0.23*eye_dx+bias,0.0036)
			+0.73*incision(swept+0.71*eye_dx+0.012,0.0029)
			+0.46*incision(swept+0.41*eye_dx+0.033+1.7*bias,0.0022);
		float tired=y-1.972-1.48*(ax-0.12)*(ax-0.12)-0.17*eye_dx-0.008*draw_side;
		float orbit_arc=feature(vec2((ax-0.161)*16.0,tired*14.0));
		float fold_end=0.82*incision(tired+0.006*sin(55.0*x),0.0046)
			+0.48*incision(tired+0.017-0.13*eye_dx+bias,0.0027);
		float bridge_cut=incision(ax-0.041+0.64*(y-2.108)+0.004*sin(101.0*y),0.0041)
			*feature(vec2((ax-0.043)*19.0,(y-2.107)*25.0));
		float forehead_arc=y-2.144+0.021*muscle.z-0.007*sin(46.0*x+0.69)+0.13*ax;
		float brow_lines=incision(forehead_arc,0.0035)+0.68*incision(forehead_arc-0.034+0.08*x,0.0032);
		furrows=spray*crease_fan*(0.37+0.09*draw_side)+orbit_arc*fold_end*0.32+0.39*bridge_cut;
		furrows+=0.23*brow_lines*(1.0-smoothstep(0.082,0.173,ax));
		furrows+=midface*(0.20*incision(groove-0.004,0.009)+0.17*incision(groove-0.022,0.004));
		// Broken trough beneath the eye, two unequal arcs across the
		// forehead and a fold from the nose into the raised cheek.
		float pad_edge=y-1.998-2.5*(ax-0.139)*(ax-0.139)-0.009*draw_side+0.002*sin(71.0*x);
		float worry=y-2.181-0.015*abs(sin(9.0*x+0.26))+0.005*cos(56.0*x)-0.010*lift;
		float smile=ax-(0.074+0.54*(1.86-y)+0.007*sin(y*28.0)-0.006*draw_side);
		furrows+=0.46*incision(pad_edge,0.0054)*feature(vec2((ax-0.149)*14.0,pad_edge*15.0));
		furrows+=feature(vec2((x+0.02)*6.9,worry*10.0))*(0.38*incision(worry,0.0047)+0.31*incision(worry-0.028+0.04*x,0.0044));
		furrows+=(0.34+0.34*max(draw_side,0.0))*incision(smile,0.0075)*feature(vec2(0.0,(y-1.852)*16.0));
		furrows=clamp(furrows*1.24,-0.26,0.59)*(0.44+0.56*grain);
		vec2 uv_skin=vec2(x,y);
		pigment_spots=lentigo(uv_skin,vec2(-0.178,1.935),vec2(0.0069,0.0052))
			+0.71*lentigo(uv_skin,vec2(-0.191,1.928),vec2(0.0034,0.0047))
			+0.63*lentigo(uv_skin,vec2(-0.201,1.950),vec2(0.0041,0.0035))
			+0.81*lentigo(uv_skin,vec2(0.158,1.916),vec2(0.0045,0.0067))
			+0.58*lentigo(uv_skin,vec2(0.184,1.937),vec2(0.0057,0.0042));
		float breakup=0.67*pores+0.170*(fine*grain)-0.26*pit;
		skin*=vec3(1.0)+breakup-vec3(0.36,0.51,0.56)*pigment_spots;
		skin*=vec3(1.0)-vec3(0.10,0.16,0.13)*orbital+vec3(0.052,0.027,-0.013)*nose;
	}
	float relief=-0.41*furrows+0.062*bank-0.098*fold_line-0.108*pit+pores*0.25+grey.r*0.83-0.085*crease-0.067*tracks-0.036*spots;
	vec2 delta=vec2(-dFdx(relief),dFdy(relief));
	vec3 softened=normalize(NORMAL+vec3(clamp(delta,vec2(-0.11),vec2(0.11)),0.0)*grain*0.88);
	NORMAL=normalize(mix(NORMAL,softened,flesh));
	float veil=hood*(0.17+0.83*center)*(1.0-0.15*socket);
	vec3 diffuse=skin*(0.49+0.42*warm+0.033*nose)*veil*ao;
	// Low candle bounce reaches the lower eyelids under the visor.
	vec3 scatter=skin*(vec3(0.304,0.211,0.149)*warm+vec3(0.23,0.175,0.143)*bounce
		+vec3(0.08,0.105,0.155)*(0.28+cool))*veil*ao;
	scatter+=vec3(0.012,0.008,0.006)*nose*warm;
	// Broad red falloff across the terminator, with a narrower, cooler
	// reflection on the bridge, upper lip and zygomatic ridge.
	vec3 view_n=normalize(mat3(INV_VIEW_MATRIX)*VIEW);
	vec3 incident=normalize(vec3(-0.73,0.50,0.71));
	vec3 skin_n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	float wrap=clamp((dot(skin_n,incident)+0.46)/1.46,0.0,1.0);
	float transmission=wrap*(1.0-warm)*(0.42+0.58*COLOR.r);
	float shine_zone=clamp(nose+cheek*0.43+0.42*orbital,0.0,1.0);
	float edge_light=pow(max(0.0,dot(skin_n,normalize(vec3(0.94,0.31,0.23)))),3.0);
	float gloss=pow(clamp(dot(skin_n,normalize(incident+view_n)),0.0,1.0),21.0);
	vec3 sheen=vec3(0.079,0.061,0.044)*gloss*(0.38+shine_zone)*(0.26+0.74*COLOR.g);
	scatter+=veil*flesh*(skin*vec3(0.32,0.141,0.096)*transmission+sheen+
		vec3(0.057,0.102,0.167)*edge_light*(0.20+0.80*COLOR.b)+skin*orbital*0.108);
	// Candle at frame left and window at frame right. Preserve the
	// occlusion below the brow and the hood shadow across the forehead.
	float face_gate=flesh*smoothstep(1.74,1.91,y)*(1.0-0.64*socket);
	float window_side=smoothstep(-0.012,0.209,x);
	float window_wrap=clamp(dot(skin_n,normalize(vec3(0.86,0.32,0.45))),0.0,1.0);
	float temple_rim=window_wrap*window_side*(0.30+0.70*COLOR.b);
	float amber_wrap=wrap*(1.0-window_side)*(0.32+0.68*COLOR.g);
	scatter+=face_gate*hood*(skin*vec3(0.21,0.118,0.064)*amber_wrap*ao
		+(skin*vec3(0.13,0.28,0.51)+vec3(0.013,0.023,0.044))*temple_rim);
	float scatter_wrap=4.0*wrap*(1.0-wrap);
	scatter+=tissue*veil*scatter_wrap*(skin*vec3(0.21,0.087,0.046)+vec3(0.012,0.004,0.002));
	diffuse*=1.0-flesh*(0.14*nose+0.064*cheek*warm);
	// The low sun is behind the dealer. Only broad reflected light
	// reaches under the brim, strongest on the cheek facing the fields.
	if(sunrise.x>0.0 && flesh>0.5){
		vec3 field_dir=normalize(vec3(sunrise.xy,0.64));
		float field=clamp(0.28+0.72*dot(skin_n,field_dir),0.0,1.0);
		float skylight=clamp(0.43+0.57*dot(skin_n,incident),0.0,1.0);
		float cover=veil*ao*(1.0-0.13*brow_band);
		float highlight=pow(max(0.0,dot(skin_n,normalize(field_dir+view_n))),15.0);
		vec3 complexion=mix(skin,grey,0.09)*(1.0-0.052*crease);
		diffuse=complexion*cover*(0.50+0.27*field+0.075*skylight-0.086*nose);
		scatter=complexion*cover*(vec3(0.236,0.265,0.316)*skylight
			+vec3(0.42,0.29,0.186)*field+vec3(0.17,0.13,0.103)*bounce+orbital*0.124);
		scatter+=cover*(vec3(0.078,0.064,0.047)*highlight*(0.24+shine_zone)
			+vec3(0.064,0.027,0.014)*tissue*(0.43+0.57*field)+vec3(0.057,0.034,0.019)*temple_rim);
	}
	vec3 silver=mix(texel,grey,0.83)*vec3(1.02,1.035,1.10);
	// A few long grizzled streaks follow the direction of growth. Fade
	// to the mapped colour once the strands become subpixel.
	float flow_x=x+0.013*sin(y*13.0+x*19.0)+0.005*sin(x*22.0-y*11.0);
	float flow_y=y+0.024*ax+0.144*pow(min(1.0,ax*5.14),3.2);
	float root=mix(flow_x,flow_y,upper);
	float fiber=sin(root*801.0)+0.64*sin(root*447.0+sin(x*22.0+y*17.0));
	silver*=1.0+0.073*fiber*coarse*(1.0-smoothstep(0.0012,0.005,fwidth(root)));
	float depth=(0.51+0.49*COLOR.r)*(0.58+0.42*center)*hood;
	depth*=1.0-0.92*smoothstep(0.25,0.323,abs(x));
	depth*=1.0-0.28*upper;
	// A combed sheen crosses the large curved locks and breaks at
	// the parting below the mouth. Keep the muzzle darker than the chin.
	float waves=sin(76.0*root+0.83*sin(43.0*root+2.1*y));
	float cleft=feature(vec2((x+0.012*sin(17.0*y))*30.0,(y-1.596)*8.0));
	float lip_shadow=feature(vec2(x*9.2,(y-1.705)*22.0));
	float band=feature(vec2((y-1.46-0.064*waves-0.21*x)*4.6,x*2.8));
	depth*=1.0+coarse*(0.062*waves-0.25*cleft-0.32*lip_shadow);
	silver+=coarse*(vec3(0.034,0.037,0.045)+band*vec3(0.046,0.045,0.043));
	// Compress the brightest ridges while retaining dark separations.
	silver=mix(silver,silver*1.18/(vec3(1.0)+1.12*silver),coarse);
	vec3 hair=silver*depth*(0.44+0.37*warm+0.19*bounce);
	vec3 glint=silver*depth*(vec3(0.35,0.28,0.24)*warm+vec3(0.215,0.212,0.22)
		+vec3(0.18,0.26,0.39)*cool+vec3(0.10,0.073,0.055)*bounce);
	if(sunrise.x>0.0 && locks>0.5){
		// Follow the combed clumps. A broad silver return softens the
		// individual strip normals without flattening the lip shadow.
		float rake=smoothstep(-0.20,0.73,dot(n,normalize(vec3(sunrise.xy,0.29))));
		float glancing=(0.20+0.80*window_side)*rake*(0.56+0.44*COLOR.b);
		float lock_light=coarse*(1.0-upper)*(0.48+0.30*band+0.22*waves);
		vec3 ash=silver+vec3(0.034,0.036,0.041)*lock_light;
		hair=ash*depth*(0.56+0.11*bounce+0.14*rake);
		glint=depth*(ash*(vec3(0.46,0.465,0.49)+vec3(0.21,0.155,0.098)*rake)
			+lock_light*(vec3(0.037,0.039,0.044)+vec3(0.149,0.096,0.046)*glancing));
	}
	// Candle key and chapel return are tied to the same clocks as the hall.
	// The low-frequency kick survives the 960px play camera.
	float eye_fill=socket*(1.0-0.72*brow_band)+0.41*orbital;
	vec3 moonlight=mix(vec3(0.21,0.34,0.55),vec3(0.68,0.20,0.075),hearth.z);
	vec3 firelight=vec3(0.59,0.295,0.132)*hearth.x;
	vec3 incoming=firelight*(1.0-window_side)+moonlight*window_side*hearth.y;
	scatter+=skin*incoming*(0.17+0.56*eye_fill+0.14*cheek)*hood;
	scatter+=skin*vec3(0.18,0.14,0.11)*eye_fill*(0.66+0.34*far_field);
	float salt=0.5+0.5*sin(127.0*root+3.4*sin(9.7*y+root*43.0));
	float flank=smoothstep(0.07,0.20,ax);
	float comb=(0.31+0.69*salt)*(0.31+0.69*band)*coarse;
	glint+=depth*(vec3(0.078,0.082,0.092)+0.22*incoming)*(comb+0.19*flank);
	float silver_lock=0.5+0.24*sin(51.0*root+1.1*sin(8.0*y+root*33.0))+0.21*sin(124.0*root+2.2*waves);
	// Longitudinal lobe follows the lateral sweep above the lip.
	vec3 growth_axis=normalize(mix(vec3(0.24*waves-0.55*x,-1.0,0.14),vec3(sign(x),-0.44,0.2),upper));
	float tangent_dot=dot(growth_axis,normalize(incident+view_n));
	float silk_lobe=pow(max(0.0,1.0-tangent_dot*tangent_dot),12.0);
	glint+=coarse*depth*silk_lobe*vec3(0.054,0.053,0.055)*(0.52+0.48*salt);
	float tips=1.0-smoothstep(1.15,1.69,y);
	glint*=1.0-0.26*lip_shadow;
	glint+=depth*vec3(0.093,0.096,0.105)*silver_lock*(0.28+tips)*(0.42+0.58*salt);
	hair*=mix(vec3(0.87,0.82,0.76),vec3(1.13,1.19,1.28),silver_lock);
	float root_shadow=coarse*(1.0-upper)*smoothstep(1.36,1.72,y);
	hair*=1.0-0.18*root_shadow;
	glint*=1.0-0.22*root_shadow;
	// Flatten large painted white wedges underneath the fine geometry.
	// Combine two non-harmonic combs only where they resolve on screen.
	float comb_coord=flow_x+0.004*sin(117.0*flow_x+6.0*y);
	float variation=sin(497.0*comb_coord)+0.57*sin(863.0*comb_coord+1.17*sin(43.0*y));
	float filtered=1.0-smoothstep(0.0019,0.0065,fwidth(comb_coord));
	float dense=coarse*(1.0-upper);
	float tips_mask=1.0-smoothstep(1.37,1.69,y);
	float streak=dense*(0.105*variation*filtered+0.064*waves);
	hair*=1.0+streak;
	glint*=1.0+streak;
	vec3 return_grey=vec3(0.087,0.086,0.089)*(0.81+0.19*waves);
	hair=mix(hair,return_grey*depth,dense*(0.19+0.17*root_shadow));
	glint=mix(glint,return_grey*depth*0.81,dense*0.24);
	glint+=dense*tips_mask*vec3(0.009,0.013,0.023)*band;

	// Separate soft key and cool return inside the cowl. Keep the ambient
	// occlusion in the orbit and under the moustache. No new scene light.
	float visor=veil*ao*(1.0-0.45*socket);
	float cut=feature(vec2((ax-0.186)*10.0,(y-1.943)*16.0));
	float bounce_mask=feature(vec2(x*6.7,(y-1.819)*13.0));
	vec3 kick=sunrise.x>0.0 ? vec3(0.27,0.159,0.083) : vec3(0.064,0.162,0.31);
	vec3 low_key=sunrise.x>0.0 ? vec3(0.119,0.128,0.149) : vec3(0.146,0.083,0.051);
	float roll_light=clamp(0.19+dot(skin_n,normalize(vec3(0.79,0.48,0.06))),0.0,1.0);
	scatter+=visor*skin*(kick*window_side*(0.36+cut)*roll_light+low_key*(0.54+0.46*bounce_mask)*table);
	scatter*=1.0-0.14*cut*(1.0-roll_light)*window_side;
	glint+=coarse*depth*kick*0.26*window_side*edge_light;
	// Fold colour into the cheek planes. Keep the orbit dark and the
	// reflected light off the lid margin. Use bind space to prevent sliding.
	float plane_height=y-1.946-0.23*(ax-0.14);
	float malar_light=feature(vec2((ax-0.172)*11.6,plane_height*25.0));
	float cheek_cut=feature(vec2((ax-0.203)*14.0,(plane_height+0.076)*19.0));
	float nose_flank=feature(vec2((ax-0.061)*35.0,(y-1.965)*12.0));
	float age_line=y-2.158+0.008*sin(26.0*x)+0.016*muscle.z;
	float brow_tension=(wrinkle(age_line,0.0031)+0.64*wrinkle(age_line-0.024+0.06*x,0.0028))
		*(1.0-smoothstep(0.085,0.195,ax));
	float character_shadow=0.24*cheek_cut+0.18*nose_flank+0.17*brow_tension;
	vec3 half_tone=mix(vec3(0.97,1.003,1.0),vec3(0.87,1.035,1.06),window_side);
	diffuse*=mix(vec3(1.0),half_tone*(1.0-character_shadow),flesh);
	scatter*=1.0-flesh*(character_shadow+0.13*nose+0.082*cheek);
	vec3 cold_fill=sunrise.x>0.0?vec3(0.121,0.109,0.090):vec3(0.053,0.097,0.154);
	scatter+=face_gate*veil*ao*(cold_fill*window_side*(0.27+roll_light)*(0.40+0.79*malar_light)
		+vec3(0.077,0.036,0.018)*malar_light*warm);
	// Temple grey and a split silver fall. Use bind coordinates for colour,
	// so the directional light break follows the lock through the full turn.
	float fall_axis=x+0.021+0.017*sin(10.1*y-0.31);
	float left_lock=wrinkle(fall_axis+0.101+0.046*(1.40-y),0.044);
	float right_lock=wrinkle(fall_axis-0.164+0.095*(1.5-y),0.032);
	float temples=wrinkle(ax-0.214+0.016*sin(14.0*y+5.0*x),0.056)*smoothstep(1.37,1.76,y);
	// Break the broad streak into fine warm and cool groups. Reduce
	// coverage over the cheek roots without lightening the hood cavity.
	float tips_fade=smoothstep(0.98,1.23,y);
	float temple_fade=1.0-0.68*smoothstep(1.61,1.87,y);
	float grey_mass=dense*max(0.61*temples,max(0.93*left_lock,0.88*right_lock));
	float hairline=dense*wrinkle(fall_axis,0.025);
	float crest=0.5+0.5*sin(151.0*flow_x+1.4*sin(64.0*flow_x+2.5*y));
	float lock_grain=0.54+0.24*crest+0.22*filtered*sin(741.0*comb_coord+1.53*waves);
	vec3 silver_key=mix(vec3(0.30,0.237,0.191),vec3(0.195,0.252,0.34),window_side);
	if(sunrise.x>0.0){
		silver_key=mix(vec3(0.23,0.264,0.31),vec3(0.326,0.273,0.19),window_side);
	}
	float plane_light=depth*(0.63+0.37*silk_lobe)*(1.0-0.83*lip_shadow);
	float veil_edge=grey_mass*(0.34+0.54*lock_grain)+0.20*dense*(1.0+waves);
	float cross_grain=filtered*(0.55*sin(477.0*flow_x+0.5*waves)+0.45*sin(693.0*flow_x-0.48*y));
	veil_edge*=tips_fade*temple_fade*(0.80+0.23*crest+0.15*cross_grain);
	float split=1.0-0.18*hairline-0.18*dense*(1.0-crest);
	hair=hair*split+silver_key*plane_light*0.48*veil_edge;
	glint=glint*split+silver_key*plane_light*(veil_edge+0.26*dense*lock_grain*temple_fade);
	// A less reflective root over the mouth. The handle turns into
	// light at mid-length and sinks into the sideburn at the tip.
	float handle=upper*coarse*smoothstep(0.007,0.098,ax);
	glint+=silver_key*depth*handle*(0.37+0.48*salt+0.17*silk_lobe);
	float brow_grey=locks*smoothstep(2.055,2.092,y)*smoothstep(0.054,0.154,ax);
	glint+=silver_key*brow_grey*depth*(0.23+0.25*salt);
	if(locks>0.5){
		// The handlebar grows outwards, the fall grows downwards. Keep
		// their two coordinates separate until after filtering: mixing
		// the coordinates pulls comb lines across the upper lip.
		float fall=flow_x+0.009*sin(14.0*y+36.0*x)+0.003*sin(33.0*y-8.0*x);
		float curl=y+0.085*ax+1.48*ax*ax+0.006*sin(37.0*x+4.2*y);
		float part=sin(129.0*fall+1.45*sin(52.0*fall+5.3*y));
		float plume=sin(212.0*curl+1.01*sin(88.0*curl-8.5*ax));
		float strand_fade=1.0-smoothstep(0.0020,0.0068,fwidth(fall));
		float lip_fade=1.0-smoothstep(0.0021,0.0069,fwidth(curl));
		float threads=sin(544.0*fall+2.5*part+0.72*sin(17.0*y))
			+0.68*sin(838.0*fall+1.4*part+0.9*sin(33.0*y+18.0*x));
		float strands=sin(632.0*curl+1.96*plume)+0.63*sin(895.0*curl+1.06*plume-19.0*ax);
		float combing=mix(threads*strand_fade,strands*lip_fade,upper);
		float groups=mix(part,plume,upper);
		float tonal=0.18*combing+0.16*groups-0.27*smoothstep(0.51,0.98,-groups);
		float separated=1.0+coarse*tonal*(1.0-0.56*far_field);
		float hair_return=max(0.0,combing*0.56+0.28*groups);
		float halo=depth*(0.54+0.89*silk_lobe)*(1.0-0.85*lip_shadow)*coarse;
		vec3 pale=mix(vec3(0.44,0.36,0.29),vec3(0.31,0.39,0.50),window_side);
		if(sunrise.x>0.0){pale=silver_key*1.45;}
		float gloss_band=0.49+0.48*band+0.62*handle;
		float light_tips=halo*(0.24+0.76*tips_fade)*(0.21+0.27*salt+0.17*hair_return);
		hair=hair*separated+pale*light_tips*(0.28+0.31*gloss_band);
		glint=glint*separated+pale*(light_tips*gloss_band+halo*hair_return*0.41);
		glint+=silver_key*depth*(0.28*brow_grey+0.17*handle);
		// Broad silver locks bridge individual strands at table scale.
		// Reduce the hot specular streaks without filling the deep roots.
		float silver_mass=depth*(1.0-0.91*lip_shadow)*(0.58+0.42*temple_fade);
		float fluting=0.83+0.24*groups+0.115*combing;
		float ash=silver_mass*fluting*(0.52*coarse+0.39*upper+0.25*brow_grey);
		ash*=1.0-0.27*step(0.001,sunrise.x);
		hair=hair*0.85+pale*ash;
		// Broad grey fibres scatter the light. Compress the narrow hot
		// streaks and keep a band of half-light at the cheek and tips.
		float roots=smoothstep(0.145,0.268,ax)*smoothstep(1.61,1.86,y);
		float tips_dry=1.0-smoothstep(1.10,1.37,y);
		vec3 grey_key=mix(pale,vec3(0.40,0.386,0.373),0.74);
		float soft=coarse*(0.79+0.19*roots);
		vec3 diffuse_hair=grey_key*depth*(0.59+0.15*groups+0.16*silver_lock)
			*(1.0-0.78*lip_shadow)*(1.0-0.26*root_shadow);
		hair=mix(hair,diffuse_hair,0.36*soft);
		glint=glint*0.58+grey_key*ash*(0.88+0.15*silk_lobe);
		glint=mix(glint,glint/(vec3(1.0)+1.32*glint)+diffuse_hair*0.18,soft);
		glint*=1.0-0.26*roots-0.18*tips_dry;
		hair*=1.0-0.17*roots-0.11*tips_dry;
	}
	vec3 under=mix(pigment.rgb*veil,mix(diffuse,hair,locks),painted);
	ALBEDO=mix(under,pigment.rgb*0.71,shine);
	EMISSION=mix(scatter,glint,locks)*painted+pigment.rgb*shine*(0.30+0.21*shine);
	// Continue cheek bounce over the recessed outer rim. Keep a narrow
	// occlusion just below the lash and roll the lower lid into the bag.
	float margin=y-2.024-2.2*(ax-0.137)*(ax-0.137);
	float ridge_light=wrinkle(margin+0.009,0.007);
	vec3 reflected=lid_sample*vec3(0.305,0.213,0.185)*(0.73+0.27*warm)*hood;
	EMISSION=mix(EMISSION,reflected,0.82*flesh*temple);
	EMISSION+=flesh*lid_skin*ridge_light*vec3(0.016,0.009,0.007);
	SPECULAR=mix(0.105*veil*ao,0.015,locks)+0.15*shine;
	ROUGHNESS=0.73+0.12*pit+0.05*fold_line+0.25*locks-0.37*shine-flesh*(0.19*shine_zone+0.075*nose+0.11*pores-0.055*orbital);
	SPECULAR+=0.106*flesh*shine_zone*veil;
	// A cheek catches light below the eye bag as the mouth corner rises.
	float lift_side=mix(mouth.x,mouth.y,step(0.0,x));
	float lower_bag=y-1.977-1.72*(ax-0.133)*(ax-0.133)-0.009*lift_side;
	float under_eye=flesh*feature(vec2((ax-0.157)*13.0,lower_bag*19.0));
	float fine_skin=1.0-smoothstep(0.004,0.014,footprint);
	float trough=wrinkle(lower_bag,0.006)+0.46*fine_skin*wrinkle(lower_bag+0.015+0.003*sin(57.0*x),0.003);
	ALBEDO*=vec3(1.0)-under_eye*(vec3(0.08,0.19,0.15)+0.22*trough);
	EMISSION+=under_eye*veil*vec3(0.057,0.029,0.016)*wrinkle(lower_bag+0.009,0.008);
	EMISSION*=1.0-0.32*trough*under_eye;
	// Keep the back of the cheek and mouth seam inside the hood shadow.
	float corner=smoothstep(0.064,0.097,abs(x))*exp(-pow(abs(y-1.733)*24.0,2.0));
	// Restrict the deep occlusion to the seam. The adjacent skin
	// receives a small amount of reflected light from the table.
	float recess=feature(vec2((ax-0.116)*24.0,(y-1.715)*31.0));
	float seam=1.0-smoothstep(0.003,0.015,abs(y-1.747));
	float falloff=(1.0-corner*(0.88-0.55*recess*(1.0-seam)))*(1.0-0.91*smoothstep(0.238,0.315,abs(x)));
	ALBEDO*=mix(falloff,1.0,locks);
	EMISSION*=mix(falloff,1.0,locks);
	EMISSION+=vec3(0.018,0.009,0.006)*recess*(1.0-seam)*flesh*hood;
	// Preserve the mesh seam and carry the warm reflected light along
	// the lower roll. Keep both ends inside the moustache shadow.
	if(vermilion>0.5 || flesh>0.5){
		float mid=1.7471+0.0026*exp(-pow(abs((ax-0.043)*45.0),2.0))-0.005*smoothstep(0.055,0.096,ax);
		float line=y-mid;
		float span=1.0-smoothstep(0.066,0.111,ax);
		float lip_mask=span*(1.0-smoothstep(0.016,0.032,abs(line)));
		float lower_roll=wrinkle(line+0.020+0.002*cos(68.0*x),0.009);
		// Tint the wet rim, letting the folded inner edge fall into shade.
		float wet_edge=span*wrinkle(line+0.004,0.007);
		float commissure=smoothstep(0.044,0.098,ax)*(1.0-smoothstep(0.102,0.135,ax))
			*feature(vec2(0.0,(y-1.731)*30.0));
		ALBEDO*=1.0-0.46*wet_edge-0.48*commissure;
		EMISSION*=1.0-0.53*wet_edge-0.52*commissure;
		float grooves=sin(436.0*x+0.46*sin(163.0*x)+line*48.0);
		grooves*=1.0-smoothstep(0.003,0.009,footprint);
		float shine_lip=lower_roll*(0.59+0.22*grooves+0.18*mouth.z+0.61*feature(vec2((x+0.024)*27.0,line*24.0)));
		vec3 stain=vec3(1.10,0.90,0.91)*(1.0+0.048*grooves);
		ALBEDO*=mix(vec3(1.0),stain,lip_mask);
		EMISSION+=lip_mask*(vec3(0.030,0.008,0.006)+vec3(0.070,0.035,0.025)*shine_lip);
		float gap=span*wrinkle(line+0.0004,0.0026);
		ALBEDO*=1.0-0.85*gap;
		EMISSION*=1.0-0.83*gap;
		EMISSION+=vec3(0.054,0.026,0.021)*shine_lip*lip_mask;
		ROUGHNESS=mix(ROUGHNESS,0.49,lip_mask*shine_lip);
	}
	// Paired structural shadows. Under the arch the shadow is deepest
	// at the medial edge and falls away over the lit cheek plane.
	float socket_depth=feature(vec2((ax-0.129)*10.9,(y-2.057-0.15*(ax-0.12))*22.0));
	float malar_shadow=feature(vec2((ax-0.203)*13.0,(y-1.864+0.42*(ax-0.18))*14.0));
	float ridge_cut=feature(vec2((ax-0.184)*14.0,(y-1.945-0.12*(ax-0.14))*26.0));
	float pressure_line=wrinkle(ax-0.029-0.12*(y-2.11)+0.002*sin(y*112.0),0.0046);
	float corrugate=pressure_line*feature(vec2(0.0,(y-2.137)*17.0))*(0.10+0.27*muscle.z);
	float age_relief=flesh*(0.145*malar_shadow+0.26*socket_depth+1.45*corrugate-0.076*ridge_cut);
	ALBEDO*=1.0-age_relief;
	EMISSION*=1.0-age_relief;
	// Let the crests and hollows also interrupt the reflected sky.
	if(flesh>0.5){
		float mask=clamp(1.0-0.19*cheek_cut-0.17*nose_flank-0.14*nasal_root+0.09*ridge_cut,0.48,1.10);
		float chisel=mask*(1.0-furrows)*(1.0-0.38*tracks);
		float dusk=0.62+0.38*warm;
		ALBEDO*=chisel;
		EMISSION*=chisel*(1.0-0.17*pigment_spots);
		EMISSION+=vec3(0.115,0.080,0.045)*veil*dusk*(bank*0.64+0.42*brow_plane+0.18*ridge_cut);
		// Weathered, matte skin. Preserve the warm nose and give the
		// sharp cheek a cooler half-tone under the hood.
		vec3 patina=mix(vec3(0.855,0.96,0.95),vec3(0.96,0.96,0.99),nose);
		ALBEDO*=patina;
		EMISSION*=patina;
		ROUGHNESS=clamp(ROUGHNESS+0.09+0.16*furrows-0.13*pores+0.11*pit,0.45,0.93);
	}
	// Retain the amber return without a white pin stuck to the pupil.
	if(shine>0.1 && shine<0.6){
		// Limit the sclera to the opening between the two modeled lids.
		// UV2 belongs to the eye itself so this aperture closes on a blink.
		float u=(abs(x)-0.137)/0.064;
		float v=(y-2.043-0.002*u-0.002*sign(x))/0.021;
		// Follow the curved lash line. Fade the sclera into the lid
		// before the outer edge reaches the recessed socket.
		float canthus=abs(u);
		float vault=1.0-0.31*smoothstep(0.28,1.0,canthus);
		float lid_v=(v-0.055*(1.0-u*u))/vault;
		float oval=u*u+lid_v*lid_v;
		// Blend to the recessed eyelid outside the corneal aperture. A
		// discard here left a black triangular gap at each outer corner.
		float opening=1.0-smoothstep(0.58,1.06,oval);
		// Continue the model's actual eyelid atlas across its recessed
		// corners, including the slack lower edge on a sideways glance.
		vec3 lid_base=cap_skin;
		float lower_skin=1.0-smoothstep(2.034,2.044,y);
		vec3 eyelid=mix(lid_base,lid_sample,lower_skin)*vec3(0.68,0.66,0.69)*veil;
		eyelid*=1.0+lower_skin*(0.18*ridge_light-0.08*wrinkle(margin,0.003));
		eyelid+=vec3(0.024,0.012,0.009)*smoothstep(0.45,0.96,u)*veil;
		// Lid shadow crosses the curved sclera. Retain a warmer medial
		// corner and a cooler reflection from the window on the other side.
		float shade=1.0-0.53*smoothstep(-0.28,0.83,lid_v+0.28*u*u);
		float wet=shade*(1.0-0.69*smoothstep(0.05,1.09,oval));
		float warmth=1.0-smoothstep(-0.9,0.1,u);
		vec3 white=mix(vec3(0.28,0.262,0.26),vec3(0.32,0.214,0.168),warmth);
		float vein=wrinkle(v+0.18+0.11*sin(13.0*u+sign(x))+0.37*u,0.029);
		white*=vec3(1.0)-vec3(0.05,0.28,0.27)*vein*grain*smoothstep(0.42,0.85,canthus);
		white+=vec3(0.036,0.046,0.064)*(1.0-warmth);
		ALBEDO=mix(eyelid,white*wet*1.13,opening);
		EMISSION=mix(eyelid*0.48,white*wet*0.85,opening);
		// Warm the tear duct and carry a short, filtered reflection
		// along the lower eyelid without drawing a line over the iris.
		float duct=feature(vec2((u+0.83)*5.5,(v+0.05)*2.8));
		float light_gate=0.5+0.5*cos(3.6*u+gaze_shift);
		float meniscus=wrinkle(v+0.76-0.62*u*u,0.092)*opening;
		ALBEDO=mix(ALBEDO,eyelid*vec3(1.08,0.62,0.58),0.72*duct);
		EMISSION+=vec3(0.44,0.356,0.292)*meniscus*(0.78+0.22*light_gate)+vec3(0.043,0.012,0.009)*duct;
		SPECULAR=0.12;
		ROUGHNESS=0.42;
	}
	if(shine>0.8){
		// The iris and catchlight have separate geometry. Use rest-space
		// radial coordinates so the iris travels with its bone and blink.
		vec2 lens_uv=vec2((abs(x)-0.135)/0.019,(y-2.043)/0.018);
		vec2 lens=vec2(lens_uv.x*sign(x),lens_uv.y);
		// Shallow refractive offset through a curved tear film.
		vec3 through=refract(-VIEW,normalize(vec3(lens*0.31,1.0)),0.744);
		lens_uv+=(through.xy+vec2(head_turn*0.11,0.0))*vec2(sign(x),1.0)*0.24;
		float r=length(lens_uv);
		float blur=clamp(0.46*fwidth(r),0.045,0.30);
		// Contract in daylight and in the last firelit deals.
		float daylight=step(0.001,sunrise.x);
		float aperture=0.477-0.075*max(daylight,hearth.z)-0.021*hearth.x;
		float pupil=smoothstep(aperture-blur,aperture+blur,r);
		float border=1.0-smoothstep(0.78-blur,0.98+blur,r);
		float ray=atan(lens_uv.y,lens_uv.x+0.00001);
		float spokes=sin(21.0*ray+2.7*r+0.47*sin(7.0*ray));
		spokes*=1.0-smoothstep(0.09,0.35,fwidth(ray));
		float light=1.0-smoothstep(-0.42,0.81,lens_uv.y);
		float filaments=sin(48.0*ray+1.24*spokes+5.8*r)*(1.0-smoothstep(0.038,0.11,fwidth(ray)));
		// Irregular dark sectors sit behind a honey ring, fixed to
		// the iris even when the reflected flame travels over it.
		float sector=sin(4.0*ray+1.37*sign(x)+0.83*sin(7.0*ray+2.1*r));
		float ember=0.68+0.23*sector+0.10*sin(13.0*ray+0.78*sector);
		ember=mix(ember,0.82,smoothstep(0.11,0.59,fwidth(ray)));
		float amber=pupil*border*(0.28+0.78*light)*ember*(1.0+0.24*spokes+0.21*filaments);
		float collarette=wrinkle(r-0.51,0.078)*pupil;
		// Evaluate the reflections on all iris surfaces, including the
		// old glint geometry. Let them shift against the pupil during turns.
		// Hall fire and daylight have different shape and colour.
		// Use the stage pulse rather than a free-running shader clock.
		float flame=clamp(hearth.x-0.94,-0.14,0.14)*(1.0-daylight);
		vec2 lamp=lens-vec2(-0.34-0.16*gaze_shift-0.10*head_turn+0.25*flame,
			0.205-0.08*abs(gaze_shift)+0.16*flame);
		float radius=max(0.137,0.61*fwidth(lens.x));
		float glint_energy=min(1.20,0.049/(radius*radius));
		vec2 glow_uv=lamp/vec2(radius,radius*(1.78+1.75*flame-0.62*daylight));
		glow_uv.x+=0.20*glow_uv.y+0.31*glow_uv.y*glow_uv.y*flame;
		float candle=feature(glow_uv)*glint_energy;
		float wick=feature((lamp-vec2(0.205,-0.102))/vec2(0.62*radius,0.96*radius));
		wick*=glint_energy*(1.0-daylight)*(0.73+flame);
		float reflection=feature((lens-vec2(0.36-0.16*gaze_shift,0.24))*vec2(3.5,5.7));
		vec3 iris_color=vec3(0.019,0.011,0.008)+vec3(0.716,0.316,0.041)*amber;
		iris_color+=vec3(0.092,0.041,0.008)*collarette*light;
		iris_color+=vec3(0.060,0.095,0.146)*reflection;
		// A secondary reflection along the lower corneal arc.
		float arc=wrinkle(r-0.76,0.074+blur)*smoothstep(0.22,0.7,-lens.y);
		iris_color+=vec3(0.11,0.079,0.049)*arc*(1.0-1.9*blur);
		if(sunrise.x>0.0){
			iris_color+=vec3(0.22,0.165,0.088)*reflection+vec3(0.46,0.49,0.53)*candle;
		}else{
			iris_color+=vec3(0.84,0.57,0.28)*candle*(0.84+0.24*hearth.x);
			iris_color+=vec3(0.54,0.29,0.085)*wick;
			iris_color+=moonlight*reflection*0.44;
			iris_color+=vec3(0.081,0.038,0.009)*amber*far_field;
		}
		float iris_return=wrinkle(r-0.63-0.04*sector,0.097+0.25*blur)*light*pupil*border;
		iris_color+=iris_return*vec3(0.158,0.084,0.022)*(0.74+0.38*far_field);
		// Broad honey striations survive after fine spokes have averaged.
		float rays=0.5+0.5*sin(9.0*ray+1.4*sin(3.0*ray+2.2*r)-2.7*r);
		rays=mix(rays,0.46,smoothstep(0.16,0.58,fwidth(ray)));
		iris_color+=vec3(0.31,0.184,0.046)*(0.27+1.07*rays)*iris_return;
		iris_color+=vec3(0.076,0.043,0.016)*amber*far_field;
		iris_color+=vec3(0.144,0.192,0.251)*reflection+vec3(0.38,0.34,0.24)*candle;
		iris_color*=1.0-0.59*smoothstep(0.77,1.0,r);
		float canopy=1.0-0.68*smoothstep(0.11,0.94,lens.y+0.3*lens.x*lens.x);
		ALBEDO=iris_color*0.76*canopy;
		EMISSION=iris_color*(0.62+0.15*far_field)*canopy+vec3(0.37,0.36,0.27)*candle;
		SPECULAR=0.10;
		ROUGHNESS=0.38;
	}
	if(road_west.r>0.0 && cornea<0.5 && eye_shell<0.5){
		vec3 return_light=road_bounce(x,n.x);
		ALBEDO*=return_light;
		EMISSION*=mix(vec3(1.0),return_light,0.67+0.33*visor);
	}
}
"""
	var wisps := ShaderMaterial.new()
	wisps.shader = Shader.new()
	wisps.shader.code = """
shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
""" + FACE_MOTION + """
void fragment(){
	// Shared material for chin, moustache and guard hairs. Tone is constant per hair.
	float x=UV2.x-0.5;
	float y=(1.0-UV2.y)*3.0;
	float side=smoothstep(0.16,0.34,abs(x));
	float brow=smoothstep(1.96,2.044,y);
	float silver=smoothstep(0.05,0.98,UV.x);
	float root=smoothstep(0.0,0.33,UV.y);
	float strand=(0.141+silver*0.416)*(0.63+0.37*root)*(1.0-0.29*brow);
	float edge=smoothstep(0.06,0.27,x);
	vec3 tint=mix(vec3(1.0,0.88,0.75),vec3(0.71,0.83,1.0),edge);
	// Integrate the projected width of the tapered tips over the opaque
	// beard. Fade continuously to the mapped locks on the play camera.
	// Do not depth-write a subpixel strand over a fully covered sample.
	float footprint=2.0*abs(VERTEX.z)/(VIEWPORT_SIZE.y*abs(PROJECTION_MATRIX[1][1]));
	float distant=smoothstep(0.0031,0.0077,footprint);
	float taper=(0.23+0.77*min(1.0,UV.y*6.0))*(1.0-0.97*UV.y*UV.y);
	float coverage=clamp(0.00285*taper/max(footprint,0.0001),0.0,1.0);
	ALPHA=coverage*(0.73-0.31*distant)*mix(0.67,1.0,brow);
	// Give the finer hairs a soft belly and let the tips recede.
	strand*=mix(0.70+0.21*sin(3.14159*UV.y),1.0,brow);
	strand=mix(strand,0.33*(1.0-0.54*brow),0.39*distant);
	float rim=0.45+0.55*abs(dot(NORMAL,VIEW));
	float lip_root=(1.0-smoothstep(0.058,0.146,abs(x)))*smoothstep(1.640,1.70,y)*(1.0-smoothstep(1.70,1.729,y));
	ALPHA*=1.0-lip_root*(1.0-smoothstep(0.05,0.30,UV.y))*0.90;
	float guard_band=exp(-pow(abs(x+0.113+0.017*sin(9.0*y))*19.0,2.0));
	strand*=1.0+0.29*guard_band*(1.0-brow)*root;
	float silver_tip=(1.0-brow)*smoothstep(0.58,0.87,UV.x);
	float filament=sin(6.28*UV.y+19.0*UV.x+3.8*x);
	float glancing=smoothstep(0.36,0.98,filament)*silver*root;
	strand*=1.00+0.21*silver_tip+0.24*glancing*(1.0-distant);
	// Separate dark strands under the silver guard hairs. Keep alpha
	// and the taper fixed so a highlight cannot widen the silhouette.
	float travel=UV.y-0.50-0.11*sin(14.0*UV.x+2.7*y)-0.045*VIEW.x;
	float comb_light=exp(-travel*travel*43.0)*root*silver;
	strand*=0.86+0.35*silver+0.55*comb_light*(1.0-distant);
	strand*=1.0+0.39*brow*silver*root;
	strand=0.83*strand+(0.106+0.058*brow)*root;
	tint=mix(tint,vec3(0.95,0.93,0.91),0.31);
	float temple_root=side*(1.0-brow)*smoothstep(1.62,1.86,y);
	strand*=1.0-0.25*temple_root*(1.0-root);
	strand=strand/(1.0+(0.42-0.18*brow)*strand);
	tint=mix(tint,vec3(0.86,0.89,0.98),silver_tip*0.42);
	if(sunrise.x>0.0){
		tint=mix(vec3(0.92,0.94,0.99),vec3(1.15,0.96,0.74),edge);
		strand*=1.0+(0.11+0.26*edge)*root*(1.0-brow);
	}
	ALBEDO=tint*strand*(0.39+0.14*rim);
	EMISSION=tint*strand*(0.44+0.12*side*root+0.09*rim);
	if(road_west.r>0.0){
		vec3 return_light=road_bounce(x,NORMAL.x);
		ALBEDO*=return_light;
		EMISSION*=return_light;
	}
	SPECULAR=0.0;
	ROUGHNESS=1.0;
}
"""
	face_layers.clear()
	wisps.set_shader_parameter("sunrise",morning_sun)
	wisps.set_shader_parameter("hair_weight",1.0)
	face_layers.append(wisps)
	_fit_chin(wisps)
	# Stock glTF eye pieces carry no albedo. Bind the same full atlas
	# as the head, never the small D416 painting behind the player UI.
	var atlas := ink.get_shader_parameter("portrait") as Texture2D
	for i: int in range(portrait.mesh.get_surface_count()):
		var surface := portrait.mesh.surface_get_material(i) as StandardMaterial3D
		if surface != null and surface.resource_name == "Weathered" and surface.albedo_texture != null:
			atlas = surface.albedo_texture
			break
	for index: int in range(portrait.mesh.get_surface_count()):
		var source := portrait.mesh.surface_get_material(index) as StandardMaterial3D
		if source == null:
			continue
		if source.resource_name == "Filament":
			portrait.set_surface_override_material(index,wisps)
			continue
		var mat := ShaderMaterial.new()
		mat.shader = shader
		mat.set_shader_parameter("sculpt",source.albedo_texture if source.albedo_texture != null else atlas)
		mat.set_shader_parameter("sunrise",morning_sun)
		face_layers.append(mat)
		mat.set_shader_parameter("eye_shell",1.0 if source.resource_name == "Sclera" else 0.0)
		mat.set_shader_parameter("vermilion",1.0 if source.resource_name == "Vermilion" else 0.0)
		mat.set_shader_parameter("socket_skin",1.0 if source.resource_name == "Weathered" else 0.0)
		mat.set_shader_parameter("flesh",1.0 if source.resource_name == "Weathered" else 0.0)
		mat.set_shader_parameter("painted",1.0 if source.albedo_texture != null else 0.0)
		var hair_weight := 1.0 if source.resource_name in ["IronGrey","Charcoal","Silver"] else 0.0
		mat.set_shader_parameter("locks",hair_weight)
		mat.set_shader_parameter("hair_weight",hair_weight)
		mat.set_shader_parameter("pigment",source.albedo_color)
		mat.set_shader_parameter("cornea",float(source.resource_name in ["Iris","Catchlight","Pupil"]))
		mat.set_shader_parameter("shine",1.0 if source.resource_name in ["Iris","Catchlight","Pupil"] else (0.37 if source.resource_name == "Sclera" else 0.0))
		portrait.set_surface_override_material(index,mat)
	_fit_wrap()
	for part: String in ["Visage", "Cowl", "Mantlet"]:
		(rig.find_child(part, true, false) as MeshInstance3D).show()

# Transient acting controls. All times follow the live table's unpaused clock.
var voice := Vector2.ZERO
var clasp_ruby: ShaderMaterial
var signet_light: ShaderMaterial
var hearth := Vector3.ZERO
var mood := 0.0
var _hand_cue := 0.0
var suspicion := 0.0
var idle_age := 0.0
var window_glance := 0.0
var _syllables := PackedVector2Array()
var _contacts := PackedFloat32Array()
var _contact := 0.0
var _spoken := ""
var _line_age := 0.0
var _accent := 0.0
var _reaction_age := 0.0
var _danger_age := 0.0


# Asymmetric AU1/2, AU4 and AU12. Positive corner pull recruits the
# cheek. Compression opposes it. Values add to the existing card acting.
const EXPRESSION_KEYS := {
	"calm": Vector4.ZERO,
	"smirk": Vector4(0.02,0.14,0.07,0.44),
	"condescension": Vector4(0.38,-0.14,0.12,0.28),
	"curiosity": Vector4(0.31,0.16,-0.11,0.06),
	"suspicion": Vector4(-0.16,0.24,0.33,-0.08),
	"irritation": Vector4(-0.21,0.02,0.38,-0.27),
	"disappointment": Vector4(0.05,0.06,0.09,-0.35),
	"contempt": Vector4(-0.05,0.26,0.29,0.36),
	"satisfaction": Vector4(0.12,0.06,-0.09,0.32),
	"anxiety": Vector4(0.26,0.19,0.21,-0.19),
	"fury": Vector4(-0.35,-0.27,0.58,-0.53),
	"respect": Vector4(0.28,0.32,-0.23,0.10),
	"shock": Vector4(0.49,0.41,-0.21,-0.13),
}
var _intent := Vector4.ZERO
var _residue := Vector4.ZERO
var _viseme := Vector2.ZERO
var _recorded := false

# Optional normalized audio envelopes. A new printed line or negative
# opening returns control to the text driver, without changing game timing.
func set_viseme(opening: float, rounding: float) -> void:
	_recorded = opening >= 0.0
	_viseme = Vector2(clampf(opening,0.0,1.0),clampf(rounding,0.0,1.0))

func react_to(cue: String) -> void:
	acting.cue = cue if EXPRESSION_KEYS.has(cue) else "calm"
	_hand_cue = -1.0 if cue=="fury" else (1.0 if cue=="smirk" else 0.0)
	_accent = 0.0
	_intent = EXPRESSION_KEYS.get(cue,Vector4.ZERO)
	_reaction_age = 0.0

func respond(value: float) -> void:
	if value > 0.9:
		react_to("contempt")
	elif value > 0.0:
		react_to("condescension")
	elif value <= -0.98:
		react_to("fury")
	elif value < -0.8:
		react_to("anxiety")
	else:
		react_to("irritation" if value < 0.0 else "calm")
	_accent = value


func say(line: String) -> void:
	if line == _spoken:
		return
	_spoken = line
	_recorded = false
	_line_age = 0.0
	_syllables.clear()
	_contacts.clear()
	# Rhythmic articulation of printed Russian, with rounded vowels and
	# closed bilabials. Pauses cost time but never advance the game.
	for ch in line.to_lower().left(130):
		if ch in ".,!?:;…—":
			_syllables.append(Vector2.ZERO)
			_contacts.append(0.0)
		_contacts.append(1.0 if ch in "лдтнр" else 0.0)
		if ch in "аояэ":
			_syllables.append(Vector2(0.94,0.48 if ch=="о" else 0.08))
		elif ch in "уюё":
			_syllables.append(Vector2(0.58,0.98))
		elif ch in "иеы":
			_syllables.append(Vector2(0.48,0.05))
		elif ch in "мпб .,!?…—":
			_syllables.append(Vector2.ZERO)
		else:
			_syllables.append(Vector2(0.21,0.18))


var fixation := 0.0
var vigil := 0.0
var scrutiny := 0.0

func _gesture_clock() -> float:
	# Preserve the first sequence. Subsequent pauses drift relative to
	# breathing and blinks. Both hands and the gaze use this same clock.
	var after_first := maxf(0.0,idle_age-26.0)
	return fmod(idle_age+1.62*sin(0.226*after_first)-0.79*sin(0.417*after_first),26.0)


func act(delta: float, occupied: bool, danger: bool) -> void:
	_line_age += delta
	_reaction_age += delta
	_danger_age = minf(1.6,_danger_age+delta) if danger else 0.0
	acting.advance(delta,_reaction_age,danger,_line_age,_syllables,_recorded)
	var target := smoothstep(0.09,0.32,_danger_age)*(1.0-smoothstep(0.71,1.57,_danger_age))
	suspicion = lerpf(suspicion,target,1.0-exp(-13.0*delta))
	mood = _accent*smoothstep(0.08,0.34,_reaction_age)*(1.0-smoothstep(1.08,1.98,_reaction_age))
	var pos := maxf(0.0,(_line_age-0.16)*12.0)
	var i := floori(pos)
	var shape := Vector2.ZERO
	if i<_syllables.size():
		var following := _syllables[i+1] if i+1<_syllables.size() else Vector2.ZERO
		shape = _syllables[i].lerp(following,smoothstep(0.0,1.0,pos-i))
	var contact := _contacts[i] if i<_contacts.size() and not _recorded else 0.0
	_contact = lerpf(_contact,contact,1.0-exp(-24.0*delta))
	if _recorded:
		shape = _viseme
	var envelope := smoothstep(0.045,0.24,_reaction_age)*(1.0-smoothstep(0.76,1.66,_reaction_age))
	var target_face := _intent*envelope
	target_face += EXPRESSION_KEYS.suspicion*suspicion*(1.0-envelope)
	target_face += EXPRESSION_KEYS.curiosity*scrutiny*(1.0-envelope)
	# The turn of the act is visible to the player. Anticipation fades
	# during an explicit outcome or a dangerous offer.
	var still := (1.0-envelope)*(1.0-suspicion)*(1.0-scrutiny)
	target_face += EXPRESSION_KEYS.anxiety*0.54*vigil*still*smoothstep(1.2,3.7,idle_age)
	target_face += EXPRESSION_KEYS.smirk*0.74*still*maxf(0.0,mood)
	if _accent < -0.98:
		target_face += EXPRESSION_KEYS.respect*0.81*smoothstep(1.14,1.65,_reaction_age)*(1.0-smoothstep(1.71,2.35,_reaction_age))
	var speed := 9.5 if target_face.length_squared()>_residue.length_squared() else 3.4
	_residue = _residue.lerp(target_face,1.0-exp(-speed*delta))
	voice = voice.lerp(shape,1.0-exp(-31.0*delta))
	idle_age = 0.0 if occupied or _recorded or i<_syllables.size() else idle_age+delta
	var pause := _gesture_clock()
	# A short fixation toward the ring, released before the next gesture.
	var glance_at_ring := smoothstep(9.04,9.16,pause)*(1.0-smoothstep(10.27,10.39,pause))
	var small_shift := smoothstep(3.05,3.13,pause)*(1.0-smoothstep(3.56,3.67,pause))
	fixation = lerpf(fixation,0.006*glance_at_ring-0.0028*small_shift,1.0-exp(-28.0*delta))
	var assess := smoothstep(16.8,17.6,pause)*(1.0-smoothstep(19.2,20.1,pause))
	scrutiny = lerpf(scrutiny,assess,1.0-exp(-6.0*delta))
	var turn := smoothstep(13.0,13.53,pause)*(1.0-smoothstep(14.49,15.16,pause))
	window_glance = lerpf(window_glance,turn,1.0-exp(-11.0*delta))


func aim(yaw: float, pitch: float, focus_yaw: float = INF) -> void:
	# A glance back to the player leads the chin. Leave the original
	# input yaw untouched so the same button still drives both cameras.
	var direct := not is_inf(focus_yaw)
	var follow := yaw*(1.0-0.94*acting.head_return) if direct else yaw
	var eye := focus_yaw*(1.0-acting.eye_return) if direct else yaw
	hood_target = Vector2(follow,pitch)
	head_follow = clampf(follow / 0.17,-1.0,1.0)
	glance = clampf(eye*8.0+acting.eyes.x,-1.0,1.0)
	rig.set_bone_pose_rotation(head, Quaternion(Vector3.UP, yaw) * Quaternion(Vector3.RIGHT, pitch))

# Two delayed sections follow the actual turn, including acting cues
# that do not move the pointer. Filter at most once per simulation tick.
func _beard_response(time: float, axis: Vector2) -> Vector2:
	var dt := time-_beard_clock
	if dt<0.0 or dt>0.24:
		_beard_root = axis
		_beard_tip = axis
	elif dt>0.0:
		_beard_root = _beard_root.lerp(axis,1.0-exp(-15.0*dt))
		_beard_tip = _beard_tip.lerp(_beard_root,1.0-exp(-8.0*dt))
	_beard_clock = time
	return ((_beard_tip-axis)*Vector2(0.21,0.12)).limit_length(0.038)


func pose(time: float, selected: int, beat: float, progress: float = 1.0) -> void:
	event_arms.restore(rig)
	# Close sharply, hold, then open more slowly. Eye glints disappear
	# with the iris instead of crossing the lash on a downward glance.
	# Vary the interval after the opening blink. Monotone clock avoids
	# repeated closure on a low frame rate or a replayed instant.
	var cycle := fposmod(time+smoothstep(2.4,6.4,time)*(0.51*sin(0.246*time)+0.36*sin(0.371*time)),22.6)
	var phase_eye := cycle-2.0
	for instant: float in [5.68,6.01,11.56,17.83,20.31]:
		if absf(cycle-instant)<absf(phase_eye):
			phase_eye = cycle-instant
	var blink := smoothstep(-0.087,-0.014,phase_eye)*(1.0-smoothstep(0.027,0.166,phase_eye))
	blink *= 1.0-0.37*smoothstep(5.8,5.92,cycle)*(1.0-smoothstep(6.21,6.44,cycle))
	var air := time*1.412+0.34*sin(time*0.319)+0.17*sin(time*0.127)
	var breath := acting.breathe(air,voice.x)
	# Move a spontaneous blink away from the held stare. The scored
	# release still closes sclera, lash and pupil together.
	var still := maxf(acting.stare,maxf(acting.stillness,acting.challenge))
	blink = maxf(acting.blink,blink*(1.0-smoothstep(0.21,0.87,still)))
	# A pick may interrupt the signet in mid-air. Ease its residual
	# height out over the beginning of the 1.24 s dismissal.
	var free := 1.0 if selected<0 else 1.0-smoothstep(0.0,0.17,progress)
	var hand_free := free*(1.0-hands.hush)*(1.0-hands.grip)
	_signet_lift = acting.hand*hand_free
	_signet_turn = acting.roll*hand_free
	hands.presentation = acting.finger*hand_free
	hands.question = acting.challenge*hand_free
	# The gaze leads the decision. Neck pitches at commitment and the
	# hood follows on its own springs. Do not accumulate corrections.
	var look := smoothstep(0.03,0.26,progress)*(1.0-smoothstep(0.35,0.81,progress)) if selected>=0 else 0.0
	var recovery := smoothstep(0.39,0.64,progress)*(1.0-smoothstep(0.69,0.97,progress)) if selected>=0 else 0.0
	var nod := 0.036*look-0.012*recovery+0.025*scrutiny-0.015*mood
	var tilt := 0.023*mood-0.014*suspicion+0.011*head_follow+0.006*breath
	nod += acting.head.y+free*(0.072*acting.study-0.046*acting.head_return)
	nod += 0.023*acting.speech_accent-0.011*breath
	tilt += acting.head.z-free*(0.085*acting.inclination+0.038*acting.challenge)
	var stare := free*acting.stare
	nod += 0.028*stare
	tilt -= 0.031*stare
	var rest_aim := hood_target
	hood_target += Vector2(0.009*mood+0.005*breath+acting.head.x,nod+0.006*breath)
	hood_target.y = clampf(hood_target.y,-0.153,0.213)
	rig.set_bone_pose_rotation(head,Quaternion(Vector3.UP,hood_target.x)*Quaternion(Vector3.RIGHT,hood_target.y)*Quaternion(Vector3.BACK,tilt))
	_carry(time,breath,selected,beat)
	if event_arms.clothed:
		_garment_time = time
	else:
		_garment_time = -INF
		_drape_step(time-hood_last)
		_settle_hood(time,tilt)
	hood_target = rest_aim
	var return_gaze := smoothstep(0.30,0.39,fposmod(time,4.8))*(1.0-smoothstep(0.53,0.62,fposmod(time,4.8)))
	var glance_down := absf(glance)
	# Eyes lead the turn. The cheek and lip follow the slower neck,
	# with a brief, one-sided sneer as the host rejects a card.
	var attended := smoothstep(0.08,0.95,absf(head_follow))
	var pressure := clampf(0.16+0.09*breath+0.36*attended+0.42*beat,0.0,1.0)
	var response := 0.54*attended+0.41*beat
	var bias := 0.5+0.5*head_follow
	var left := response*(1.0-0.76*bias)
	var right := response*(0.17+0.74*bias)
	left += 0.38*maxf(0.0,mood)
	right += 0.19*maxf(0.0,mood)
	pressure = minf(1.0,pressure+0.44*maxf(0.0,-mood)+0.25*vigil+0.33*scrutiny)
	expression = Vector4(left,right,pressure,clampf(0.36*attended+blink+0.35*beat,0.0,1.0))
	# The head moves first, the tips arrive later. A saccade alone
	# must not tug the hair in the opposite direction.
	var axis := Vector2(rest_aim.x+acting.head.x+tilt,rest_aim.y+nod)
	var sway := _beard_response(time,axis)
	var drift := sway+Vector2(0.005*sin(air-0.84),0.010*sin(air-0.73)+0.013*beat)
	drift += Vector2(-0.011*torso_speed.x,0.006*voice.x+0.005*torso_speed.z).limit_length(0.011)
	# A tight lip precedes the peak of the discard. Release it while
	# the near corner rises. Both controls decay with the existing beat.
	var pull := smoothstep(0.17,0.98,beat)*smoothstep(0.12,0.43,progress)
	if selected>=0:
		var decision: Vector4 = EXPRESSION_KEYS.satisfaction
		expression.z = clampf(expression.z+decision.z*pull,0.0,1.0)
	var press := 0.84*smoothstep(0.0,0.17,progress)*(1.0-smoothstep(0.17,0.44,progress))
	var skew := bias if selected<0 else lerpf(bias,float(selected),pull)
	var tension := 0.52*attended+0.48*pull
	mouth_pose = Vector3(tension*(1.0-0.92*skew),tension*(0.08+0.92*skew),press+0.12*attended)
	mouth_pose.x += 0.72*maxf(0.0,mood)
	mouth_pose.z += 0.63*maxf(0.0,-mood)
	# A brief questioning lift leads the discard. Release the opposite
	# brow later. Both are analytic so a restored frame has no history.
	var question := smoothstep(0.03,0.16,progress)*(1.0-smoothstep(0.16,0.37,progress))
	var settle := smoothstep(0.49,0.62,progress)*(1.0-smoothstep(0.62,0.88,progress))
	var study := smoothstep(0.12,0.39,glance_down)*(1.0-smoothstep(0.43,0.85,glance_down))
	var cue := Vector2(1.0-skew,skew)
	var appraisal := (cue*(question+0.36*study)+Vector2(cue.y,cue.x)*0.38*settle)*(1.0-blink)
	appraisal += (cue*suspicion*0.94+Vector2(0.74,-0.21)*scrutiny)*(1.0-blink)
	mouth_pose.y += 0.30*scrutiny*(1.0-voice.x)
	appraisal += (Vector2(_residue.x,_residue.y)+Vector2(0.35,-0.15)*mood+Vector2(-0.34,0.54)*look)*(1.0-blink)
	expression.z = clampf(expression.z+_residue.z,0.0,1.0)
	mouth_pose.y += maxf(0.0,_residue.w-0.002)*(1.0-voice.x)
	mouth_pose.z = clampf(mouth_pose.z+maxf(0.0,-_residue.w-0.002)*(1.0-voice.x),0.0,1.0)
	if signet_light!=null:
		signet_light.set_shader_parameter("hearth",hearth)
		hands.stone.set_shader_parameter("hearth",hearth)
		clasp_ruby.set_shader_parameter("hearth",hearth)
		var pulse: Variant = hands.stone.get_shader_parameter("seal")
		clasp_ruby.set_shader_parameter("seal",pulse if pulse != null else Vector2.ZERO)
		for hand_material: ShaderMaterial in hands.palms:
			hand_material.set_shader_parameter("awakening",clampf(pulse.x,0.0,1.0) if pulse is Vector2 else 0.0)
	# Draw one corner back in contempt. Narrow the opposite eye in suspicion.
	# Preserve the envelope of each existing cue and the actor's planted hands.
	var sneer := maxf(0.0,_residue.w)
	var anger := maxf(0.0,-_residue.w)
	var query := _residue.x-_residue.y
	mouth_pose.x+=0.78*sneer-0.19*anger
	mouth_pose.y-=0.15*sneer+0.24*anger
	mouth_pose.z+=0.26*anger
	appraisal+=Vector2(0.35*query,-0.38*query)
	# The zygomatic lift narrows the same eye as the curling lip.
	# Keep the lip seal during consonants and bound the brow attachment.
	var doubt := acting.challenge*free
	var asymmetry := acting.brow+Vector2(0.58,-0.32)*doubt
	appraisal = (appraisal+asymmetry*(1.0-blink)).clamp(Vector2(-0.63,-0.63),Vector2(1.12,1.12))
	var grin := acting.cheek*(1.0-0.64*voice.x)
	mouth_pose.x = clampf(mouth_pose.x+grin.x,-0.40,1.10)
	mouth_pose.y = clampf(mouth_pose.y+grin.y-0.12*doubt,-0.40,1.02)
	mouth_pose.z = clampf(mouth_pose.z+(acting.press+0.30*doubt)*(1.0-voice.x),0.0,1.0)
	expression.x = clampf(expression.x+0.78*grin.x+0.17*doubt,-0.28,1.0)
	expression.y = clampf(expression.y+0.60*grin.y+0.32*doubt,-0.28,1.0)
	expression.z = clampf(expression.z+0.22*doubt+0.29*acting.press,0.0,1.0)
	# Conjugate fixations with short, unequal rests. Vertical and
	# horizontal motion stays below a tenth of the radius of the iris.
	var phase := fposmod(time,3.79)
	var check_left := KeeperActing.beat(phase,0.42,0.49,0.88,0.97)
	var check_right := KeeperActing.beat(phase,1.75,1.84,2.49,2.56)
	var refocus := Vector2(0.00144*check_right-0.00124*check_left,0.00053*check_left-0.00025*check_right)
	refocus *= (1.0-blink)*(1.0-0.79*stare)*(1.0-0.66*glance_down)
	var speech: Vector2 = performance.articulate(rig,time,voice,_contact,morning_sun.x>0.0)
	for layer in face_layers:
		layer.set_shader_parameter("hearth",hearth)
		layer.set_shader_parameter("phoneme",speech)
		layer.set_shader_parameter("appraisal",appraisal)
		layer.set_shader_parameter("mouth",mouth_pose)
		layer.set_shader_parameter("gaze_shift",glance)
		layer.set_shader_parameter("head_turn",head_follow)
		layer.set_shader_parameter("muscle",expression)
		layer.set_shader_parameter("follow_through",drift)
	for i: int in range(2):
		var side := -1.0 if i == 0 else 1.0
		var raised := maxf(0.0,side*head_follow)
		# Pair the lid with the same lip corner. Blink still owns full closure.
		var gather := mouth_pose[i]+0.24*maxf(0.0,mood)*(1.0+0.42*side)
		var squint := 0.003*gather+0.005*anger+0.004*maxf(0.0,-appraisal[i]) + 0.0015*glance_down + 0.0012*maxf(0.0,-side*head_follow) + 0.002*beat
		# Lid and lash move together. The sclera closes toward the lower rim.
		squint = clampf(squint+0.0047*doubt*float(i)+0.002*maxf(0.0,grin[i]),-0.002,0.011)
		# Open up the gaze below the new brow. The full blink always
		# takes precedence, including when it interrupts a reaction.
		squint -= 0.0095+0.008*appraisal[i]-0.0018*stare
		_offset(lids[i],Vector3(0,-0.044*blink-squint*(1.0-blink),0.007*blink))
		_offset(eyes[i],Vector3(0,-0.017*blink,0))
		rig.set_bone_pose_scale(eyes[i],Vector3(1.0,1.0-0.985*blink,1.0))
		# Keep the pupil and its two catchlights on the corneal arc.
		var gaze_x := 0.013*glance*(1.0-0.35*return_gaze)
		gaze_x += fixation*(1.0-blink)*(1.0-glance_down)
		var gaze_y := -0.0036*glance_down+0.00065*breath+0.004*look-0.002*scrutiny
		# Small vergence changes on near targets. Never send the eyes to
		# opposite cards. Independent drift stays below 4% of iris radius.
		var near := (1.0-blink)*glance_down
		gaze_x += refocus.x-side*0.0015*near+0.00028*sin(time*3.13+side*0.52)
		gaze_y += refocus.y+0.00032*cos(time*2.26+side*0.37)
		gaze_y += acting.eyes.y+free*(0.0034*acting.eye_return-0.0024*acting.study)
		# Centre the pupil in the raised aperture as the cheek lifts.
		gaze_y += (0.0042+0.0038*maxf(0.0,grin[i]))*(1.0-blink)
		gaze_y = clampf(gaze_y,-0.008,0.011)
		var recession := (gaze_x*gaze_x+gaze_y*gaze_y)/(2.0*0.082)
		_offset(irises[i],Vector3(gaze_x,gaze_y,0.003-0.0015*side*glance-recession))
		var arch := 0.033*appraisal[i]-0.011*anger+0.008*sneer*side-0.005*appraisal[1-i]+0.012*gather-0.006*mouth_pose[1-i]+0.040*raised-0.011*attended-0.012*beat+0.005*breath*side-0.004*blink
		arch = clampf(arch,-0.038,0.057)
		_offset(brows[i],Vector3(-side*(0.009*pressure+0.008*anger),arch,0.004*raised))
	# Chin first, then a pendular return at the free end.
	var trailing := 0.53*sway.x-0.43*tilt-0.021*torso_speed.x
	var beard_pitch := 0.016*sin(air-0.94)+beat*0.047+0.019*speech.x-0.48*nod+0.018*recovery
	_offset(beard,Vector3(0,-0.027*speech.x,-0.009*speech.x))
	rig.set_bone_pose_rotation(beard,Quaternion(Vector3.RIGHT,beard_pitch)*Quaternion(Vector3.BACK,trailing))
	hands.stroke = clampf(_reaction_age/1.98,0.0,1.0)
	hands.outcome = _hand_cue*smoothstep(0.12,0.48,_reaction_age)*(1.0-smoothstep(1.02,1.93,_reaction_age))
	hands.pose(rig,digits,time,_gesture_clock(),selected,beat,progress,mood,suspicion,attended)
	hands.light(hearth.x)
	for i: int in range(2):
		var sweep := beat if selected >= 0 and selected != i else 0.0
		_brace(i,sweep,time)
		if sleeves.size() == 2:
			var load_side := left if i == 0 else right
			sleeves[i].set_shader_parameter("strain",Vector2(sweep+0.48*hands.carry*(1-i),breath+0.66*load_side+0.14*hands.outcome))
			if not event_arms.clothed:
				sleeves[i].set_shader_parameter("sleeve_load",Vector2.ZERO)

func _offset(bone: int, delta: Vector3) -> void:
	rig.set_bone_pose_position(bone,rig.get_bone_rest(bone).origin+delta)

func check_motion() -> bool:
	if hood_guides.size()!=3 or contact_joints.size()!=2 or front_folds.size()!=2 or contact_points.is_empty():
		return false
	aim(0.0,0.0)
	hood_last = -INF
	_settle_hood(0.0)
	aim(0.17,0.04)
	_settle_hood(0.05)
	if not compression.is_finite() or compression.length()>0.206:
		return false
	if hood_angles[0].x<=hood_angles[1].x or hood_angles[0].x>=0.17:
		return false
	aim(0.0,0.0)
	for tick: int in range(1,25):
		_settle_hood(0.05+tick/24.0)
	for angle: Vector2 in hood_angles:
		if not angle.is_finite() or angle.length()>0.001:
			return false
	hood_last = -INF
	pose(0, -1, 0)
	rig.force_update_all_bone_transforms()
	pose(2.0,-1,0.0)
	if rig.get_bone_pose_position(lids[0]).y >= rig.get_bone_rest(lids[0]).origin.y-0.04:
		return false
	pose(0.0,-1,0.0)
	for yaw: float in [-0.17, 0.17]:
		aim(yaw, 0.085)
		pose(0.0,-1,0.0)
		if (rig.get_bone_pose_position(irises[0]).x-rig.get_bone_rest(irises[0]).origin.x)*signf(yaw)<0.01:
			return false
		rig.force_update_all_bone_transforms()
		var nose := rig.get_bone_global_pose(head) * Vector3(0, 0.39, 0.61)
		if nose.x * signf(yaw) < 0.09:
			return false
	aim(0.0, 0.0)
	var rest := [rig.get_bone_global_pose(wrists[0]).origin, rig.get_bone_global_pose(wrists[1]).origin]
	for pick: int in range(2):
		pose(0, pick, 1)
		rig.force_update_all_bone_transforms()
		var moving := 1-pick
		var origin: Vector3 = rest[moving]
		if rig.get_bone_global_pose(wrists[moving]).origin.y < origin.y + 0.15:
			return false
		if not rig.get_bone_global_pose(wrists[pick]).origin.is_equal_approx(rest[pick]):
			return false
	hood_last = -INF
	pose(0, -1, 0)
	rig.force_update_all_bone_transforms()
	return rig.get_bone_global_pose(wrists[0]).origin.is_equal_approx(rest[0]) and rig.get_bone_global_pose(wrists[1]).origin.is_equal_approx(rest[1])
