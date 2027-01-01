extends Node2D
## The offer keeps its original printed layers and stationary input zone.
## The same lift projection also transforms these cut edges and corner folds.
var upper := false
var extent := Vector2.ZERO
var right := false

static func attach(button: Button, enabled: bool) -> void:
	# The road binds its lift before the 3D hall seats a card. Keep its
	# projection list in sync when these two late paper edges come and go.
	var layers: Array = button.get_meta("physical_layers", [])
	for item in ["Deckle","Fold"]:
		var old := button.get_node_or_null(item)
		if old!=null:
			layers.erase(old)
			old.free()
		if not enabled:
			continue
		var layer = new()
		layer.name = item
		layer.extent = button.size
		layer.right = button.position.x>490.0
		layer.upper = item=="Fold"
		layer.show_behind_parent = not layer.upper
		button.add_child(layer)
		layers.append(layer)

func _draw() -> void:
	var w := extent.x
	var h := extent.y
	if upper:
		# A little rolled tip outside the title, illustration and body.
		draw_set_transform(Vector2(w if right else 0.0,h),0,Vector2(-1 if right else 1,-1))
		draw_colored_polygon(PackedVector2Array([Vector2(2,20),Vector2(3,5),Vector2(20,2),Vector2(12,11)]),Color("381c13bb"))
		draw_colored_polygon(PackedVector2Array([Vector2(2,19),Vector2(7,7),Vector2(19,2),Vector2(11,10)]),Color("d7aa6d"))
		draw_line(Vector2(3,17),Vector2(17,3),Color("ffe1a5"),1.25,true)
		return
	var outline := PackedVector2Array([Vector2(6,1),Vector2(w-6,1),Vector2(w-1,6),Vector2(w-1,h-6),
		Vector2(w-6,h-1),Vector2(6,h-1),Vector2(1,h-6),Vector2(1,6)])
	for i in range(4,0,-1):
		var shade: Color = [Color.BLACK,Color("d6aa69"),Color("965b34"),Color("6b4027"),Color("311b15")][i]
		draw_set_transform(Vector2((-0.49 if right else 0.49)*i,1.06*i))
		draw_colored_polygon(outline,shade)
	for i in 8:
		var pt := Vector2(13+i*(w-30.0)/8.0,h)
		draw_line(pt,pt+Vector2(6.0+sin(i)*4,0),Color("f5cd8e"),0.8)

# The eleven journey positions and the active twelfth use one curved,
# double-sided sheet mesh. Its transform parent remains the reader's hit plane.
static var _stock: ArrayMesh
static var _shader: Shader
const COLS := 12
const ROWS := 18

static func _make_sheet() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stride := COLS+1
	var side := stride*(ROWS+1)
	for surface in 2:
		for y in ROWS+1:
			for x in COLS+1:
				var st := Vector2(float(x)/COLS,float(y)/ROWS)
				var point := Vector3((st.x-0.5)*0.91,(0.5-st.y)*1.37,-0.014*surface)
				if x in [0,COLS] and y in [0,ROWS]:
					point.x *= 0.966
					point.y *= 0.982
				tool.set_uv(st)
				tool.set_uv2(Vector2(surface,0))
				tool.add_vertex(point)
				if x*y>0:
					var end := surface*side+y*stride+x
					for idx: int in [end-stride-1,end-stride,end,end,end-1,end-stride-1]:
						tool.add_index(idx)
	var loop: Array[int] = []
	for x in COLS:
		loop.append(x)
	for y in ROWS:
		loop.append(y*stride+COLS)
	for x in COLS:
		loop.append(side-1-x)
	for y in ROWS:
		loop.append((ROWS-y)*stride)
	for k in loop.size():
		var a := loop[k]
		var b := loop[(k+1)%loop.size()]
		for index: int in [a,b,b+side,b+side,a+side,a]:
			tool.add_index(index)
	return tool.commit()

static func sheet(parent: Sprite3D, atlas: Texture2D, verso: Texture2D, slot: int) -> ShaderMaterial:
	if _stock==null:
		_stock = _make_sheet()
		_shader = Shader.new()
		_shader.code = PAPER
	var material := ShaderMaterial.new()
	material.shader = _shader
	material.set_shader_parameter("atlas",atlas)
	material.set_shader_parameter("verso",verso)
	material.set_shader_parameter("cell",Vector2(slot%4,floori(slot/4.0)))
	var paper := MeshInstance3D.new()
	paper.name = "Parchment"
	paper.mesh = _stock
	paper.material_override = material
	paper.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	paper.extra_cull_margin = 0.21
	parent.layers = 0
	parent.add_child(paper)
	return material

const PAPER := """
shader_type spatial;
render_mode cull_disabled,unshaded;
uniform sampler2D atlas : source_color,filter_linear,repeat_disable;
uniform sampler2D verso : source_color,filter_linear_mipmap,repeat_disable;
uniform vec2 cell;
uniform vec2 motion;
// Signed twist and arc-length correction for the moving card only.
uniform vec2 flex;
varying float bend;
void vertex(){
	vec2 t=UV*2.0-1.0;
	float corner=max(0.0,abs(t.x)+abs(t.y)-1.57);
	float curl=corner*corner*(0.11+0.04*sin(cell.x*3.1+cell.y));
	bend=motion.x*(1.0-t.y*t.y)*(0.92-0.18*t.x);
	bend+=flex.x*t.x*t.y;
	VERTEX.z+=curl+bend;
	// Preserve the apparent arc length of the bent centreline.
	VERTEX.y*=1.0-1.36*flex.y*motion.x*motion.x;
}
void fragment(){
	vec2 page=(cell+mix(vec2(0.048,0.033),vec2(0.952,0.967),UV))*0.25;
	vec3 print_color=texture(atlas,page).rgb;
	if(UV2.x>0.999){
		print_color=texture(verso,vec2(1.0-UV.x,UV.y)).rgb*0.82;
	}else if(UV2.x>0.001){
		print_color=mix(vec3(0.68,0.43,0.22),vec3(0.21,0.081,0.027),UV2.x);
	}
	float tip=smoothstep(0.81,0.98,abs(UV.x-0.5)+abs(UV.y-0.5));
	ALBEDO=print_color*(1.0+tip*0.29+0.86*bend)*mix(vec3(1),vec3(1.0,0.878,0.66),motion.y);
}
"""
