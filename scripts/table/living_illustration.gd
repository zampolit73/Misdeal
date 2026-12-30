extends SubViewport
## One private print per visible offer. The table still lifts the original Art
## control with all its neighbours. The reader can sample the same live print.
const PAINT := preload("res://shaders/living_illustration.gdshader")
const SUBJECTS := ["bone_patrol", "lost_purse", "whispering_well"]
const EXTENT := Vector2i(448, 274)
var _ink: ShaderMaterial
var _slot: Button
var _lift: Node
var _picture: TextureRect
var _elapsed := 0.0
var _attention := 0.0
var _subject := -1


static func bind_offer(host: Control, slot: Button, art: TextureRect, id: String) -> void:
	var key := "LivingPrint_" + String(slot.name)
	var previous := host.get_node_or_null(key)
	var subject := SUBJECTS.find(id)
	if not slot.has_node("PrintedAperture") or art.texture == null or art.texture.get_size() != Vector2(EXTENT) \
			or OS.get_environment("MISDEAL_CARDS71") == "0" or DisplayServer.get_name() == "headless":
		subject = -1
	if previous != null:
		if subject >= 0 and previous._subject == subject and previous._picture.texture == art.texture:
			art.texture = previous.get_texture()
			return
		host.remove_child(previous)
		previous.queue_free()
	if subject < 0:
		return
	var print_view := (load("res://scripts/table/living_illustration.gd") as Script).new() as SubViewport
	print_view.name = key
	print_view.configure(slot, art.texture, subject)
	host.add_child(print_view)
	art.texture = print_view.get_texture()


func configure(slot: Button, source: Texture2D, subject: int) -> void:
	_slot = slot
	_lift = slot.get_node("TableCardLift")
	_subject = subject
	size = EXTENT
	disable_3d = true
	gui_disable_input = true
	render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_ink = ShaderMaterial.new()
	_ink.shader = PAINT
	_ink.set_shader_parameter("subject", subject)
	_picture = TextureRect.new()
	_picture.size = Vector2(EXTENT)
	_picture.texture = source
	_picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.material = _ink
	add_child(_picture)


func _process(delta: float) -> void:
	if not _slot.is_visible_in_tree() or not _slot.get_node("Art").visible:
		return
	_elapsed += delta
	var target := clampf(float(_lift.elevation), 0.0, 1.0)
	_attention = move_toward(_attention, target, delta * (3.8 if target > _attention else 2.2))
	var tilt: Vector2 = _lift.angles
	_ink.set_shader_parameter("elapsed", _elapsed)
	_ink.set_shader_parameter("attention", _attention)
	_ink.set_shader_parameter("tilt", Vector2(tilt.y, tilt.x) * _attention)
