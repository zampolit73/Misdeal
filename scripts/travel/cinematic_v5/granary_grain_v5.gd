extends Node2D
## Local, seekable grain spill. All times relative to the committed fair action;
## no process loop, timers, global RNG, or new gameplay/animation events.
const REVEAL := preload("res://shaders/travel_granary_grain.gdshader")
const AIR_EMIT := 1.42
const FLOOR_START := 0.48
const FLOOR_SETTLE := 2.18
const FLOOR_PATH := [Vector2(550,505), Vector2(575,501), Vector2(606,506),
	Vector2(632,523), Vector2(669,547), Vector2(704,573)]
# Small ochre kernels, not sparkles: shades sampled to match the source grain.
const COLORS := [Color(0.62,0.43,0.23),Color(0.76,0.55,0.30),
	Color(0.84,0.64,0.38),Color(0.55,0.38,0.21),Color(0.90,0.73,0.47)]
var kernel := PackedVector2Array([Vector2(-1.5,-0.25),Vector2(-0.8,-0.8),
	Vector2(0.8,-0.65),Vector2(1.5,0.1),Vector2(0.6,0.75),Vector2(-0.8,0.5)])
var floor_material: ShaderMaterial
var floor_progress := 0.0
var airborne: Array[Dictionary] = []
var rolling: Array[Dictionary] = []
var settled_connector: Array[Dictionary] = []

func build(floor_layer: Sprite2D) -> void:
	floor_material=ShaderMaterial.new()
	floor_material.shader=REVEAL
	floor_layer.material=floor_material
	# The painted final trail remains the source of truth.
	seek(-1.0)

func _unit(i: int, salt: int) -> float:
	# Stable, local hash, independent of frame order and the run RNG.
	return fposmod(sin(float(i*173+salt*971+37)*0.1379)*43758.5453,1.0)

func _floor_at(u: float) -> Vector2:
	var portion := clampf(u,0.0,1.0)*float(FLOOR_PATH.size()-1)
	var k := mini(int(portion),FLOOR_PATH.size()-2)
	return FLOOR_PATH[k].lerp(FLOOR_PATH[k+1],portion-float(k))

func seek(age: float) -> void:
	airborne.clear()
	rolling.clear()
	settled_connector.clear()
	floor_progress=smoothstep(FLOOR_START,FLOOR_SETTLE,age)
	floor_material.set_shader_parameter("progress",floor_progress)
	visible=age>=0.0
	# A few grounded kernels bridge the counter-side gap to the authored
	# trail. They accumulate once and remain through the departure.
	if age>=FLOOR_START:
		for i in 38:
			var u := _unit(i,21)
			var arrival := FLOOR_START+0.10+u*0.32+_unit(i,22)*0.23
			if age<arrival: continue
			var p := Vector2(551.0+u*24.0,505.0-u*4.0+(_unit(i,23)-0.5)*8.0)
			settled_connector.append({"p":p,"angle":_unit(i,24)*TAU,
				"scale":lerpf(0.52,0.84,_unit(i,25)),"color":COLORS[i%COLORS.size()],
				"alpha":smoothstep(arrival,arrival+0.14,age)*0.86})
	if age>=0.0 and age<2.62:
		# A slightly fanned, gravity-driven pour from the actual torn sack
		# (x=433,y=290). Kernels pass over the shelf lip and disappear into
		# the narrow gap behind the counter; the scarecrow is never painted over.
		for i in 168:
			var born := AIR_EMIT*(float(i)+_unit(i,1))/168.0
			var life := lerpf(0.47,0.67,_unit(i,2))
			var u := (age-born)/life
			if u<0.0 or u>=1.0: continue
			var spread := _unit(i,3)-0.5
			var x := 433.0+35.0*(1.0-pow(1.0-u,3.0))+spread*lerpf(8.0,12.0,u)
			var y := 289.0+145.0*u*u+11.0*u+(_unit(i,4)-0.5)*4.0
			# Keep the vertical fall inside the free slot, left of the straw
			# bodies, and soften it as it drops behind the counter.
			x=minf(x,474.0)
			var lip := 1.0-0.65*smoothstep(319.0,325.0,y)*(1.0-smoothstep(333.0,339.0,y))
			var alpha := smoothstep(0.0,0.09,u)*(1.0-smoothstep(0.79,1.0,u))*lip
			airborne.append({"p":Vector2(x,y),"angle":_unit(i,5)*TAU+u*8.0,
				"scale":lerpf(0.62,1.04,_unit(i,6)),"color":COLORS[i%COLORS.size()],"alpha":alpha})
		# The lower fall is hidden by the counter and queue. Re-emerge at
		# its ground-side edge; small bounces decay while the source trail
		# is revealed along precisely the same floor route.
		for i in 96:
			var born := FLOOR_START+1.22*(float(i)+_unit(i,11))/96.0
			var life := lerpf(0.42,0.86,_unit(i,12))
			var u := (age-born)/life
			if u<0.0 or u>=1.0: continue
			var reach := lerpf(0.16,1.0,_unit(i,13))
			var along := reach*(1.0-pow(1.0-u,2.4))
			var p := _floor_at(along)
			p+=Vector2((_unit(i,14)-0.5)*9.0,(_unit(i,15)-0.5)*8.0)
			# No grains float: very low, diminishing ballistic hops.
			p.y-=absf(sin(u*PI*3.0))*5.0*pow(1.0-u,2.0)
			if p.x<550.0: continue
			rolling.append({"p":p,"angle":_unit(i,16)*TAU+u*5.0,
				"scale":lerpf(0.60,0.95,_unit(i,17)),"color":COLORS[i%COLORS.size()],
				"alpha":smoothstep(0.0,0.08,u)*(1.0-smoothstep(0.78,1.0,u))})
	queue_redraw()

func _draw_kernel(k: Dictionary) -> void:
	var color: Color=k.color
	color.a=float(k.alpha)*0.88
	draw_set_transform(k.p,float(k.angle),Vector2.ONE*float(k.scale))
	draw_colored_polygon(kernel,color)
	# Restrained warm ridge, no glow/emission.
	draw_line(Vector2(-0.65,-0.2),Vector2(0.65,-0.25),
		Color(minf(color.r*1.15,1.0),minf(color.g*1.12,1.0),color.b*1.04,color.a*0.62),0.65,true)

func _draw() -> void:
	for k in settled_connector: _draw_kernel(k)
	for k in airborne: _draw_kernel(k)
	for k in rolling: _draw_kernel(k)
	draw_set_transform(Vector2.ZERO)
