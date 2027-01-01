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
var _sack: Texture2D


const Carriers := preload("res://scripts/table/road_travellers.gd")
const TRAVEL := "res://assets/pixel/travel/act2_batch"
const HARVEST := {
	"driver":"6/flag/carter_reins", "grain":"3/share/grain",
	"cart":"2/bed/cart", "farmer":"3/share/carter_carry",
}
const FERRY := {
	"boat":"2/fish/boat", "hull_front":"2/fish/hull_front",
	"rower_0":"2/fish/rower_0", "rower_1":"2/fish/rower_1",
}
const STALL := {"food":"4/market/merchant_food","gear":"4/market/merchant_gear"}
var _team := Carriers.new(self)
var _props := {}
var _mist: GradientTexture2D
var _arrival := 0.0
var age := 0.0
var visit_time := 0.0
var shower := 0.0
var fair_light := 0.0


func _prepare(place: int) -> void:
	# Raw WebPs are already in Travel's export family. Decode once per
	# visit and retain only small mipmapped copies for the current stop.
	_props.clear()
	var set_art: Dictionary = [HARVEST,FERRY,STALL,HARVEST][place]
	for key in set_art:
		var path := TRAVEL+String(set_art[key])+".webp"
		var image := Image.new()
		if not FileAccess.file_exists(path) or image.load_webp_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
			push_warning("Missing roadside art: "+path)
			_props.clear()
			return
		var ratio := minf(1.0,256.0/maxi(image.get_width(),image.get_height()))
		if ratio<1.0 and key not in ["driver","cart","rower_0","rower_1"]:
			image.resize(roundi(image.get_width()*ratio),roundi(image.get_height()*ratio),Image.INTERPOLATE_BILINEAR)
		_props[key] = _filtered(image)


static func passage(elapsed: float, place: int) -> float:
	# An immediate arrival, then variable intervals. Seekable with no RNG,
	# timers or deferred work. A new deal in this chapter keeps the clock.
	var span := 34.0+place*1.25
	var trip := floori(elapsed/span)
	var offset := 0.0 if trip==0 else 5.5+5.5*sin(2.38*trip+place)
	return elapsed-trip*span-offset


func _glow(center: Vector2, radius: float, color: Color) -> void:
	draw_texture_rect(_mist,Rect2(center-Vector2.ONE*radius,Vector2.ONE*radius*2.0),false,color)


func _dash(a: Vector2, b: Vector2, color: Color, width: float) -> void:
	var edge := (b-a).normalized().orthogonal()*(width*0.5)
	draw_primitive([a-edge,b-edge,b+edge,a+edge],[color,color,color,color],[])


func _ready() -> void:
	_mist = GradientTexture2D.new()
	_mist.gradient = Gradient.new()
	_mist.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	_mist.fill = GradientTexture2D.FILL_RADIAL
	_mist.fill_from = Vector2(0.5,0.5)
	_mist.fill_to = Vector2(1.0,0.5)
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
	# The passing grain dealer carries the same tied sack as the farm cart.
	var cargo: String = TRAVEL+HARVEST.grain+".webp"
	var burlap := Image.new()
	if FileAccess.file_exists(cargo) and burlap.load_webp_from_buffer(FileAccess.get_file_as_bytes(cargo)) == OK:
		burlap.resize(112,roundi(112.0*burlap.get_height()/burlap.get_width()),Image.INTERPOLATE_BILINEAR)
		_sack = _filtered(burlap)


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


func storm_wind(wind: float) -> float:
	return lerpf(wind,-1.14+0.26*wind,shower)


func sample(place: int, hours: float, wind: float, hang: float) -> void:
	var frame := floori(24.0*hours)
	if frame==_frame and place==stop:
		return
	if _frame<0 or stop!=place:
		_arrival = hours
		_prepare(place)
	# The weather and watch continue through the quiet intervals between
	# convoys. They share the visit clock, never the gameplay random stream.
	visit_time = maxf(0.0,hours-_arrival)
	age = passage(visit_time,place)
	var squall := fposmod(visit_time,27.0)
	shower = smoothstep(0.55,2.4,squall)*(1.0-smoothstep(5.6,9.3,squall)) if place==1 else 0.0
	fair_light = 0.0
	if place==2:
		for i in 3:
			fair_light += _burn(i,hours)/3.0
	_frame = frame
	time = hours
	stop = place
	breeze = storm_wind(wind)
	_lamp = hang
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO,0,size/Vector2(1280,720))
	_atmosphere()
	match stop:
		0:
			_smoke(Vector2(241,250),Color(0.91,0.84,0.78,0.13))
			_birds()
			_fields()
			_wheat()
			_swallow()
		1:
			_smoke(Vector2(1118,223),Color(0.83,0.73,0.70,0.12))
			_reflections()
			_wharf()
			_ferry_life()
			_runoff()
		2:
			_bunting()
			_birds()
			_fair_lights()
			_market()
			_pass_by(false)
		3:
			_smoke(Vector2(321,334),Color(0.41,0.38,0.42,0.18))
			_cinders()
			_wall_watch()
			_checkpoint()
			_pass_by(true)
	draw_set_transform(Vector2.ZERO)


# Projection onto the silk, then attenuation of the lamp at the sill.
# Sampled from the same walk as the figure. No independent shadow timer.
func crossing_light() -> Vector3:
	if stop<2:
		return Vector3.ZERO
	var t := fposmod(visit_time,17.0)
	var fade := _pass_fade(t)
	var distance := 22.0+84.0*t
	if stop==2:
		return Vector3(distance*0.82-76.0,fade*(1.0-smoothstep(202.0,341.0,distance)),0)
	var gap := (distance-71.0)/209.0
	return Vector3(distance,0,fade*_torch_burn()*exp(-gap*gap))


func _torch_burn() -> float:
	return 0.9+0.07*sin(13.0*time)+0.03*sin(19.0*time)


func _pass_fade(t: float) -> float:
	return smoothstep(0.0,0.5,t)*(1.0-smoothstep(4.0,5.4,t))


