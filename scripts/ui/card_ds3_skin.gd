extends RefCounted

# D315 — ONE visual card system, authored from the user-approved card sheet.
# All source texts, card IDs, effects, rewards, click handlers and art catalogs
# remain authoritative. Never paste composite card mockups over controls.
const UNIFIED := preload("res://scripts/ui/unified_card_skin.gd")
const TAROT_STOCK := preload("res://scripts/ui/tarot_card_stock.gd")
const PRINTED := preload("res://scripts/ui/tarot_printed_face.gd")
const TYPE_MARKS := preload("res://scripts/ui/tarot_type_marks.gd")
const FRONT := "res://assets/pixel/ui/card_ds3_locked/front_frame.webp"
const BACK := "res://assets/pixel/ui/card_ds3_locked/card_back.webp"
const INK := "res://assets/pixel/ui/card_ds3_locked/ink_substrate.webp"
const CARD_SHADER: Shader = preload("res://shaders/card_ds3_ink.gdshader")
const GOLD := Color("#e4b46c")
const INK_TEXT := UNIFIED.GOLD # Revealed Fate miniatures use the same light title.
const FACE_STONE := Color("#211c19")
const BONE := Color("#eddbbd")
const TABLE_SIZE := Vector2(272, 338)
# Printed paper is symmetric; live title and body share the physical center.
const TABLE_COPY_CENTER_X := 136.0
const TABLE_TAB_CENTER_X := 136.0
const REWARD_COPY_CENTER_X := 146.0

static var _textures: Dictionary = {}

static func _texture(path: String) -> Texture2D:
    if _textures.has(path):
        return _textures[path] as Texture2D
    var result := load(path) as Texture2D
    if result != null:
        _textures[path] = result
    return result

static func _empty_button(button: Button) -> void:
    var blank := StyleBoxEmpty.new()
    for state in ["normal", "hover", "pressed", "disabled", "focus"]:
        button.add_theme_stylebox_override(state, blank)
    button.add_theme_color_override("font_color", BONE)
    button.add_theme_color_override("font_hover_color", GOLD)

static func _new_art(host: Control, node_name: String, texture: Texture2D, dimensions: Vector2) -> TextureRect:
    var layer := TextureRect.new()
    layer.name = node_name
    # D323: assigning the texture FIRST activates its intrinsic 375x509
    # minimum size. Setting size before IGNORE_SIZE clamps the frame to that
    # native size, and the 272x338 Button clips its right/bottom edges.
    layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    layer.stretch_mode = TextureRect.STRETCH_SCALE
    layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
    layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.texture = texture
    host.add_child(layer)
    layer.position = Vector2.ZERO
    layer.size = dimensions
    return layer

# D320: the old INK bitmap is a complete card back with its OWN gilt
# border and large compass. Under FRONT it created TWO frames and ghost
# ornament in every face. Front cards use borderless stone; backs unchanged.
static func _new_face_stone(host: Control, node_name: String, dimensions: Vector2) -> ColorRect:
    var stone := ColorRect.new()
    stone.name = node_name
    stone.color = FACE_STONE
    # The opaque square legacy mat would show through the new rounded edge.
    # Keep the compatibility node, but the C2 card stock owns this surface.
    stone.hide()
    stone.position = Vector2.ZERO
    stone.size = dimensions
    stone.mouse_filter = Control.MOUSE_FILTER_IGNORE
    host.add_child(stone)
    return stone

# D322: a restrained recessed mount, never a second OUTER card frame.
# Original Art/Portrait nodes remain direct children for all live game updates.
static func _new_art_well(host: Control, node_name: String,
        at: Vector2, dimensions: Vector2) -> Panel:
    var well := Panel.new()
    well.name = node_name
    well.position = at
    well.size = dimensions
    well.mouse_filter = Control.MOUSE_FILTER_IGNORE
    # D324: native QA showed the visible 1px rectangle floating around
    # letterboxed landscape art. That is NOT the approved frame.
    # A seamless mount shares the stone color and has NO second outline.
    var style := StyleBoxFlat.new()
    style.bg_color = FACE_STONE
    style.draw_center = true
    style.set_border_width_all(0)
    well.add_theme_stylebox_override("panel", style)
    host.add_child(well)
    return well

