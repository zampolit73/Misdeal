extends "res://scripts/dev/act2_campaign_handoff_smoke.gd"
## Production scenes and atomic slot, isolated QA path. Controlled battle results.
var CODEC: GDScript
var service: RefCounted
var path: String
var host: Control
var view: Control

func _read() -> Dictionary:
	return service.read_slot(state)

func _dispose_view() -> void:
	if not is_instance_valid(view):return
	for child in view.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	view.free()
	view=null

func _mount(scene: String) -> Control:
	_dispose_view()
	view=load(scene).instantiate()
	root.add_child(view)
	current_scene=view
	await process_frame
	return view

func _wait_scene(scene: String) -> bool:
	var transition:=root.get_node("SceneTransition")
	var deadline:=Time.get_ticks_msec()+15000
	while Time.get_ticks_msec()<deadline:
		RenderingServer.frame_post_draw.emit()
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path==scene and not transition.get("_busy"):
			view=current_scene
			return true
	return _check(false,"scene routing timed out: "+scene)

func _reopen() -> bool:
	var saved:=_read()
	if not _check(not saved.is_empty(),"read valid v4 checkpoint: "+service.error_message): return false
	await _mount(SAVE.CAMPAIGN)
	if not _check(is_instance_valid(view.deck),"production resume: "+service.error_message): return false
	host=view.deck
	_check(CODEC.route_snapshot(host.route)==saved.road,"exact route, RNG, offered and history restored")
	_check(MEMORY.instance().run_uid==saved.memory_run,"unchanged run UID")
	_check(_read()==saved,"loading is read-only")
	return true

func _start(index: int, route_through_menu: bool=false, no_relic: bool=false, route_seed: int=713) -> bool:
	_dispose_view()
	for suffix in ["",".bak",".tmp"]:
		DirAccess.remove_absolute(path+suffix)
	_finish(state,["ranger","knight"],index)
	if no_relic:
		# The shared handoff fixture now grants several expansion relics.
		# Remove ALL through the production API, preserving health clamping.
		for artifact_id: String in state.artifact_ids.duplicate():
			state.remove_artifact(artifact_id)
		if not _check(state.artifact_ids.is_empty(), "no-relic source fixture is actually empty"):
			return false
	# Act I route completed by a controlled legitimate RunState fixture.
	await _mount("res://scenes/run_end/run_end.tscn")
	if not _check(view._new_run.text=="НА ЮЖНУЮ ДОРОГУ","normal victory action"): return false
	var source:=_read()
	if not _check(not source.is_empty() and source.version==3 and service.continue_scene(state,source)==SAVE.CAMPAIGN,"finished Act I eligible from actual slot"): return false
	if route_through_menu:
		await _mount("res://scenes/main/main.tscn")
		_check(not view.get_node("ContinueButton").disabled,"main Continue accepts completed Act I")
		view.get_node("ContinueButton").pressed.emit()
	else:
		view._enable_new_run()
		view._new_run.pressed.emit()
	if not await _wait_scene(SAVE.CAMPAIGN): return false
	source=_read()
	if not _check(is_instance_valid(view.comic),"production gateway shows comic"): return false
	view.route_seed=route_seed
	view.comic.step(4)
	await process_frame
	_check(_read()==source,"comic not yet writes v4")
	if not _check(view.continue_to_road(),"production landing: "+service.error_message): return false
	host=view.deck
	var data:=_read()
	if not _check(not data.is_empty() and data.version==4,"first v4 valid"): return false
	_check(data.source==source and data.memory_run==source.memory_run,"exact immutable Act I source")
	_check(data.state.gold==source.state.gold and data.state.hero_current_hp==source.state.hero_current_hp and data.state.party_roles==source.state.party_roles,"no reset or free heal")
	_check(service.read_slot(state,path+".bak")==source,"Act I backup preserved at handoff")
	_check(service.continue_scene(state,data)==SAVE.CAMPAIGN,"v4 Continue target")
	if not await _reopen(): return false
	var pause:=root.get_node("RunMenu")
	if index == 1:
		for key in [KEY_R, KEY_TAB, KEY_A, KEY_M]:
			var input := InputEventKey.new()
			input.keycode = key
			input.pressed = true
			root.push_input(input)
			await process_frame
			_check(view.has_table_modal() and not host.choose_card(host.route.offered[0].id), "shared navigation key opens a safe modal: " + str(key))
			var escape := InputEventKey.new()
			escape.keycode = KEY_ESCAPE
			escape.pressed = true
			root.push_input(escape)
			for frame in range(30):
				await process_frame
			_check(not view.has_table_modal() and not is_instance_valid(pause.menu) and _read() == data, "Escape closes modal before pause and preserves checkpoint: " + str(key))
	_check(pause.safe_scene()==SAVE.CAMPAIGN and pause.checkpoint(),"normal pause accepts persisted Act II")
	pause.open_menu()
	pause.load_now()
	if not await _wait_scene(SAVE.CAMPAIGN):return false
	host=view.deck
	_check(CODEC.route_snapshot(host.route)==data.road and _read()==data,"pause Load uses actual scene routing and identical checkpoint")
	return true

