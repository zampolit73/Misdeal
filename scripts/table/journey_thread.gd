extends Node2D
## Attached to the existing Fate button, including Act II's shared table.
## Presentation only. No slot writes, deals, modal overlays or input capture.
const FONT := preload("res://scripts/battle/planning/battle_plan_skin.gd")
const GOLD := Color("f6cf87")
const INK := Color("150e0bef")
const SEAL := Color("983b2b")
const KEY := &"ux21_selected"
var count := 0
var returning := false
var show_receipt := true
var progress := 0.0
var art: Texture2D
var result := ""
var adverse := false

static func snapshot(state: Node, act: int, slot: int, id: String) -> Dictionary:
	var hp := 0
	for role in state.party_roles:
		hp += ceili(state.get_hero_current_hp(role))
	return {"act":act, "slot":slot, "id":id, "gold":state.gold, "hp":hp,
		"party":state.party_roles.size(), "items":state.artifact_ids.duplicate(),
		"skills":state.hero_upgrade_ids.duplicate(), "scar":state.rescue_scar_roles.size(),
		"danger":state.wizard_mark_danger_active, "debt":state.wizard_debt_active}

static func enter(state: Node, source: Button, prior: Dictionary) -> void:
	var image := source.get_node_or_null("Art") as TextureRect
	if image == null or image.texture == null: return
	# The live texture is owned by this offer. Only its source survives a
	# trip through a battle or an event. Never store a freed viewport in RunState.
	prior.art = image.texture.get_meta(&"journey_source", null) if image.texture is ViewportTexture else image.texture
	prior.session = state.get_meta("battle_plan_drafts", {})
	state.set_meta(KEY, prior)
	# Open the illustration inside the running choice animation. Its own
	# aspect ratio and grading are preserved as the edges leave the frame.
	var echo := TextureRect.new()
	echo.name = "OpeningIllustration"
	echo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	echo.texture = image.texture
	echo.material = image.material
	echo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	echo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	echo.position = image.position
	echo.size = image.size
	echo.pivot_offset = echo.size * 0.5
	echo.z_index = 15
	echo.modulate.a = 0
	source.add_child(echo)
	var tween := echo.create_tween().set_parallel(true)
	tween.tween_property(echo, "modulate:a", 1.0, 0.14).set_delay(0.10)
	tween.tween_property(echo, "scale", Vector2.ONE * 5.6, 0.29).set_delay(0.09).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_property(echo, "position:y", image.position.y - 115.0, 0.29).set_delay(0.09)
	tween.tween_property(echo, "self_modulate", Color("8c7861"), 0.13).set_delay(0.25)

func present(table: Control, state: Node, act: int, history: Array, needs_receipt := true) -> void:
	show_receipt = needs_receipt
	var button: Button = table.get_node("FateSpreadButton")
	count = mini(history.size(), 12)
	name = "JourneyThread"
	button.add_child(self)
	position = Vector2(button.size.x * 0.5, button.size.y + 15)
	var lines := PackedStringArray(["Акт %s   ·   %d / 12   ·   XIII — %s" % ["I" if act == 1 else "II", count, "Надзиратель" if act == 1 else "Гарт"]])
	var last_id := ""
	for i in count:
		var entry: Variant = history[i]
		last_id = str(entry) if act == 1 else str(entry.id)
		var title: String = ""
		if act == 1:
			var card: Resource = state.get_card(last_id)
			if card != null: title = card.title
		else:
			title = str(entry.get("title", ""))
		if not title.is_empty(): lines.append("%02d   %s" % [i+1, title])
	lines.append("R  ·  Открыть расклад")
	button.tooltip_text = "\n".join(lines)
	if not state.has_meta(KEY): return
	var old: Dictionary = state.get_meta(KEY)
	state.remove_meta(KEY)
	if not is_same(old.session, state.get_meta("battle_plan_drafts", {})): return
	if old.act != act or old.slot != count or old.id != last_id or count == 0: return
	var now := snapshot(state, act, count, last_id)
	var parts := PackedStringArray()
	var delta := int(now.gold) - int(old.gold)
	if delta != 0:
		parts.append("%+d золота" % delta)
		_pulse(table, 1, delta < 0)
	if now.party != old.party:
		parts.append("%+d в отряде" % (int(now.party)-int(old.party)))
		_pulse(table, 2, now.party < old.party)
	elif now.hp != old.hp:
		parts.append("%+d ОЗ" % (int(now.hp)-int(old.hp)))
	if now.items.size() > old.items.size():
		var item: Resource = state.get_artifact(now.items.back())
		if item != null: parts.append(item.title)
		_pulse(table, 4, false)
	if now.skills.size() > old.skills.size():
		var skill: Resource = state.get_hero_upgrade(now.skills.back())
		if skill != null: parts.append(skill.title)
		_pulse(table, 3, false)
	adverse = (now.danger and not old.danger) or (now.debt and not old.debt) or now.scar > old.scar
	if adverse:
		parts.append("Печать" if now.danger and not old.danger else ("Шрам" if now.scar > old.scar else "Долг"))
	if act == 1: table._pulse_wizard_reaction("meddle" if adverse else "attention")
	result = "   ·   ".join(parts)
	if not result.is_empty():
		lines.insert(1, result)
		button.tooltip_text = "\n".join(lines)
	art = old.art
	returning = true
	var tween := create_tween()
	tween.tween_method(_advance, 0.0, 1.0, 0.62)
	tween.tween_interval(1.18)
	tween.tween_method(_advance, 1.0, 2.0, 0.26)
	tween.tween_callback(_settle)