static func _fit_art_in_well(art: TextureRect, at: Vector2, dimensions: Vector2) -> void:
    # Order matters here too: live Table Art may already hold a 448x274
    # texture when we apply its 211x188 authored inner rectangle.
    art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    _at(art, at, dimensions)

static func _at(control: Control, at: Vector2, dimensions: Vector2) -> void:
    control.position = at
    control.size = dimensions
    control.mouse_filter = Control.MOUSE_FILTER_IGNORE

static func grade(art: TextureRect) -> void:
    art.material = null
    art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

# Approved B Table geometry; legacy CARD_SIZE remains the slot-centering reference.
static func table_study_size() -> Vector2:
    return Vector2(211, 338)

static func apply_table(button: Button, legacy_gallery: bool = false, printed_face: bool = false) -> bool:
    if button.has_node("DS3CardFrame"):
        return true
    # The legacy mixed QA gallery has its own fixed 272px clip-well geometry.
    # Keep that explicitly separate until its complete layout is migrated.
    var extent := TABLE_SIZE if legacy_gallery else table_study_size()
    var experimental := not legacy_gallery
    var printed := experimental and printed_face
    if printed and OS.get_environment("MISDEAL_CARDS51") != "0":
        extent.x = 185
    button.custom_minimum_size = extent
    button.size = extent
    button.clip_contents = false
    _empty_button(button)
    var substrate := _new_face_stone(button, "DS3CardStone", extent)
    button.move_child(substrate, 0)
    var window := UNIFIED.art_rect(extent, 0.53)
    if printed:
        # Cards 3.0 B: explicit Act I pilot; source art is never distorted.
        window = PRINTED.ART_RECT
        window.size.x = extent.x - 20
    elif experimental:
        # Reserve real room for two title lines and a three-line preview.
        var art_width := minf(extent.x - 26.0, 216.0)
        var art_height := art_width * 274.0 / 448.0
        window = Rect2((extent.x - art_width) * 0.5, 36.0, art_width, art_height)
    var well := _new_art_well(button, "DS3ArtWell", window.position, window.size)
    var stock_textures: Dictionary = {}
    if experimental:
        stock_textures = PRINTED.textures() if printed else TAROT_STOCK.textures()
        if printed and OS.get_environment("MISDEAL_CARDS51") != "0":
            stock_textures["face"] = PRINTED.unruled_face()
    var frame := UNIFIED.mount(button, Rect2(Vector2.ZERO, extent), 0.53, "DS3CardFrame", false, stock_textures)
    button.move_child(substrate, 0)
    button.move_child(well, 2)
    var art := button.get_node("Art") as TextureRect
    UNIFIED.fit_art(art, window, printed or not experimental)
    button.move_child(art, 3)
    if printed:
        var aperture := _new_art(button, "PrintedAperture", PRINTED.aperture(), window.size)
        aperture.position = window.position
        button.move_child(aperture, art.get_index() + 1)
    var title := button.get_node("Title") as Label
    UNIFIED.style_label(title, Rect2(13, 181, 246, 38), 18, UNIFIED.GOLD, true)
    title.max_lines_visible = 2
    var category := button.get_node("Type") as Label
    UNIFIED.style_label(category, Rect2(67, 7, 138, 27), 14, UNIFIED.GOLD, true, false)
    var body := button.get_node("Description") as Label
    UNIFIED.style_label(body, Rect2(17, 219, 238, 62), 15, UNIFIED.COPY)
    body.max_lines_visible = 3
    var hint := button.get_node("Hint") as Label
    var action := UNIFIED.action(button, Rect2(27, 286, 218, 39), "", 15)
    UNIFIED.style_label(hint, Rect2(29, 287, 214, 37), 17, UNIFIED.GOLD, true, false)
    button.move_child(hint, -1)
    var mark := button.get_node("Mark") as Label
    UNIFIED.style_label(mark, Rect2(12, 37, 248, 23), 11, Color("#ffd0a1"), true)
    var roman := UNIFIED.label(button, "DS3Roman", "", Rect2(25, 7, 40, 27), 13, UNIFIED.GOLD)
    if printed:
        UNIFIED.style_label(title, Rect2(13, 194, extent.x - 26, 48), 18, PRINTED.INK, true)
        UNIFIED.style_label(category, Rect2(36, 6, extent.x - 72, 26) if extent.x < 211 else Rect2(43, 6, extent.x - 86, 26), 13, PRINTED.INK, true, false)
        UNIFIED.style_label(roman, Rect2(13, 6, 29, 26), 13, PRINTED.INK)
        var type_mark := _new_art(button, "TarotTypeMark", null, Vector2(20, 20))
        type_mark.position = Vector2(extent.x - 35, 9)
        type_mark.hide()
        UNIFIED.style_label(body, Rect2(13, 245, extent.x - 26, 55), 16, PRINTED.BODY_INK)
        body.add_theme_font_override("font", PRINTED.body_font())
        UNIFIED.place(action, Rect2(17, 302, extent.x - 34, 28))
        UNIFIED.style_label(hint, Rect2(17, 302, extent.x - 34, 28), 14, PRINTED.INK, true, false)
        UNIFIED.style_label(mark, Rect2(12, 37, extent.x - 24, 23), 11, Color("#ffd0a1"), true)
        if OS.get_environment("MISDEAL_CARDS51") != "0":
            _new_art(button, "PrintedWear", null, extent)
            var rule := _new_art(button, "PrintedOfferRule", PRINTED.offer_rule(), Vector2(144, 10))
            rule.position = Vector2((extent.x - rule.size.x) * 0.5, 240)
            title.add_theme_constant_override("line_spacing", -2)
            body.add_theme_constant_override("line_spacing", -2)
            title.uppercase = false
        var seal := _new_art(button, "PrintedFooterSeal", PRINTED.seal(), Vector2(146, 21))
        seal.position = Vector2((extent.x - seal.size.x) * 0.5, 308)
        action.self_modulate.a = 0.0
    elif experimental:
        var title_y := window.end.y + 5.0
        var body_y := title_y + 48.0 + 4.0
        UNIFIED.style_label(title, Rect2(13, title_y, extent.x - 26, 48), 18, UNIFIED.GOLD, true)
        UNIFIED.style_label(category, Rect2(43, 7, extent.x - 86, 27), 14, UNIFIED.GOLD, true, false)
        UNIFIED.style_label(roman, Rect2(13, 7, 29, 27), 13, UNIFIED.GOLD)
        if uses_r3_back():
            var type_mark := _new_art(button, "TarotTypeMark", null, Vector2(22, 22))
            type_mark.position = Vector2(extent.x - 36, 9.5)
            type_mark.hide()
        UNIFIED.style_label(body, Rect2(15, body_y, extent.x - 30, 285.0 - body_y), 15, UNIFIED.COPY)
        UNIFIED.place(action, Rect2(17, 290, extent.x - 34, 33))
        UNIFIED.style_label(hint, Rect2(17, 290, extent.x - 34, 33), 16, UNIFIED.GOLD, true, false)
        UNIFIED.style_label(mark, Rect2(12, 37, extent.x - 24, 23), 11, Color("#ffd0a1"), true)
        # Approved printed action, with no separate plate.
        action.self_modulate.a = 0.0
    UNIFIED.bind_action(button, frame, action)
    return true

