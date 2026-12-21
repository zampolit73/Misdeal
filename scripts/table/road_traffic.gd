extends Control
## Distant actors are drawn behind the meshes. All trajectories are sampled
## from the presentation clock, so re-entering a deal never spawns a queue.
const INK := Color("402827")
const OAK := Color("77432a")
const CLOAK := Color("893729")
const WHEAT := Color("d29a57")
const IRON := Color("636171")
var stop := 0
var time := 0.0
var breeze := 0.0
const FOCAL := 360.0 / tan(PI / 8.0)
const CENTER := Vector2(640,360)
var _view := Transform3D.IDENTITY
var _frame := -1
var _lamp := 0.0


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
	var t := fmod(time,64.0)
	match stop:
		0:
			_smoke(Vector2(241,250),Color(0.91,0.84,0.78,0.13))
			if t<14.0:
				_road(t/14.0,0)
			elif t>23.0 and t<34.0:
				_road((t-23.0)/11.0,1)
			elif t>46.0 and t<53.0:
				_road((t-46.0)/7.0,2)
		1:
			_smoke(Vector2(1130,193),Color(0.83,0.73,0.70,0.14))
			for i in 2:
				var u := fmod(time*0.042+0.18+i*0.36,1.0)
				_pose(Vector2(915+270*u,330+18*u),0.48,1)
				_walker(time*6+i*2,i==1,CLOAK if i==1 else OAK)
		2:
			for i in 6:
				var u := fmod(time*0.042+0.16*i,1.0)
				var x := lerpf(102,434,u) if i%2 else lerpf(1161,828,u)
				_pose(Vector2(x,434-67*u+7*sin(i)),1.03-0.41*u,1 if i%2 else -1)
				_walker(6.0*time+i,i==3,[OAK,IRON,CLOAK][i%3])
		3:
			_smoke(Vector2(321,333),Color(0.41,0.38,0.42,0.22))
			for i in 4:
				var patrol := sin(0.56*time+1.54*i)
				_pose(Vector2(971+31*i+13*patrol,351+10*i+3*sin(i)),0.86+0.098*i,1 if i<2 else -1)
				_walker(patrol*6,true,Color("4c2720"))
	draw_set_transform(Vector2.ZERO)


func _ground_point(p: Vector2) -> Vector2:
	var distance := 36.0
	if stop==0:
		distance = 36.0/(1.0+smoothstep(300.0,392.0,p.y))
	elif stop==2:
		var awning := maxf(1.0-smoothstep(398.0,610.0,p.x),smoothstep(1000.0,1133.0,p.x))
		distance = 36.0/(1.0+maxf(awning,smoothstep(407.0,490.0,p.y)))
	return project_point(p,distance)


func _pose(p: Vector2, s: float, facing: int) -> void:
	var unit := size/Vector2(1280,720)
	draw_set_transform(_ground_point(p)*unit,0,Vector2(s*facing,s)*unit)
	draw_line(Vector2(-12,0),Vector2(11,1),Color(0.09,0.04,0.08,0.52),3.5,true)


func _road(u: float, actor: int) -> void:
	var path := Vector2(962,393).bezier_interpolate(Vector2(1069,357),Vector2(960,339),Vector2(923,330),u)
	var s := (1.0-smoothstep(0.87,1.0,u))*(0.88-0.57*u)
	if s<0.05:
		return
	for i in 4:
		var a := float(i)
		draw_circle(_ground_point(path)-Vector2(13+a*3,5+4*sin(2*time+a)),s*(6+a),Color(0.84,0.63,0.43,0.09))
	_pose(path,s,-1)
	if actor==1:
		_walker(time*7,false,OAK)
		_pose(path+Vector2(12,-1)*s,s*0.94,-1)
		_walker(time*7+2,false,CLOAK)
	else:
		if actor==0:
			_wagon()
		_horse(actor==2)


func _walker(phase: float, guard: bool, coat: Color) -> void:
	var step := sin(phase)
	if guard:
		_sentry(step,cos(phase))
		return
	var hip := Vector2(0,-12-absf(step))
	for side: int in [-1,1]:
		var ankle := Vector2(side*5*step,-1-maxf(0,side*cos(phase))*3)
		draw_line(hip,ankle,INK,3,true)
		draw_line(ankle,ankle+Vector2(2,0),INK,2,true)
		draw_line(hip+Vector2(0,-9),hip+Vector2(-side*step*5,0),INK,3,true)
	draw_line(hip+Vector2(0,2),hip+Vector2(0,-11),INK,10,true)
	draw_line(hip+Vector2(1,1),hip+Vector2(1,-10),coat,7,true)
	draw_line(hip+Vector2(-4,-3),hip+Vector2(4,-3),INK,2)
	draw_circle(hip+Vector2(1,-15),4.2,INK)
	draw_circle(hip+Vector2(2,-15),2.9,Color("c48752"))
	draw_line(hip+Vector2(-3,-17),hip+Vector2(4,-17),OAK,4,true)


