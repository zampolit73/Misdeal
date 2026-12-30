extends SceneTree

# D285 tests the real live Godot dossier, not the approved static mockup.
# Load dynamically AFTER creating /root/RunState in script-mode test.
const PORTRAITS := ["knight", "ranger", "mage"]

func _initialize() -> void:
	call_deferred("_verify")

func _verify() -> void:
	var state: Node = root.get_node_or_null("RunState")
	if state == null:
		state = (load("res://scripts/core/run_state.gd") as Script).new() as Node
		state.name = "RunState"
		root.add_child(state)
	state.call("reset_run")
	if not state.call("choose_protagonist", "knight"):
		_fail("cannot choose starting Knight")
		return
	# D288 opt-in style contract: DS3 is usable but does not globally override DS2.
	var kit := load("res://scripts/ui/misdeal_ds3.gd") as Script
	var reference_plate := kit.make_plate(Color(0.1, 0.2, 0.3, 0.9), Color(0.8, 0.6, 0.4, 1), 2, 7) as StyleBoxFlat
	if reference_plate == null or reference_plate.border_width_left != 2 or reference_plate.shadow_size != 7 or reference_plate.content_margin_left != 5.0:
		_fail("D288 native DS3 style helper contract invalid")
		return
	for surface in ["table", "dossier", "battle"]:
		var surface_plate := kit.make_surface(surface) as StyleBoxFlat
		if surface_plate == null or surface_plate.border_width_left < 1:
			_fail("D288 DS3 surface material missing: " + surface)
			return
	var test_button := Button.new()
	kit.apply_action(test_button, true)
	if test_button.get_theme_stylebox("normal") == null or test_button.get_theme_stylebox("disabled") == null:
		_fail("D288 DS3 button states missing")
		return
	test_button.free()
	var packed := load("res://scenes/table/squad_status.tscn") as PackedScene
	var dossier := packed.instantiate() as Control
	if dossier == null:
		_fail("dossier scene invalid")
		return
	root.add_child(dossier)
	await process_frame
	for role in PORTRAITS:
		var btn := dossier.get_node_or_null("Frame/" + role.capitalize() + "Button") as Button
		if btn == null or btn.get_node_or_null("MiniPortrait") == null or btn.get_node_or_null("RoleStatus") == null:
			_fail("real portrait role card missing: " + role)
			return
		var pic := btn.get_node("MiniPortrait") as TextureRect
		if pic.texture == null or pic.texture.get_width() != 640:
			_fail("runtime class portrait failed: " + role)
			return
	var main_portrait := dossier.get_node("Frame/PortraitFrame/Portrait") as TextureRect
	var frame := dossier.get_node("Frame/PortraitFrame") as Panel
	# The approved Codex supersedes the old D285/D287 tall panel. Verify
	# the production book, live portrait, readable stats and real slots.
	var book := dossier.get_node_or_null("Frame/CodexBook") as TextureRect
	if book == null or book.texture == null or book.mouse_filter != Control.MOUSE_FILTER_IGNORE:
		_fail("approved Codex book missing")
		return
	if main_portrait.texture == null or main_portrait.texture.get_size() != Vector2(640, 960) or frame.get_rect() != Rect2(44, 78, 308, 530) or main_portrait.get_rect() != Rect2(0, 0, 308, 530) or not frame.clip_contents:
		_fail("Codex portrait source or visible bounds changed")
		return
	var stats := dossier.get_node("Frame/Stats") as RichTextLabel
	# The approved living spread fills the left illustration up to the text column.
	if frame.get_rect().intersects(stats.get_rect()) or main_portrait.material == null:
		_fail("Living portrait covers the stats or lost its edge shading")
		return
	if not dossier.has_node("Frame/TurningLeaf") or not dossier.has_node("Frame/FolioDetail"):
		_fail("Living dossier lacks the animated leaf or the seals")
		return
	var role_caption := dossier.get_node("Frame/RoleDescription") as Label
	if stats.get_theme_font_size("normal_font_size") < 14 or stats.size.y < 200 or not stats.scroll_active:
		_fail("Codex stats legibility regression")
		return
	if dossier.get_node("Frame/PortraitRubyCrest").visible or dossier.get_node("Frame/HeroInfoRule").visible:
		_fail("historical ornaments overlap the Codex")
		return
	for idx in 3:
		var gem := dossier.get_node_or_null("Frame/UpgradeGem%d" % (idx + 1)) as Panel
		var slot := dossier.get_node_or_null("Frame/RelicSlot%d" % (idx + 1)) as Panel
		if gem == null or slot == null or slot.get_node_or_null("D414ArtifactImage") == null:
			_fail("live Codex progression/relic slot hierarchy missing")
			return
	if dossier.get_node("Frame/HeroName").text != "Рыцарь" or stats.text.is_empty():
		_fail("Knight/real stats absent")
		return
	if not stats.text.contains("330") or role_caption.text.is_empty():
		_fail("effective solo Knight stats or description not sourced")
		return
	if (dossier.get_node("Frame/UpgradeCount") as Label).text != "0 / 3":
		_fail("progress count differs from real RunState")
		return
	var footer := dossier.get_node("Frame/CommonPanel") as Panel
	if not (footer.get_node("Summary0") as Label).text.contains("1 / 3"):
		_fail("real party count not shown in segmented footer")
		return
	for role in ["ranger", "mage"]:
		dossier.call("_select_role", role, false)
		if dossier.get_node("Frame/HeroName").text.is_empty():
			_fail("role switch cleared name: " + role)
			return
		if not (dossier.get_node("Frame/Specialization") as Label).text.contains("НЕ РАЗЫГРАНА"):
			_fail("unavailable companion fate not preserved: " + role)
			return
		if (dossier.get_node("Frame/RelicCount") as Label).text != "—":
			_fail("unavailable companions got false relics")
			return
	dossier.call("_select_role", "knight", false)
	if not (dossier.get_node("Frame/CommonPanel/Strength") as Label).text.contains("ОДИНОЧКА"):
		_fail("solo party modifiers not displayed")
		return
	var source := dossier.get_node("Frame/BuildList") as RichTextLabel
	if not source.text.contains("Пока без личного развития"):
		_fail("real empty upgrades message missing")
		return
	(dossier.get_node("Frame/CloseButton") as Button).emit_signal("pressed")
	await create_timer(0.28).timeout
	if is_instance_valid(dossier):
		_fail("close button did not dismiss squad dossier")
		return
	print("D285_SQUAD_DOSSIER_NATIVE_PASS: three portrait cards, role fates, true solo stats, live upgrade/relic states, segmented footer and close")
	quit(0)

func _fail(reason: String) -> void:
	push_error("D285_SQUAD_DOSSIER_FAIL: " + reason)
	quit(1)
