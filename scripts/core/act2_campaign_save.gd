extends RefCounted
## Version 4 continuation. Canonical card resources are restored by stable ID.
## The entire completed v3 Act I checkpoint remains the immutable source.
const ENTRY := preload("res://scripts/core/act2_campaign_entry.gd")
const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const SCENE := "res://scenes/campaign/act2_campaign.tscn"
const VERSION := 4
# Existing v4 payment checkpoint. Used only for display, never to authorize a retry.
const PAID_MESSAGE := "Последняя сделка оплачена"
const PHASES := ["offer","card","last_deal","epilogue","done"]
const MUTABLE := ["gold","hero_current_hp","artifact_ids","event_outcomes","deals_survived",
	"wizard_debt_active","wizard_memory_counts","wizard_memory_pending_event","wizard_memory_pending_detail",
	"last_deal_used","last_deal_hp_penalty","last_deal_payment_text","sacrifice_order_ready","defiance_order_ready",
	"last_deal_pending","last_deal_offer_artifact_id","battle_target_preview_enabled"]
const ROUTE_FIELDS := ["seed","rng_state","remaining","offered","active","history","facts","debt","defeated","boss_won","ending"]

static func route_snapshot(route: RefCounted) -> Dictionary:
	return {
		"seed":route.rng.seed, "rng_state":route.rng.state,
		"remaining":route.remaining.map(func(c): return c.id),
		"offered":route.offered.map(func(c): return c.id),
		"active":route.active.get("id",""), "history":route.history.duplicate(true),
		"facts":route.facts.duplicate(true), "debt":route.debt,
		"defeated":route.defeated, "boss_won":route.boss_won, "ending":route.ending,
	}

static func _catalog() -> Dictionary:
	var cards := {}
	for card in RUN.CATALOG.data:
		cards[card.id] = card
	cards[RUN.BOSS_ID] = RUN.BOSS
	return cards

static func restore_route(route: RefCounted, saved: Dictionary) -> void:
	# Only called with validated/captured route data. Never reroll offers.
	var cards := _catalog()
	route.rng.seed = saved.seed
	route.rng.state = saved.rng_state
	route.remaining = saved.remaining.map(func(id): return cards[id])
	route.offered.assign(saved.offered.map(func(id): return cards[id]))
	route.active = {} if saved.active.is_empty() else cards[saved.active]
	route.history.assign(saved.history.duplicate(true))
	route.facts = saved.facts.duplicate(true)
	route.debt = saved.debt
	route.defeated = saved.defeated
	route.boss_won = saved.boss_won
	route.ending = saved.ending

static func is_paid_rematch(data: Dictionary) -> bool:
	return data.get("phase") == "card" and data.get("message") == PAID_MESSAGE and data.state.last_deal_used

static func snapshot(state: Node, source: Dictionary, route: RefCounted, phase: String, message: String, formation: int) -> Dictionary:
	var prepared := ENTRY.prepare(state, source)
	if not prepared.error.is_empty():
		return {}
	var values: Dictionary = SAVE.new().snapshot(state).state
	# The Act II road, not the obsolete Act I dealer, owns progression.
	for key in ENTRY.ACT_LOCAL:
		if not key in ["last_deal_pending","last_deal_offer_artifact_id"]:
			values[key] = prepared.values[key]
	return {"version":VERSION,"act":2,"scene":SCENE,"phase":phase,
		"state":values,"source":source.duplicate(true),"road":route_snapshot(route),
		"message":message,"formation":formation,"finished":phase=="done",
		"saved_at":Time.get_datetime_string_from_system(),"memory_run":MEMORY.instance().run_uid}

static func validate(data: Variant, state: Node) -> bool:
	if not data is Dictionary or data.size()!=12 or data.get("version")!=VERSION or data.get("act")!=2 or data.get("scene")!=SCENE:
		return false
	if not data.get("source") is Dictionary or not data.get("state") is Dictionary or not data.get("road") is Dictionary:
		return false
	if not data.get("phase") is String or not data.phase in PHASES or not data.get("finished") is bool or data.finished!=(data.phase=="done"):
		return false
	if not data.get("message") is String or data.message.length()>2048 or not data.get("saved_at") is String or not data.get("formation") is int or data.formation<0 or data.formation>1:
		return false
	var prepared := ENTRY.prepare(state,data.source)
	if not prepared.error.is_empty() or data.get("memory_run")!=data.source.memory_run:
		return false
	var values: Dictionary = data.state
	if values.size()!=SAVE.FIELDS.size():
		return false
	var probe: Dictionary = data.source.duplicate(true)
	for key in SAVE.FIELDS:
		if not values.has(key) or typeof(values[key])!=typeof(prepared.values[key]):
			return false
		if not key in MUTABLE and values[key]!=prepared.values[key]:
			return false
		if not key in ENTRY.ACT_LOCAL:
			probe.state[key]=values[key]
	# Reuse v3's field/type/resource checks with the immutable old act-local
	# values. Act II local phase, identities and outcomes are validated below.
	if not SAVE.new().validate(probe,state):
		return false
	var old: Dictionary = data.source.state
	if old.last_deal_used and not values.last_deal_used:
		return false
	if values.last_deal_hp_penalty < old.last_deal_hp_penalty:
		return false
	for key in ["sacrifice_order_ready","defiance_order_ready","wizard_debt_active"]:
		if values[key] and not old[key]:
			return false
	for id in old.event_outcomes:
		if values.event_outcomes.get(id)!=old.event_outcomes[id]:
			return false
	if values.last_deal_pending!=(data.phase=="last_deal") or (values.last_deal_pending and values.last_deal_used):
		return false
	if not values.last_deal_offer_artifact_id.is_empty() and (not values.last_deal_pending or not values.artifact_ids.has(values.last_deal_offer_artifact_id)):
		return false
	var candidate: Node=state.get_script().new()
	SAVE.new().restore_values(candidate,values)
	var healthy := true
	for role in values.party_roles:
		var hp: Variant=values.hero_current_hp.get(role)
		var maximum: float=candidate.get_hero_max_hp(role)
		if not hp is float or not is_finite(hp) or not is_finite(maximum) or hp<=0.0 or hp>maximum:
			healthy=false
	candidate.free()
	if not healthy or not _validate_route(data.road,data.phase,values):
		return false
	var victories: int=0
	var cards:=_catalog()
	for record in data.road.history:
		if cards[record.id].has("fight"): victories+=1
	if data.road.boss_won: victories+=1
	return values.deals_survived==old.deals_survived+victories

