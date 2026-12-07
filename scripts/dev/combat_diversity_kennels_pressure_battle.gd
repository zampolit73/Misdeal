extends "res://scripts/dev/combat_diversity_kennels_pair_battle.gd"
## QA-only single-axis tuning. No shared UnitData mutation or campaign route.
@export var hound_hp_percent := 25

func _ready() -> void:
	var session := get_tree().root.get_node_or_null("QAHubSession")
	if campaign_trial or not is_instance_valid(session) or not session.available or hound_hp_percent not in [25,50] or session.last_entry.get("id","") != "diversity58:kennels_hp_"+str(hound_hp_percent) or not session.last_entry.get("isolated",false):
		push_error("KENNELS_PRESSURE_FAIL: unauthorized pressure route")
		set_process(false)
		get_tree().change_scene_to_file.call_deferred("res://scenes/dev/qa_hub.tscn")
		return
	super._ready()
	if not pair_art_ready:
		return
	deal_label.text = "АКТ I · QA · ГОНЧИЕ +%d%% HP" % hound_hp_percent
	HUD.fit_battle_progress(deal_label)

func _spawn_unit(data: UnitData, team: int, spawn_position: Vector2, name_override: String = "") -> void:
	super._spawn_unit(data,team,spawn_position,name_override)
	if team == 1 and data.resource_path == "res://resources/units/bone_raider.tres":
		# The tactics controller identifies hounds by their original resource
		# path. Keep the shared data and identity intact. Set only the spawned
		# instance's HP and visible bar before _ready finishes or combat starts.
		var hound: BattleUnit = units.back()
		hound.max_hp *= 1.0 + float(hound_hp_percent)/100.0
		hound.hp = hound.max_hp
		hound.health_bar.max_value = hound.max_hp
		hound.health_bar.value = hound.hp

func _finish_battle(player_won: bool) -> void:
	super._finish_battle(player_won)
	result_subtitle.text = "QA: здоровье гончих +%d%% · остальное как в B." % hound_hp_percent