func _pass_by(sentry: bool) -> void:
	# One pass on the apron outside the tent. The layer sits behind the
	# dealer's sleeve, so the torch must die away before the far cuff.
	var t := fposmod(visit_time,17.0)
	var role := GUARD if sentry else MEDIC
	if t>5.4 or not _cels.has(role):
		return
	var facing := -1.0 if sentry else 1.0
	var foot := Vector2(640.0+facing*(84.0*t-618.0),453)
	var unit := size/Vector2(1280,720)
	var anchor := project_point(foot,15.0)*unit
	var pixels := unit*_view.basis.x.length()*Vector2(facing,1)
	var stride := 84.0*t/85.0
	var bob := 1.9*cos(TAU*stride*2.0)
	var fade := _pass_fade(t)
	var scale_px := (144.0 if sentry else 136.0)/78.0
	# Keep the burning end above the nearer table candles in projection.
	var flame := Vector2(53+2.5*sin(TAU*stride),-170+bob)
	var burn := _torch_burn()
	draw_set_transform(anchor,0,pixels*Vector2(52,8))
	draw_circle(Vector2.ZERO,1.0,Color(0.10,0.06,0.08,0.48*fade))
	draw_set_transform(anchor,0,pixels)
	if sentry:
		# Shaft disappears behind the shield, on the off hand.
		var hand := Vector2(30,-67+bob)
		_dash(hand,flame,Color(0.17,0.09,0.08,fade),5.0)
		_dash(hand+Vector2(1,0),flame+Vector2(1,0),Color(0.8,0.39,0.15,fade),1.5)
		_glow(flame,93,Color(1,0.34,0.045,0.43*burn*fade))
	elif _sack!=null:
		draw_set_transform(anchor+Vector2(-25,-91+bob)*pixels,0.13+sin(TAU*stride)*0.04,pixels)
		draw_texture_rect(_sack,Rect2(-47,-28,78,60),false,Color(1.05,0.83,0.65,fade))
	var tone := Color(0.85+0.31*burn,0.88,0.84,fade) if sentry else Color(1.09,0.88,0.65,fade)
	draw_set_transform(anchor,0,pixels*scale_px)
	draw_texture(_pose(role,true,stride),Vector2(-48,-93),tone)
	if sentry:
		draw_set_transform(anchor+flame*pixels,0,pixels)
		_hand_torch(burn,fade)


func _hand_torch(burn: float, fade: float) -> void:
	var amber := Color(1,0.37,0.025,fade)
	var heart := Color(1,1,0.74,fade)
	_glow(Vector2(-22,18),61,Color(1,0.43,0.055,0.28*fade*burn))
	_glow(Vector2(0,-7),34,Color(1,0.45,0.04,0.60*fade*burn))
	for i in 4:
		var edge := Vector2(5.7-0.6*i,-1.6+0.2*i)
		var p := Vector2(-0.68*i,2.1*i)
		_dash(p-edge,p+edge,Color(0.73-0.13*i,0.28-0.05*i,0.07,fade),2.3)
	for i in 3:
		var phase := 14*time+2.1*i
		var x := 3.6*(i-1)
		var top := Vector2(x*2.0-7.0*breeze+4.0*sin(phase),(-29.0+9*absf(x/3.6)+3*sin(phase))*burn)
		var mid := Vector2(x-2.7*breeze+2*cos(phase),0.44*top.y)
		var root := Vector2(x,0)
		var a := mid-Vector2(3.3,0)
		var b := mid+Vector2(3.3,0)
		draw_primitive([a,top,b,root],[amber,Color(amber,0.38*fade),amber,heart],[])
		draw_primitive([root-Vector2(2,0),mid,root+Vector2(2,0)],[heart,amber,heart],[])
	for i in 7:
		var u := fposmod(time*1.48+0.383*i,1.0)
		var p := Vector2((24.0-9*breeze)*u+5*sin(time*6.2+i),-13-35*u)
		_dash(p,p+Vector2(-1,2.7),Color(amber,(1.0-u)*fade),1.37)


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
	draw_texture_rect_region(_pose(role,walk,cycle),Rect2(-48,-93,96,visible_rows),
		Rect2(0,0,96,visible_rows),LIGHT[stop]*light)


func _pose(role: String, walk: bool, cycle: float) -> Texture2D:
	var cells: Array[Texture2D] = _cels[role]["walk" if walk else "idle"]
	return cells[floori(fposmod(cycle,1.0)*cells.size()) % cells.size()]


func _convoy(t: float, mounted: bool) -> void:
	if t<0.0 or t>10.0 or _props.is_empty():
		return
	# The road curves towards the viewer. Its projected speed grows
	# in proportion to the team. Distance drives both contact and tread.
	var gate := stop==3
	var speed := 71.0 if mounted else 59.0
	var distance := t*speed
	var start := 0.54 if gate else 0.47
	var growth := 0.00125
	var scale_px := start+growth*distance
	var travel := distance*(start+scale_px)*0.5
	var x := (935.0 if gate else 868.0)+travel
	if x>1320.0:
		return
	var y := 324.0+0.231*travel+0.00048*travel*travel
	var tone := Color(1.18,0.99,0.83)
	if gate:
		y = 397+0.078*travel+0.00048*travel*travel
		var fire := exp(-pow((x-1070.0)/58.0,2.0))
		tone = Color(0.79+0.56*fire,0.77+0.27*fire,0.91, smoothstep(0.0,0.80,t))
	var unit := size/Vector2(1280,720)
	_team.horse(_ground_point(Vector2(x,y))*unit,unit*scale_px,distance,mounted,_props,tone)
	if not gate:
		var run := t*80.0
		var ahead := 0.68*run+18.0
		var foot := Vector2(868+ahead,327+0.219*ahead+0.00052*ahead*ahead)
		if foot.x<1220:
			_team.dog(_ground_point(foot)*unit,unit*(0.82+run*0.00085),run,Color(1.18,1.04,0.90))


func _fields() -> void:
	# The distant grain porter is knee-deep in the ears by the farmhouse.
	if not _props.is_empty() and age>=0.0 and age<15.0:
		var unit := size/Vector2(1280,720)
		var base := _ground_point(Vector2(386-23*age,315+0.72*sin(11.0*age)))
		draw_set_transform(base*unit,0.026*sin(5.5*age),Vector2(-1,1)*unit)
		var farmer: Texture2D = _props.farmer
		draw_texture_rect_region(farmer,Rect2(-10,-27,20,27),
			Rect2(Vector2.ZERO,farmer.get_size()*Vector2(1,0.68)),Color(1.24,1.05,0.87))
	_convoy(age,false)
	# The foot party follows the wain after the shafts have cleared.
	for i in range(2,-1,-1):
		var delay := age-8.4-i*1.36
		if delay<0 or delay>8.0:
			continue
		var u := delay/8.0
		var foot := Vector2(946,349).bezier_interpolate(Vector2(958,351),
			Vector2(1013,385),Vector2(1035,430),u)
		var opacity := smoothstep(0.0,0.14,u)*(1.0-smoothstep(0.84,1.0,u))
		var sun := 0.91+0.08*sin(0.078*foot.x+time)
		_actor([MEDIC,STANDARD,TRAPPER][i],foot,24.0+26.0*u,1,
			delay*0.76+0.28*i,true,Color(1.18,sun+0.13,sun,opacity))


