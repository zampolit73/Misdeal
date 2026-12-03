class_name ApprovedEventChoiceArt
extends RefCounted

const CARD_CATALOG := preload("res://scripts/ui/card_art_catalog.gd")
# Deliberate detail windows in the 448×274 approved run paintings. These are
# event-specific reuse, not new paintings or generic rescue/loot/leave motifs.
const CONTEXT_REGIONS := {
	"ash_rest": {
		"recruit": Rect2(35, 74, 384, 160), # the invitation at the lit campfire
		"loot": Rect2(0, 126, 216, 90), # the bedroll and equipment
		"abandon": Rect2(160, 0, 288, 120), # the open road / distant horizon
	},
	"lost_purse": {
		"greedy": Rect2(0, 114, 384, 160), # coins beneath the dead hand
	},
	"chained_prisoner": {
		"abandon": Rect2(0, 48, 384, 160), # the prisoner still behind bars
	},
}
# Contextual detail exports derived from existing approved Travel masters and
# their real outcome layers. No unrelated cost symbols or predicted rewards.
const CONTEXT_EXPORT_ROOT := "res://assets/pixel/ui/approved_event_choice_polish/context_v83/"
const CONTEXT_EXPORTS := {
	"moon_seal": ["keep", "sell", "burn"],
	"debtor_bones": ["safe", "break"],
	"broken_crown": ["break", "melt"],
	"echo_crypt": ["relic_forced", "relic_kept", "empty_plain", "empty_kept",
		"gold_plain", "gold_kept", "listen_plain", "listen_kept"],
}
const CONTEXT_EXPORT_SIZE := Vector2i(384, 160)
const TITHE_REFUSAL_PATH := "res://assets/pixel/travel/batch_02/wizard_tithe/outcomes/refuse/final.png"
const TITHE_REFUSAL_REGION := Rect2(256, 200, 768, 320)

const LEGACY_ATLAS_PATH := "res://assets/pixel/ui/approved_event_choice_polish/event_choice_atlas.bin"
const LEGACY_CELL_SIZE := Vector2i(384, 160)
const LEGACY_SHEET_SIZE := Vector2i(1152, 320)
const LEGACY_COLUMNS := 3

const APPROVED_SHEET_PARTS: Array[String] = [
	"res://assets/pixel/event/choice/approved_choice_sheet_v2/part_00.txt",
	"res://assets/pixel/event/choice/approved_choice_sheet_v2/part_01a.txt",
	"res://assets/pixel/event/choice/approved_choice_sheet_v2/part_01b.txt",
	"res://assets/pixel/event/choice/approved_choice_sheet_v2/part_01c.txt",
	"res://assets/pixel/event/choice/approved_choice_sheet_v2/part_02.txt",
	"res://assets/pixel/event/choice/approved_choice_sheet_v2/part_03.txt",
	"res://assets/pixel/event/choice/approved_choice_sheet_v2/part_04.txt",
]
const APPROVED_SOURCE_CELL_SIZE := Vector2i(192, 80)
const APPROVED_SOURCE_SHEET_SIZE := Vector2i(576, 320)
const APPROVED_CELL_SIZE := Vector2i(384, 160)
const APPROVED_SHEET_SIZE := Vector2i(1152, 640)
const APPROVED_COLUMNS := 3

const RATTLING_BRIDGE_CELL_SIZE := Vector2i(384, 160)
const RATTLING_BRIDGE_SHEET_SIZE := Vector2i(1152, 160)
const RATTLING_BRIDGE_COLUMNS := 3
const RATTLING_BRIDGE_PARTS: Array[String] = [
	"res://assets/pixel/event/choice/rattling_bridge_hd/part_00.txt",
	"res://assets/pixel/event/choice/rattling_bridge_hd/part_01.txt",
]

const ROW_RATTLING_BRIDGE := 0
const ROW_WHISPERING_WELL := 1
const ROW_CHAINED_PRISONER_RECRUITMENT := 2
const ROW_BLACK_ALTAR_RECRUITMENT := 3

static var _legacy_sheet_texture: Texture2D
static var _approved_sheet_texture: Texture2D
static var _rattling_bridge_texture: Texture2D
static var _tithe_refusal_texture: Texture2D
static var _context_export_cache: Dictionary = {}