func _tapestry_key(code: Key) -> void:
	for pressed in [true, false]:
		var key := InputEventKey.new()
		key.keycode = code
		key.pressed = pressed
		root.push_input(key)
	for frame in range(3):
		await process_frame

func _check_tapestry(expected: int) -> void:
	# The previous event/fight checkpoint has been loaded into the production deck.
	for frame in range(20):
		await process_frame
	var saved := _read()
	var unlocked: Array = MEMORY.instance().unlocked.duplicate()
	var source: Button = host.table_view.get_node("MemoryWindow")
	await _tapestry_key(KEY_M)
	var loom: Control = host._table_modal
	if not _check(is_instance_valid(loom) and loom.name == "RoadTapestry", "M opens the Southern Road tapestry"):
		return
	_check(loom.pages.size() == expected and loom.selected == expected - 1, "latest chapter after Continue")
	loom.actions.toggle.pressed.emit()
	_check(loom.detail and not host.choose_card(host.route.offered[0].id), "story blocks card acceptance")
	await _tapestry_key(KEY_ESCAPE)
	_check(not loom.detail and loom.selected == expected - 1, "Escape returns to the selected place")
	if expected == 4:
		loom.actions.glass.pressed.emit()
		_check(is_instance_valid(loom.castle) and loom.castle.profile == MEMORY.instance(), "Act I glass reuses the campaign collection")
		await _tapestry_key(KEY_ESCAPE)
		_check(not is_instance_valid(loom.castle) and loom.stage.visible, "glass returns to the tapestry")
	await _tapestry_key(KEY_ESCAPE)
	_check(not view.has_table_modal() and not paused and root.gui_get_focus_owner() == source, "tapestry returns focus without pausing")
	_check(_read() == saved and CODEC.route_snapshot(host.route) == saved.road and MEMORY.instance().unlocked == unlocked, "unchanged slot, RNG, offers and glass")
	print("TAPESTRY_CHECKPOINT ", expected, " cards=", host.route.history.size())

func _block_write() -> void:
	DirAccess.remove_absolute(path+".tmp")
	_check(DirAccess.make_dir_absolute(path+".tmp")==OK,"forced temp write failure")

func _unblock_write() -> void:
	DirAccess.remove_absolute(path+".tmp")

func _check_payment_preview(option: Dictionary) -> void:
	var balance: int = state.gold
	var price := -int(option.gold)
	var path_to_choice := "EventChoices/" + String(option.id)
	var button: Button = host.screen.get_node(path_to_choice)
	var preview := "−%d золота · останется %d" % [price, balance - price]
	_check(button.get_node("Copy/Cost").text == preview and button.accessibility_description.contains(preview), "paid card and reader show remaining gold")
	state.gold = price - 1
	host._show_card()
	button = host.screen.get_node(path_to_choice)
	_check(button.disabled and button.get_node("Copy/Availability").text == "Не хватает 1 золота", "one coin short shows exact deficit")
	_check(not host.choose_event(option.id) and state.gold == price - 1, "blocked purchase does not spend")
	state.gold = price
	host._show_card()
	button = host.screen.get_node(path_to_choice)
	_check(not button.disabled and button.get_node("Copy/Cost").text.ends_with("останется 0"), "exact price remains payable")
	state.gold = balance
	host._show_card()