func _wharf() -> void:
	# The quay rail crosses in front of the porters' shins.
	_actor(TRAPPER,Vector2(1128,341),28.0,-1,time*0.59,false,Color(1.17,1.04,0.95),9.0)
	var walk := fposmod(time,22.0)
	var x := 1244.0-20.5*walk
	var sill := 343.0-0.026*(x-956.0)
	var window := 0.5+0.5*cos((x-1080.0)*0.126)
	_actor(MEDIC,Vector2(x,sill),26.0,-1,walk*0.86,true,
		Color(1.01+0.40*window,1.02+0.21*window,1.0),8.0)


func _reflections() -> void:
	# Keep short, broken highlights below the boat and lit quay windows.
	# The water following the wharf is on its middle depth plane.
	for window: Vector2 in [Vector2(190,415),Vector2(1062,384),Vector2(1125,384)]:
		var left := window.x < CENTER.x
		for i in 11:
			var phase := i*3.72+window.x
			var life := fposmod(time*0.64+0.37*i+phase,1.0)
			var glint := sin(PI*life)
			var span := (2.0+3.5*absf(sin(phase)))*glint
			var point := window+Vector2(9.0*sin(phase+time)+4.0*sin(21.0*life),life*41.0)
			var base := project_point(point,18.0 if left else 36.0)
			_dash(base-Vector2(span,0),base+Vector2(span,0),
				Color(1.0,0.73,0.41,0.64*glint),1.15)
	# Raindrops break the two strips of open water, clear of the gunwale.
	if shower>0.0:
		for i in 22:
			var period := visit_time*(1.22+0.21*sin(i))+i*0.618
			var life := fposmod(period,1.0)
			var seed := floorf(period)*7.3+i*21.37
			var x := 147+48*sin(seed) if i%2==0 else 1142+34*sin(seed)
			var hit := project_point(Vector2(x,430+11*cos(seed*3.7)),18.0)
			var radius := 1.0+life*9.0
			var glint := Color(0.82,0.88,1.0,shower*0.69*(1.0-life))
			_dash(hit-Vector2(radius,0),hit+Vector2(0,radius*0.19),glint,1.1)
			_dash(hit+Vector2(0,radius*0.19),hit+Vector2(radius,0),glint,1.1)
			if life<0.27:
				_dash(hit,hit+Vector2(1.3,-4.0*sin(11.6*life)),glint,1.1)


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


func _burn(index: int, clock: float) -> float:
	var wick := smoothstep(0.6,1.34,visit_time-1.54*index)
	return wick*(0.95+0.065*sin(clock*9.3+index)+0.045*cos(clock*12.7-index))


func _fair_lights() -> void:
	# The far end is tied to the flagstaff. The three lanterns catch in
	# succession and stay lit when the stall reopens on the next passage.
	var unit := size/Vector2(1280,720)
	var first := _ground_point(Vector2(64,224))
	var last := _ground_point(Vector2(316,262))
	var previous := first
	for i in range(1,21):
		var u := i/20.0
		var point := first.lerp(last,u)+Vector2(0,(74+3*breeze)*u*(1-u))
		_dash(previous,point,Color("361e21"),1.85)
		previous = point
	for i in 3:
		var u := 0.4+0.21*i
		var hook := first.lerp(last,u)+Vector2(0,(74+3*breeze)*u*(1-u))
		var scale_px := (1.0-0.14*i)*_view.basis.x.length()
		var angle := 0.094*breeze+0.104*sin(time*(2.95+i*0.22)+i*1.6)
		draw_set_transform(hook*unit,angle,unit*scale_px)
		_fair_lantern(_burn(i,time))


func _fair_lantern(burn: float) -> void:
	var iron := Color("321d19")
	var brass := Color("966338").lerp(Color("f6aa45"),burn)
	var glass := Color("773924").lerp(Color("fc8c22"),burn)
	var heart := Color("ae6940").lerp(Color("fff5a4"),burn)
	_glow(Vector2(0,26),49,Color(1,0.45,0.08,0.34*burn))
	_dash(Vector2.ZERO,Vector2(0,13),iron,1.85)
	_dash(Vector2(-3,9),Vector2(3,9),brass,2.8)
	for side: float in [-1.0,1.0]:
		var a := Vector2(side*9.2,15)
		var b := Vector2(side*6.3,31)
		draw_primitive([a,b,Vector2(0,33),Vector2(0,17)],[iron,glass,heart,glass],[])
		draw_primitive([Vector2(0,10),Vector2(0,17),a,Vector2(side*2,10)],[brass,iron,iron,brass],[])
		_dash(a,b,iron,2.25)
		_dash(Vector2(0,17),a,brass,1.2)
		_dash(b,Vector2(0,33),iron,3.2)
		_dash(b*Vector2(0.4,1),Vector2(a.x*0.42,16.7),iron,1.1)
	_dash(Vector2(0,31),Vector2(0,21),heart,3.0)
	_dash(Vector2(-2,35),Vector2(2,35),brass,2.5)
	_glow(Vector2(0,25),15,Color(1.0,0.66,0.13,0.46*burn))


func _cinders() -> void:
	# The brazier sits behind the left hand and in front of the gate.
	# Reduce the rise before the dialogue line, even on the strongest gust.
	for i in 22:
		var phase := i*4.87
		var life := fposmod(time*(0.48+0.15*cos(phase))+i*0.618,1.0)
		var travel := 68.0+23.0*sin(phase)
		var x := 321.0+12.0*sin(phase)+life*(26.0+18.0*breeze+8.0*cos(phase+time*3.7))
		var tip := project_point(Vector2(x,345.0-travel*life),18.0)
		var light := sin(PI*life)*(0.76+0.24*sin(11.0*time+phase))
		draw_line(tip,tip+Vector2(-1.0-breeze,2.7-1.7*life),
			Color(1.0,0.52+0.31*light,0.16,light),1.35,true)


