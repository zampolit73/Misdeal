extends SceneTree
## Only in a disposable XDG_DATA_HOME. The default game never loads this script.
const NAMES := ["", "B1   Единая диорама", "B2   Три миниатюры"]
var state: Node
var save: RefCounted
var compact := false
var play := ""
var frame_number := 0
var age := 0
var shot := 0
var host:Control
var director:Node
var overlay := Control.new()
var typeface: Font
var cursor := Vector2(-99,-99)
var pulse := -100

func _initialize() -> void:
	if OS.get_environment("MISDEAL_CAMP_TABLE") != "1":
		quit(2)
		return
	compact = "--compact" in OS.get_cmdline_user_args()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--play="): play=arg.get_slice("=",1)
	if play.is_empty():
		create_timer(42.).timeout.connect(func(): quit(1))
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
	var file:="/tmp/board/"+("small" if compact else "large")+str(shot)+"_"+tag+".jpg"
	assert(root.get_texture().get_image().save_jpg(file,.95)==OK)

func slate() -> void:
	var caption:String=NAMES[shot]
	var width:=typeface.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x+49.
	var fade:=1. if shot==0 else 1.-smoothstep(56.,74.,age)
	var origin:=Vector2(18,88)
	if fade>0.:
		var rect:=Rect2(origin,Vector2(width,48))
		overlay.draw_rect(rect,Color(.056,.034,.031,.95*fade))
		overlay.draw_rect(rect.grow(-3.),Color(.74,.55,.32,.73*fade),false,1.4)
		overlay.draw_string(typeface,origin+Vector2(0,32),caption,HORIZONTAL_ALIGNMENT_CENTER,width,26,Color(1.,.866,.61,fade))
	elif age<269:
		var center:=origin+Vector2(23,23)
		overlay.draw_circle(center,21,Color(.04,.03,.025,.92))
		overlay.draw_arc(center,19.,0.,TAU,42,Color("ae824e"),1.6,true)
		overlay.draw_string(typeface,origin+Vector2(0,31),caption.left(2),HORIZONTAL_ALIGNMENT_CENTER,46,21,Color("ffda8a"))
	if age<248 and age>41:
		var tip:=PackedVector2Array([cursor,cursor+Vector2(5,25),cursor+Vector2(11,15),cursor+Vector2(22,13),cursor])
		overlay.draw_polyline(tip,Color("170e07"),4.5,true)
		overlay.draw_colored_polygon(tip,Color("e1aa58"))
		overlay.draw_polyline(tip,Color("fff0bf"),1.5,true)
	if age-pulse<14:
		var k:float=(age-pulse)/14.
		overlay.draw_arc(cursor,6.+29.*k,0.,TAU,36,Color(1.,.84,.47,1.-k),2.,true)
	if not compact:
		var fade_out:=maxf(1.-smoothstep(0.,6.,age),smoothstep(328.,335.,age))
		if fade_out>0.: overlay.draw_rect(Rect2(0,0,1280,720),Color(.016,.011,.009,fade_out))
		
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

func open_stop() -> void:
	fixture()
	host=load("res://scenes/table/table.tscn").instantiate() as Control
	root.add_child(host)
	current_scene=host
	# TablePresentation intentionally opts out of scripted runs. Mount exactly the
	# same stage that it uses during F5, including physical decks and FateCircle.
	var scenery:=load("res://scripts/table/table_scenery.gd").new() as Node
	host.add_child(scenery)
	scenery.player_view=true
	scenery._mount(host)
	assert(host.has_node("DealerHall/FateCircle"))
	director=load("res://scripts/table/camp_display.gd").new() as Node
	host.add_child(director)
	director.install(host,shot)
	assert(host.selection_locked and not host.cards_root.visible)
	assert(not host.get_node("DealerHall/FateCircle").visible)

func play_stop() -> void:
	var view:Control=director.view
	var hp:float=state.get_hero_current_hp("knight")
	var price:float=load("res://scripts/core/run_camp_stops.gd").rite_cost(state)
	var x:=245. if shot==1 else 315.
	point(Vector2(640.-x,366))
	await frames(12)
	still("hall")
	await frames(21)
	still("entry")
	await frames(23 if compact else 55)
	assert(view.current==0)
	still("rest")
	await glide(Vector2(648,363),4 if compact else 16)
	assert(view.current==1)
	if not compact: await frames(13)
	await glide(Vector2(803,539),3 if compact else 9)
	click(Vector2(803,539))
	await frames(5 if compact else 30)
	click(Vector2(803,539))
	await frames(5 if compact else 18)
	assert(view.model.training[view.pupil].role=="mage")
	still("training")
	await glide(Vector2(640.+x,355),4 if compact else 14)
	await frames(6 if compact else 31)
	assert(view.current==2)
	still("rite")
	await glide(Vector2(1020,676),3 if compact else 10)
	await glide(Vector2(640,680),4 if compact else 11)
	assert(view.current==2)
	var at:=cursor
	click(at)
	click(at)
	assert(director.answers==1 and state.camp_stop.is_empty())
	assert(state.artifact_ids.count("ash_chalice")==1 and state.cards_resolved==4 and state.gold==65)
	assert(is_equal_approx(state.get_hero_current_hp("knight"),hp-price))
	var disk:Dictionary=save.read_slot(state)
	assert(not disk.is_empty() and disk.state.camp_stop.is_empty() and disk.state.artifact_ids.count("ash_chalice")==1)
	await frames(20)
	still("paid")
	await frames(49)
	assert(director.restored and host.cards_root.visible)
	assert(host.get_node("DealerHall/FateCircle").visible)
	assert(is_equal_approx(host.get_node("DealerHall").camera.fov,45.))
	assert(host.get_node_or_null("CampStop")==null and not is_instance_valid(director.pieces))
	await frames(4 if compact else 21)
	still("deal")
	await frames(6)

func review() -> void:
	state=root.get_node("RunState")
	save=load("res://scripts/core/run_save_service.gd").instance()
	if not play.is_empty():
		shot=["","B1","B2"].find(play)
		if shot<1:
			quit(2)
			return
		open_stop()
		return
	typeface=load("res://scripts/ui/misdeal_typography.gd").face(true)
	var layer:=CanvasLayer.new()
	root.add_child(layer)
	layer.layer=100
	layer.add_child(overlay)
	overlay.size=Vector2(1280,720)
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	overlay.draw.connect(slate)
	for i in [1,2]:
		shot=i
		age=0
		pulse=-100
		print("TABLE_CAMP_SEGMENT ",i," ",frame_number)
		open_stop()
		await play_stop()
		if not compact: assert(age==336)
		if i==1:
			current_scene=null
			host.queue_free()
			await frames(1)
	print("TABLE_CAMP_COMPLETE ",frame_number," ",root.size)
	quit()