func _event(failure: bool=false) -> bool:
	var saved:=_read()
	var card: Dictionary=host.route.offered[0]
	if failure:
		_block_write()
		_check(not host.choose_card(card.id) and _read()==saved and CODEC.route_snapshot(host.route)==saved.road,"failed choice rolls back pair and RNG")
		_unblock_write()
	if not _check(host.choose_card(card.id),"event card selection: "+service.error_message): return false
	var active:=_read()
	_check(active.phase=="card" and active.road.active==card.id,"active card checkpoint")
	if not await _reopen(): return false
	var option: Dictionary=host.route.options(state).filter(func(o):return o.enabled)[0]
	if failure:
		_check_payment_preview(option)
		_block_write()
		_check(not host.choose_event(option.id) and _read()==active and CODEC.route_snapshot(host.route)==active.road and state.gold==active.state.gold and state.hero_current_hp==active.state.hero_current_hp,"failed event rolls back payment and route")
		_unblock_write()
	if not _check(host.choose_event(option.id),"event resolved: "+service.error_message): return false
	var done:=_read()
	if failure:
		_check(done.state.gold == active.state.gold + int(option.gold), "one payment after failed write")
	_check(done.phase=="offer" and done.road.history.size()==active.road.history.size()+1,"event checkpoint before travel")
	_check(not host.choose_event(option.id) and _read()==done,"no duplicate event")
	return await _reopen()

func _combat_card() -> bool:
	var cards: Array=host.route.offered.filter(func(c):return c.has("fight"))
	if not _check(not cards.is_empty(),"fight offered"):return false
	if not _check(host.choose_card(cards[0].id),"choose fight: "+service.error_message):return false
	if not await _reopen():return false
	host.start_battle()
	_check(root.get_node("RunMenu").safe_scene().is_empty(),"pause cannot save partial battle")
	if not _check(is_instance_valid(host.battle),"actual combat opens: "+service.error_message):
		return false
	return _check(host.campaign_live and host.battle.has_node("UnitsLayer/CombatRangedFeedback")
		and not host.battle.has_node("UnitsLayer/CombatReadabilityPreview"), "live Act II attaches the production ranged layer, without QA melee")

func _win(failure: bool=false) -> bool:
	if not await _combat_card():return false
	return await _finish_win(failure)

func _finish_win(failure: bool) -> bool:
	var before:=_read()
	if failure:
		_block_write()
		host.battle._on_target_preview_toggled(true)
	host.battle._finish_battle(true)
	if failure:
		_check(_read()==before and state.gold==before.state.gold and CODEC.route_snapshot(host.route)==before.road,"failed fight save rolls back reward and route")
		var result: Control = host.battle
		var note: Label = result.get_node("ResultOverlay/ResultNote")
		var encounter: Label = result.get_node("ResultOverlay/ResultEncounter")
		result.continue_button.pressed.emit()
		await process_frame
		_check(_read()==before and not result.continue_button.disabled, "second failed write keeps retry enabled")
		_check(not note.get_rect().intersects(encounter.get_rect()), "retry error clears encounter title")
		_unblock_write()
		result.continue_button.pressed.emit()
		result.continue_button.pressed.emit()
		await process_frame
		var saved := _read()
		if _check(is_instance_valid(host.battle) and host.phase=="battle", "successful retry keeps reward visible"):
			_check(result.result_subtitle.text==saved.message and result.continue_button.text=="К СТОЛУ" and not result.continue_button.disabled, "committed payout replaces retry action")
			_check(not host.screen.has_node("CampaignSaveError") and note.text=="Результат сохранён", "stale error gone")
			result.continue_button.pressed.emit()
			await process_frame
			_check(_read()==saved and host.phase!="battle", "continue leaves committed reward unchanged")
	var after:=_read()
	if not _check(not after.is_empty() and after.phase in ["offer","epilogue"],"fight result saved before continue: "+service.error_message):return false
	_check(after.state.deals_survived==before.state.deals_survived+1,"one cumulative battle win")
	return await _reopen()