func _market() -> void:
	var unit := size/Vector2(1280,720)
	var close := smoothstep(5.2,7.0,age)*(1.0-smoothstep(15.0,17.8,age))
	# A departing customer turns towards the scales. Mirror all three
	# poses about the merchant's back, not the centre of each crop.
	var dip := maxf(0.0,1.0-absf(age-2.03)*4.0)+maxf(0.0,1.0-absf(age-3.85)*4.0)
	var counter := _ground_point(Vector2(231,363+dip*4.2+0.62*sin(2.4*time)+close*21))
	if _seller != null:
		var pose: Texture2D = _seller
		if not _props.is_empty() and age>=2.03 and age<5.6:
			pose = _props.food if age<3.85 else _props.gear
		var width := 114.0*pose.get_width()/pose.get_height()
		draw_set_transform(counter*unit,-0.012*sin(1.87*time),Vector2(-1,1)*unit)
		draw_texture_rect(pose,Rect2(0,0,width,114),false,Color(1.24,1.0,0.82))
	else:
		_actor(TRAPPER,Vector2(202,465),104.0,-1,time*0.69,false,Color.WHITE,39.0)
	if age>=0.0 and age<6.3:
		var arrival := smoothstep(0.0,2.15,age)
		var departure := smoothstep(3.94,6.3,age)
		var x := 52.0+76.0*(arrival-departure)
		var walking := age<2.15 or age>3.94
		_actor(MEDIC,Vector2(x,453),78,1 if age<3.94 else -1,
			age*0.78,walking,Color(1.0,0.91,0.88))
	# A striped blind drops under its own weight behind the outer rail.
	if close>0.0:
		_blind(close,unit)
	var walk := smoothstep(1.2,6.9,age)
	if age>=0 and age<7.0:
		_actor(TRAPPER,Vector2(1053+163*walk,464+5*walk),73,1,time*0.69,walk>0.0,Color(1.16,1.04,0.97))


# Use the very same strip of weathered canvas as the open canopy. The
# source points run along the painted seam in the 1280 x 720 panorama.
const SEAM := [Vector2(77,234),Vector2(115,249),Vector2(148,258),
	Vector2(181,265),Vector2(214,271),Vector2(243,274),Vector2(266,276)]


func _blind(drop: float, unit: Vector2) -> void:
	var sky := get_parent() as TextureRect
	if sky == null or sky.texture == null:
		return
	draw_set_transform(Vector2.ZERO,0,unit)
	var hem := PackedVector2Array()
	var last := Vector2.ZERO
	var last_uv := Vector2.ZERO
	var travel := Vector2(1.35,1.0)*drop*38.0/Vector2(1280,720)
	var dark := Color("5b4650")
	var amber := Color("daa46c")
	for i in SEAM.size():
		var p: Vector2 = SEAM[i]
		var uv := (p-Vector2(3,5))/Vector2(1280,720)
		var top := _ground_point(Vector2(p.x,118.0+0.88*p.y))
		var bow := 3.3*sin(i+time*1.77)+5.0*sin(i*0.55)
		var end := top+Vector2(1.6*breeze,116+bow)*drop
		if i>0:
			var mid := (last+top)*0.5
			var foot := (hem[i-1]+end)*0.5+Vector2(1,3)*drop
			var center := (last_uv+uv)*0.5
			draw_primitive([last,mid,foot,hem[i-1]],[dark,dark,amber,Color("865c44")],
				[last_uv,center,center-travel,last_uv-travel],sky.texture)
			draw_primitive([mid,top,end,foot],[dark,dark,Color("73524a"),amber],
				[center,uv,uv-travel,center-travel],sky.texture)
		last = top
		last_uv = uv
		hem.append(end)
	for i in range(1,hem.size()):
		var end := hem[i]
		var start := hem[i-1]
		var mid := (start+end)*0.5+Vector2(1,3)*drop
		_dash(start,mid,Color("361c18"),4.4)
		_dash(mid,end,Color("361c18"),4.4)
		_dash(start,mid,Color("b6753a"),1.4)
		_dash(mid,end,Color("d09954"),1.45)
		_dash(end,end+Vector2(0,3.8*drop),Color("b47736"),2.1)


func _checkpoint() -> void:
	# One stationary pair faces the road. Relief comes out of the arch
	# into the brazier's light and passes in front of the right guard.
	var fire := 0.78+0.14*sin(8.7*time)+0.08*sin(13.9*time)
	_actor(SPEAR,Vector2(967,397),41.0,1,time*0.61,false,Color(1.32,1.07,0.89))
	_actor(GUARD,Vector2(1020,396),47.0,-1,time*0.72+0.45,false,
		Color(1.0+0.86*fire,0.94+0.37*fire,0.89))
	_convoy(age-2.65,false)
	_convoy(age,true)
	for i in range(1,-1,-1):
		var delay := age-12.1-2.15*i
		if delay<0 or delay>8.0:
			continue
		var u := delay/8.0
		var foot := Vector2(985+196*u,397+28*u+62*u*u)
		var torch := fire*(1.0-smoothstep(0.0,67.0,absf(foot.x-1068.0)))
		_actor(STANDARD if i==0 else SPEAR,foot,35+38*u,1,
			delay*0.82+0.3*i,true,Color(1.29+0.76*torch,1.02+0.34*torch,0.93,smoothstep(0.0,0.08,u)*(1.0-smoothstep(0.90,1.0,u))))


# Left edges and heights of the painted stone in seated-view coordinates.
# Clip to each gap so the guard's belt is visible between the merlons.
const PARAPET := [Vector2(922,202),Vector2(939,212),Vector2(943,201),
	Vector2(954,211),Vector2(958,199),Vector2(975,209),Vector2(980,197),
	Vector2(1001,207),Vector2(1007,194),Vector2(1026,204),Vector2(1032,192),Vector2(1042,192)]


