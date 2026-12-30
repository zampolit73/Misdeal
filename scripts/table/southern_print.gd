extends SubViewport
## Each active offer owns its print. The modal reads the very same texture.
## The controller and its clock are freed with the button on a change of screen.
const FIELDS := preload("res://shaders/southern_fields.gdshader")
const RIVER := preload("res://shaders/southern_river.gdshader")
const TOWN := preload("res://shaders/southern_town.gdshader")
const SUBJECTS := {
	"act2_southern_ruts": [FIELDS, 1],
	"act2_two_uniforms": [FIELDS, 2],
	"act2_sack_under_canvas": [FIELDS, 3],
	"act2_broken_signpost": [FIELDS, 4],
	"act2_wheel_wager": [FIELDS, 5],
	"act2_bread_with_crown": [FIELDS, 6],
	"act2_seed_sack": [FIELDS, 7],
	"act2_night_collectors": [FIELDS, 8],
	"act2_horseshoe_on_door": [FIELDS, 9],
	"act2_borrowed_bed": [FIELDS, 10],
	"act2_silent_millstone": [FIELDS, 11],
	"act2_mill_channel": [FIELDS, 12],
	"act2_flour_on_boots": [FIELDS, 13],
	"act2_fisher_smokehouse": [FIELDS, 14],
	"act2_water_gate": [FIELDS, 15],
	"act2_forest_share": [RIVER, 16],
	"act2_watchtower_whistle": [RIVER, 17],
	"act2_snare_on_trail": [RIVER, 18],
	"act2_pine_marks": [RIVER, 19],
	"act2_hunter_shelter": [RIVER, 20],
	"act2_no_banners_fire": [RIVER, 21],
	"act2_white_dust": [RIVER, 22],
	"act2_debt_board": [RIVER, 23],
	"act2_three_stone_knocks": [RIVER, 24],
	"act2_marked_contractor": [RIVER, 25],
	"act2_salt_for_flour": [RIVER, 26],
	"act2_grain_ledger": [RIVER, 27],
	"act2_river_healer": [RIVER, 28],
	"act2_false_receipt": [RIVER, 29],
	"act2_closing_market": [RIVER, 30],
	"act2_convoy_in_ditch": [TOWN, 31],
	"act2_carters_in_ditch": [TOWN, 32],
	"act2_sealed_granary": [TOWN, 33],
	"act2_white_flag": [TOWN, 34],
	"act2_burning_hay": [TOWN, 35],
	"act2_detainee_yard": [TOWN, 36],
	"act2_price_of_protection": [TOWN, 37],
	"act2_guard_change": [TOWN, 38],
	"act2_signal_horn": [TOWN, 39],
	"act2_two_wagon_seats": [TOWN, 40],
	"act2_last_lodging": [TOWN, 41],
	"act2_rope_under_bridge": [TOWN, 42],
	"act2_false_pass": [TOWN, 43],
	"act2_two_captains_yard": [TOWN, 44],
	"act2_gart_last_offer": [TOWN, 45],
	"act2_gart_xiii": [TOWN, 46],
}
var _lift: Node
var _material: ShaderMaterial
var _clock := 0.0
var _attention := 0.0

static func attach(slot: Button) -> void:
	if DisplayServer.get_name() == "headless" or OS.get_environment("MISDEAL_CARDS80") == "0":
		return
	var id := String(slot.get_meta("card_id", ""))
	if not SUBJECTS.has(id) or not slot.has_node("PrintedAperture") or slot.has_node("SouthernPrint"):
		return
	var art := slot.get_node("Art") as TextureRect
	if art.texture == null or not slot.has_node("PhysicalCardLift"):
		return
	var surface = (load("res://scripts/table/southern_print.gd") as Script).new()
	surface.name = "SouthernPrint"
	surface._configure(slot.get_node("PhysicalCardLift"), art.texture, SUBJECTS[id])
	slot.add_child(surface)
	var original := art.texture
	art.texture = surface.get_texture()
	art.texture.set_meta(&"journey_source", original)

func _configure(lift: Node, source: Texture2D, subject: Array) -> void:
	_lift = lift
	var h := mini(288,source.get_height())
	size = Vector2i(roundi(source.get_size().aspect() * h), h)
	disable_3d = true
	gui_disable_input = true
	render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_material = ShaderMaterial.new()
	_material.shader = subject[0]
	_material.set_shader_parameter("subject", subject[1])
	var ink := TextureRect.new()
	ink.name = "Ink"
	ink.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ink.size = Vector2(size)
	ink.texture = source
	ink.material = _material
	ink.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ink)

func _process(delta: float) -> void:
	if not get_parent().is_visible_in_tree():
		return
	_clock += delta
	var up := clampf(float(_lift.elevation),0.,1.)
	_attention = move_toward(_attention, up, delta * (3.8 if up > _attention else 2.2))
	var angles: Vector2 = _lift.angles
	_material.set_shader_parameter("elapsed", _clock)
	_material.set_shader_parameter("attention", _attention)
	_material.set_shader_parameter("tilt", Vector2(angles.y, angles.x) * _attention)