# Keep the larger V3 type when it fits; long localized titles still get two lines.
static func fit_table_copy(label: Label, preferred: int, minimum: int, max_lines: int, legacy_gallery: bool = false) -> void:
    # Table buttons are reused between deals. Restore normal tracking first.
    if label.has_meta("offer_text_width"):
        label.size.x = label.get_meta("offer_text_width")
        label.scale.x = 1.0
        label.remove_meta("offer_text_width")
    if label.has_meta("offer_regular"):
        label.add_theme_font_override("font", label.get_meta("offer_regular"))
        label.remove_meta("offer_regular")
    var font := label.get_theme_font("font")
    # Printed descriptions must also fit the uncompressed font bounds. A
    # negative line-spacing override is not permission to rely on overflow.
    var printed_offer := not legacy_gallery and label.get_parent() != null and label.get_parent().has_node("PrintedOfferRule")
    var require_full_bounds := printed_offer and label.name == "Description"
    # WORD_SMART may fit two lines by carrying a few letters onto the next.
    # Prefer the largest point size that keeps every printed word intact.
    var title_words := PackedStringArray()
    if printed_offer and label.name == "Title":
        title_words = label.text.replace("\n", " ").split(" ", false)
    for point in range(preferred, minimum - 1, -1):
        if not title_words.is_empty() and point > minimum and not _words_fit(title_words, font, point, label.size.x):
            continue
        label.add_theme_font_size_override("font_size", point)
        var bounds := font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_CENTER, label.size.x, point)
        if not legacy_gallery:
            # Label wrapping includes theme line spacing, unlike a raw Font
            # measurement. Check the actual shaped lines on the live label.
            var lines := label.get_line_count()
            var used_height := font.get_height(point) * lines + label.get_theme_constant("line_spacing") * maxi(0, lines - 1)
            if lines <= max_lines and used_height <= label.size.y + 0.5 and label.get_visible_line_count() >= lines and (not require_full_bounds or bounds.y <= label.size.y):
                break
        elif bounds.y <= minf(label.size.y, font.get_height(point) * max_lines + 1.0):
            break

    if label.uppercase and label.get_line_count() > max_lines and label.name == "Title":
        var compact := FontVariation.new()
        compact.base_font = font
        compact.spacing_glyph = -1
        label.set_meta("offer_regular", font)
        label.add_theme_font_override("font", compact)
    # Keep long printed descriptions inside their original physical bounds.
    # Preserve point size and visual bounds when glyphs force an extra line.
    if printed_offer and label.name in ["Title", "Description"]:
        if label.get_line_count() <= max_lines and label.get_visible_line_count() == label.get_line_count():
            return
        var width := label.size.x
        for extra in [8.0, 16.0, 24.0, 32.0, 40.0]:
            if label.get_line_count() <= max_lines and label.get_visible_line_count() == label.get_line_count():
                break
            label.set_meta("offer_text_width", width)
            label.size.x = width + extra
            label.scale.x = width / label.size.x
        if label.name == "Description" and label.get_line_count() > max_lines:
            var tighter := FontVariation.new()
            tighter.base_font = font
            tighter.spacing_glyph = -1
            label.set_meta("offer_regular", font)
            label.add_theme_font_override("font", tighter)

