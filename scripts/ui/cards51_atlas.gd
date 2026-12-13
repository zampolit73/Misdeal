extends RefCounted
## Owner reference, 941 x 1672. Keep the two existing approved originals as fallback.
const SOURCE := "res://assets/pixel/ui/tarot_b2/cards51_reference.webp"
const REGIONS := {
	"lost_purse": Rect2(95, 708, 296, 281),
	"whispering_well": Rect2(481, 708, 296, 281),
	"footer": Rect2(133, 1241, 217, 46),
}
static var _cache: Dictionary = {}

static func region(key: String) -> Texture2D:
	if not REGIONS.has(key) or OS.get_environment("MISDEAL_CARDS51") != "1":
		return null
	if not _cache.has(key):
		if not ResourceLoader.exists(SOURCE):
			return null
		var source := load(SOURCE) as Texture2D
		if source == null or source.get_size() != Vector2(941, 1672):
			return null
		var part := AtlasTexture.new()
		part.atlas = source
		part.region = REGIONS[key]
		part.filter_clip = true
		_cache[key] = part
	return _cache[key]
