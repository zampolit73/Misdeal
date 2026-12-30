extends Control
## Distant actors are drawn behind the meshes. All trajectories are sampled
## from the presentation clock, so re-entering a deal never spawns a queue.
var stop := 0
var time := 0.0
var breeze := 0.0
const FOCAL := 360.0 / tan(PI / 8.0)
const CENTER := Vector2(640,360)
var _view := Transform3D.IDENTITY
var _frame := -1
var _lamp := 0.0


const Animations := preload("res://scripts/battle/unit_animation_library.gd")
const MERCHANT := "res://assets/pixel/travel/act2_batch4/market/merchant_idle.webp"
const MEDIC := "road_field_medic"
const TRAPPER := "road_trapper"
const STANDARD := "road_banner"
const GUARD := "royal_deserter_shield"
const SPEAR := "road_spearman"
const LIGHT := [Color(1.13,0.99,0.88),Color(0.91,0.94,1.09),Color(1.18,0.91,0.76),Color(0.82,0.83,1.03)]
var _cels := {}
var _seller: Texture2D


func _ready() -> void:
	# Keep mip chains local to these small silhouettes. Never filter across
	# cell boundaries or modify the atlas used by the battle renderer.
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for role in [MEDIC,TRAPPER,STANDARD,GUARD,SPEAR]:
		var sheet := Animations.get_frames(role)
		if sheet == null:
			continue
		var atlas := (sheet.get_frame_texture("idle",0) as AtlasTexture).atlas.get_image()
		_cels[role] = {}
		for state in ["idle","walk"]:
			var cells: Array[Texture2D] = []
			for i in sheet.get_frame_count(state):
				var tile := sheet.get_frame_texture(state,i) as AtlasTexture
				var image := atlas.get_region(Rect2i(tile.region))
				cells.append(_filtered(image))
			_cels[role][state] = cells
	# Travel Batch 4 stores its WebPs as raw files under .gdignore.
	var portrait := Image.new()
	if FileAccess.file_exists(MERCHANT) and portrait.load_webp_from_buffer(FileAccess.get_file_as_bytes(MERCHANT)) == OK:
		_seller = _filtered(portrait)


func _filtered(source: Image) -> Texture2D:
	if source.is_compressed():
		source.decompress()
	source.fix_alpha_edges()
	source.generate_mipmaps()
	return ImageTexture.create_from_image(source)


func follow(view: Transform3D) -> void:
	_view = view
	queue_redraw()


func project_point(pixel: Vector2, distance: float) -> Vector2:
	var plane := (pixel-CENTER)*distance/FOCAL
	var point := _view * Vector3(plane.x,-plane.y,-distance)
	return CENTER + Vector2(point.x,-point.y)*FOCAL/(-point.z)


func sample(place: int, hours: float, wind: float, hang: float) -> void:
	var frame := floori(24.0*hours)
	if frame==_frame and place==stop:
		return
	_frame = frame
	time = hours
	stop = place
	breeze = wind
	_lamp = hang
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO,0,size/Vector2(1280,720))
	_atmosphere()
	_birds()
	match stop:
		0:
			_smoke(Vector2(241,250),Color(0.91,0.84,0.78,0.13))
			_fields()
		1:
			_smoke(Vector2(1118,223),Color(0.83,0.73,0.70,0.12))
			_reflections()
			_wharf()
		2:
			_bunting()
			_market()
		3:
			_smoke(Vector2(321,334),Color(0.41,0.38,0.42,0.18))
			_cinders()
			_checkpoint()
	draw_set_transform(Vector2.ZERO)


func _ground_point(p: Vector2) -> Vector2:
	var distance := 36.0
	if stop==0:
		distance = 36.0/(1.0+smoothstep(300.0,392.0,p.y))
	elif stop==2:
		var awning := maxf(1.0-smoothstep(398.0,610.0,p.x),smoothstep(1000.0,1133.0,p.x))
		distance = 36.0/(1.0+maxf(awning,smoothstep(407.0,490.0,p.y)))
	return project_point(p,distance)


func _actor(role: String, foot: Vector2, height: float, facing: int, cycle: float,
		walk: bool, light: Color, rail: float = 0.0) -> void:
	if not _cels.has(role) or light.a <= 0.001:
		return
	var cells: Array[Texture2D] = _cels[role]["walk" if walk else "idle"]
	var frame := floori(fposmod(cycle,1.0)*cells.size()) % cells.size()
	# The 96px Act II sheets have the same support line at row 93.
	var scale_px := height/78.0
	var unit := size/Vector2(1280,720)
	var base := _ground_point(foot)
	if rail<=0.0:
		draw_set_transform(base*unit,0,Vector2(height*0.34,height*0.064)*unit)
		draw_circle(Vector2(0.34,0.0),1.26,Color(0.09,0.045,0.07,0.24*light.a))
		draw_circle(Vector2.ZERO,0.92,Color(0.08,0.035,0.05,0.52*light.a))
	draw_set_transform(base*unit,0,Vector2(facing,1)*unit*scale_px)
	var visible_rows := minf(96.0,93.0-rail/scale_px) if rail>0.0 else 96.0
	draw_texture_rect_region(cells[frame],Rect2(-48,-93,96,visible_rows),
		Rect2(0,0,96,visible_rows),LIGHT[stop]*light)


