extends Node
## Read-only route observer for a disposable client with a fresh profile.
## Loaded via override.cfg after editor import. No production autoload changes.
var out := OS.get_environment("UX_OUT")
var pick := int(OS.get_environment("UX_SEED"))
var who := OS.get_environment("UX_ROLE")
var film := OS.get_environment("UX_FILM") == "1"
var accept := OS.get_environment("UX_ACCEPT") == "1"
var long_route := OS.get_environment("UX_SEED") == "12"
var before := OS.get_environment("UX_BEFORE") == "1"
var shots := OS.get_environment("UX_SHOTS") == "1"
var skip := OS.get_environment("UX_SKIP") == "1"
var jump := OS.get_environment("UX_JUMP") == "1"
var headless := DisplayServer.get_name() == "headless"
var stage := "menu"
var clicks := 0
var last := 0
var page := 0
var deal := 0
var active := ""
var chosen := ""
var prev := 0
var travel := false
var seen := {}
var mid := false
var done := false
var start := 0
var busy := false
var frames := 0
var old_gold := -1
var old_upgrade := 0

func _ready():
	if out.is_empty() or not OS.get_user_data_dir().begins_with("/tmp/misdeal-control-ux-"):
		set_process(false)
		return
	process_mode = PROCESS_MODE_ALWAYS
	start = Time.get_ticks_msec()
	last = start
	note("boot", {"seed":pick,"role":who,"size":str(get_window().size),"skip":skip,"jump":jump,"shots":shots,"display":DisplayServer.get_name(),"version":Engine.get_version_info().string})

func note(tag: String, more: Dictionary = {}):
	var focus := get_viewport().gui_get_focus_owner()
	var row := {"tag":tag,"t":Time.get_ticks_msec(),"n":clicks,"gold":RunState.gold,"r":RunState.cards_resolved,"up":RunState.hero_upgrade_ids.duplicate(),"frame":frames,"focus":str(focus.name) if focus else ""}
	row.merge(more,true)
	print("UX40 ",JSON.stringify(row))

func snap(tag):
	if shots and not headless:
		var img := get_viewport().get_texture().get_image()
		if img != null:
			img.save_jpg(out+"/"+tag+".jpg",0.93)

func valid(b) -> bool:
	return is_instance_valid(b) and b.is_visible_in_tree() and not b.disabled and b.size.x > 1 and b.modulate.a > (0.7 if jump and b.text.contains("ESC") else 0.96) and b.self_modulate.a > 0.96

func end(ok):
	if done: return
	done = true
	note("done" if ok else "fail",{"stage":stage,"chosen":chosen,"active":active})
	if not ok: snap("failure")
	var scene = get_tree().current_scene
	if is_instance_valid(scene):
		var audio = scene.get_node_or_null("TableAudio")
		if audio and audio.has_method("release_for_exit"): await audio.release_for_exit()
	get_tree().quit(0 if ok else 3)

func click(b, label: String, next: String):
	if not valid(b): return
	busy = true
	if shots:
		var delay := 0.8
		if film:
			delay = 0.32
			if label in ["page3", "page4", "page5", "role"]: delay = 1.15
			if label in ["confirm","victory","receipt1","refuse2"]: delay = 2.2
		await get_tree().create_timer(delay).timeout
		if not valid(b):
			busy = false
			return
	var v := get_viewport()
	var p: Vector2 = b.get_global_transform_with_canvas() * (b.size/2)
	var box: Rect2 = b.get_global_transform_with_canvas() * Rect2(Vector2.ZERO,b.size)
	var px: Rect2 = v.get_screen_transform() * box
	note("ready/"+label,{"p":str(p),"rect":str(px),"button":str(b.get_path()),"text":b.text.left(100),"id":active})
	snap(label)
	if label == "victory":
		for l in get_tree().current_scene.find_children("*","Label",true,false):
			if l.is_visible_in_tree() and "→" in l.text and " / " in l.text:
				note("readout",{"caption":l.text})
	if label == "confirm":
		var cs = get_tree().current_scene
		var badge = cs.card_buttons[who].get_node("ChosenSeal")
		note("seal",{"overlap":badge.get_global_rect().intersects(cs.wizard_line.get_global_rect())})
	var m := InputEventMouseMotion.new()
	m.position = p
	m.global_position = p
	v.push_input(m,true)
	await get_tree().process_frame
	var h := v.gui_get_hovered_control()
	if not valid(b) or h == null or (h != b and not b.is_ancestor_of(h)):
		note("miss/"+label,{"hit":str(h.get_path()) if h else "-"})
		if label.begins_with("page"): page -= 1
		busy = false
		return
	clicks += 1
	last = Time.get_ticks_msec()
	stage = next
	note("click/"+label)
	if label == "menu": seed(pick)
	for press in [true,false]:
		var e := InputEventMouseButton.new()
		e.position = p
		e.global_position = p
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = press
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if press else 0
		v.push_input(e,true)
	busy = false

func motion():
	if not film or headless: return
	var clip := ""
	if long_route:
		if clicks == 15: clip = "refusal"
		elif clicks == 18 and stage in ["fight", "result"] and not seen.has("mid"): clip = "combat"
	else:
		if clicks in [3,4,5]: clip = "story"
		elif stage in ["role","confirm"]: clip = "hero"
		elif clicks == 11: clip = "purse"
		elif travel and not mid: clip = "road"
		elif clicks == 14 and seen.has("finish"): clip = "victory"
	if clip != "": snap(clip+"_%05d"%frames)

