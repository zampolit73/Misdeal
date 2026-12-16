extends SceneTree

var state:Node
var service:RefCounted
var old:=false
var dest:=""

func _initialize()->void:
	run.call_deferred()

func capture(tag:String)->void:
	for i in 12: await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var pic:=root.get_texture().get_image()
		assert(pic.save_png(dest+"-"+tag+".png")==OK)
	print("CAPTURE ",tag," ",state.current_offer_ids," ",current_scene.default_wizard_line)

func inspect_card(b:Button)->void:
	var title:=b.get_node("Title") as Label
	var broken:=false
	for i in range(1,title.text.length()):
		if title.text[i]==" " or title.text[i-1]==" ": continue
		if title.get_character_bounds(i-1).position.y!=title.get_character_bounds(i).position.y:broken=true
	print("TITLE ",title.text," ",title.get_theme_font_size("font_size")," ",broken)
	assert(broken==old)
	assert(title.get_line_count()==2 and title.get_visible_line_count()==2)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	old=args[0]=="old"
	dest=args[1]
	var mode:=args[3]
	var save:Script=load("res://scripts/core/run_save_service.gd")
	state=root.get_node("RunState")
	service=save.instance()
	service.path="user://table_probe.json"
	var snapshot:Dictionary=service.read_slot(state,args[2])
	assert(not snapshot.is_empty())
	if mode.begins_with("reload"): snapshot=service.read_slot(state)
	assert(service.continue_scene(state,snapshot)==save.TABLE)
	change_scene_to_file(save.TABLE)
	for i in 112:await process_frame
	var table:=current_scene
	if mode=="altar":
		assert(table.can_open_table_modal())
		assert(state.current_offer_ids==["black_altar","firing_square"])
		inspect_card(table.offer_buttons[1])
		await capture("altar")
		# Controlled copy comparison in both slots. No card is selected in this fixture.
		for index in 2:
			var id:String=["funeral_procession","chained_prisoner"][index]
			table._setup_offer_button(table.offer_buttons[index],state.get_card(id))
			inspect_card(table.offer_buttons[index])
		await capture("pair")
	else:
		assert(state.current_offer_ids==["whispering_well","graveyard_ambush"])
		var yes:=mode.ends_with("accept")
		if not mode.begins_with("reload"):
			assert(table.wager_root.visible and state.has_pending_wizard_wager())
			assert(root.gui_get_focus_owner()==table.wager_refuse_button)
			var quote:Label=table.wager_panel.get_node("Quote")
			assert(quote.text.contains("ШЕПЧУЩИЙ КОЛОДЕЦ")!=old)
			assert(quote.get_theme_font("font").get_string_size(quote.text,0,-1,quote.get_theme_font_size("font_size")).x<=quote.size.x)
			print("QUOTE ",quote.text)
			if yes: await capture("wager")
			var button:Button=table.wager_accept_button if yes else table.wager_refuse_button
			button.pressed.emit()
			button.pressed.emit()
			for i in 56:await process_frame
		assert(table.can_open_table_modal() and not table.wager_root.visible)
		assert(state.wizard_debt_active==yes and state.sacrifice_order_ready==yes)
		assert(state.get_reward_multiplier()==(2 if yes else 1))
		assert(state.wizard_wagers_accepted==int(yes) and state.wizard_wagers_declined==int(not yes))
		assert(state.get_wizard_memory_count("held_card_return")==1)
		assert(state.current_offer_ids==["whispering_well","graveyard_ambush"])
		var disk:Dictionary=service.read_slot(state)
		assert(disk.state.current_offer_ids==state.current_offer_ids and disk.state.wizard_debt_active==yes)
		assert(disk.state.wizard_memory_pending_event!="held_card_return")
		await capture(mode)
	print("TABLE_224_PASS ",args)
	await table.get_node("TableAudio").release_for_exit()
	await root.get_node("SoundDirector").release_for_exit()
	for i in 30:await process_frame
	quit()