func _check_rematch_win() -> void:
	# Seed 34 offers Two Uniforms and Water Gate on consecutive cards.
	if not await _start(3, true, true, 34) or not await _event() or not await _combat_card():
		return
	host.battle._finish_battle(false)
	var pending := _read()
	if not _check(pending.phase == "last_deal" and pending.state.artifact_ids.is_empty(), "HP deal before rematch"):
		return
	var cost: float = state.get_last_deal_hp_cost()
	host.battle.last_deal_accept_button.pressed.emit()
	await process_frame
	var paid := _read()
	if not _check(CODEC.is_paid_rematch(paid) and paid.state.last_deal_hp_penalty == cost, "HP charged once"):
		return
	if not await _reopen(): return
	_check(host.screen.find_child("DealReceipt", true, false) != null and host.screen.find_child("DealSpentWarning", true, false) == null, "rematch shows only its receipt")
	host.start_battle()
	if not await _finish_win(true): return
	var won := _read()
	_check(won.state.gold == paid.state.gold + 9 and won.road.history.size() == 2 and won.road.history.back().id == "act2_two_uniforms", "one reward and one history row after retry and reload")
	_check(won.state.last_deal_used and won.state.last_deal_hp_penalty == cost, "victory keeps the paid cost")
	if not _check(host.choose_card("act2_water_gate"), "next combat offered"): return
	if not await _reopen(): return
	var warning := host.screen.find_child("DealSpentWarning", true, false) as Label
	_check(warning != null and warning.text.contains("Поражение завершит забег") and host.screen.find_child("DealReceipt", true, false) == null, "next fight warns of terminal loss without stale payment")
	host.start_battle()
	host.battle._finish_battle(false)
	var lost := _read()
	_check(lost.finished and lost.road.defeated and not lost.state.last_deal_pending and not host.battle.last_deal_accept_button.visible, "later defeat offers no second deal")
	_check(lost.state.gold == won.state.gold and lost.state.last_deal_hp_penalty == cost and lost.state.deals_survived == won.state.deals_survived, "later loss keeps reward and cost unchanged")
	var book: RefCounted = ARCHIVE.new()
	book.open_profile(path + ".archive")
	var record: Dictionary = book.history[lost.memory_run].act2
	_check(lost.memory_run == paid.memory_run and record.finished and not record.won and record.last_deal and record.cards == 2, "same archive record ends on card III")

func _check_chronicle() -> void:
	var book: Control = load("res://scripts/ui/wizard_chronicle.gd").new()
	root.add_child(book)
	var legacy := {"role":"knight", "party":["knight"], "style":"", "oath":0, "last_deal":false,
		"relics":[], "card":13, "won":true, "date":"2026-12-16T12:00:00"}
	var entry := legacy.duplicate(true)
	entry.date = "2026-12-15T12:00:00"
	var road := {"cards":7.0, "date":"2026-12-17T14:15:00", "won":false, "finished":false,
		"ending":"", "last_deal":true, "relics":["blind_quiver"]}
	entry.act2 = road
	var history := {"old":legacy, "current":entry}
	var original := history.duplicate(true)
	book.set_history(history, "")
	_check(book._outcome.text == "II · В ПУТИ" and book._date.text.contains("VIII") and book._date.text.contains("17.12.2026"), "road date sorts ahead of later Act I victory")
	_check(book._loot_label.text == "Реликвии (1)" and book._last_deal.text.ends_with(": использована"), "road inventory and deal")
	_check(original == history, "display does not rewrite achievements or history")
	road.finished = true
	book.set_history(history, "")
	_check(book.first_record().get_node("Outcome").text == "II · Поражение" and book._outcome.text == "II · ПОРАЖЕНИЕ", "road defeat overrides Act I victory")
	road.cards = 12
	road.won = true
	road.finished = false
	book.set_history(history, "")
	_check(book._outcome.text == "II · У ВОРОТ" and book._summary.text.contains("Решите"), "pending grain choice")
	road.finished = true
	var endings := {"city":"город", "villages":"деревням", "divide":"ведомости"}
	for ending in endings:
		road.ending = ending
		book.set_history(history, "")
		_check(book._outcome.text == "II · ПОБЕДА" and book._date.text.contains("XIII") and book._summary.text.contains(endings[ending]) and book.first_record().tooltip_text.contains(book._summary.text), "chronicle ending " + ending)
	book._rows[1].pressed.emit()
	_check(book._summary.text.is_empty() and book._outcome.text == "ПОБЕДА" and book._loot_label.text == "Реликвии (0)", "legacy row clears road detail")
	entry.act2 = {"cards":99}
	book.set_history({"current":entry}, "")
	_check(book._summary.text.is_empty() and book._outcome.text == "ПОБЕДА", "incomplete optional road data")
	book.free()