static func get_contextual_action_texture(event_id: String, action: String) -> Texture2D:
	# If a source is missing/changed, retain the event's own context rather
	# than silently substituting an unrelated scene or a blank card.
	var context := CARD_CATALOG.get_run_card_texture(event_id)
	if action in CONTEXT_EXPORTS.get(event_id, []):
		var path := CONTEXT_EXPORT_ROOT.path_join(event_id).path_join(action + ".webp")
		if not _context_export_cache.has(path):
			var image := Image.new()
			var data := FileAccess.get_file_as_bytes(path)
			if not data.is_empty() and image.load_webp_from_buffer(data) == OK and image.get_size() == CONTEXT_EXPORT_SIZE:
				_context_export_cache[path] = ImageTexture.create_from_image(image)
			else:
				push_warning("Contextual choice art missing/invalid; using event context: " + path)
				_context_export_cache[path] = null
		var detail := _context_export_cache[path] as Texture2D
		return detail if detail != null else context
	if event_id == "wizard_tithe" and action == "refuse":
		if _tithe_refusal_texture == null:
			var image := Image.new()
			if image.load_png_from_buffer(FileAccess.get_file_as_bytes(TITHE_REFUSAL_PATH)) == OK:
				_tithe_refusal_texture = ImageTexture.create_from_image(image)
		if _tithe_refusal_texture != null:
			return _context_region(_tithe_refusal_texture, TITHE_REFUSAL_REGION)
		return context
	var entries: Dictionary = CONTEXT_REGIONS.get(event_id, {})
	if context != null and context.get_size() == Vector2(448, 274) and entries.has(action):
		return _context_region(context, entries[action])
	return context


static func _context_region(source: Texture2D, region: Rect2) -> Texture2D:
	if not Rect2(Vector2.ZERO, source.get_size()).encloses(region):
		return source
	var atlas := AtlasTexture.new()
	atlas.atlas = source
	atlas.region = region
	atlas.filter_clip = true
	return atlas


static func get_rattling_bridge_texture(index: int) -> Texture2D:
	if index < 0 or index >= RATTLING_BRIDGE_COLUMNS:
		return null
	var sheet := _get_rattling_bridge_texture()
	if sheet == null:
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(
		Vector2(float(index * RATTLING_BRIDGE_CELL_SIZE.x), 0.0),
		Vector2(float(RATTLING_BRIDGE_CELL_SIZE.x), float(RATTLING_BRIDGE_CELL_SIZE.y))
	)
	return atlas


static func _get_rattling_bridge_texture() -> Texture2D:
	if _rattling_bridge_texture != null:
		return _rattling_bridge_texture

	var encoded := ""
	for part_path: String in RATTLING_BRIDGE_PARTS:
		if not FileAccess.file_exists(part_path):
			push_error("Missing Rattling Bridge choice-art part: %s" % part_path)
			return null
		encoded += FileAccess.get_file_as_string(part_path).strip_edges()

	var bytes := Marshalls.base64_to_raw(encoded)
	if bytes.is_empty():
		push_error("Rattling Bridge choice-art atlas decoded to an empty buffer.")
		return null

	var image := Image.new()
	var error := image.load_webp_from_buffer(bytes)
	if error != OK:
		push_error("Could not decode Rattling Bridge choice-art atlas: %s" % error_string(error))
		return null
	if image.get_width() != RATTLING_BRIDGE_SHEET_SIZE.x or image.get_height() != RATTLING_BRIDGE_SHEET_SIZE.y:
		push_error(
			"Rattling Bridge choice-art atlas has unexpected size %dx%d; expected %dx%d." % [
				image.get_width(),
				image.get_height(),
				RATTLING_BRIDGE_SHEET_SIZE.x,
				RATTLING_BRIDGE_SHEET_SIZE.y,
			]
		)
		return null

	_rattling_bridge_texture = ImageTexture.create_from_image(image)
	return _rattling_bridge_texture


static func get_whispering_well_texture(index: int) -> Texture2D:
	# Dedicated Well screen uses the approved sheet path because it is packed as
	# text parts and has proven more reliable across local/editor runs.
	return _get_approved_cell(ROW_WHISPERING_WELL, index)


static func get_chained_prisoner_recruitment_texture(index: int) -> Texture2D:
	match index:
		0:
			return _get_legacy_cell(4) # broken chains
		1:
			return _get_legacy_cell(5) # search / loot
		2:
			return get_contextual_action_texture("chained_prisoner", "abandon")
		_:
			return null


static func get_black_altar_texture(index: int) -> Texture2D:
	match index:
		0:
			return _get_approved_cell(ROW_BLACK_ALTAR_RECRUITMENT, 0) # blood sacrifice
		1:
			return _get_legacy_cell(1) # coins / payment
		2:
			return _get_approved_cell(ROW_BLACK_ALTAR_RECRUITMENT, 2) # altar offering
		_:
			return null