func _fields() -> void:
	# Out of the bend, down the rutted road, then behind the table rim.
	# The lateral speed grows with apparent height as the company approaches.
	for i in range(2,-1,-1):
		var age := fposmod(time-2.35-i*1.38,18.0)
		if age>8.0:
			continue
		var u := age/8.0
		var foot := Vector2(946,349).bezier_interpolate(Vector2(958,351),
			Vector2(1013,385),Vector2(1035,430),u)
		var opacity := smoothstep(0.0,0.14,u)*(1.0-smoothstep(0.84,1.0,u))
		var sun := 0.91+0.08*sin(0.078*foot.x+time)
		_actor([MEDIC,STANDARD,TRAPPER][i],foot,24.0+26.0*u,1,
			age*0.76+0.28*i,true,Color(1.18,sun+0.13,sun,opacity))


func _wharf() -> void:
	# The quay rail crosses in front of the porters' shins.
	_actor(TRAPPER,Vector2(1128,341),28.0,-1,time*0.59,false,Color(1.17,1.04,0.95),9.0)
	var age := fposmod(time,22.0)
	var x := 1244.0-20.5*age
	var sill := 343.0-0.026*(x-956.0)
	var window := 0.5+0.5*cos((x-1080.0)*0.126)
	_actor(MEDIC,Vector2(x,sill),26.0,-1,age*0.86,true,
		Color(1.01+0.40*window,1.02+0.21*window,1.0),8.0)


func _reflections() -> void:
	# Keep short, broken highlights below the boat and lit quay windows.
	# The water following the wharf is on its middle depth plane.
	for window: Vector2 in [Vector2(190,415),Vector2(1062,384),Vector2(1125,384)]:
		var left := window.x < CENTER.x
		for i in 11:
			var phase := i*3.72+window.x
			var age := fposmod(time*0.64+0.37*i+phase,1.0)
			var glint := sin(PI*age)
			var span := (2.0+3.5*absf(sin(phase)))*glint
			var point := window+Vector2(9.0*sin(phase+time)+4.0*sin(21.0*age),age*41.0)
			var base := project_point(point,18.0 if left else 36.0)
			draw_line(base-Vector2(span,0),base+Vector2(span,0),
				Color(1.0,0.73,0.41,0.64*glint),1.15,true)


func _bunting() -> void:
	# One end is tied under the painted red flag, the other is outside
	# the opening. The line sags with weight and the loose points flutter.
	var start := project_point(Vector2(40,170),18.0)
	var end := project_point(Vector2(329,257),18.0)
	var sag := Vector2(0,27.0+1.4*breeze)
	# Contiguous triangles let the canvas batch the whole string. Interleaving
	# individual Polygon2D fills with the cord would break the batch per flag.
	var cord := PackedVector2Array()
	for i in 21:
		var u := i/20.0
		cord.append(start.lerp(end,u)+sag*(4.0*u*(1.0-u)))
	draw_polyline(cord,Color("442421"),1.45,true)
	var dyes := [Color("852e28"),Color("bd8e49"),Color("384451")]
	for i in range(1,21,2):
		var phase := i*0.79+time*2.3
		var color: Color = dyes[i%3]
		var tip := cord[i]+Vector2(breeze*6.4+3.6*sin(phase),15.0+3.0*sin(i)+1.9*cos(phase))
		var peak := cord[i-1].lerp(cord[i],0.55)
		var shade := color.darkened(0.25+0.11*sin(phase))
		draw_primitive([cord[i-1],peak,tip],[color,color,color],[])
		draw_primitive([peak,cord[i],tip],[shade,shade,shade],[])
	for i in range(1,21,2):
		draw_line(cord[i-1],cord[i],dyes[i%3].lightened(0.18),1.2,true)


func _cinders() -> void:
	# The brazier sits behind the left hand and in front of the gate.
	# Reduce the rise before the dialogue line, even on the strongest gust.
	for i in 22:
		var phase := i*4.87
		var age := fposmod(time*(0.48+0.15*cos(phase))+i*0.618,1.0)
		var travel := 68.0+23.0*sin(phase)
		var x := 321.0+12.0*sin(phase)+age*(26.0+18.0*breeze+8.0*cos(phase+time*3.7))
		var tip := project_point(Vector2(x,345.0-travel*age),18.0)
		var light := sin(PI*age)*(0.76+0.24*sin(11.0*time+phase))
		draw_line(tip,tip+Vector2(-1.0-breeze,2.7-1.7*age),
			Color(1.0,0.52+0.31*light,0.16,light),1.35,true)


