extends Node

var out := OS.get_environment("RITUAL")
var tree: SceneTree
var failed := false

func _ready() -> void:
	if not out.is_empty():
		tree = get_tree()
		start.call_deferred()

func fail(reason: String) -> void:
	failed = true
	push_error(reason)
	tree.quit(1)

func shot(tag: String) -> void:
	get_viewport().get_texture().get_image().save_webp(out.path_join(tag+".webp"),true,0.92)

func start() -> void:
	await tree.process_frame
	# Player path only. This driver is mounted by CI in a disposable profile.
	match OS.get_environment("SAMPLE"):
		"well": await play("whispering_well",1,35,"knight","well",true)
		"altar": await play("black_altar",0,35,"knight","altar",true)
		"tithe": await play("black_altar",1,35,"knight","tithe",true)
		"plunder": await play("black_altar",2,35,"knight","plunder",true)
		"mask": await play("faceless_card",0,35,"knight","mask",true)
		"bribe": await play("faceless_card",1,35,"knight","bribe",true)
		"pyre": await play("faceless_card",2,35,"knight","pyre",true)
		"debt": await play("faceless_card",2,35,"knight","debt",true)
		"vacant": await play("faceless_card",3,35,"knight","vacant",true)
		"untouched": await play("faceless_card",3,35,"knight","untouched",true)
		"mask_fates":
			await play("faceless_card",0,35,"knight","reveal_relic",false)
			await play("faceless_card",0,35,"knight","reveal_upgrade",false)
			await play("faceless_card",0,35,"knight","reveal_relic_empty",false)
			await play("faceless_card",0,35,"knight","reveal_upgrade_empty",false)
			await play("faceless_card",1,15,"knight","bribe_scar",false)
		"mask_promises":
			await play("faceless_card",3,35,"knight","scarred_relic",false)
			await play("faceless_card",3,35,"knight","riskbound_upgrade",false)
			await play("faceless_card",3,35,"knight","scarred_empty",false)
			await play("faceless_card",3,35,"knight","riskbound_empty",false)
		"vault": await play("echo_crypt",0,35,"knight","vault",true)
		"breach": await play("echo_crypt",0,35,"knight","breach",true)
		"tribute": await play("echo_crypt",1,35,"knight","tribute",true)
		"voices": await play("echo_crypt",2,35,"knight","voices",true)
		"shut": await play("echo_crypt",3,35,"knight","shut",true)
		"echo_edges":
			await play("echo_crypt",0,35,"knight","bare",false)
			await play("echo_crypt",0,35,"knight","spent",false)
			await play("echo_crypt",1,35,"knight","plain",false)
			await play("echo_crypt",2,35,"knight","heard",false)
		"keep": await play("moon_seal",0,35,"knight","keep",true)
		"sell": await play("moon_seal",1,35,"knight","sell",true)
		"burn": await play("moon_seal",2,35,"knight","burn",true)
		"bowl": await play("moon_seal",3,35,"knight","bowl",true)
		"skim": await play("lost_purse",0,35,"knight","skim",true)
		"snatch": await play("lost_purse",2,35,"knight","snatch",true)
		"mercy": await play("lost_purse",3,35,"knight","mercy",true)
		"purse": await play("lost_purse",1,35,"knight","purse",true)
		"captive": await play("chained_prisoner",0,35,"ranger","captive",true)
		"key": await play("chained_prisoner",0,35,"knight","key",true)
		"search": await play("chained_prisoner",1,35,"ranger","search",true)
		"forsake": await play("chained_prisoner",2,35,"ranger","forsake",true)
		"irons":
			await play("chained_prisoner",1,10,"knight","relic_chain",false)
			await play("chained_prisoner",2,35,"knight","take_chain",false)
		"raise": await play("last_camp",0,100,"mage","raise",true)
		"gear": await play("last_camp",2,100,"mage","gear",true)
		"train": await play("last_camp",0,35,"knight","train",true)
		"moveon": await play("last_camp",3,35,"knight","moveon",true)
		"drill":
			await play("last_camp",1,35,"ranger","archer",false)
			await play("last_camp",2,35,"mage","spell",false)
			await play("last_camp",2,0,"ranger","broke",false)
		"camp": await play("last_camp",1,100,"mage","camp",true)
		"controls":
			await play("whispering_well",0,10,"knight","blood",false)
			await play("whispering_well",2,35,"ranger","leave",false)
			await play("whispering_well",1,35,"mage","relic",false)
			await play("black_altar",2,35,"mage","party",false)
			await play("chained_prisoner",3,35,"knight","decline",false)
			await play("last_camp",3,35,"knight","proceed",false)
		_: return fail("unknown fixture")
	if failed: return
	print("RITUAL_PASS")
	tree.quit()