func _wall_watch() -> void:
	# Walk from tower to tower with a short lookout pause. The march and
	# bob both follow distance so the torch settles when the sentry stops.
	var t := fposmod(visit_time,19.0)-0.35
	if t<0.0 or t>9.0 or not _cels.has(GUARD):
		return
	var stride := t-clampf(t-2.75,0.0,1.9)
	var distance := stride*17.5
	var x := 1044.0-distance
	var y := 193.0+0.088*distance
	var fade := smoothstep(0.0,0.93,t)*(1.0-smoothstep(7.6,9.0,t))
	var walk := t<2.75 or t>4.65
	var unit := size/Vector2(1280,720)
	var foot := Vector2(x,y+15)
	var cel := _pose(GUARD,walk,stride if walk else t*0.6)
	var scale_px := 36.0/78.0
	draw_set_transform(project_point(foot,36.0)*unit,0,Vector2(-1,1)*unit*scale_px*_view.basis.x.length())
	for i in PARAPET.size()-1:
		var left := clampf(48+(x-PARAPET[i+1].x)/scale_px,0,96)
		var right := clampf(48+(x-PARAPET[i].x)/scale_px,0,96)
		if right>left:
			var rows: float = 93+(PARAPET[i].y-foot.y)/scale_px
			var region := Rect2(left,0,right-left,rows)
			draw_texture_rect_region(cel,Rect2(left-48,-93,right-left,rows),region,Color(1.05,0.94,1.09,fade))
	var lift := 4.7*smoothstep(2.54,3.75,t)*(1.0-smoothstep(4.1,5.07,t))
	var torch := project_point(Vector2(x-12,y-20-lift+sin(TAU*stride*2)),36.0)
	draw_set_transform(torch*unit,0,unit*_view.basis.x.length())
	var flicker := 0.87+0.08*sin(8.4*time)+0.05*cos(13.5*time)
	var light := flicker*fade
	_glow(Vector2(1,13),46.0,Color(1,0.39,0.04,0.28*light))
	_glow(Vector2(0,-4),19.0,Color(1,0.49,0.07,0.57*light))
	var wood := Color(0.18,0.093,0.05,fade)
	_dash(Vector2(6,16+lift),Vector2.ZERO,wood,2)
	_dash(Vector2(-1.9,0),Vector2(2.8,-1),wood,3.6)
	var tip := Vector2(-3.5*breeze+sin(18*time),-14*flicker)
	var tongue := Vector2(2*breeze,-5)
	var amber := Color(1,0.41,0.04,fade)
	var hot := Color(1,0.99,0.72,fade)
	draw_primitive([Vector2(-3,-3),tip,tongue+Vector2(2,0),Vector2(0,-1)],[amber,amber,amber,hot],[])
	draw_primitive([Vector2(-2,-2),tongue+Vector2(0,-3),Vector2(1,-2)],[hot,amber,hot],[])
	for i in 5:
		var f := fposmod(time*0.84+i*0.39,1.0)
		var ember := tip+Vector2((12*breeze+5*sin(i+time*5))*f,-15*f)
		_dash(ember,ember+Vector2(0.9,1.7),Color(amber,fade*(1-f)),1.0)


func _birds() -> void:
	# The flock flushes from the grain, banks in the gap by the farm,
	# then recedes over the ridge. Only distant birds pass over the fair.
	var flight := fposmod(visit_time,23.0 if stop==0 else 31.0)
	if flight>12.0:
		return
	for i in (7 if stop==0 else 4):
		var t := flight-0.44-i*0.19
		if t<0.0:
			continue
		var phase := i*2.41
		var turn := smoothstep(0.6,2.2,t) if stop==0 else 1.0
		var x := 271+42*cos(phase)-74*t+211*maxf(t-1.0,0.0)*smoothstep(0.8,2.8,t)
		if stop==2:
			x = t*136+32*sin(phase)
		if x>1310:
			continue
		var y := 181+15*sin(phase)+6*cos(t*2.2+phase)
		if stop==0:
			y += 144*exp(-1.46*t)+6*sin(phase+3.8*t)
		var far := smoothstep(1.2,5.8,t) if stop==0 else 1.0
		var at := project_point(Vector2(x,y),lerpf(26,105,far))
		var span := (1.0+0.12*cos(phase)-0.50*far)*_view.basis.x.length()
		var stroke := t*(20+sin(phase))+phase-5.6*maxf(t-1.4,0)
		var glide := smoothstep(0.3,0.8,sin(phase+t*2.43))*turn
		var body := Color("271d23").lerp(Color("503640"),far)
		body.a = smoothstep(0.0,0.19,t)
		var bank := (turn-0.5)*2.0
		var head := at+Vector2(6.5*bank,-1.0)*span
		_dash(at-Vector2(5*bank,-1)*span,head,body,3.1*span)
		_dash(head,head+Vector2(2.5*bank,0.7)*span,body,1.1*span)
		for side: float in [-1.0,1.0]:
			var reach := side*(1.0-0.37*absf(bank))
			var lift := lerpf(sin(stroke),0.08,glide)+side*0.38*sin(t*2.1+phase)
			var elbow := at+span*Vector2(8.0*reach,-2.4-5.7*lift)
			var tip := elbow+span*Vector2(8*reach-3*bank,1.5-6.3*lerpf(sin(stroke-0.88),0.2,glide))
			var edge := elbow+Vector2(-2.1*bank,2.8)*span
			draw_primitive([at,elbow,edge,at+Vector2(0,span*1.5)],[body,body,body,body],[])
			# Keep a four-point fan throughout the flock to stay in one batch.
			draw_primitive([elbow,tip,tip.lerp(edge,0.45)+Vector2(0,span),edge],[body,body,body,body],[])


func _swallow() -> void:
	# Dive and pull up in the right opening. The outer primaries lag the
	# shoulder and the tail scissors open when banking to climb.
	var u := (fposmod(visit_time,16.0)-1.05)/2.44
	if u<0.0 or u>1.0:
		return
	var pos := Vector2(1270-454*u,254+41*sin(PI*u)-18*u)
	var unit := size/Vector2(1280,720)
	var span := (0.78+0.51*sin(PI*u))*_view.basis.x.length()
	draw_set_transform(project_point(pos,14.8)*unit,-0.40*cos(PI*u)+0.04,unit*span)
	var ink := Color("191524")
	var blue := Color("383547")
	var tail := 3.4+5.7*smoothstep(0.38,0.87,u)
	var beat := u*TAU*10
	var flight := 1.0-smoothstep(0.21,0.43,u)+smoothstep(0.56,0.68,u)
	for side: float in [-1.0,1.0]:
		var elbow := Vector2(1.1+4.5*side,-3-10*sin(beat)*flight+7.2*side)
		var tip := elbow+Vector2(14.0+3.2*side,13*side-14*sin(beat-0.78)*flight)
		var edge := elbow+Vector2(7.3,1.0)
		draw_primitive([Vector2(-5,-1),elbow,edge,Vector2(7,2)],[ink,blue,ink,ink],[])
		draw_primitive([elbow,tip,edge],[blue,ink,ink],[])
		draw_primitive([Vector2(5,1),Vector2(28,tail*side),Vector2(12,1)],[blue,ink,ink],[])
	draw_primitive([Vector2(-12,0),Vector2(-5,-4),Vector2(15,1),Vector2(-3,4)],[ink,blue,ink,ink],[])
	draw_primitive([Vector2(-10,1),Vector2(10,1),Vector2(-3,4.4)],[Color("c57948"),Color("8d7467"),Color("f7da9e")],[])
	draw_circle(Vector2(-8,-1),3.5,ink)
	_dash(Vector2(-11,0),Vector2(-7,2.5),Color("a54c30"),2.2)
	_dash(Vector2(-10,-1),Vector2(-15,0),ink,1.5)


