extends "res://scripts/dev/battery_campaign_guarded_run.gd"
## Additional natural cohort: prefer the missing Knight/Mage only when
## an authentic offered recruitment event is already available before VI/VII.
## No card/deck/HP injection; the actual recruitment option is still used.
var counterpart_prefix := OS.get_environment("MISDEAL_BATTERY_COUNTERPART") == "1"

func _configure_random() -> bool:
	print("BATTERY_COUNTERPART "+JSON.stringify({"enabled":counterpart_prefix,"role":role,"seed":run_seed}))
	return super._configure_random()

func _choose_control_offer(options: Array, default_pick: Array) -> Array:
	if counterpart_prefix and state.cards_resolved+1<target_slot:
		var wanted := "mage" if role=="knight" else "knight"
		if state.can_recruit_companion(wanted):
			for option in options:
				if RECRUIT_CARDS.get(option[1].card_id,"")==wanted:
					return option
	return super._choose_control_offer(options,default_pick)
