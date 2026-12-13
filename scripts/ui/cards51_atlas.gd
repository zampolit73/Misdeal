extends RefCounted
## Standalone Cards 5.7 artwork. Keep the 5.1 entry point for the QA switch.
const ART := {
	"lost_purse": "res://assets/pixel/ui/tarot_b2/lost_purse_57.webp",
	"whispering_well": "res://assets/pixel/ui/tarot_b2/whispering_well_57.webp",
}

static func region(key: String) -> Texture2D:
	if not ART.has(key) or OS.get_environment("MISDEAL_CARDS51") != "1":
		return null
	var path: String = ART[key]
	if not ResourceLoader.exists(path):
		return null
	var texture := load(path) as Texture2D
	return texture if texture != null and texture.get_size() == Vector2(448, 448) else null