func _wheat() -> void:
	# Alternating spikelets on a curved stem. Each loose ear spins around
	# its weighted head, while the lighter straw trails the gust.
	var unit := size/Vector2(1280,720)
	for i in 5:
		var seed := 2.38*i
		var u := fposmod(visit_time/(4.6+0.6*sin(seed))+0.39*i,1.0)
		var x := (140.0 if i%2==0 else 1010.0)+135*u+28*sin(seed+u*8)+23*breeze
		var y := 135+295*u+24*sin(seed+11*u)
		var roll := seed+u*(8.8+3*cos(seed))+0.81*breeze
		var span := (0.81+0.26*cos(seed))*_view.basis.x.length()
		draw_set_transform(project_point(Vector2(x,y),13.8)*unit,roll,unit*span)
		var alpha := smoothstep(0.0,0.18,u)*(1.0-smoothstep(0.82,1.0,u))
		var straw := Color(0.89,0.64,0.29,alpha)
		var light := Color(1,0.84,0.46,alpha)
		_dash(Vector2(-17,2),Vector2(-5,0),straw,1.1)
		_dash(Vector2(-5,0),Vector2(14,0),light,1.2)
		for j in 9:
			var side := -1.0 if j%2==0 else 1.0
			var root := Vector2(-5.0+1.54*j,0)
			var ear := root+Vector2(4.6,side*(2.8-0.13*j))
			var h := root.lerp(ear,0.44)
			draw_primitive([root,h+Vector2(0,1.44),ear,h-Vector2(0,1.44)],
				[Color(0.51,0.27,0.09,alpha),straw,light,light],[])
			_dash(ear,ear+Vector2(5.7,side*1.78),light,0.76)


func _smoke(origin: Vector2, tone: Color) -> void:
	origin = project_point(origin,18.0 if stop==3 else 36.0)
	for i in 23:
		var u := fmod(time*0.10+i/23.0,1.0)
		var p := origin+Vector2(u*(43+11*breeze+9*sin(15*u+time)), -u*96)
		_glow(p,3.5+18*u,Color(tone,tone.a*1.56*(1-u)))


func _atmosphere() -> void:
	var power := 0.92+0.05*sin(time*6.8)+0.03*cos(time*14.7)
	var halo := project_point(Vector2(141+sin(_lamp)*115,207),13.32)
	_glow(halo,70.0,Color(1,0.52,0.13,(0.11+0.068*stop)*power))
	if stop==0 or stop==3:
		_windborne()
	for i in 67:
		var a := float(i)
		var x := fposmod(a*117.2+time*7.3+7*breeze+9*sin(time+a),1280)
		var y := 172+fposmod(a*47.2-time*3.8+11*sin(1.34*time+a),329)
		var glow := (0.24+0.17*sin(a+time*1.31))*power
		_glow(project_point(Vector2(x,y),14.0),0.84+0.63*absf(sin(a*3.41)),Color(1,0.82,0.53,glow*1.3*(1.0-shower)))


func _runoff() -> void:
	# Release from low scallops behind the braid, then accelerate under
	# gravity. Keep the short trails in the openings, away from the dealer.
	if shower<=0.0:
		return
	draw_set_transform(Vector2.ZERO,0,size/Vector2(1280,720))
	for i in 16:
		var root: Vector2 = [Vector2(215,151),Vector2(375,138),Vector2(903,138),Vector2(1066,150)][i%4]
		var fall := fposmod(visit_time+i*0.261,0.84+0.08*sin(3.21*i))
		var distance := 545.0*fall*fall
		var p := root+Vector2(8.0*sin(4.8*i)-43.0*fall*fall,distance)
		var tip := project_point(p,12.94)
		var fade := shower*(1.0-smoothstep(184.0,275.0,distance))
		_dash(tip,tip+Vector2(1.2*fall,-1.6-17*fall),Color(0.72,0.86,1,0.54*fade),1.38)
		_dash(tip,tip+Vector2(0,-2.7),Color(0.97,0.99,1,0.86*fade),2.1)
	# At the two low corners the runoff breaks into beads. Each bead
	# starts its own short crown on contact with the water, not a timer.
	for corner in 2:
		var lip := Vector2(181 if corner==0 else 1161,148)
		for i in 13:
			var seed := 2.37*i+4.13*corner
			var fall := fposmod(visit_time+0.082*i+0.03*sin(seed)+0.2*corner,1.066)
			var duration := 0.715+0.011*cos(seed)
			var u := minf(fall/duration,1.0)
			var drift := 28.0*breeze+6.0*cos(seed*4.1)
			var p := lip+Vector2(2.8*sin(seed)+drift*u*u,545.0*duration*duration*u*u)
			var at := project_point(p,12.94)
			var pulse := (0.76+0.24*cos(seed))*shower
			if fall<duration:
				var tail := Vector2(-drift/278.0,-1.0)*(4.0+31.0*u)
				_dash(at,at+tail,Color(0.49,0.71,0.84,0.45*pulse),2.3+1.2*(1.0-u))
				_dash(at,at+tail*0.57,Color(0.91,0.96,1,0.86*pulse),1.38)
				_dash(at,at+Vector2(0,-2),Color(1,1,1,pulse),2.8)
				continue
			var life := (fall-duration)/0.315
			if life>=1.0:
				continue
			var water := Color(0.87,0.95,1.0,pulse*(1.0-life))
			var rim := Vector2(2+life*16.0,0)
			_dash(at-rim,at+rim,water,1.48)
			for side: float in [-1.0,1.0]:
				var arc := 14.0+9.0*sin(seed*side)
				var speed := side*(19.0+9.0*cos(seed))+4.0*breeze
				var drop := at+Vector2(life*speed,-4.0*arc*life*(1.0-life))
				var trail := Vector2(speed,4.0*arc*(2.0*life-1.0))
				_dash(drop,drop-trail*0.097,water,1.78)


