extends SceneTree
var out: String
var mf: FileAccess
var state: Node
func _initialize() -> void:
	call_deferred("_run")
func _row(d:Dictionary) -> void:
	mf.store_line(JSON.stringify(d))
	mf.flush()
func _frames(n:int) -> void:
	for i in range(n):
		await process_frame
func _tex(t:Texture2D, group:String, id:String, context:Dictionary={}) -> void:
	var d:=context.duplicate()
	d.merge({"kind":"texture","group":group,"id":id})
	if t==null:
		d["error"]="null texture"
		_row(d)
		return
	var im:=t.get_image()
	d["resource"]=t.resource_path
	d["size"]=[t.get_width(),t.get_height()]
	if t is AtlasTexture:
		d["atlas"]=t.atlas.resource_path
		d["region"]=str(t.region)
	if im==null or im.is_empty():
		d["error"]="empty image"
	else:
		var file: String= group+"/"+id.validate_filename()+".png"
		DirAccess.make_dir_recursive_absolute(out.path_join(group))
		d["file"]=file
		d["save"]=im.save_png(out.path_join(file))
	_row(d)
func _run() -> void:
	out=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	mf=FileAccess.open(out.path_join("manifest.jsonl"),FileAccess.WRITE)
	root.size=Vector2i(1280,720)
	state=root.get_node("RunState")
	var lib:Script=load("res://scripts/battle/unit_animation_library.gd")
	for role:String in ["gart","jack","road_firepot"]:
		var frames:SpriteFrames=lib.get_frames(role,true,role!="jack")
		if frames==null:
			_row({"kind":"missing","role":role})
			continue
		for anim:String in frames.get_animation_names():
			for i in range(frames.get_frame_count(anim)):
				_tex(frames.get_frame_texture(anim,i),"actors",role+"__"+anim+"__"+str(i).pad_zeros(2),{"source":"res://scripts/battle/unit_animation_library.gd","count":frames.get_frame_count(anim),"speed":frames.get_animation_speed(anim),"scope":"catalog; not spawned"})
	change_scene_to_file("res://scenes/dev/qa_hub.tscn")
	for i in range(600):
		await process_frame
		if current_scene!=null and current_scene.has_method("get_entries") and not current_scene.get_entries().is_empty(): break
	var entries:Array=current_scene.get_entries().duplicate(true)
	var session:=root.get_node("QAHubSession")
	session.hidden_panel=true
	for entry:Dictionary in entries:
		var id:String=entry.id
		var selected:bool=entry.scene in ["res://scenes/main/main.tscn","res://scenes/class_select/class_select.tscn"] or id=="screen:intro"
		if not selected: continue
		var configs:Array=[["knight","ranger","mage"]]

		for roles:Array in configs:
			var key:String=entry.scene.get_file().get_basename()
			seed(713)
			if not session.launch_entry(entry,{"roles":roles,"gold":200,"seed":713,"upgrades":false,"facts":true}):
				_row({"kind":"route","id":key,"error":session.error_message,"scene":entry.scene})
				continue
			await _frames(30)
			if current_scene==null:
				_row({"kind":"route","id":key,"error":"no scene"})
				continue
			await RenderingServer.frame_post_draw
			DirAccess.make_dir_recursive_absolute(out.path_join("screens"))
			var file:="screens/"+key+".jpg"
			var im:=root.get_texture().get_image()
			var err:=im.save_jpg(out.path_join(file),0.9)
			_row({"kind":"route","id":key,"title":entry.title,"scene":current_scene.scene_file_path,"target":entry.scene,"file":file,"save":err,"roles":roles,"group":entry.group})
			print("captured ",key)
	quit()