static func _words_fit(words: PackedStringArray, font: Font, point: int, width: float) -> bool:
    for word in words:
        if font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x > width:
            return false
    return true

static func update_table_type(button: Button, type_label: String) -> void:
    var mark := button.get_node_or_null("TarotTypeMark") as TextureRect
    if mark == null:
        return
    mark.texture = TYPE_MARKS.for_type(type_label)
    mark.visible = mark.texture != null
    if uses_r3_back() and button.has_node("PrintedAperture"):
        var frame := button.get_node("DS3CardFrame") as TextureRect
        var wear := button.get_node_or_null("PrintedWear") as TextureRect
        if wear != null:
            wear.texture = PRINTED.wear_for(String(button.get_meta("card_id", "")))
        var face := PRINTED.rank_face(type_label, not button.has_node("PrintedOfferRule"))
        frame.texture = face
        frame.set_meta("open_face", face)
        var category := button.get_node("Type") as Label
        var ink := PRINTED.INK
        match type_label:
            "ЭЛИТА": ink = Color("#6d441b")
            "БОСС": ink = Color("#7e3025")
        category.add_theme_color_override("font_color", ink)
        mark.self_modulate = Color("#80533a") if type_label == "БОСС" else Color("#6e583f")
    elif uses_r3_back():
        var frame := button.get_node("DS3CardFrame") as TextureRect
        var face := TAROT_STOCK.rank_face(type_label)
        frame.texture = face
        frame.set_meta("open_face", face)
        var category := button.get_node("Type") as Label
        var ink := UNIFIED.GOLD
        match type_label:
            "ЭЛИТА": ink = Color("#eed4a3")
            "БОСС": ink = Color("#f0a58b")
        category.add_theme_color_override("font_color", ink)
        mark.self_modulate = Color("#ffc9a9") if type_label == "БОСС" else Color.WHITE