func _process(_delta):
	if headless: RenderingServer.frame_post_draw.emit()
	if done or out.is_empty(): return
	frames += 1
	motion()
	if Time.get_ticks_msec() - last > (130000 if stage in ["fight","result"] else 72000):
		end(false)
		return
	var s = get_tree().current_scene
	if not is_instance_valid(s): return
	# A second table can coexist under the veil, with a generated node name.
	var scene := "Table" if s.scene_file_path == "res://scenes/table/table.tscn" else str(s.name)
	if prev != s.get_instance_id():
		prev = s.get_instance_id()
		note("scene/"+scene)
	if old_gold != RunState.gold or old_upgrade != RunState.hero_upgrade_ids.size():
		old_gold = RunState.gold
		old_upgrade = RunState.hero_upgrade_ids.size()
		note("balance")
	if busy: return
	var road = get_tree().root.get_node_or_null("TravelTransition")
	if road != null:
		if not travel:
			note("road",{"duration":road.duration()})
			travel = true
			mid = false
		if not mid and road.elapsed > 1.25:
			mid = true
			snap("travel"+str(deal))
		if jump and not seen.has(road.get_instance_id()) and valid(road.skip_button):
			seen[road.get_instance_id()] = true
			click(road.skip_button,"jump"+str(deal),stage)
		return
	elif travel:
		note("road_end")
		travel = false
	if SceneTransition._busy: return
	match stage:
		"menu":
			if scene == "Main" and frames >= 3 and valid(s.start_button):
				click(s.start_button,"menu","intro")
		"intro":
			if scene == "Intro" and s.frame_index == page and not s.transitioning:
				if skip: click(s.skip_button,"skip","role")
				else:
					click(s.next_button,"page"+str(page+1),"role" if page == 5 else "intro")
					if busy: page += 1
		"role":
			if scene == "ClassSelect": click(s.card_buttons[who],"role","confirm")
		"confirm":
			if scene == "ClassSelect" and s.selected_role == who: click(s.confirm_button,"confirm","table")
		"table","back":
			if scene != "Table" or s.has_node("TableEncounter"): return
			if stage == "back" and ((s.can_open_table_modal() and valid(s.offer_buttons[0])) or valid(s.wager_refuse_button)):
				if shots:
					busy = true
					await get_tree().create_timer(0.85).timeout
				note("returned",{"wager":valid(s.wager_refuse_button),"offers":RunState.current_offer_ids})
				snap("returned")
				end(RunState.hero_upgrade_ids.has(chosen))
				return
			if valid(s.wager_refuse_button):
				click(s.wager_accept_button if accept else s.wager_refuse_button,("accept" if accept else "refuse")+str(deal),"table")
				return
			if not s.can_open_table_modal() or not valid(s.offer_buttons[0]): return
			var target = s.offer_buttons[0]
			for id in ["lost_purse","moon_seal","ash_rest","borrowed_boots","debtor_bones"]:
				for button in s.offer_buttons:
					if valid(button) and button.get_meta("card_id","") == id:
						target = button
						break
				if target.get_meta("card_id","") == id: break
			active = target.get_meta("card_id","")
			var fight: bool = RunState.get_card(active).resolution_type == "combat"
			deal = RunState.cards_resolved + 1
			note("deal",{"hall":s.has_node("DealerHall"),"offers":RunState.current_offer_ids,"slot":RunState.forced_combat_slots[0]+1,"target":active,"combat":fight})
			click(target,"table"+str(deal),"prep" if fight else "event")
		"event","receipt":
			var event = s.get_node_or_null("TableEncounter") if scene == "Table" else s
			if event == null: return
			if stage == "receipt":
				click(event.get("continue_button"),"receipt"+str(deal),"table")
			else:
				var r = event.get_node_or_null("TableRitual")
				if r and r.deal and r.deal.opening:
					if not seen.has("ritual"+str(deal)):
						seen["ritual"+str(deal)] = true
						note("ritual"+str(deal))
					return
				var first = event.get("choice_a")
				if not valid(first): first = event.get("choice_b")
				if not valid(first): first = event.get("leave_button")
				click(first,"choice"+str(deal),"receipt")
		"prep":
			if scene == "Battle" and s.combat_plan_controller and s.combat_plan_controller.ui:
				click(s.combat_plan_controller.ui.start_button,"prep","fight")
		"fight":
			if s.combat_live:
				note("live",{"debt":RunState.wizard_debt_active,"mark":RunState.wizard_mark_danger_active,"status":s.status_label.text})
				stage = "result"
		"result":
			if not seen.has("mid") and s.combat_elapsed > 2.0:
				seen.mid = true
				snap("battle")
				note("status",{"debt":RunState.wizard_debt_active,"caption":s.status_label.text})
				if accept and not (RunState.wizard_debt_active and "Ставка сделана" in s.status_label.text):
					push_error("Accepted wager was not shown")
			if s.battle_finished:
				if not seen.has("finish"):
					seen.finish = true
					note("finish",{"won":RunState.last_battle_won,"elapsed":s.combat_elapsed})
				if valid(s.continue_button):
					if not RunState.last_battle_won:
						snap("defeat")
						end(false)
						return
					click(s.continue_button,"victory","reward")
		"reward":
			if scene == "Reward" and not s.reward_input_locked and is_instance_valid(s._development):
				var b = s._development.get_node_or_null("Option0")
				if valid(b):
					chosen = s.option_ids[0]
					note("options",{"options":s.option_ids,"mode":s.reward_mode,"choice":chosen})
					click(b,"reward","back")
