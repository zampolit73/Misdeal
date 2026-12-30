extends RefCounted
## Check the exact approved input and the bound output together. An arbitrary
## ViewportTexture or the other offer's illustration must never pass this test.
static func matches(table: Node, slot: Button, source: Texture2D, subject: String) -> bool:
	var art := slot.get_node("Art") as TextureRect
	var view := table.get_node_or_null("LivingPrint_" + String(slot.name)) as SubViewport
	if DisplayServer.get_name() == "headless" or OS.get_environment("MISDEAL_CARDS71") == "0" or not slot.has_node("PrintedAperture"):
		return view == null and art.texture == source
	if view == null or view.get("_id") != subject or art.texture != view.get_texture():
		return false
	var picture := view.get("_picture") as TextureRect
	return picture != null and picture.texture == source and picture.get_parent() == view