func _pulse(table: Control, index: int, negative: bool) -> void:
	var value := table.get_node_or_null("HudPanel/MetricValue%d" % index) as Label
	if value == null: return
	var prior := value.self_modulate
	var tw := value.create_tween()
	tw.tween_property(value, "self_modulate", Color(1.35,0.7,0.6) if negative else Color(1.5,1.45,1.1), 0.22)
	tw.tween_property(value, "self_modulate", prior, 0.75)

func _settle() -> void:
	returning = false
	art = null
	queue_redraw()

func _advance(t: float) -> void:
	progress = t
	queue_redraw()

func _diamond(p: Vector2, size: float, tint: Color) -> void:
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*size,p+Vector2.RIGHT*size,p+Vector2.DOWN*size,p+Vector2.LEFT*size]), tint)

func _draw() -> void:
	if not has_meta("on_table"):
		_draw_track()
	if returning:
		_draw_receipt()

func _draw_track() -> void:
	draw_line(Vector2(-124,0),Vector2(119,0),INK,5,true)
	draw_line(Vector2(-124,0),Vector2(119,0),Color("836342"),1,true)
	for i in 12:
		var p := Vector2(-110+i*18,0)
		var r := 7.5 if i == count else (5.5 if (i+1)%4 == 0 else 4.5)
		_diamond(p,r+2,INK)
		_diamond(p,r,GOLD if i <= count else Color("937650"))
		if i >= count: _diamond(p,r-1.5,SEAL if i == count else INK)
		if i == count: _diamond(p,2.8,Color("fff1b9"))
	var font := FONT.serif(true)
	draw_circle(Vector2(115,0),15,INK)
	draw_circle(Vector2(115,0),13,SEAL if count == 12 else Color("46221c"))
	draw_arc(Vector2(115,0),13,0,TAU,36,GOLD if count == 12 else Color("9f7748"),1.4,true)
	draw_string(font, Vector2(101,4), "XIII", HORIZONTAL_ALIGNMENT_CENTER,28,11,GOLD)
	if not returning: return
	var point := Vector2(-110 + (count-1)*18, 0)
	if progress < 1.0 and art != null:
		var u := smoothstep(0.0,1.0,progress)
		var center := Vector2(0,143).lerp(point,u)
		var half := lerpf(117,6,u)
		var box := Rect2(center-Vector2.ONE*half,Vector2.ONE*half*2)
		draw_rect(box.grow(5),INK)
		draw_rect(box.grow(3),GOLD,false,2)
		var a := art.get_size()
		var side := minf(a.x,a.y)
		draw_texture_rect_region(art,box,Rect2((a-Vector2.ONE*side)*0.5,Vector2.ONE*side),Color("dfbf91"))
		var seal := center + Vector2(0.65,0.62)*half
		draw_circle(seal,half*0.24,SEAL)
		draw_arc(seal,half*0.19,0,TAU,32,GOLD,1.4,true)
		_diamond(seal,half*0.115,GOLD)

func _draw_receipt() -> void:
	if show_receipt and not result.is_empty() and progress > 0.45:
		var alpha := smoothstep(0.45,0.96,progress) * (1.0-clampf(progress-1,0,1))
		var f := FONT.serif(false)
		var size := 19
		while size > 14 and f.get_string_size(result,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x > 450: size -= 1
		var w := minf(456,f.get_string_size(result,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)
		var at := Vector2(-w*0.5,-88.0 + 8.0*(1.0-alpha))
		draw_rect(Rect2(at-Vector2(16,22),Vector2(w+32,32)),Color(INK,0.93*alpha))
		draw_line(at+Vector2(-8,9),at+Vector2(w+8,9),Color(GOLD,0.5*alpha),1)
		draw_string(f,at,result,HORIZONTAL_ALIGNMENT_CENTER,w+1,size,Color(Color("ffae86") if adverse else GOLD,alpha))