func _windborne() -> void:
	# Chaff tumbles down through the openings. Ash rises on the updraft
	# from the two braziers. Both remain behind the table and its HUD.
	var ash := stop==3
	for i in 32:
		var seed := 4.67*i
		var u := fposmod(visit_time*(0.18+0.05*sin(seed))+0.386*i,1.0)
		var x := 175.0+935.0*(i%2)+80.0*sin(seed)+62.0*(u-0.5)
		x += 17.0*sin(10*u+seed)+14*breeze
		var y := (390.0-252*u if ash else 150.0+256*u)+14.0*cos(14*u+seed)
		var point := project_point(Vector2(x,y),12.7)
		var angle := seed+u*(12+6*cos(seed))
		var shaft := Vector2.from_angle(angle)*(2.4+1.7*sin(seed+u*12))
		var alpha := sin(PI*u)*(0.62+0.32*cos(angle))
		var color := Color("bea69a") if ash else Color("ffd382")
		if ash and i%3==0:
			color = Color("ff8635")
		_dash(point-shaft,point+shaft,Color(color,alpha),1.3+0.84*cos(angle))


# A ferryman leaves the wharf by lantern light. The water is still visible
# under the pier in the gap between the folio and the curtain.
func _ferry_life() -> void:
	var unit := size / Vector2(1280,720)
	draw_set_transform(Vector2.ZERO,0,unit)
	_lift_off(unit)
	draw_set_transform(Vector2.ZERO,0,unit)
	if age<0.0 or age>12.0 or _props.is_empty():
		return
	var phase := TAU*age/1.92
	# Boat advances left fastest on the drive. The blade is moving aft
	# relative to the hull at that point in the stroke.
	var pos := Vector2(1233.0-32.0*age+2.25*cos(phase),406.0+0.65*age)
	var bob := 1.15*sin(2.05*age)+0.61*sin(phase-0.62)
	var rock := 0.016*cos(phase)+0.009*sin(1.97*age)
	var pixel := project_point(pos,36.0/(1.0+smoothstep(376.0,484.0,pos.y)))
	var zoom := (1.0+age*0.004)*_view.basis.x.length()
	var root := pixel+Vector2(0,bob)
	var intensity := 0.91+0.055*sin(time*12.14)+0.035*cos(16.68*time)
	var lamp := root+Vector2(-42,-30).rotated(rock)*zoom
	draw_set_transform(pixel*unit,0,unit*Vector2(60,4.6))
	draw_circle(Vector2.ZERO,1.07,Color(0.035,0.078,0.10,0.58))
	draw_set_transform(Vector2.ZERO,0,unit)
	# Broken reflected light, warped by the wake instead of a solid ellipse.
	for n in 19:
		var r := float(n)
		var q := Vector2(lamp.x+2.7*sin(r*7.1+time*2.8)+0.23*r*cos(phase+r),pixel.y+1.6*r+1.0)
		var span := 1.5+4.2*pow(absf(sin(r*12.7+phase)),3.0)
		_dash(q-Vector2(span,0),q+Vector2(span,0),Color(1.0,0.63,0.23,0.88*intensity*(1-r/19.0)),1.3)
	for n in 23:
		var u := fposmod(age*0.64+n*0.618,1.0)
		var origin := pixel+Vector2(49.0+u*83.0,0.24*n-1.5+4.0*sin(n*6.9+age)*u)
		var reflect := Color(0.86,0.82,0.68,0.52*(1.0-u)*sin(PI*u))
		_dash(origin,origin+Vector2(6+3*sin(n*2.1),0.8),reflect,1.14)
	# Rear gunwale, boatman, oarlock and near planking are separate layers.
	draw_set_transform(root*unit,rock,unit*zoom)
	var bounds := Rect2(-61,-21.4,122,23.7)
	draw_texture_rect(_props.boat,bounds,false,Color(0.72,0.69,0.82))
	var grip := _scull(phase)
	_lantern(intensity)
	draw_texture_rect(_props.hull_front,bounds,false,Color(0.80,0.71,0.74))
	draw_line(Vector2(-53,-4),Vector2(-6,-3),Color(0.90,0.48,0.16,0.31),1.3,true)
	var pin := Vector2(7,-9.4)
	var stroke := pin-grip
	var tip := pin+1.70*stroke
	var shaft := stroke.normalized()
	var cross := Vector2(-shaft.y,shaft.x)
	var blade := lerpf(0.85,2.1,smoothstep(-0.55,0.58,sin(phase)))
	draw_line(grip-shaft*1.9,tip,Color("281a17"),2.6,true)
	draw_line(grip,tip,Color("a16c45"),1.3,true)
	draw_colored_polygon([tip-shaft*8.2,tip-cross*blade,tip+shaft*2.5,tip+cross*blade],Color("603826"))
	draw_line(tip-shaft*7.9,tip+cross*blade,Color("ca9354"),0.8,true)
	draw_circle(pin,1.77,Color("c89258"))
	draw_set_transform(Vector2.ZERO,0,unit)
	var impact := root+tip.rotated(rock)*zoom
	var wet := smoothstep(1.8,8.5,impact.y-pixel.y)
	for n in 7:
		var f := fposmod(phase*0.84+n*0.313,1.0)
		var drop := impact+Vector2((n-2)*2.1*f,-0.65-14*f*(1-f))
		_dash(drop,drop+Vector2(0.64,0.72),Color(1.0,0.92,0.74,wet*(1-f)*0.83),1.0)
	for n in 3:
		var radius := 3.0+fposmod(phase*0.83+n*0.333,1.0)*8.7
		draw_set_transform((impact+Vector2(2,n*0.8))*unit,0,unit*Vector2(1,0.22))
		draw_arc(Vector2.ZERO,radius,0.22,3.4,12,Color(0.79,0.83,0.81,wet*0.70),2.7,true)
	draw_set_transform(Vector2.ZERO,0,unit)
	for n in 14:
		var u := fposmod(n*0.37+age*1.4,1.0)
		var dot := root+Vector2(-59.5+u*33,-5.6*pow(1-u,2)+0.9*sin(n*3.1)+0.9)
		_dash(dot,dot+Vector2(2.9,0.8),Color(0.76,0.82,0.83,0.64*(1-u)),1.18)
	_glow(lamp,19.0,Color(1,0.51,0.087,0.55*intensity))


