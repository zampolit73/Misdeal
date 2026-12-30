extends "res://scripts/event/ritual_props.gd"
## Act I only. Reactions use the actual resolution. No economy calls, RNG
## draws, travel timers or editing of the hall or its camera.
const IDS := [
	"moon_seal","echo_crypt","faceless_card","blood_ledger","broken_crown",
	"ash_rest","jack","rattling_bridge","banner_seamstress","borrowed_boots",
	"gravedigger_shop","candle_seller","curse_forge","bone_tax","false_weights",
	"debtor_bones","wizard_tithe","unsent_letters","last_signal",
]
const SETTLE := 1.12
const CABINET := preload("res://scripts/event/cabinet_stage.gd")
const FINALE := {
	"gravedigger_shop": preload("res://scripts/event/cabinet_traders.gd"),
	"candle_seller": preload("res://scripts/event/cabinet_traders.gd"),
	"curse_forge": preload("res://scripts/event/cabinet_forge.gd"),
	"bone_tax": preload("res://scripts/event/cabinet_balance.gd"),
	"false_weights": preload("res://scripts/event/cabinet_balance.gd"),
	"debtor_bones": preload("res://scripts/event/cabinet_debts.gd"),
	"wizard_tithe": preload("res://scripts/event/cabinet_debts.gd"),
	"unsent_letters": preload("res://scripts/event/cabinet_post.gd"),
	"last_signal": preload("res://scripts/event/cabinet_signal.gd"),
}
var cabinet: CABINET
var key := ""
var assembly := Node3D.new()
var mechanism := Node3D.new()
var detail := Node3D.new()
var oxblood := _metal("882b25",0.20)
var black := _metal("191015",0.04)
const LUNAR := preload("res://scripts/event/moon_rite.gd")
var lunar: LUNAR
const CRYPT := preload("res://scripts/event/crypt_rite.gd")
var crypt: CRYPT
var prior_seal := ""
const FACELESS := preload("res://scripts/event/faceless_rite.gd")
var faceless: FACELESS
const LEDGER := preload("res://scripts/event/ledger_rite.gd")
var ledger: LEDGER
const CROWN := preload("res://scripts/event/crown_rite.gd")
var crown: CROWN
const ASH_REST := preload("res://scripts/event/ash_rest_rite.gd")
var embers: ASH_REST
const JACK := preload("res://scripts/event/jack_rite.gd")
var bond: JACK
const BRIDGE := preload("res://scripts/event/bridge_rite.gd")
var span: BRIDGE
const BANNER_RITE := preload("res://scripts/event/banner_rite.gd")
var banner: BANNER_RITE
const BOOTS_RITE := preload("res://scripts/event/boots_rite.gd")
var footwear: BOOTS_RITE
var fire := _metal("ff923a",2.0)

func install(id: String, kind: int, available: bool, portrait: Texture2D) -> void:
	key = id
	story = kind
	rescue = available
	grip = GRASP.new(get_parent().body_study)
	if key=="borrowed_boots":
		footwear = BOOTS_RITE.new(self,grip,assembly,mechanism,detail)
		parts.append(assembly)
		return
	if key=="banner_seamstress":
		banner = BANNER_RITE.new(self,grip,assembly,mechanism,detail)
		parts.append(assembly)
		return
	if key=="rattling_bridge":
		span = BRIDGE.new(self,grip,assembly,mechanism,detail,rescue)
		parts.append(assembly)
		return
	if key=="jack":
		bond = JACK.new(self,grip,assembly,mechanism,detail)
		parts.append(assembly)
		return
	if key=="ash_rest":
		embers = ASH_REST.new(self,grip,assembly,mechanism,detail,rescue)
		parts.append(assembly)
		return
	if key=="broken_crown":
		crown = CROWN.new(self,grip,assembly,mechanism,detail)
		parts.append(assembly)
		return
	if key=="blood_ledger":
		ledger = LEDGER.new(self,grip,assembly,mechanism,detail)
		parts.append(assembly)
		return
	if key=="faceless_card":
		faceless = FACELESS.new(self,grip,assembly,mechanism,detail)
		parts.append(assembly)
		return
	if key=="echo_crypt":
		crypt = CRYPT.new(self,grip,assembly,prior_seal)
		parts.append(assembly)
		mechanism.free()
		detail.free()
		return
	if key=="moon_seal":
		lunar = LUNAR.new(self,grip,assembly,mechanism,detail)
		parts.append(assembly)
		return
	cabinet = FINALE[key].new()
	cabinet.install(self,grip,assembly,mechanism,detail,key)
	parts.append(assembly)


func _block(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var small := minf(size.x,minf(size.y,size.z))
	if small>=0.036:
		var bevel := minf(0.043,small*0.24)
		return _piece(parent,CRAFT.block(size,bevel),mat,pos)
	var thin := BoxMesh.new()
	thin.size = size
	return _piece(parent,thin,mat,pos)


func _bar(parent: Node3D, a: Vector3, b: Vector3, r: float, mat: Material) -> Node3D:
	var line := _disc(parent,r,a.distance_to(b),mat,(a+b)*0.5,10)
	line.quaternion = Quaternion(Vector3.UP,a.direction_to(b))
	return line


func _stone(parent: Node3D, p: Vector3, r: float, mat: Material) -> Node3D:
	var bead := _bead(parent,r,mat)
	bead.position = p
	return bead


func _pivot(parent: Node3D, p: Vector3) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	node.position = p
	return node


func advance(t: float, elapsed: float, selected: int, _payment: int, _dt: float) -> void:
	age = t
	after = minf(elapsed,t-SETTLE) if selected>=0 else -1.0
	choice = selected if after>=0.0 else -1
	if footwear!=null:
		footwear.advance(age,elapsed if selected>=0 else -1.)
		contact = footwear.contact
		get_parent().call("_update_contact")
		return
	if banner!=null:
		banner.advance(age,elapsed if selected>=0 else -1.)
		contact = banner.contact
		get_parent().call("_update_contact")
		return
	if span!=null:
		span.advance(age,elapsed if selected>=0 else -1.)
		contact = span.contact
		get_parent().call("_update_contact")
		return
	if bond!=null:
		bond.advance(age,elapsed if selected>=0 else -1.)
		contact = bond.contact
		get_parent().call("_update_contact")
		return
	if embers!=null:
		embers.advance(age,elapsed if selected>=0 else -1.)
		contact = embers.contact
		get_parent().call("_update_contact")
		return
	if crown!=null:
		crown.advance(age,elapsed if selected>=0 else -1.)
		contact = crown.contact
		get_parent().call("_update_contact")
		return
	if ledger!=null:
		# A skipped deal can be committed before SETTLE. Both the quill and
		# the returning cards must use the same clock once Enter is pressed.
		ledger.advance(age,elapsed if selected>=0 else -1.)
		contact = ledger.contact
		get_parent().call("_update_contact")
		return
	if faceless!=null:
		faceless.advance(age,after)
		contact = faceless.contact
		get_parent().call("_update_contact")
		return
	if crypt!=null:
		crypt.advance(age,after)
		contact = crypt.contact
		get_parent().call("_update_contact")
		return
	if lunar!=null:
		lunar.advance(age,after,choice)
		contact = lunar.contact
		get_parent().call("_update_contact")
		return
	if cabinet!=null:
		cabinet.advance(age,elapsed if selected>=0 else -1.)
		contact = cabinet.contact
		get_parent().call("_update_contact")
