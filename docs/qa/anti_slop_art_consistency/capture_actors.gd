extends SceneTree
var out: String
var mf: FileAccess
var state: Node
var seen := {}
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
func _actor(u:Node,r:String)->void:
	var role:String=u.visual_role
	if seen.has(role):return
	seen[role]=true
	var info:Dictionary={"route":r,"resource":u.unit_data.resource_path,"display_scale":[u.art_sprite.scale.x,u.art_sprite.scale.y]}
	if u.sprite_frames==null:
		_tex(u.art_sprite.texture,"actors",role+"__static",info)
		return
	for anim:String in u.sprite_frames.get_animation_names():
		var count:int=u.sprite_frames.get_frame_count(anim)
		info["count"]=count
		info["speed"]=u.sprite_frames.get_animation_speed(anim)
		# Three representative poses: first, center and last; not motion evidence.
		for i:int in range(count):
			_tex(u.sprite_frames.get_frame_texture(anim,i),"actors",role+"__"+anim+"__"+str(i).pad_zeros(2),info)

func _run() -> void:
	out=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	mf=FileAccess.open(out.path_join("manifest.jsonl"),FileAccess.WRITE)
	root.size=Vector2i(1280,720)
	state=root.get_node("RunState")
	change_scene_to_file("res://scenes/dev/qa_hub.tscn")
	for i in range(600):
		await process_frame
		if current_scene!=null and current_scene.has_method("get_entries") and not current_scene.get_entries().is_empty(): break
	var entries:Array=current_scene.get_entries().duplicate(true)
	var session:=root.get_node("QAHubSession")
	session.hidden_panel=true
	for entry:Dictionary in entries:
		var id:String=entry.id
		var selected:bool=(id.begins_with("card:") and entry.group=="БОЙ") or id.begins_with("road_battle:") or id.begins_with("road_card:") and entry.group=="СОБЫТИЯ" or id in ["card:ash_rest","road:table","road:squad","road:inspect","road:archive"]
		if not selected: continue
		var configs:Array=[["knight","ranger","mage"]]
		if id=="card:ash_rest": configs=[["knight"]]
		for roles:Array in configs:
			var key:=id.replace(":","__")+("_solo" if roles.size()==1 else "")
			seed(713)
			if not session.launch_entry(entry,{"roles":roles,"gold":200,"seed":713,"upgrades":false,"facts":true}):
				_row({"kind":"route","id":key,"error":session.error_message,"scene":entry.scene})
				continue
			await _frames(18 if entry.group=="БОЙ" else 10)
			if id == "card:bone_warden":
				await _frames(52)
			if entry.group=="БОЙ":
				var b:Node=current_scene.battle if id.begins_with("road_battle:") else current_scene
				if is_instance_valid(b) and "units" in b:
					var atlas:Texture2D=b.battle_backdrop.texture
					_row({"kind":"arena","id":key,"arena":b.encounter.arena_id,"source":atlas.resource_path if atlas!=null else ""})
					for u:Node in b.units:
						_actor(u, key)

			if current_scene==null:
				_row({"kind":"route","id":key,"error":"no scene"})
				continue
			await RenderingServer.frame_post_draw
			DirAccess.make_dir_recursive_absolute(out.path_join("screens"))
			var file:="screens/"+key+".jpg"
			var im:=root.get_texture().get_image()
			var err:=im.save_jpg(out.path_join(file),0.9)
			_row({"kind":"route","id":key,"title":entry.title,"scene":current_scene.scene_file_path,"target":entry.scene,"file":file,"save":err,"roles":roles,"group":entry.group})
			if id=="card:ash_rest":
				var count:=0
				for a:Node in current_scene.find_children("ChoiceArt","TextureRect",true,false):
					if not a.is_visible_in_tree():continue
					count+=1
					var p:Node=a.get_parent()
					var title:String=str(p.get_meta("event_action",""))
					if p is Button: title+=" "+p.text
					_tex(a.texture,"live_choices_I" if id.begins_with("card:") else "live_choices_II",key+"__"+str(count),{"scene":current_scene.scene_file_path,"node":str(a.get_path()),"route":key,"title":title,"screen":file})
			print("captured ",key)
	quit()