func _lantern(light: float) -> void:
	draw_line(Vector2(-47,-14),Vector2(-47,-36),Color("39231e"),1.8,true)
	draw_line(Vector2(-47,-36),Vector2(-42,-36),Color("805031"),1.45,true)
	draw_line(Vector2(-42,-36),Vector2(-42,-31),Color("2c1814"),1.0,true)
	draw_rect(Rect2(-45.0,-34.0,6,8),Color("321916"))
	draw_rect(Rect2(-44,-33,4.0,5.4),Color(1.0,0.73*light,0.28))
	draw_line(Vector2(-42.0,-32),Vector2(-42.0,-28),Color(1.0,0.96,0.71),1.7,true)
	draw_line(Vector2(-46,-34),Vector2(-38,-34),Color("c58241"),1.2,true)


# Articulated, textured limbs pivot about the hips, shoulder and elbow.
# Rig coordinates are in source pixels. The seat stays fixed in the hull.
func _cut(tex: Texture2D, contour: PackedVector2Array, source: Vector2,
		target: Vector2, scale_factor: float, angle: float, light: Color) -> void:
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for p in contour:
		points.append(target+(p-source).rotated(angle)*scale_factor)
		uv.append(p/tex.get_size())
	draw_polygon(points,[light],uv,tex)


func _scull(phase: float) -> Vector2:
	var reach := cos(phase)
	var lean := 0.26*cos(phase+0.18)-0.12
	var hip := Vector2(-13.8,-17.4)
	var pin := Vector2(7,-9.4)
	var grip := pin+Vector2(8.0*reach,-9.1-3.6*sin(phase))
	var tone := Color(0.98,0.86,0.85)
	var body: Texture2D = _props.rower_0
	_cut(_props.rower_1,[Vector2(0,221),Vector2(193,221),Vector2(296,276),Vector2(346,473),Vector2(0,458)],
		Vector2(117,228),hip,0.102,0.0,tone)
	_cut(body,[Vector2(0,0),Vector2(244,0),Vector2(244,101),Vector2(193,112),Vector2(176,199),Vector2(180,242),Vector2(0,248)],
		Vector2(112,224),hip,0.116,lean,tone)
	var shoulder := hip+Vector2(23,-99).rotated(lean)*0.116
	var delta := grip-shoulder
	var a := 10.7
	var b := 14.3
	var inner := acos(clampf((a*a+delta.length_squared()-b*b)/(2.0*a*delta.length()),-1,1))
	var elbow := shoulder+Vector2.RIGHT.rotated(delta.angle()+inner)*a
	_cut(body,[Vector2(107,93),Vector2(159,90),Vector2(228,157),Vector2(213,210),Vector2(145,182),Vector2(100,153)],
		Vector2(135,125),shoulder,a/87.0,(elbow-shoulder).angle()-0.63,tone)
	_cut(body,[Vector2(193,144),Vector2(297,150),Vector2(318,147),Vector2(358,157),Vector2(355,187),Vector2(320,203),Vector2(190,207)],
		Vector2(202,177),elbow,(elbow.distance_to(grip))/133.0,(grip-elbow).angle(),tone)
	return grip


# The skiff flushes three gulls off the far rail. Rear wing, body and
# near wing turn separately. Offset their takeoff, not the whole animation.
func _lift_off(unit: Vector2) -> void:
	for n: int in [1,2,0]:
		var elapsed := age-(1.55+0.34*n)
		if elapsed>9.6:
			continue
		var u := clampf(elapsed/9.6,0.0,1.0)
		var start := Vector2(1065+n*26,329-n*0.68)
		# Sprint along the rail, climb behind the shoulder, then cross the
		# left opening well above the lettering.
		var x := start.x-1290.0*(u*0.46+0.54*u*u)
		var climb := 111.0*(1.0-exp(-5.8*u))+45.0*smoothstep(0.26,0.50,u)
		var y := start.y-climb+sin(TAU*u*2.1+1.7*n)*7.0*smoothstep(0.03,0.45,u)
		var lift := smoothstep(0.0,0.32,elapsed)
		var flap := 19.5*elapsed-5.4*maxf(0.0,elapsed-1.0)+2.24*n
		var glide := smoothstep(0.0,0.56,sin(elapsed*2.74))*smoothstep(0.8,1.6,elapsed)
		var span := (0.82+lift*(0.50+0.29*sin(u*PI)+0.086*n))*_view.basis.x.length()
		var base := project_point(Vector2(x,y),36.0)
		draw_set_transform(base*unit,lift*(0.12+0.26*exp(-9*u)-0.105*sin(27*u)),unit*span)
		if lift<0.01:
			draw_line(Vector2(-0.9,0),Vector2(-0.9,-2.1),Color("583727"),0.85,true)
		var bank := (0.66*sin(u*15.1+n*0.4)+0.26)*lift
		_wing(-1.0,flap,bank,lift,glide)
		_dash(Vector2(-3,-2.6),Vector2(6,-2.4),Color("625352"),2.4)
		_dash(Vector2(-4,-3.4),Vector2(5.5,-3.0),Color("eacda6"),1.5)
		draw_circle(Vector2(-3.6,-3.6),1.58,Color("f5d8ae"),true,-1,true)
		draw_line(Vector2(-4.5,-3.8),Vector2(-6.7,-3.4),Color("a95a32"),0.97,true)
		_wing(1.0,flap,bank,lift,glide)


func _wing(side: float,flap: float,bank: float,lift: float,glide: float) -> void:
	if lift<=0.0:
		return
	var spread := lerpf(sin(flap),0.24,glide)
	var wrist := lerpf(sin(flap-0.85),0.04,glide)
	var base := Vector2(-1.7,-3.0)
	var bend := base+Vector2(1.9+side*3,-(5.3*spread+1.6+2.2*bank*side))*lift
	var tip := bend+Vector2(3.1+side*3.1,-(5.7*wrist+1.5*side*bank-0.52))*lift
	var color := Color("77605b") if side<0 else Color("f2d4b0").darkened(0.23*(1-spread))
	var elbow := bend+Vector2(2.1,0.9)*lift
	draw_primitive([base,bend,elbow,base+Vector2(4.35,0.2)], [color,color,color,color],[])
	var dark := Color("443b40")
	draw_primitive([bend,tip,elbow],[color,dark,color],[])
	draw_line(bend.lerp(tip,0.51),tip,dark,0.95,true)
