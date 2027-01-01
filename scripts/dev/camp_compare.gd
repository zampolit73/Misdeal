extends SceneTree
## Only in a disposable XDG_DATA_HOME. The default game never loads this script.
const NAMES := ["БЫЛО", "A    Живой лагерь", "B    Диорама Хранителя", "C    Триптих"]
var state: Node
var save: RefCounted
var compact := false
var play := ""
var frame_number := 0
var age := 0
var shot := 0
var answers := 0
var overlay := Control.new()
var typeface: Font
var cursor := Vector2(-99,-99)
var pulse := -100

func _initialize() -> void:
	if OS.get_environment("MISDEAL_CAMP_REVIEW") != "1":
		quit(2)
		return
	compact = "--compact" in OS.get_cmdline_user_args()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--play="): play=arg.get_slice("=",1)
	if play.is_empty():
		create_timer(50.).timeout.connect(func(): quit(1))
	call_deferred("review")

func frames(count: int) -> void:
	for j in count:
		overlay.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		frame_number+=1
		age+=1

func point(at:Vector2) -> void:
	cursor=at
	var event:=InputEventMouseMotion.new()
	event.position=at
	event.global_position=at
	root.push_input(event,true)

func click(at:Vector2) -> void:
	point(at)
	pulse=age
	for down in [true,false]:
		var event:=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.position=at
		event.global_position=at
		event.pressed=down
		root.push_input(event,true)

func glide(at:Vector2,n:int) -> void:
	var start:=cursor
	for i in n:
		point(start.lerp(at,smoothstep(0.,float(n),i+1.)))
		await frames(1)

func still(tag:String) -> void:
	print("CAMP_FRAME ",shot," ",tag," ",frame_number)
	var file:="/tmp/camp/"+("small" if compact else "large")+str(shot)+"_"+tag+".jpg"
	assert(root.get_texture().get_image().save_jpg(file,.95)==OK)

func slate() -> void:
	var caption:String=NAMES[shot]
	var width:=typeface.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x+49.
	var fade:=1. if shot==0 else 1.-smoothstep(58.,78.,age)
	var origin:=Vector2(18,64)
	if fade>0.:
		var rect:=Rect2(origin,Vector2(width,48))
		overlay.draw_rect(rect,Color(.056,.034,.031,.95*fade))
		overlay.draw_rect(rect.grow(-3.),Color(.74,.55,.32,.73*fade),false,1.4)
		overlay.draw_string(typeface,origin+Vector2(0,32),caption,HORIZONTAL_ALIGNMENT_CENTER,width,26,Color(1.,.866,.61,fade))
	elif shot>0:
		var center:=origin+Vector2(23,23)
		overlay.draw_circle(center,21,Color(.04,.03,.025,.92))
		overlay.draw_arc(center,19.,0.,TAU,42,Color("ae824e"),1.6,true)
		overlay.draw_string(typeface,origin+Vector2(0,31),caption.left(1),HORIZONTAL_ALIGNMENT_CENTER,46,25,Color("ffda8a"))
	if age<258:
		var tip:=PackedVector2Array([cursor,cursor+Vector2(5,25),cursor+Vector2(11,15),cursor+Vector2(22,13),cursor])
		overlay.draw_polyline(tip,Color("170e07"),4.5,true)
		overlay.draw_colored_polygon(tip,Color("e1aa58"))
		overlay.draw_polyline(tip,Color("fff0bf"),1.5,true)
	if age-pulse<14:
		var k:float=(age-pulse)/14.
		overlay.draw_arc(cursor,6.+29.*k,0.,TAU,36,Color(1.,.84,.47,1.-k),2.,true)
	if not compact:
		var end:=180 if shot==0 else 300
		var vignette:=maxf(1.-smoothstep(0.,7.,age),smoothstep(end-9.,end-1.,age))
		if vignette>0.: overlay.draw_rect(Rect2(0,0,1280,720),Color(.017,.011,.009,vignette))

func fixture() -> void:
	save.path=""
	seed(418)
	state.reset_run()
	assert(state.choose_protagonist("knight"))
	assert(state.recruit_companion("ranger","QA"))
	assert(state.recruit_companion("mage","QA"))
	for i in 4:
		var offers:Array=state.get_offer_cards()
		assert(state.choose_card(offers[0].card_id))
		state.complete_active_card()
	state.gold=65
	state.change_hero_hp("knight",-74.)
	state.change_hero_hp("ranger",-46.)
	state.change_hero_hp("mage",-32.)
	state.mark_fate_milestone_shown(4)
	assert(state.camp_stop.slot==4)
	state.camp_stop.stock.assign(["relic/ash_chalice"])
	save.path="user://camp_lab.json"

