extends RefCounted
## Dev-only glazing for dealt offers. The live painting stays on its own surface.
const GLASS := preload("res://scripts/dev/cards98_glass.gd")
const CHAPEL := preload("res://scripts/dev/cards99_chapel.gd")
const BOOK := preload("res://scripts/dev/cards97_book.gd")
const SKIN := BOOK.SKIN
const UI := SKIN.UNIFIED
const STOCK := BOOK.STOCK
const VARIANTS := ["m","n","o","p","q","r","s"]
const LABELS := {"m":"V1","n":"V2","o":"V3","p":"V4","q":"V2.1","r":"V2.2","s":"V2.3"}

class Light extends Node:
	var lift: Node
	var pane: TextureRect
	var proof: TextureRect
	var brightest := 0.
	func _process(_delta: float) -> void:
		var elevation := clampf(lift.elevation,0.,1.)
		var tilt: Vector2 = lift.angles
		var power := clampf(.87*elevation+tilt.x*.7+tilt.y*.43,0.,.96)
		pane.self_modulate.a = power
		brightest = maxf(brightest,power)
		if is_instance_valid(proof):
			proof.self_modulate.a = power

static func apply(b: Button,v: String,n: int) -> void:
	var art := b.get_node("Art") as TextureRect
	var live := art.texture
	var title := b.get_node("Title") as Label
	var frame := b.get_node("DS3CardFrame") as TextureRect
	var arch := b.get_node("PrintedAperture") as TextureRect
	var rule := b.get_node("PrintedOfferRule") as TextureRect
	var seal := b.get_node("PrintedFooterSeal") as TextureRect
	var wear := b.get_node("PrintedWear") as TextureRect
	var area := BOOK.ARCH
	var whole := v=="o"
	var chapel := v in ["q","r","s"]
	var raised := v in ["r","s"]
	var base := "b" if v=="m" else "K"
	BOOK.apply(b,base,n)
	b.set_meta("paper_study",v)
	if v!="m":
		# Reuse only the tabletop mount, physical paper and impression marks.
		# Remove the old caption's rule and replace the frame above the art.
		rule.hide()
		arch.texture = null
		var stamp := Rect2(16,285,153,23)
		var copy := Rect2(13,223,159,57)
		if v=="n" or chapel:
			area = CHAPEL.opening(v)
			stamp = Rect2(24,290,137,22)
			copy = Rect2(24,221 if v=="s" else (226 if raised else 232),137,54)
			wear.hide()
			UI.fit_art(art,area,true)
			BOOK._focus(art,b.get_meta("card_id"),area)
			if raised and b.get_meta("card_id")=="death_wager":
				# Move the crop seven source pixels towards the left swordsman.
				# Only the local AtlasTexture changes, never the shared source.
				var crop := art.get_node("Portrait").texture as AtlasTexture
				crop.region.position.x = roundf((live.get_width()-crop.region.size.x)*.5)-7.
		elif v=="p":
			frame.texture = STOCK.page("c")
			frame.set_meta("open_face",frame.texture)
			area = Rect2(11,12,163,183)
			UI.fit_art(art,area,true)
			BOOK._focus(art,b.get_meta("card_id"),area)
			copy = Rect2(11,201,163,55)
			stamp = Rect2(41,283,103,20)
			seal.visible = n==0
			wear.self_modulate.a = .18
		else:
			area = Rect2(9,159.-83.5/live.get_size().aspect(),167,167./live.get_size().aspect())
			UI.fit_art(art,area,false)
			arch.texture = STOCK.edge(area.size.y,true)
			stamp.position.y = 292.
			UI.place(arch,area.grow(4))
		if chapel:
			seal.texture = CHAPEL.seal(n)
			stamp.position.y = 286. if v=="s" else 288.
		UI.place(seal,stamp)
		var size := 20 if v=="n" or chapel else 22
		UI.style_label(title,copy,size,Color("ead9b9") if chapel else Color("ffdda3"),true)
		SKIN.fit_table_copy(title,size,15,2)
		if not whole:
			UI.place(arch,Rect2(0,0,185,338))
	var layers := CHAPEL.plate(v) if chapel else GLASS.plate(v,area.size.y,n)
	var glass := SKIN._new_art(arch,"Glass",layers[0],Vector2(185,338))
	glass.position = -arch.position
	var amber := SKIN._new_art(glass,"Reflection",layers[1],glass.size)
	amber.self_modulate.a = 0.
	var lamp := Light.new()
	lamp.name = "WindowLight"
	lamp.lift = b.get_node("TableCardLift" if b.has_node("TableCardLift") else "PhysicalCardLift")
	lamp.pane = amber
	b.add_child(lamp)
	assert(art.texture==live and art.material==null)
	assert(frame.texture==frame.get_meta("open_face"))
	assert(seal.texture==(CHAPEL.seal(n) if chapel else STOCK.footer(base,n)))