static func _validate_route(road: Dictionary, phase: String, values: Dictionary) -> bool:
	if road.size()!=ROUTE_FIELDS.size() or not ROUTE_FIELDS.all(func(k):return road.has(k)):
		return false
	for k in ["seed","rng_state","debt"]:
		if not road[k] is int: return false
	for k in ["remaining","offered","history"]:
		if not road[k] is Array: return false
	if not road.active is String or not road.ending is String or not road.facts is Dictionary or not road.defeated is bool or not road.boss_won is bool:
		return false
	if road.debt<0 or road.debt>9 or road.history.size()>RUN.ACT_LENGTH or (road.boss_won and road.defeated):
		return false
	var cards:=_catalog()
	var pool:={}
	for id in road.remaining:
		if not id is String or not cards.has(id) or id==RUN.BOSS_ID or pool.has(id): return false
		pool[id]=true
	var seen:={}
	var permitted_facts: Dictionary={"grain_proof":true,"infirmary_supplied":true,"toll_book":true}
	for card in RUN.CATALOG.data:
		for option in card.get("options",[]):
			for flag in option.get("flags",[]): permitted_facts[flag]=true
		var flag: String=card.get("fight",{}).get("flag","")
		if not flag.is_empty(): permitted_facts[flag]=true
	for flag in road.facts:
		if not permitted_facts.has(flag) or road.facts[flag]!=true: return false
	for i in road.history.size():
		var item: Variant=road.history[i]
		if not item is Dictionary or item.size()!=3 or not item.get("id") is String or not item.get("title") is String or not item.get("result") is String or item.result.length()>2048:
			return false
		var id: String=item.id
		if not cards.has(id) or id==RUN.BOSS_ID or pool.has(id) or seen.has(id) or int(cards[id].tier)!=i/4 or item.title!=cards[id].title or not values.event_outcomes.has(id):
			return false
		if (i%4==0 and cards[id].has("fight")) or (i%4==1 and not cards[id].has("fight")): return false
		seen[id]=true
	var count: int=road.history.size()
	var boss_due:=count==RUN.ACT_LENGTH
	if not road.active.is_empty():
		if not cards.has(road.active) or pool.has(road.active) or seen.has(road.active): return false
		if boss_due!=(road.active==RUN.BOSS_ID): return false
		if not boss_due and int(cards[road.active].tier)!=count/4: return false
		if not boss_due and ((count%4==0 and cards[road.active].has("fight")) or (count%4==1 and not cards[road.active].has("fight"))): return false
		if phase=="last_deal" and not cards[road.active].has("fight"): return false
	var offers:={}
	for id in road.offered:
		if not id is String or not cards.has(id) or offers.has(id): return false
		if boss_due:
			if id!=RUN.BOSS_ID: return false
		elif not pool.has(id) or int(cards[id].tier)!=count/4:
			return false
		offers[id]=true
	var extra: int=1 if (not boss_due and (not road.active.is_empty() or road.defeated)) else 0
	if road.remaining.size()!=45-2*(count+extra):
		return false
	match phase:
		"offer":
			if not road.active.is_empty() or road.offered.size()!=(1 if boss_due else 2) or road.defeated or road.boss_won or not road.ending.is_empty(): return false
			if not boss_due:
				var fights:=0
				for id in road.offered:
					if cards[id].has("fight"): fights+=1
				if fights!=([0,2,1,1][count%4]): return false
		"card","last_deal":
			if road.active.is_empty() or not road.offered.is_empty() or road.defeated or road.boss_won or not road.ending.is_empty(): return false
		"epilogue":
			if not boss_due or not road.boss_won or road.defeated or not road.active.is_empty() or not road.offered.is_empty() or not road.ending.is_empty(): return false
		"done":
			if not road.active.is_empty() or not road.offered.is_empty(): return false
			if road.defeated:
				if not road.ending.is_empty(): return false
			elif not boss_due or not road.boss_won or not road.ending in ["city","villages","divide"]:
				return false
	if road.boss_won and values.event_outcomes.get(RUN.BOSS_ID)!="carters_freed": return false
	if not road.ending.is_empty() and values.event_outcomes.get("act2_gate_grain")!=road.ending: return false
	if road.ending=="divide" and not (road.facts.has("grain_proof") and road.facts.has("transport")): return false
	return true