func make_panel() -> Control:
	fixture()
	var panel:=load("res://scripts/table/camp_stop_panel.gd").new() as Control
	root.add_child(panel)
	var old:=panel.get_node("CampRest") as Control
	if shot==0: return old
	panel.remove_child(old)
	old.free()
	var view:=load("res://scripts/table/embers.gd").new() as Control
	panel.add_child(view)
	var font=load("res://scripts/ui/misdeal_typography.gd")
	var data:Dictionary=load("res://scripts/table/embers_data.gd").quote()
	view.build(panel._title(),data,font.face(),font.face(true),shot-1)
	panel._message=view.message
	panel._action_buttons=view.action_buttons
	view.action_requested.connect(panel._choose)
	panel.finished.connect(func(result:String):
		answers+=1
		view.reparent(root)
		view.receipt=result
		print("CAMP_CHOICE ",shot," ",frame_number," ",result)
		if not play.is_empty(): create_timer(1.75).timeout.connect(quit))
	return view

func original(panel:Control) -> void:
	point(Vector2(376,394))
	await frames(47)
	still("before")
	await glide(Vector2(637,403),12)
	await frames(30)
	panel._trainee.select(1)
	panel._trainee.item_selected.emit(1)
	await frames(24)
	panel._trainee.select(2)
	panel._trainee.item_selected.emit(2)
	await frames(14)
	await glide(Vector2(928,389),13)
	await frames(40)

func compare(view:Control) -> void:
	var stops=load("res://scripts/core/run_camp_stops.gd")
	var hp:float=state.get_hero_current_hp("knight")
	var price:float=stops.rite_cost(state)
	var rest:float=minf(state.get_hero_max_hp("knight"),hp+state.get_hero_max_hp("knight")*stops.rest_fraction(state))
	var upgrade:String=state.get_next_extra_hero_upgrade_id("mage")
	point(Vector2(248,352))
	await frames(48 if compact else 65)
	assert(view.current==0)
	still("rest")
	if compact:
		point(Vector2(656,352))
	else:
		await glide(Vector2(654,366),14)
		await frames(30)
		await glide(Vector2(803,518),11)
	assert(view.current==1)
	click(Vector2(803,518))
	await frames(4 if compact else 33)
	click(Vector2(803,518))
	await frames(5 if compact else 22)
	assert(view.model.training[view.pupil].role=="mage")
	still("training")
	if compact:
		point(Vector2(1058,365))
		await frames(8)
	else:
		await glide(Vector2(1073,332),15)
		await frames(41)
	assert(view.current==2)
	still("rite")
	var choice:=shot-1 if compact else 2
	if compact:
		point(Vector2(223+418*choice,349))
		await frames(3)
	else:
		# Stay in the rite column until the pointer reaches the footer.
		await glide(Vector2(1060,675),10)
		await glide(Vector2(640,678),11)
	assert(view.current==choice)
	var at:=cursor
	click(at)
	click(at)
	assert(answers==1 and state.camp_stop.is_empty())
	assert(state.cards_resolved==4 and state.gold==65)
	var disk:Dictionary=save.read_slot(state)
	assert(not disk.is_empty() and disk.state.camp_stop.is_empty() and disk.state.cards_resolved==4)
	match choice:
		0: assert(is_equal_approx(state.get_hero_current_hp("knight"),rest))
		1: assert(state.hero_upgrade_ids.count(upgrade)==1 and disk.state.hero_upgrade_ids.count(upgrade)==1)
		2:
			assert(state.artifact_ids.count("ash_chalice")==1 and disk.state.artifact_ids.count("ash_chalice")==1)
			assert(is_equal_approx(state.get_hero_current_hp("knight"),hp-price))
	await frames(18)
	still("result")
	if not compact: await frames(30)

func review() -> void:
	state=root.get_node("RunState")
	save=load("res://scripts/core/run_save_service.gd").instance()
	if not play.is_empty():
		shot=["original","A","B","C"].find(play)
		if shot<0:
			quit(2)
			return
		make_panel()
		return
	typeface=load("res://scripts/ui/misdeal_typography.gd").face(true)
	var layer:=CanvasLayer.new()
	root.add_child(layer)
	layer.layer=100
	layer.add_child(overlay)
	overlay.size=Vector2(1280,720)
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	overlay.draw.connect(slate)
	for i in range(1 if compact else 0,4):
		shot=i
		age=0
		answers=0
		pulse=-100
		point(Vector2(5,5))
		print("CAMP_SEGMENT ",i," ",frame_number)
		var view:=make_panel()
		if i==0:
			await original(view)
			view.get_parent().free()
		else:
			await compare(view)
			view.free()
		if not compact: assert(age==(180 if i==0 else 300))
	print("CAMP_COMPLETE ",frame_number," ",root.size)
	quit()