func _sentry(step: float, stride: float) -> void:
	# Pikes, kettle hats and a shaded kite shield at a 30 px body height.
	var y := -13.0-1.4*absf(step)
	var near := Color("251922")
	var iron := Color("4f4142")
	var copper := Color("b37a48")
	draw_line(Vector2(-11,1),Vector2(10,1),Color(0.12,0.06,0.09,0.39),3,true)
	for side in [-1,1]:
		var toe := Vector2(side*(2+step*3.8),-1.0-maxf(0,side*stride)*2.1)
		var knee := Vector2(1.5+toe.x*0.7,-6.8)
		draw_line(Vector2(side*2,y),knee,near,4.1,true)
		draw_line(knee,toe,near,3.2,true)
		draw_line(toe,toe+Vector2(2,0),near,2.1,true)
	var tip := Vector2(11.0+1.5*step,y-29)
	draw_line(Vector2(7,-1),tip,Color("34211a"),1.6,true)
	draw_colored_polygon(PackedVector2Array([tip+Vector2(-1.6,2),tip+Vector2(0.6,-5),tip+Vector2(1.5,2)]),iron)
	draw_line(tip+Vector2(0.5,-5),tip+Vector2(1.2,1),copper,0.74,true)
	draw_colored_polygon(PackedVector2Array([Vector2(-6,y-10),Vector2(-1,y-12),Vector2(6,y-9),
		Vector2(5,y),Vector2(7,y+5),Vector2(-8+1.5*step,y+5)]),near)
	draw_line(Vector2(4,y-8),Vector2(8,y-4),iron,4,true)
	draw_line(Vector2(5,y-7),Vector2(9,y-4),copper,0.8,true)
	draw_circle(Vector2(0,y-14),3.8,near)
	draw_line(Vector2(2,y-15),Vector2(2,y-12),Color("926045"),1.9,true)
	draw_arc(Vector2(0,y-15),3,PI,TAU,6,iron,2.2,true)
	draw_line(Vector2(-4.7,y-15),Vector2(5,y-15.6),near,1.8,true)
	draw_line(Vector2(1.0,y-18),Vector2(3.5,y-16),copper,0.88,true)
	var rim := PackedVector2Array([Vector2(-8,y-7),Vector2(-3,y-10),Vector2(2,y-8),
		Vector2(1,y+0.5),Vector2(-2,y+4),Vector2(-7,y+0.5),Vector2(-8,y-7)])
	draw_colored_polygon(rim,Color("452425"))
	draw_polyline(rim,Color("20161c"),1.4,true)
	draw_line(rim[1],rim[2],copper,0.8,true)
	draw_line(rim[2],rim[3],Color("815136"),0.7,true)
	draw_circle(Vector2(-3,y-4),1.6,near)
	draw_circle(Vector2(-2.6,y-4.4),0.83,copper)


func _horse(rider: bool) -> void:
	var phase := time*(9.0 if rider else 5.4)
	var saddle := Vector2(0,-22+1.4*sin(2*phase))
	for i in 4:
		var cycle := phase+i*PI+0.64*floorf(i/2.0)
		var hip := saddle+Vector2(-10 if i<2 else 10,2)
		var toe := Vector2(hip.x+6*sin(cycle),-1.0-5.0*maxf(0.0,cos(cycle)))
		var knee := hip.lerp(toe,0.51)+Vector2(-3 if i<2 else 3,-1)
		draw_line(hip,knee,INK,4,true)
		draw_line(knee,toe,INK,2.6,true)
	var poll := saddle+Vector2(16,-13+1.2*cos(phase))
	draw_line(saddle+Vector2(-14,0),saddle+Vector2(12,0),INK,16,true)
	draw_line(saddle+Vector2(8,1),poll,INK,10,true)
	draw_line(poll,poll+Vector2(10,7),INK,7,true)
	draw_line(poll,poll+Vector2(8,5),OAK,4,true)
	draw_line(saddle+Vector2(-11,-2),saddle+Vector2(-19,-2),INK,6,true)
	draw_line(saddle+Vector2(-18,-2),saddle+Vector2(-24+3*sin(phase),13),INK,3.5,true)
	draw_line(saddle+Vector2(-10,-2),saddle+Vector2(9,-2),OAK,9,true)
	draw_line(saddle+Vector2(-5,-8),saddle+Vector2(-5,4),WHEAT,2.5,true)
	if rider:
		draw_line(saddle+Vector2(-2,-6),saddle+Vector2(2,-21),CLOAK,10,true)
		draw_circle(saddle+Vector2(2,-25),4.7,INK)
		draw_line(saddle+Vector2(0,-16),poll+Vector2(-7,4),INK,3.4,true)
		draw_line(saddle+Vector2(0,-7),saddle+Vector2(6,7),INK,4,true)


func _wagon() -> void:
	var hub := Vector2(-47,-11)
	draw_line(hub+Vector2(5,-3),Vector2(6,-17),OAK,3.2,true)
	draw_rect(Rect2(-70,-29,45,17),INK)
	for i in 4:
		var p := Vector2(-64+11*i,-31-3*sin(i))
		draw_circle(p,6.8,OAK)
		draw_circle(p+Vector2(1,-1),5.6,WHEAT)
	for i in 3:
		draw_line(Vector2(-70,-27+5*i),Vector2(-25,-27+5*i),OAK,3)
	for x in [-66,-30]:
		draw_line(Vector2(x,-30),Vector2(x,-12),INK,2)
	for i in 5:
		var spoke := Vector2.from_angle(time*1.88+PI*i/5.0)*10
		draw_line(hub-spoke,hub+spoke,INK,1.35,true)
	draw_arc(hub,10.4,0,TAU,16,INK,3,true)
	draw_circle(hub,3,WHEAT)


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
	var power := 0.84+0.16*sin(time*0.64)
	var halo := project_point(Vector2(141+_lamp*115,207),13.32)
	for i in 12:
		draw_circle(halo,52-i*3.1,Color(1,0.56,0.15,(0.013+0.004*stop)*power))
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
