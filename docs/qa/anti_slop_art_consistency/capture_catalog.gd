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
	var art:Script=load("res://scripts/ui/card_art_catalog.gd")
	var relic:Script=load("res://scripts/ui/artifact_art_catalog.gd")
	var road:Script=load("res://scripts/core/act2_southern_road_run.gd")
	var deck:Node=load("res://scripts/dev/act2_southern_road_deck.gd").new()
	for id:String in state.CARD_PATHS:
		var card:Resource=state.get_card(id)
		_tex(art.get_run_card_texture(id),"cards_I",id,{"title":card.title,"card":state.CARD_PATHS[id],"scene":card.target_path,"type":card.resolution_type})
	var cards:Array=road.CATALOG.data.duplicate()
	cards.append(road.BOSS)
	for c:Dictionary in cards:
		_tex(deck._offer_art(c),"cards_II",c.id,{"title":c.title,"source":c.get("art_path",""),"type":"combat" if c.has("fight") else "event"})
		for o:Dictionary in c.get("options",[]):
			if o.has("choice_art"):
				_tex(load(o.choice_art),"choices_II",c.id+"__"+str(o.id),{"title":o.label,"source":o.choice_art,"card":c.id})
	deck.free()
	for id:String in state.HERO_UPGRADE_PATHS:
		_tex(art.get_upgrade_texture(id),"upgrades",id,{"source":state.HERO_UPGRADE_PATHS[id]})
	for id:String in state.ARTIFACT_PATHS:
		_tex(relic.get_reliquary_texture(id),"relics",id,{"source":state.ARTIFACT_PATHS[id]})
	for id:String in art.REWARD_INDEX:
		_tex(art.get_reward_texture(id),"rewards",id)
	change_scene_to_file("res://scenes/dev/qa_hub.tscn")
	for i in range(600):
		await process_frame
		if current_scene!=null and current_scene.has_method("get_entries") and not current_scene.get_entries().is_empty(): break
	var entries:Array=current_scene.get_entries().duplicate(true)
	var session:=root.get_node("QAHubSession")
	session.hidden_panel=true
	for entry:Dictionary in entries:
		var id:String=entry.id
		var selected:bool=id.begins_with("card:") or id.begins_with("road_battle:") or (id.begins_with("road_card:") and entry.group=="СОБЫТИЯ") or id in ["screen:archive_relics_full","screen:table_inspect","screen:squad","road:table","road:squad","road:epilogue","road:inspect","road:archive","screen:gateway"]
		if not selected: continue
		var configs:Array=[["knight","ranger","mage"]]
		if id.begins_with("card:") and entry.group=="СОБЫТИЯ": configs=[["knight","ranger","mage"],["ranger"]]
		for roles:Array in configs:
			var key:=id.replace(":","__")+("_solo" if roles.size()==1 else "")
			seed(713)
			if not session.launch_entry(entry,{"roles":roles,"gold":200,"seed":713,"upgrades":false,"facts":true}):
				_row({"kind":"route","id":key,"error":session.error_message,"scene":entry.scene})
				continue
			await _frames(18 if entry.group=="БОЙ" else 10)
			if current_scene==null:
				_row({"kind":"route","id":key,"error":"no scene"})
				continue
			await RenderingServer.frame_post_draw
			DirAccess.make_dir_recursive_absolute(out.path_join("screens"))
			var file:="screens/"+key+".jpg"
			var im:=root.get_texture().get_image()
			var err:=im.save_jpg(out.path_join(file),0.9)
			_row({"kind":"route","id":key,"title":entry.title,"scene":current_scene.scene_file_path,"target":entry.scene,"file":file,"save":err,"roles":roles,"group":entry.group})
			if id.begins_with("card:") or id.begins_with("road_card:"):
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