func _market() -> void:
	# The copperware counter hides the lower part of the shopkeeper.
	var unit := size/Vector2(1280,720)
	var counter := _ground_point(Vector2(218,437))
	draw_set_transform(counter*unit,0.009*sin(1.87*time),unit)
	var height := 67.0+0.65*sin(2.4*time)
	if _seller != null:
		var width := 109.0*_seller.get_width()/_seller.get_height()
		draw_texture_rect_region(_seller,Rect2(-width*0.5,-height,width,height),
			Rect2(0,0,_seller.get_width(),_seller.get_height()*0.61),Color(1.24,0.99,0.80))
	else:
		_actor(TRAPPER,Vector2(218,476),104.0,1,time*0.69,false,Color.WHITE,39.0)
	# People pass in front of the goods, below the pitched awnings.
	var x := 486.0-34.0*fposmod(time,16.0)
	_actor(MEDIC,Vector2(x,486),81.0,-1,time*0.67,true,Color(0.98,0.91,0.88))
	_actor(TRAPPER,Vector2(1122,483),76.0,-1,time*0.64,false,Color(1.13,1.04,0.96))


func _checkpoint() -> void:
	# One stationary pair faces the road. Relief comes out of the arch
	# into the brazier's light and passes in front of the right guard.
	var fire := 0.78+0.14*sin(8.7*time)+0.08*sin(13.9*time)
	_actor(SPEAR,Vector2(967,397),41.0,1,time*0.61,false,Color(1.32,1.07,0.89))
	_actor(GUARD,Vector2(1033,404),47.0,-1,time*0.72+0.45,false,
		Color(1.0+0.86*fire,0.94+0.37*fire,0.89))
	for i in range(1,-1,-1):
		var age := fposmod(time-10.24-1.72*i,16.0)
		if age>8.0:
			continue
		var u := age/8.0
		var foot := Vector2(985+196*u,397+28*u+62*u*u)
		var torch := fire*(1.0-smoothstep(0.0,67.0,absf(foot.x-1068.0)))
		_actor(STANDARD if i==0 else SPEAR,foot,35+38*u,1,
			age*0.82+0.3*i,true,Color(1.29+0.76*torch,1.02+0.34*torch,0.93,smoothstep(0.0,0.08,u)*(1.0-smoothstep(0.90,1.0,u))))


func _birds() -> void:
	var flight := fmod(time+4,31.0)
	if flight>16 or stop==3:
		return
	for i in 6:
		var x := flight*86.0-23*i
		var y := 199+21*cos(i*3.6)+9*sin(i*4+time*1.4)
		var tip := 3.7*sin(time*8+i*4.1)
		var center := project_point(Vector2(x,y),70.0)
		for s in [-1,1]:
			var wrist := center+Vector2(s*2,-1.5)
			draw_line(center,wrist,Color("51373a"),1.27,true)
			draw_line(wrist,center+Vector2(s*4.7,tip),Color("51373a"),1.08,true)


func _smoke(origin: Vector2, tone: Color) -> void:
	origin = project_point(origin,18.0 if stop==3 else 36.0)
	for i in 23:
		var u := fmod(time*0.10+i/23.0,1.0)
		var p := origin+Vector2(u*(43+11*breeze+9*sin(15*u+time)), -u*96)
		draw_circle(p,2.2+13*u,Color(tone,tone.a*(1-u)),true,-1,true)


func _atmosphere() -> void:
	var power := 0.92+0.05*sin(time*6.8)+0.03*cos(time*14.7)
	var halo := project_point(Vector2(141+_lamp*115,207),13.32)
	for i in 12:
		draw_circle(halo,69-i*4.9,Color(1,0.52,0.13,(0.009+0.006*stop)*power))
	if stop<3:
		for i in 3:
			var top := project_point(Vector2(950+36*i+7*breeze,157),105.0)
			var end := top+Vector2(-172+14*i,294)
			var beam := Color(1,0.84,0.55,0.069*power)
			draw_polygon(PackedVector2Array([top,top+Vector2(12,0),end+Vector2(44,0),end]),
				PackedColorArray([beam,beam,Color(beam,0),Color(beam,0)]))
	for i in 67:
		var a := float(i)
		var x := fposmod(a*117.2+time*7.3+7*breeze+9*sin(time+a),1280)
		var y := 172+fposmod(a*47.2-time*3.8+11*sin(1.34*time+a),329)
		var glow := (0.24+0.17*sin(a+time*1.31))*power
		draw_circle(project_point(Vector2(x,y),14.0),0.46+0.48*absf(sin(a*3.41)),Color(1,0.82,0.53,glow),true,-1,true)