static func get_action_texture(action: String) -> Texture2D:
	match action:
		"dice":
			return preload("res://assets/pixel/ui/approved_event_choice_polish/final_audit_v1/dice.webp")
		"wounded_knight":
			return preload("res://assets/pixel/ui/approved_event_choice_polish/final_audit_v1/wounded_knight.webp")
		"burning_card":
			return preload("res://assets/pixel/ui/approved_event_choice_polish/final_audit_v1/burning_card.webp")
		"whisper":
			return _get_legacy_cell(0)
		"coins":
			return _get_legacy_cell(1)
		"occult_card":
			return _get_legacy_cell(3)
		"chains":
			return _get_legacy_cell(4)
		"loot_body":
			return _get_legacy_cell(5)
		"blood":
			return _get_approved_cell(ROW_BLACK_ALTAR_RECRUITMENT, 0)
		"cursed_relic":
			return _get_approved_cell(ROW_BLACK_ALTAR_RECRUITMENT, 2)
		_:
			return null


static func get_chained_prisoner_texture(index: int) -> Texture2D:
	return _get_legacy_cell(LEGACY_COLUMNS + index)


static func _get_approved_cell(row: int, index: int) -> Texture2D:
	if index < 0 or index >= APPROVED_COLUMNS:
		return null
	var sheet := _get_approved_sheet_texture()
	if sheet == null:
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(
		Vector2(float(index * APPROVED_CELL_SIZE.x), float(row * APPROVED_CELL_SIZE.y)),
		Vector2(float(APPROVED_CELL_SIZE.x), float(APPROVED_CELL_SIZE.y))
	)
	return atlas


static func _get_approved_sheet_texture() -> Texture2D:
	if _approved_sheet_texture != null:
		return _approved_sheet_texture

	var encoded := ""
	for part_path: String in APPROVED_SHEET_PARTS:
		if not FileAccess.file_exists(part_path):
			push_error("Missing approved event-choice sheet part: %s" % part_path)
			return null
		encoded += FileAccess.get_file_as_string(part_path).strip_edges()

	var bytes := Marshalls.base64_to_raw(encoded)
	if bytes.is_empty():
		push_error("Approved event-choice sheet decoded to an empty buffer.")
		return null

	var image := Image.new()
	var error := image.load_webp_from_buffer(bytes)
	if error != OK:
		push_error("Could not decode approved event-choice sheet: %s" % error_string(error))
		return null
	if image.get_width() != APPROVED_SOURCE_SHEET_SIZE.x or image.get_height() != APPROVED_SOURCE_SHEET_SIZE.y:
		push_error(
			"Approved event-choice sheet has unexpected size %dx%d; expected %dx%d." % [
				image.get_width(),
				image.get_height(),
				APPROVED_SOURCE_SHEET_SIZE.x,
				APPROVED_SOURCE_SHEET_SIZE.y,
			]
		)
		return null

	# The approved mockup cells were intentionally stored compactly, but the live
	# card art is rendered around 300 px wide. Upscale once with a high-quality
	# reconstruction filter so Godot does not magnify 192x80 cells directly.
	image.resize(APPROVED_SHEET_SIZE.x, APPROVED_SHEET_SIZE.y, Image.INTERPOLATE_LANCZOS)

	_approved_sheet_texture = ImageTexture.create_from_image(image)
	return _approved_sheet_texture


static func _get_legacy_cell(index: int) -> Texture2D:
	if index < 0 or index >= 6:
		return null
	var sheet := _get_legacy_sheet_texture()
	if sheet == null:
		return null
	var column := index % LEGACY_COLUMNS
	var row := index / LEGACY_COLUMNS
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(
		Vector2(float(column * LEGACY_CELL_SIZE.x), float(row * LEGACY_CELL_SIZE.y)),
		Vector2(float(LEGACY_CELL_SIZE.x), float(LEGACY_CELL_SIZE.y))
	)
	return atlas


static func _get_legacy_sheet_texture() -> Texture2D:
	if _legacy_sheet_texture != null:
		return _legacy_sheet_texture
	if not FileAccess.file_exists(LEGACY_ATLAS_PATH):
		push_error("Missing legacy event-choice atlas: %s" % LEGACY_ATLAS_PATH)
		return null

	var bytes := FileAccess.get_file_as_bytes(LEGACY_ATLAS_PATH)
	if bytes.is_empty():
		push_error("Legacy event-choice atlas is empty.")
		return null

	var image := Image.new()
	var error := image.load_webp_from_buffer(bytes)
	if error != OK:
		push_error("Could not decode legacy event-choice atlas: %s" % error_string(error))
		return null
	if image.get_width() != LEGACY_SHEET_SIZE.x or image.get_height() != LEGACY_SHEET_SIZE.y:
		push_error(
			"Legacy event-choice atlas has unexpected size %dx%d; expected %dx%d." % [
				image.get_width(),
				image.get_height(),
				LEGACY_SHEET_SIZE.x,
				LEGACY_SHEET_SIZE.y,
			]
		)
		return null

	_legacy_sheet_texture = ImageTexture.create_from_image(image)
	return _legacy_sheet_texture