func _run() -> void:
	state=root.get_node("RunState")
	_check_chronicle()
	SAVE=load("res://scripts/core/run_save_service.gd")
	MEMORY=load("res://scripts/memory/memory_profile.gd")
	ARCHIVE=load("res://scripts/core/wizard_archive.gd")
	ENTRY=load(ENTRY_PATH)
	CODEC=load("res://scripts/core/act2_campaign_save.gd")
	SAVE.shared=SAVE.new()
	MEMORY.shared=MEMORY.new()
	ARCHIVE.shared=ARCHIVE.new()
	service=SAVE.instance()
	path="user://act2_campaign_v4_qa_%d.json" % Time.get_ticks_usec()
	service.path=path
	ARCHIVE.instance().open_profile(path+".archive")
	Engine.time_scale=4.0
	state.reset_run()
	state.choose_protagonist("knight")
	state.get_offer_cards()
	_check(service.write_slot(state),"legacy unfinished slot writes")
	var legacy:=_read()
	_check(legacy.version==3 and service.continue_scene(state,legacy)==SAVE.TABLE,"legacy unfinished Continue routes to normal Act I table")
	state.run_failed=true
	_check(service.write_slot(state) and not service.can_continue(state,_read()),"legacy defeat remains terminal")
	# Real animated offer, distinct from the restored-card route verified below.
	if await _start(1) and await _event():
		var fights: Array = host.route.offered.filter(func(c): return c.has("fight"))
		if _check(not fights.is_empty(), "fight available after horseshoe"):
			var selected: String = fights[0].id
			_check(host._commit_offer(selected, true), "accept printed combat card")
			for frame in 120:
				await process_frame
				if host.phase != "choosing": break
			_check(host.phase == "battle" and is_instance_valid(host.battle), "straight to deployment without extra confirmation")
			_check(_read().phase == "card" and _read().road.active == selected, "interruption restores the chosen card")
	if await _start(1):
		await _check_tapestry(1)
		var initial:=_read()
		var bad:=initial.duplicate(true)
		bad.road.offered[0]="unknown"
		_check(not service.validate(bad,state),"invalid card ID rejected")
		bad=initial.duplicate(true)
		bad.state.hero_current_hp.ranger=999999.0
		_check(not service.validate(bad,state),"invalid HP rejected")
		bad=initial.duplicate(true)
		bad.road.remaining[0]=bad.road.remaining[1]
		_check(not service.validate(bad,state),"duplicate card rejected")
		bad=initial.duplicate(true)
		bad.state.protagonist_role="mage"
		_check(not service.validate(bad,state),"identity change rejected")
		SAVE.new().restore_values(state,initial.source.state)
		_check(not service.write_slot(state) and _read()==initial,"stale v3 cannot overwrite v4")
		if await _reopen() and await _event(true) and await _win(true):
			var current:=_read()
			host._show_journal()
			var spread: Control = host.screen.get_node("JourneyJournal")
			_check(spread.slot_panels[0].get_node("CardTitle").text == host.route.history[0].title and spread.slot_panels[0].get_node("Art").texture != null, "road history renders real chosen face")
			_check(spread.road_view.rejected == 2 and not spread.boss_panel.visible, "real rejected count and secret XIII")
			spread.close()
			for frame in range(30):
				await process_frame
			_check(_read()==current and not view.has_table_modal(), "Fate review never changes persisted route")
			_check(current.state.battle_target_preview_enabled,"battle target preference persists")
			_check(not service.write_campaign(state,host.campaign_source,host.route,current.phase,current.message,current.formation,initial) and _read()==current,"stale campaign cannot overwrite a newer committed boundary")
			while host.route.history.size()<12:
				var cards: Array=host.route.offered
				var ok: bool
				if cards[0].has("fight"):
					ok=await _win()
				else:
					ok=await _event()
				if not ok: break
				if host.route.history.size() in [4, 8, 12]:
					await _check_tapestry(1 + floori(host.route.history.size() / 4.0))
			if _check(host.route.history.size()==12 and host.route.offered[0].id==host.RUN.BOSS_ID,"exact XIII after twelve"):
				if await _win():
					_check(host.phase=="epilogue","boss result resumes epilogue")
					_check(host.choose_ending("city"),"terminal ending: "+service.error_message)
					var final:=_read()
					_check(final.finished and final.road.ending=="city" and not service.can_continue(state,final),"terminal state cannot Continue")
					await _mount("res://scenes/main/main.tscn")
					_check(view.get_node("ContinueButton").disabled,"main disables Continue at terminal")
	if await _start(3,true) and await _event() and await _combat_card():
		_block_write()
		var before:=_read()
		host.battle._finish_battle(false)
		_check(_read()==before and not state.last_deal_pending and host.battle.continue_button.visible,"failed defeat save retains retry action")
		_unblock_write()
		host.battle.continue_button.pressed.emit()
		host.battle.continue_button.pressed.emit()
		await process_frame
		var pending:=_read()
		_check(not host.screen.has_node("CampaignSaveError"), "retry clears defeat error")
		var review: Button = host.battle.combat_plan_controller.review_button
		_check(review.has_focus() and not review.get_rect().intersects(host.battle.last_deal_accept_button.get_rect()), "retried deal retains safe separate review")
		if _check(not pending.is_empty() and pending.phase=="last_deal" and pending.state.last_deal_pending,"real pending Last Deal: "+service.error_message):
			await _mount("res://scenes/main/main.tscn")
			_check(view.status_label.text.contains("Последняя сделка ждёт решения") and not view.get_node("ContinueButton").disabled, "menu identifies pending choice")
			if await _reopen():
				_check(host.battle.battle_finished and host.battle.last_deal_accept_button.visible,"offer UI restored")
				_check(state.last_deal_offer_artifact_id==pending.state.last_deal_offer_artifact_id,"same payment on reload")
				_block_write()
				host.battle.last_deal_accept_button.grab_focus()
				host.battle.last_deal_accept_button.pressed.emit()
				_check(_read()==pending and state.last_deal_pending and not host.battle.last_deal_accept_button.has_focus(), "blocked campaign payment retains offer without payment focus")
				_unblock_write()
				host.battle.last_deal_accept_button.pressed.emit()
				await process_frame
				var paid:=_read()
				_check(paid.phase=="card" and paid.state.last_deal_used and not paid.state.last_deal_pending,"payment committed before retry: "+service.error_message)
				_check(not paid.state.artifact_ids.has(pending.state.last_deal_offer_artifact_id),"relic paid once")
				await _mount("res://scenes/main/main.tscn")
				_check(view.status_label.text.contains("Повторный бой оплачен"), "menu distinguishes a paid rematch")
				if await _reopen():
					var receipt := host.screen.find_child("DealReceipt",true,false) as Label
					_check(receipt != null and receipt.text.contains(paid.state.last_deal_payment_text), "restored card shows actual price")
					var later := paid.duplicate(true)
					later.message = "Победа"
					_check(not CODEC.is_paid_rematch(later), "used deal alone never marks later cards as paid")
					host.start_battle()
					if _check(is_instance_valid(host.battle),"paid retry restored"):
						host.battle._finish_battle(false)
						var terminal:=_read()
						_check(terminal.finished and terminal.road.defeated and not terminal.state.last_deal_pending and not service.can_continue(state,terminal),"second defeat terminal")
	if await _start(5,true,true) and await _event() and await _combat_card():
		# The actual event and battle checkpoint must not have granted a relic.
		_check(_read().state.artifact_ids.is_empty(), "no-relic battle checkpoint is actually empty")
		host.battle._finish_battle(false)
		var pending:=_read()
		if _check(pending.phase=="last_deal" and pending.state.last_deal_offer_artifact_id.is_empty(),"no relic preserves HP price"):
			_block_write()
			host.battle.last_deal_refuse_button.grab_focus()
			host.battle.last_deal_refuse_button.pressed.emit()
			_check(host.battle.last_deal_accept_button.disabled, "cannot pay during deferred refusal")
			await process_frame
			_check(_read()==pending and not host.battle.last_deal_accept_button.disabled and not host.battle.last_deal_refuse_button.disabled and not host.battle.last_deal_refuse_button.has_focus(), "failed refusal restores both choices with safe focus")
			_unblock_write()
			host.battle.last_deal_refuse_button.pressed.emit()
			await process_frame
			var declined:=_read()
			_check(declined.finished and declined.road.defeated and not declined.state.last_deal_used,"refused Last Deal terminal")
			var reopened: RefCounted=ARCHIVE.new()
			reopened.open_profile(path+".archive")
			_check(reopened.history.has(declined.memory_run) and reopened.history[declined.memory_run].act2.finished and not reopened.history[declined.memory_run].act2.won,"one archived UID carries terminal Act II outcome")
	await _check_rematch_win()
	_dispose_view()
	await process_frame
	# As in act2_red_sails_smoke, fixed FPS can outrun the mixer at shutdown.
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	await process_frame
	for suffix in ["",".bak",".tmp",".archive",".archive.bak",".archive.tmp"]:DirAccess.remove_absolute(path+suffix)
	service.path=""
	print("ACT II production save: %d/%d checks; %d failures" % [checks-failures,checks,failures])
	quit(0 if failures==0 else 1)