func play(id: String, slot: int, coins: int, role: String, tag: String, movie: bool) -> void:
	RunState.reset_run()
	RunState.choose_protagonist(role)
	if tag in ["archer","spell"]: RunState.recruit_companion("knight","Camp fixture")
	var previous := str({"vault":"kept","breach":"sold","tribute":"kept","voices":"burned","shut":"left","spent":"kept","heard":"kept"}.get(tag,""))
	var exhausted := tag in ["bare","spent"]
	if id=="echo_crypt":
		if not previous.is_empty(): RunState.set_event_outcome("moon_seal",previous)
		if exhausted:
			for relic_id in RunState.get_available_artifact_ids(): RunState.add_artifact(relic_id)
		if RunState.get_available_artifact_ids().is_empty()!=exhausted: return fail("crypt stock setup")
	var expected_mask := str({"mask":"reveal_gold","debt":"burn_debt","pyre":"burn_gold","vacant":"witnessless","untouched":"leave"}.get(tag,tag))
	if id=="faceless_card":
		if tag=="debt": RunState.wizard_debt_active = true
		if tag=="bribe_scar" or tag.begins_with("scarred"): RunState.add_rescue_scar("ranger")
		if tag.begins_with("scarred"): RunState.add_rescue_scar("mage")
		if tag.begins_with("riskbound"): RunState.wizard_wagers_accepted = 2
		if tag=="vacant":
			RunState.lose_companion("mage","Faceless fixture")
			RunState.lose_companion("ranger","Faceless fixture")
		if tag in ["reveal_relic_empty","scarred_empty"]:
			for relic_id in RunState.get_available_artifact_ids(): RunState.add_artifact(relic_id)
		if tag in ["reveal_upgrade_empty","riskbound_empty"]:
			for i in RunState.MAX_EXTRA_HERO_UPGRADES: RunState.add_next_extra_hero_upgrade(role)
	var initial_upgrades: int = RunState.hero_upgrade_ids.size()
	var initial_relics: int = RunState.artifact_ids.size()
	RunState.gold = coins
	var damage_before: float = RunState.party_damage_bonus
	var health_before: float = RunState.party_hp_bonus
	var healer_cost := RunState.get_last_camp_healer_price() if id=="last_camp" else 0
	RunState.current_offer_ids.assign([id,"ash_rest"])
	tree.change_scene_to_file("res://scenes/table/table.tscn")
	await tree.scene_changed
	var table := tree.current_scene
	get_viewport().warp_mouse(Vector2(24,407))
	for i in 45:
		await tree.process_frame
		if i>15 and table.can_open_table_modal(): break
	if not table.can_open_table_modal(): return fail("table locked")
	var stage := table.get_node("DealerHall")
	var camera: Camera3D = stage.camera
	var pose := camera.global_transform
	var lens := camera.fov
	print("BEFORE ", tag," ",camera.global_transform)
	var button: Button = table.offer_buttons[0]
	if button.get_meta("card_id","") != id: return fail("missing offer")
	var index := 0
	var spray_frames := 0
	var variant := tag in ["blood","leave"]
	var heard := {}
	var traces := Vector2i.ZERO
	var root: Node
	var start_index := -1
	var paid := false
	button.pressed.emit()
	var next_frame := 0
	for frame in 205:
		next_frame = frame+1
		await RenderingServer.frame_post_draw
		if movie or variant: shot("%s_%03d" % [tag,frame])
		if not is_instance_valid(root):
			root = table.get_node_or_null("TableEncounter") if is_instance_valid(table) else null
			if root == null:
				if frame > 40: return fail("event missing")
				continue
			start_index = frame
		index = frame-start_index
		var view = root.choice_view
		# Frame zero still belongs to the table's offer animation. The stage
		# consumes the cleared lean on its next process tick.
		if index==0:
			print("OFFER END ",tag," ",camera.global_transform)
		if (index>0 and not camera.global_transform.is_equal_approx(pose)) or not is_equal_approx(camera.fov,lens):
			return fail("camera drift %s %d %s" % [tag,index,camera.global_transform])
		var props := stage.get_node("RitualProps")
		if id=="black_altar":
			for key in props.rite.played:
				if heard.has(key): continue
				heard[key] = true
				var entry: Array = props.rite.played[key]
				var sample := str(entry[0])
				print("ALTAR_SFX ",tag," ",frame," ",sample," ",entry[1]," ",entry[2])
				var file := FileAccess.open(out.path_join(sample+".ogg"),FileAccess.WRITE)
				file.store_buffer(FileAccess.get_file_as_bytes("res://assets/audio/act1/"+sample+".ogg"))
				file.close()
		if tag=="well" or variant:
			if not props.scenery.scale.is_equal_approx(Vector3.ONE): return fail("well resized")
			for key in props.foley.played:
				if heard.has(key): continue
				heard[key] = true
				var entry: Array = props.foley.played[key]
				var sample := str(entry[0])
				print("WELL_SFX ",tag," ",frame," ",sample," ",entry[1]," ",entry[2])
				if sample=="water":
					preload("res://scripts/event/well_foley.gd")._water().save_to_wav(out.path_join("water.wav"))
				else:
					var file := FileAccess.open(out.path_join(sample+".ogg"),FileAccess.WRITE)
					file.store_buffer(FileAccess.get_file_as_bytes("res://assets/audio/act1/"+sample+".ogg"))
					file.close()
		if tag=="well":
			if props.ground.visible and props.ground.strength>0.45:
				if props.after<0.0: traces.x += 1
				if props.after>2.35: traces.y += 1
			for drop in props.spray:
				if drop.visible:
					if props.impact<0.0: return fail("early splash")
					spray_frames += 1
					break
		if tag=="well" and props.choice==1 and props.after>=0.34 and props.after<=1.03:
			var held := props.parts[0] as Node3D
			if not held.visible or held.position.distance_to(props.grip.pinch(1))>0.1:
				return fail("coin separated from grasp")
		if tag=="key" and index>=85 and index<=101:
			print("BOW ",index," ",props.grip.pad(1)," ",props.irons.key_error)
		if movie and index in [18,32,55,78,82,87,92,98,110]:
			print("GRIP ",index," ",props.grip.pad(0)," ",props.grip.pad(1)," ",props.contact," ",props.parts[0].position)

		var deal := stage.get_node("KeeperDeal")
		var all_cards: int = (1<<view._cards.size())-1
		if not movie and index==14:
			var jump := InputEventAction.new()
			jump.action = &"ui_right"
			jump.pressed = true
			get_viewport().push_input(jump,true)
			jump.pressed = false
			get_viewport().push_input(jump,true)
		if movie and index in [9,14,18,23,29,34,41,116,121,126,133,141,148]:
			print("DEAL ",index," ",deal.dealt_touch," ",deal.delivered," ",deal.taken_touch," ",deal.collected)
		if index == (58 if movie else 18):
			if tag=="broke" and not view._cards[1].disabled: return fail("unfunded camp healer")
			if tag=="relic_chain" and not view._cards[0].disabled: return fail("unfunded key")
			if id == "whispering_well" and coins<25 and not view._cards[1].disabled: return fail("poor")
			if slot == 1 and view._cards[slot].disabled: return fail("invalid gate")
			view._cards[slot].grab_focus()
		if index == (69 if movie else 24):
			if deal.delivered!=all_cards or (movie and deal.dealt_touch!=all_cards): return fail("incomplete deal")
			if not camera.global_transform.is_equal_approx(pose) or not is_equal_approx(camera.fov,lens):
				return fail("camera changed")
			if stage != table.get_node("DealerHall"): return fail("replaced hall")
			for card in view._cards:
				var face := card.get_node("TablePrint") as Control
				if face.size.y<face.size.x*1.45 or not face.get_node("Rank").is_visible_in_tree():
					return fail("tarot")
				for label in face.get_children():
					if label is Label and label.get_line_count()*label.get_line_height()>label.size.y:
						return fail("overflow %s %s %s" % [tag,label.name,label.text])
				if not face.is_visible_in_tree() or not Rect2(0,0,1280,720).encloses(face.get_global_rect()):
					return fail("face bounds")
			shot(tag+"_open")
			print("IN EVENT ", tag, " ",camera.global_transform)
			for card in view._cards:
				print("CHOICE ",card.get_global_rect()," ",card.accessibility_description)
		if index == (80 if movie else (53 if variant else 26)):
			if view._cards[slot].disabled: return fail("disabled")
			if not view._cards[slot].has_focus(): return fail("focus")
			if id=="echo_crypt":
				if props.crypt.branch!=-1 or props.crypt.shown or props.crypt.clue or props.crypt.scar or props.crypt.payout!=0: return fail("crypt preview revealed choice")
				seed(235171)
			if id=="faceless_card":
				var prop_face = props.faceless
				if not prop_face.action.is_empty() or prop_face.turn!=0.0 or prop_face.peak!=0.0 or prop_face.counted!=0 or prop_face.mask.visible: return fail("faceless early reveal")
				# Only in the isolated capture. Choose a reproducible draw without
				# changing the offer, the resolver, or the game's random stream.
				var wanted := 1 if tag.begins_with("reveal_relic") else (2 if tag.begins_with("reveal_upgrade") else 0)
				for trial in range(330,400):
					seed(trial)
					if randi_range(0,2)==wanted:
						seed(trial)
						break
			var key := InputEventKey.new()
			key.keycode = KEY_ENTER
			key.pressed = true
			get_viewport().push_input(key,true)
			var lift := key.duplicate() as InputEventKey
			lift.pressed = false
			get_viewport().push_input(lift,true)
			paid = true
		if index == (158 if movie else (131 if variant else 99)):
			if (tag=="well" or variant) and (not heard.has(["pulse","drop","empty"][slot]) or not heard.has("withdraw")): return fail("missed well sound")
			var rest: int = all_cards ^ (1<<slot)
			if deal.collected!=rest or deal.taken_touch!=rest: return fail("wrong pickup")
			for i in view._cards.size():
				var page := view._cards[i].get_node("TablePrint") as Control
				if page.is_visible_in_tree()!=(slot==i) or deal.leaves[i].visible==(slot==i):
					return fail("wrong face")
				var seal := deal.presses[i].get_child(0).get_node("Seal") as Label
				if i!=slot and seal.visible: return fail("returned print still prompts choice")
			print("PRESS ",tag," ",deal.pressed_mask," ",deal.press_error)
			if deal.pressed_mask!=rest or deal.press_error>9.0: return fail("pickup before contact")
			print("KEPT ",tag," ",slot," RETURNED ",deal.collected)
			print("CONTACT ",tag," ",deal.rolled_out," ",deal.rolled_in," ",deal.contact_error)
			if deal.contact_error>0.012 or deal.rolled_in!=rest or (movie and deal.rolled_out!=all_cards):
				return fail("card edge lost contact")
			if tag=="well":
				print("WELL_TRACE ",traces)
				if traces.x<5 or traces.y<5: return fail("missing summon or retrieval")
				print("WELL_BLOCKING ",props.carry_samples," ",props.carry_error," ",props.crank_samples," ",props.crank_error)
				if props.carry_samples<12 or props.crank_samples<20 or props.carry_error>0.055 or props.crank_error>0.055: return fail("lost well grip")
				if props.scenery.visible or props.surface.visible or props.ground.visible or not props.ritual_complete: return fail("well not cleared")
			if tag=="well" and spray_frames<4: return fail("missing splash")
			if tag=="well" and (props.impact<0.0 or props.parts[0].visible): return fail("coin did not enter water")
			if movie and id=="black_altar":
				print("ALTAR_CHECK ",props.rite.grips," ",props.rite.hand_error," ",props.rite.hit," ",props.rite.peak)
				if props.rite.branch!=slot or props.rite.grips<10 or props.rite.hand_error>0.065 or not props.rite.handoff or props.rite.peak<0.8 or props.rite.altar.visible: return fail("altar blocking")
				if slot==0 and not props.rite.stream_seen: return fail("no blood stream")
				if slot==2 and (props.rite.pile.visible or not heard.has("paid")): return fail("unfinished scatter")
				if not heard.has("verdict"): return fail("altar sound")
			if id=="chained_prisoner":
				var item = props.irons
				var unlock := tag=="key"
				var free := tag in ["captive","key","relic_chain"]
				var paid_out := tag in ["search","take_chain"]
				print("CHAIN_TEST ",tag," ",item.grip_samples," ",item.grip_error," ",item.opened," ",item.knight.rise," ",item.played.keys())
				if unlock:
					print("CHAIN_KEY_ERROR ",item.key_error)
					if item.key_error>0.042: return fail("finger missed key bow")
				if not item.reaction or item.opened!=free or item.inserted!=unlock or item.money_out!=paid_out: return fail("wrong restraint action")
				if (item.knight.rise>0.99)!=free or item.played.has("open")!=free or item.played.has("gold")!=paid_out: return fail("prisoner release")
				if movie and (item.scene.visible or item.grip_samples<8 or item.grip_error>0.085): return fail("chain grip or cleanup")
				for strand in item.strands:
					print("CHAIN_PITCH ",tag," ",strand.longest," ",strand.floor_gap)
					if strand.longest>0.205 or strand.floor_gap< -0.002 or strand.detached!=free or not strand.dropped: return fail("lost chain constraint")
			if id=="last_camp":
				var hearth = props.hearth
				var wanted := slot if tag in ["raise","camp","gear","broke"] else slot+3
				print("CAMP_TEST ",tag," ",hearth.branch," ",hearth.grip_samples," ",hearth.grip_error," ",hearth.tip_samples," ",hearth.tip_error," ",hearth.peak," ",hearth.cooled)
				if hearth.branch!=wanted or not hearth.verdict: return fail("camp branch")
				if hearth.tip_samples<4 or hearth.tip_error>0.005 or not hearth.fire.kicked or hearth.peak<0.83: return fail("poker strike")
				if hearth.grip_samples.x<12 or (wanted!=6 and hearth.grip_samples.y<12) or hearth.grip_error.x>0.065 or hearth.grip_error.y>0.065: return fail("lost camp grip")
				if hearth.cooled!=(wanted in [2,6]): return fail("wrong embers")
				if not hearth.sound.played.has("stoke") or hearth.sound.played.has("price")!=(wanted<3): return fail("camp sound")
				if movie and (hearth.scene.visible or hearth.shadow.visible or hearth.fire.flare.light_energy>0.0 or hearth.sound.voice.playing): return fail("camp cleanup")
			if id=="lost_purse":
				var cash = props.purse
				print("PURSE_CHECK ",tag," ",cash.landed," ",cash.counted," ",cash.samples," ",cash.error," ",cash.played.keys())
				if cash.branch!=slot or cash.landed!=[3,7,11,0][slot] or cash.counted!=[1,2,3,0][slot]: return fail("purse count")
				if cash.samples.x<14 or cash.samples.y<4 or cash.error.x>0.06 or cash.error.y>0.06: return fail("purse grip")
				if cash.played.has("cinch")!=(slot==3) or cash.played.has("tap0")!=(slot<3): return fail("purse cues")
				if cash.scene.visible or cash.shadow.visible or cash.shine.light_energy>0.0: return fail("purse cleanup")
			if id=="faceless_card":
				var prop_face = props.faceless
				var handoff := expected_mask.ends_with("_relic") or expected_mask.ends_with("_upgrade") or expected_mask.begins_with("bribe")
				var refused := expected_mask=="leave"
				var burned := expected_mask.begins_with("burn_")
				print("MASK_GRIP ",tag," ",prop_face.samples," ",prop_face.grip_error," relief ",prop_face.peak," counted ",prop_face.counted," prize ",prop_face.reward," sounds ",prop_face.played.keys())
				if prop_face.action!=expected_mask or prop_face.leaving!=refused: return fail("faceless staging")
				if prop_face.samples.x<12 or prop_face.samples.y<12 or prop_face.grip_error.x>0.055 or prop_face.grip_error.y>0.055: return fail("faceless lost grip")
				if (prop_face.peak>0.93)==refused or prop_face.erased==refused or (prop_face.turn>0.999)==refused: return fail("faceless turn")
				if prop_face.fire_seen!=burned or prop_face.debt!=(tag=="debt") or prop_face.played.has("free")!=(tag=="debt"): return fail("faceless fire")
				if prop_face.image_seen!=handoff or (handoff and prop_face.mats[0].get_shader_parameter("prize_art")==null): return fail("faceless image")
				if handoff and prop_face.reward!=(RunState.artifact_ids.back() if expected_mask.ends_with("_relic") else RunState.get_last_hero_upgrade_id()): return fail("wrong portrait reward")
				if prop_face.payment*5!=RunState.gold-coins or prop_face.counted!=absi(prop_face.payment): return fail("faceless coins")
				if movie and (prop_face.body.visible or prop_face.shadow.visible or prop_face.ash.ash.visible or prop_face.fire.visible or prop_face.spark.visible or prop_face.light.light_energy>0.0): return fail("faceless cleanup")
			if id=="echo_crypt":
				var crypt = props.crypt
				var held := previous=="kept"
				var clue := slot==2 or (slot==0 and held)
				var dispensed := (8 if held else 5) if slot==1 else (7 if slot==0 and exhausted else 0)
				print("CRYPT_GRIP ",tag," ",crypt.samples," ",crypt.grip_error," open ",crypt.peak," coins ",crypt.paid," relic ",crypt.reward," sounds ",crypt.played.keys())
				if crypt.branch!=slot or crypt.kept!=held or (crypt.kit.moon!=null)!=held: return fail("crypt seal")
				if crypt.samples.x<10 or crypt.samples.y<10 or crypt.grip_error.x>0.055 or crypt.grip_error.y>0.055: return fail("lost crypt handle")
				if crypt.peak<[1.36,1.36,0.86,0.0][slot] or (slot==3 and crypt.peak>0.15): return fail("crypt doors")
				if crypt.scar!=(slot==2 or (slot==0 and not held and not exhausted)): return fail("false blood price")
				if crypt.shown!=(slot==0 and not exhausted) or crypt.paid!=dispensed or crypt.echoes!=(3 if slot==2 else 0): return fail("crypt outcome")
				if crypt.shown and (crypt.reward!=RunState.artifact_ids.back() or crypt.icon.albedo_texture==null): return fail("crypt prize")
				if crypt.clue!=clue or crypt.played.has("orders")!=clue or not crypt.played.has("stop"): return fail("crypt orders")
				if movie and (crypt.body.visible or crypt.shadow.visible or crypt.ash.ash.visible or crypt.light.light_energy>0.0): return fail("crypt cleanup")
			if id=="moon_seal":
				var dial = props.lunar
				print("MOON_CHECK ",tag," ",dial.samples," ",dial.grip_error," ",dial.transfer_samples," ",dial.transfer_error," ",dial.peak," ",dial.paid," ",dial.played.keys()," adjust ",dial.max_adjustment)
				if dial.max_adjustment>0.055: return fail("seal leaves arm reach")
				if dial.branch!=slot or dial.samples.x<6 or dial.samples.y<6: return fail("seal timing")
				if dial.grip_error.x>0.055 or dial.grip_error.y>0.055: return fail("finger lost winding stud")
				if slot<2 and (dial.transfer_samples<6 or dial.transfer_error>0.055): return fail("finger lost seal")
				if dial.paid!=[2,6,0,0][slot] or dial.broken!=(slot==2) or dial.seated!=(slot==3): return fail("seal resolution")
				if dial.token.visible!=(slot in [0,3]) or dial.peak<0.79 or not dial.played.has("lock"): return fail("seal illumination")
				if dial.body.visible or dial.shadow.visible or dial.debris.visible or dial.light.light_energy>0.0: return fail("seal cleanup")
			if movie and props.contact<0.015: return fail("contact")
			if not paid or RunState.has_active_card() or RunState.cards_resolved != 1: return fail("resolve")
			print("RESULT ",tag," ", RunState.gold," ",RunState.party_roles," ",RunState.get_event_outcome(id)," travel ",not root.travel_context.is_empty())
			shot(tag+"_result")
			if not root.continue_button.visible or root.continue_button.disabled: return fail("continue")
			break
	if not paid: return fail("no action")
	if id=="faceless_card":
		var action := str(root.travel_context.get("visual_action",""))
		print("MASK_RESULT ",tag," ",action," ",RunState.gold-coins," ",RunState.artifact_ids.size()-initial_relics," ",RunState.hero_upgrade_ids.size()-initial_upgrades," ",RunState.wizard_debt_active)
		if action!=expected_mask: return fail("faceless action "+action+" expected "+expected_mask)
		var gain := int({"reveal_gold":60,"bribe":-30,"bribe_scar":-15,"burn_gold":20,"witnessless":50}.get(action,35 if action.ends_with("_empty") else 0))
		if RunState.gold!=coins+gain or RunState.wizard_debt_active: return fail("faceless money or debt")
		if RunState.artifact_ids.size()!=initial_relics+int(action.ends_with("_relic")): return fail("faceless relic")
		if RunState.hero_upgrade_ids.size()!=initial_upgrades+int(action.ends_with("_upgrade") or action.begins_with("bribe")): return fail("faceless upgrade")
		if slot==3 and action!="leave" and RunState.get_event_outcome(id)!=action.get_slice("_",0): return fail("faceless history")
	if id=="echo_crypt":
		var kept := previous=="kept"
		var payment := (5.0 if kept else 15.0) if slot==2 else (15.0 if slot==0 and not kept and not exhausted else 0.0)
		var gain := (40 if kept else 25) if slot==1 else (35 if slot==0 and exhausted else 0)
		if RunState.gold!=coins+gain or not is_equal_approx(RunState.party_hp_bonus,health_before-payment): return fail("crypt price")
		if not is_equal_approx(RunState.party_damage_bonus,damage_before+(1.5 if slot==2 else 0.0)): return fail("crypt damage")
		if RunState.artifact_ids.size()!=initial_relics+int(slot==0 and not exhausted): return fail("crypt relic")
		if RunState.get_event_outcome("moon_seal")!=previous or RunState.get_event_outcome(id)!=["opened","gold","listened","left"][slot]: return fail("crypt history")
		if RunState.has_castle_fact(RunState.CASTLE_FACT_CONFLICT)!=(slot==2 or (slot==0 and kept)): return fail("crypt clue")
		print("CRYPT_RESULT ",tag," ",previous," ",gain," ",payment," ",RunState.artifact_ids.size()-initial_relics)
	if id=="moon_seal":
		if RunState.gold!=coins+[10,30,0,0][slot]: return fail("seal gold")
		if RunState.get_event_outcome(id)!=["kept","sold","burned","left"][slot]: return fail("seal outcome")
		if not is_equal_approx(RunState.party_damage_bonus,damage_before+(1.0 if slot==2 else 0.0)): return fail("seal damage")
		if not is_equal_approx(RunState.party_hp_bonus,health_before-(10.0 if slot==2 else 0.0)): return fail("seal health")
	if id=="last_camp":
		var expected := coins
		if tag=="camp": expected -= healer_cost
		if tag in ["gear","broke"]: expected += 40
		if RunState.gold!=expected: return fail("camp price")
		if RunState.party_roles.has("knight")!=(tag not in ["gear","broke"]): return fail("camp party")
		print("CAMP_OUTCOME ",tag," ",root.result_label.text.get_slice("\n",0))
	if id=="chained_prisoner":
		var money := {"captive":35,"key":10,"search":60,"forsake":35,"take_chain":60,"decline":35}
		if money.has(tag) and RunState.gold!=money[tag]: return fail("prisoner payment")
		if RunState.party_roles.has("knight")!=(tag not in ["search","forsake"]): return fail("prisoner party")
		print("CHAIN_OUTCOME ",tag," ",root.result_label.text.get_slice("\n",0))
	if movie and root.travel_context.is_empty(): return fail("missing travel")
	if movie:
		if id=="black_altar":
			var result := str(RunState.get_event_outcome(id))
			if result!=["rescue_blood","rescue_gold","abandon_loot"][slot]: return fail("altar outcome")
			if RunState.gold!=[35,0,75][slot] or RunState.party_roles.has("mage")!=(slot!=2): return fail("altar cost or party")
		if tag=="well" and (RunState.gold!=10 or not RunState.party_roles.has("mage")): return fail("gold rescue")
		root.continue_button.pressed.emit()
		for i in 400:
			await RenderingServer.frame_post_draw
			if tag=="well" or id in ["black_altar","chained_prisoner","last_camp","lost_purse","moon_seal","echo_crypt","faceless_card"]: shot("%s_%03d" % [tag,next_frame+i])
			if i==23:
				if tree.root.find_children("*","Node",true,false).all(func(n: Node) -> bool: return n.scene_file_path!="res://scenes/travel/travel_transition.tscn"):
					return fail("missing live travel overlay")
				shot("travel")
			if not is_instance_valid(root):
				for tail in 22:
					await RenderingServer.frame_post_draw
					if tag=="well" or id in ["black_altar","chained_prisoner","last_camp","lost_purse","moon_seal","echo_crypt","faceless_card"]: shot("%s_%03d" % [tag,next_frame+i+1+tail])
				shot("returned")
				if tree.current_scene.scene_file_path != "res://scenes/table/table.tscn": return fail("route")
				print("RETURN ",tree.current_scene.scene_file_path)
				break
		if is_instance_valid(root): return fail("travel still open")
	if id=="lost_purse":
		if RunState.gold!=coins+[15,35,55,0][slot]: return fail("purse gold")
		if not is_equal_approx(RunState.party_hp_bonus,health_before+[0.0,-10.0,-25.0,0.0][slot]): return fail("purse health")
		if RunState.get_event_outcome(id)!=["safe","greedy","all_in","untouched"][slot]: return fail("purse outcome")
	if tag == "camp" and not RunState.party_roles.has("knight"): return fail("camp")
	if tag == "captive" and not RunState.party_roles.has("knight"): return fail("captive")
	if tag == "altar" and not RunState.party_roles.has("mage"): return fail("altar")
	if tag=="blood" and RunState.get_event_outcome(id)!="rescue_blood": return fail("scar")
	if tag=="leave" and RunState.get_event_outcome(id)!="leave_lost": return fail("lost")