# Ordinary selection uses the table instruction; special states stay explicit.
static func update_printed_footer(button: Button) -> void:
    var seal := button.get_node_or_null("PrintedFooterSeal") as TextureRect
    if seal == null:
        return
    var hint := button.get_node("Hint") as Label
    seal.visible = hint.text == "ВЫБРАТЬ"
    hint.visible = not seal.visible
    # Printed cards are smaller in the hall. Keep the expected stakes legible
    # through swaps and restore parchment when the button is reused.
    if hint.text.begins_with("РИСК "):
        var band := StyleBoxFlat.new()
        band.bg_color = Color("382017")
        band.border_color = Color("966737")
        band.set_border_width_all(1)
        band.set_corner_radius_all(3)
        hint.add_theme_stylebox_override("normal", band)
        hint.add_theme_color_override("font_color", Color("ffe3a7"))
        var point := 16
        while point > 12 and hint.get_theme_font("font").get_string_size(hint.text, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x > hint.size.x - 6:
            point -= 1
        hint.add_theme_font_size_override("font_size", point)
    else:
        hint.remove_theme_stylebox_override("normal")
        hint.add_theme_color_override("font_color", PRINTED.INK)
        hint.add_theme_font_size_override("font_size", 14)

static func update_table_roman(button: Button, number: int) -> void:
    var mark := button.get_node_or_null("DS3Roman") as Label
    if mark == null:
        return
    const ROMAN := ["I","II","III","IV","V","VI","VII","VIII","IX","X","XI","XII","XIII"]
    mark.text = ROMAN[clampi(number - 1, 0, 12)]

static func uses_r3_back() -> bool:
    return true

static func table_back_texture() -> Texture2D:
    return TAROT_STOCK.back_texture() if uses_r3_back() else UNIFIED.CARD_BACK

static func apply_table_backs(scene: Control) -> void:
    var back := table_back_texture()
    if back == null:
        return
    # The sealed/dealt face stays hidden; only the original live Back textures
    # change. RunState's future-card privacy and transition timings remain.
    for path in ["OfferBackLeft", "OfferBackRight"]:
        var view := scene.get_node_or_null(path) as TextureRect
        if view != null:
            view.texture = back
            view.material = null
            view.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
            view.stretch_mode = TextureRect.STRETCH_SCALE
            if uses_r3_back():
                var center := view.position + view.size * 0.5
                view.size = table_study_size()
                view.position = center - view.size * 0.5
                view.pivot_offset = view.size * 0.5

# Preserve the actual visibility of face nodes, including conditional marks.
static func show_deal_back(button: Button, closed: bool) -> void:
    if not uses_r3_back():
        return
    var back := button.get_node_or_null("R3DealBack") as TextureRect
    if closed:
        if back == null:
            back = _new_art(button, "R3DealBack", table_back_texture(), button.size)
            back.hide()
        if back.visible:
            return
        var states: Dictionary = {}
        for child in button.get_children():
            if child is CanvasItem and child != back:
                states[child] = child.visible
                child.hide()
        button.set_meta("r3_face_visibility", states)
        button.move_child(back, -1)
        back.show()
    elif back != null and back.visible:
        back.hide()
        var states: Dictionary = button.get_meta("r3_face_visibility", {})
        for child in states:
            if is_instance_valid(child):
                child.visible = states[child]
        button.remove_meta("r3_face_visibility")

static func apply_reward(button: Button, portrait: TextureRect,
        role: Label, heading: Label, effect: Label, description: Label) -> bool:
    if button.has_node("DS3CardFrame"):
        return true
    _empty_button(button)
    var extent := Vector2(292, 456)
    button.custom_minimum_size = extent
    button.focus_mode = Control.FOCUS_ALL
    button.clip_contents = false
    var frame := UNIFIED.mount(button, Rect2(Vector2.ZERO, extent), 0.45, "DS3CardFrame")
    var bottom := _new_face_stone(button, "DS3CardStone", extent)
    button.move_child(bottom, 0)
    var window := UNIFIED.art_rect(extent)
    var well := _new_art_well(button, "DS3ArtWell", window.position, window.size)
    button.move_child(well, 2)
    UNIFIED.fit_art(portrait, window, false)
    button.move_child(portrait, 3)
    style_reward_copy(button, role, heading, effect, description)
    return true

static func style_reward_copy(button: Button, role: Label, heading: Label,
        effect: Label, description: Label) -> void:
    if not button.has_node("DS3CardFrame"):
        return
    UNIFIED.style_label(role, Rect2(20, 7, 252, 34), 14, UNIFIED.INK, true)
    UNIFIED.style_label(heading, Rect2(16, 209, 260, 44), 19, UNIFIED.INK, true)
    UNIFIED.style_label(effect, Rect2(20, 254, 252, 58), 16, UNIFIED.COPY)
    UNIFIED.style_label(description, Rect2(18, 314, 256, 83), 15, UNIFIED.COPY)
    heading.max_lines_visible = 2
    effect.max_lines_visible = 2
    description.max_lines_visible = 4

static func apply_inspection(host: Control, illustration: TextureRect) -> bool:
    if host.has_node("DS3InspectFrame"):
        return true
    # Same physical B footprint as both offer tables, centred in the existing
    # reader mount. The right-hand description/annotation and controls are untouched.
    const AT := Vector2(95.5, 46)
    const EXTENT := Vector2(211, 338)
    var stone := _new_face_stone(host, "DS3InspectStone", EXTENT)
    stone.position = AT
    host.move_child(stone, illustration.get_index())
    var frame := UNIFIED.mount(host, Rect2(AT, EXTENT), 0.64, "DS3InspectFrame", false, PRINTED.textures())
    host.move_child(frame, illustration.get_index() - 1)
    var window := PRINTED.ART_RECT
    window.position += AT
    var well := _new_art_well(host, "DS3InspectArtWell", window.position, window.size)
    host.move_child(well, illustration.get_index())
    UNIFIED.fit_art(illustration, window)
    var aperture := _new_art(host, "DS3InspectPrintedAperture", PRINTED.aperture(), window.size)
    aperture.position = window.position
    host.move_child(aperture, illustration.get_index() + 1)
    var category := UNIFIED.label(host, "DS3InspectCardType", "", Rect2(AT + Vector2(13, 6), Vector2(185, 26)), 13, PRINTED.INK, true)
    category.autowrap_mode = TextServer.AUTOWRAP_OFF
    var title := UNIFIED.label(host, "DS3InspectCardTitle", "", Rect2(AT + Vector2(13, 194), Vector2(185, 48)), 18, PRINTED.INK, true)
    title.max_lines_visible = 3
    if OS.get_environment("MISDEAL_CARDS51") != "0":
        title.uppercase = false
        title.add_theme_constant_override("line_spacing", -2)
    var hint := UNIFIED.label(host, "DS3InspectCardHint", "ИЗ КНИГИ СУДЬБЫ", Rect2(AT + Vector2(13, 260), Vector2(185, 25)), 12, PRINTED.INK)
    var seal := _new_art(host, "DS3InspectPrintedSeal", PRINTED.seal(), Vector2(146, 21))
    seal.position = AT + Vector2(32.5, 310)
    UNIFIED.bind_face_preview(host, frame, [frame, well, illustration, aperture, category, title, hint, seal], "compact")
    return true

static func update_inspection_rank(host: Control, category: String) -> void:
    var frame := host.get_node_or_null("DS3InspectFrame") as TextureRect
    if frame == null:
        return
    var face := PRINTED.rank_face(category)
    frame.set_meta("open_face", face)
    UNIFIED.set_face_texture(frame, face)
    frame.get_node("PaperCut").show()

static func apply_spread_slot(panel: Panel, art: TextureRect, title_plate: ColorRect,
        title: Label, dimensions: Vector2) -> void:
    if panel.has_node("DS3CardFrame"):
        return
    _mini(panel, art, title_plate, title, Vector2.ZERO, dimensions, "DS3Card")
    panel.clip_contents = false

static func apply_sidebar_card(host: Control, art: TextureRect,
        title_plate: ColorRect, title: Label, at: Vector2, dimensions: Vector2) -> void:
    if host.has_node("DS3SidebarFrame"):
        return
    _mini(host, art, title_plate, title, at, dimensions, "DS3Sidebar")

static func _mini(host: Control, art: TextureRect, title_plate: ColorRect, title: Label,
        at: Vector2, dimensions: Vector2, prefix: String) -> void:
    var bg := _new_face_stone(host, prefix + "Stone", dimensions)
    bg.position = at
    host.move_child(bg, art.get_index())
    var frame := UNIFIED.mount(host, Rect2(at, dimensions), UNIFIED.MINI_SPLIT, prefix + "Frame", false, PRINTED.textures())
    host.move_child(frame, art.get_index() - 1)
    var window := UNIFIED.art_rect(dimensions, UNIFIED.MINI_SPLIT, false)
    window.position += at
    var well_name := "DS3ArtWell" if prefix == "DS3Card" else "DS3SidebarArtWell"
    var well := _new_art_well(host, well_name, window.position, window.size)
    host.move_child(well, art.get_index())
    UNIFIED.fit_art(art, window)
    # Miniatures retain the approved board footprint, not the full card layout.
    var aperture := _new_art(host, prefix + "PrintedAperture", PRINTED.aperture(), window.size)
    aperture.position = window.position
    host.move_child(aperture, art.get_index() + 1)
    title_plate.modulate.a = 0.0
    UNIFIED.style_label(title, Rect2(at + Vector2(dimensions.x * 0.06, dimensions.y * 0.73),
        Vector2(dimensions.x * 0.88, dimensions.y * 0.23)), 11 if dimensions.x < 110 else 13, PRINTED.INK, true, true)
    title.max_lines_visible = 2
    title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
    UNIFIED.bind_face_preview(host, frame, [frame, well, art, aperture, title], "spread" if prefix == "DS3Card" else "mini",
        prefix == "DS3Card" and host.mouse_filter != Control.MOUSE_FILTER_IGNORE)

static func set_mini_revealed(host: Control, revealed: bool, sidebar: bool = false, rank: String = "") -> void:
    var frame := host.get_node_or_null("DS3SidebarFrame" if sidebar else "DS3CardFrame") as TextureRect
    if frame != null:
        var face := PRINTED.rank_face(rank)
        frame.set_meta("open_face", face)
        UNIFIED.set_face_texture(frame, face if revealed else UNIFIED.face(UNIFIED.MINI_SPLIT, true))
        # The generic legacy setter knows only its original FRAME silhouette.
        # Restore the cut only for a revealed custom-stock miniature.
        frame.get_node("PaperCut").visible = revealed
    var aperture := host.get_node_or_null("DS3SidebarPrintedAperture" if sidebar else "DS3CardPrintedAperture") as TextureRect
    if aperture != null:
        aperture.visible = revealed
    var well := host.get_node_or_null("DS3SidebarArtWell" if sidebar else "DS3ArtWell") as Panel
    if well != null:
        well.visible = revealed
    var hover_area := host.get_node_or_null("CardHoverArea") as Control
    if hover_area != null:
        hover_area.mouse_filter = Control.MOUSE_FILTER_PASS if revealed else Control.MOUSE_FILTER_IGNORE
