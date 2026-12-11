extends RefCounted
## Cards 2.4: original printed type marks; actual RunCardData labels stay authoritative.
const MARKS := {
	"БОЙ": '<path d="M5 3l15 15m-4-1l4 4 2-2-4-4M19 3L4 18m4-1l-4 4-2-2 4-4M5 3l4 1-3 3zM19 3l-4 1 3 3z"/>',
	"ЭЛИТА": '<path d="M12 2l8 5-2 10-6 5-6-5L4 7zM8 8l4 3 4-3M8 12l4 3 4-3"/>',
	"БОСС": '<path d="M4 17L2 6l6 5 4-8 4 8 6-5-2 11zM5 21h14M12 12l2 3-2 2-2-2z"/>',
	"СОБЫТИЕ": '<path d="M12 2l8 10-8 10-8-10zM12 7l4 5-4 5-4-5z"/><circle cx="12" cy="12" r="1"/>',
	"ЛАВКА": '<circle cx="12" cy="12" r="9"/><path d="M12 6l4 6-4 6-4-6zM3 12h2m14 0h2"/>',
	"ПРИВАЛ": '<path d="M3 21l18-5M3 16l18 5M12 2c1 5 6 6 6 11a6 6 0 0 1-12 0c0-3 2-6 3-7 0 4 3 5 3 5 1-3 0-5 0-9z"/>',
	"АРТЕФАКТ": '<path d="M12 2l7 7-3 11H8L5 9zM5 9h14M8 20l4-11 4 11M12 2v7"/>',
	"ОСОБОЕ": '<path d="M2 12Q12 2 22 12Q12 22 2 12z"/><circle cx="12" cy="12" r="3.5"/><path d="M12 2v3m0 14v3"/>',
}
static var _cache: Dictionary = {}

static func for_type(type_label: String) -> Texture2D:
	if not MARKS.has(type_label):
		return null
	if not _cache.has(type_label):
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 24 24"><g fill="none" stroke="#bc9762" stroke-width="1.55" stroke-linecap="round" stroke-linejoin="round">%s</g></svg>' % MARKS[type_label]
		var image := Image.new()
		if image.load_svg_from_string(svg) != OK:
			return null
		_cache[type_label] = ImageTexture.create_from_image(image)
	return _cache[type_label] as Texture2D
