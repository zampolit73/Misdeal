extends SubViewport
## One private print per visible offer. The table still lifts the original Art
## control with all its neighbours. The reader can sample the same live print.
# The lookup is by stable card id. Shader indices are local to each family.
# Missing or non-standard prints retain the catalog texture.
const ILLUSTRATION := preload("res://shaders/living_illustration.gdshader")
const ROAD := preload("res://shaders/living_road.gdshader")
const VOWS := preload("res://shaders/living_vows.gdshader")
const SIEGE := preload("res://shaders/living_siege.gdshader")
const MOTIFS := {
	"bone_patrol": [ILLUSTRATION, 0],
	"lost_purse": [ILLUSTRATION, 1],
	"whispering_well": [ILLUSTRATION, 2],
	"ash_rest": [ROAD, 0],
	"black_crossing": [ROAD, 1],
	"black_lantern_road": [ROAD, 2],
	"bone_shepherd": [ROAD, 3],
	"bone_tax": [ROAD, 4],
	"borrowed_boots": [ROAD, 5],
	"chained_prisoner": [ROAD, 6],
	"funeral_procession": [ROAD, 7],
	"gravedigger_shop": [ROAD, 8],
	"jack": [ROAD, 9],
	"last_camp": [ROAD, 10],
	"last_signal": [ROAD, 11],
	"rattling_bridge": [ROAD, 12],
	"threadbare_theatre": [ROAD, 13],
	"cursed_kennels": [ROAD, 14],
	"banner_seamstress": [VOWS, 0],
	"black_altar": [VOWS, 1],
	"blood_ledger": [VOWS, 2],
	"broken_crown": [VOWS, 3],
	"candle_seller": [VOWS, 4],
	"court_of_the_mute": [VOWS, 5],
	"curse_forge": [VOWS, 6],
	"debtor_bones": [VOWS, 7],
	"defiled_laboratory": [VOWS, 8],
	"echo_crypt": [VOWS, 9],
	"faceless_card": [VOWS, 10],
	"false_weights": [VOWS, 11],
	"moon_seal": [VOWS, 12],
	"unsent_letters": [VOWS, 13],
	"wizard_tithe": [VOWS, 14],
	"bone_crush": [SIEGE, 0],
	"bone_ritual": [SIEGE, 1],
	"bone_swarm": [SIEGE, 2],
	"crypt_guard": [SIEGE, 3],
	"cursed_armory": [SIEGE, 4],
	"death_wager": [SIEGE, 5],
	"firing_square": [SIEGE, 6],
	"gallows_volley": [SIEGE, 7],
	"grave_bell": [SIEGE, 8],
	"grave_crossfire": [SIEGE, 9],
	"graveyard_ambush": [SIEGE, 10],
	"iron_wall": [SIEGE, 11],
	"last_bell": [SIEGE, 12],
	"ossuary_gate": [SIEGE, 13],
	"bone_warden": [SIEGE, 14],
}
const EXTENT := Vector2i(448, 274)
var _ink: ShaderMaterial
var _slot: Button
var _lift: Node
var _picture: TextureRect
var _elapsed := 0.0
var _attention := 0.0
var _id: String


static func clear_offer(host: Control, slot: Button) -> void:
	var old := host.get_node_or_null("LivingPrint_" + String(slot.name))
	if old != null:
		var face := slot.get_node("Art") as TextureRect
		if face.texture == old.get_texture():
			face.texture = old._picture.texture
		host.remove_child(old)
		old.queue_free()


static func bind_offer(host: Control, slot: Button, art: TextureRect, id: String) -> void:
	# The two historic F6 trials borrow the swarm's slot, not its painting.
	if OS.is_debug_build() and id == "bone_swarm":
		var trial := host.get_node_or_null("/root/QAHubSession")
		if trial != null and trial.has_method("kennels_trial_art") and trial.call("kennels_trial_art", id) != null:
			id = "cursed_kennels"
		elif trial != null and trial.has_method("armory_trial_art") and trial.call("armory_trial_art", id) != null:
			id = "cursed_armory"
	var key := "LivingPrint_" + String(slot.name)
	var previous := host.get_node_or_null(key)
	if not MOTIFS.has(id) or not slot.has_node("PrintedAperture") or art.texture == null or art.texture.get_size() != Vector2(EXTENT) \
			or OS.get_environment("MISDEAL_CARDS71") == "0" or DisplayServer.get_name() == "headless":
		clear_offer(host, slot)
		return
	if previous != null:
		if previous._id == id and previous._picture.texture == art.texture:
			art.texture = previous.get_texture()
			return
		clear_offer(host, slot)
	var print_view := (load("res://scripts/table/living_illustration.gd") as Script).new() as SubViewport
	print_view.name = key
	print_view.configure(slot, art.texture, id)
	host.add_child(print_view)
	art.texture = print_view.get_texture()
	art.texture.set_meta(&"journey_source", print_view._picture.texture)


func configure(slot: Button, source: Texture2D, id: String) -> void:
	_slot = slot
	_lift = slot.get_node("TableCardLift")
	_id = id
	size = EXTENT
	disable_3d = true
	gui_disable_input = true
	render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_ink = ShaderMaterial.new()
	_ink.shader = MOTIFS[id][0]
	_ink.set_shader_parameter("subject", MOTIFS[id][1])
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
