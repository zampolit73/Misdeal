# Run save system

**Travel 2.30 · 2026-12-17** [Elite trophy preview](qa/travel_road_v5/elite_preview.md). Act I v3 may include an optional top-level elite_preview string for elite_artifact on Reward. Save and Save & Exit store the selected ID. Moving focus alone triggers no autosave or backup rotation. Continue resolves the hint against the current offer and otherwise focuses the first option. This UI hint never grants an item or freezes the catalog. It is absent from the completed Table checkpoint.

**Travel 2.28 · 2026-12-17** [Death Wager save verification](qa/travel_road_v5/wager_exit.md). The Act I writer still refreshes the primary on explicit saves. If only saved_at differs it retains a validated backup or rebuilds a missing or invalid one. A changed phase, new deal or run UID rotates the previous slot. Campaign v4 is unchanged.

**Act I autosave · 2026-12-17** [Continue verification](qa/travel_road_v5/continue_replay.md). Pause saves and timed checkpoint checks share a signature that excludes only the timestamp. An automatic check with no matching cached signature compares the live snapshot with the validated slot before rotating the backup. Changed phases, consumed memories and new holds are real changes. Failed writes remain eligible for retry. Explicit saves still write. Schema 3 retains the current offer and hold schedule. It does not serialize the global random stream for later unseen deals.

Gameplay 2.0 uses schema 3 for Act I. The joined campaign uses schema 4 from the confirmed Act II landing onward (see below). The legacy schema 1 field audit below remains a migration reference. Schema 2 added hero HP, pending stops and paid Last Deal checkpoints. Schema 3 stores the starting style and oath. Both legacy versions are read and migrated before validation. The Wizard Archive has a separate profile and survives either New Game choice. [Gameplay 2.0 checkpoints and QA](GAMEPLAY_2_0.md)

## Campaign v4 — Act II (2026-12-01)

One slot and one run UID. Completed, authentic Act I v3 is eligible for Continue to the gateway; a lost run is not. The comic is read-only until the player confirms landing. At that moment v4 stores the exact v3 source checkpoint, normalized RunState and the new road state (RNG seed/state, remaining/offered/active by stable card IDs, history, facts, debt, boss, ending), phase and confirmed formation. Schema 1/2 migrations and Act I schema 3 writer remain unchanged. v4 source and earlier checkpoint identity guard against stale writes. Same SHA256 envelope, safe temp validation, backup and atomic replace; failed transitions roll back before UI continuation.

Phases: `offer`, `card`, `last_deal`, `epilogue`, `done`. The next offer is dealt once before commit. Save/Load from Pause uses the persisted stable phase; no partial combat, SFX or movie state. A resolved event/battle never reapplies, a partially played battle restarts the chosen encounter, a committed movie is skipped on reload. Pending Last Deal preserves the same artifact or HP price; payment is committed before retry. Both acts share the once-per-run limit. Terminal II cannot Continue. F6 previews do not write real slots. [Campaign v4 QA and known limits](qa/act2_gateway_handoff/CAMPAIGN_SAVE_V4.md).

## New Game means a clean collection — user correction

Main-menu «Новая игра» now starts both run and Memory Glass at0/24, after an explicit confirmation. The dialog separately offers «Новый забег — сохранить витраж»; RunEnd's existing new-run action still preserves collection. This supersedes earlier text saying main New Game always preserves glass. Continue/load never reset collection. Merely opening/canceling the dialog leaves both files untouched. No automatic migration/reset is run on launch/update.

Before clearing, the memory source is retained as a unique `memory_glass.json.before_new_game_<token>` and `.bak`; previous run remains `.previous`. Failed reset restores the run slot and does not clear the in-memory collection. Real Godot confirmation→Intro→Knight→Table→viewer verifies0/24 without resolving a card; the empty profile is also re-read from disk. First resolved card can legitimately open a new fragment. All QA uses injected paths; the player's current profile is not touched by agent testing.


Single automatic run slot: `user://current_run.json`, validated previous generation `.bak`, explicit New Game archive `.previous`. Permanent stained glass stays in `memory_glass.json`. No art replacements or gameplay changes.

## State audit

All67 authored RunState variables are explicitly listed below; GUT compares the list to Godot script properties so a future field cannot silently be omitted.66 pre-existing fields plus `pending_wager_artifact_id`, replacing the formerly scene-local random relic reroll. No Node, Texture, Callable or Resource is serialized. Typed primitive Godot variants preserve Array[String]/Array[int], dictionaries and numeric types inside a versioned JSON envelope with SHA256. Decoder disallows objects; validation completes before any state mutation.

extends RefCounted
const FIELDS := [
  "pending_wager_artifact_id",
  "gold",
  "deals_survived",
  "cards_resolved",
  "party_hp_bonus",
  "party_damage_bonus",
  "last_battle_won",
  "selected_encounter_path",
  "combat_formation_by_card",
  "whispering_well_resolved",
  "wizard_debt_active",
  "boss_defeated",
  "run_failed",
  "run_end_reason",
  "battle_target_preview_enabled",
  "last_deal_used",
  "last_deal_pending",
  "last_deal_offer_artifact_id",
  "last_deal_payment_text",
  "last_deal_hp_penalty",
  "remaining_card_ids",
  "current_offer_ids",
  "rejected_card_ids",
  "resolved_card_ids",
  "fate_choice_history",
  "active_rejected_card_id",
  "fate_spread_last_milestone_shown",
  "active_card_id",
  "artifact_ids",
  "protagonist_role",
  "party_roles",
  "hero_fates",
  "hero_fate_notes",
  "rescue_scar_roles",
  "event_outcomes",
  "castle_memory_facts",
  "castle_memory_pending_facts",
  "hero_upgrade_ids",
  "extra_hero_upgrade_ids",
  "claimed_upgrade_tiers",
  "current_major_upgrade_offer_ids",
  "current_bonus_upgrade_offer_ids",
  "forced_combat_slots",
  "wizard_meddling_slots",
  "wizard_meddling_consumed_slots",
  "wizard_meddling_pending",
  "wizard_meddling_offer_index",
  "wizard_meddling_original_id",
  "wizard_meddling_replacement_id",
  "wizard_wager_slots",
  "wizard_wager_consumed_slots",
  "wizard_wager_pending",
  "wizard_wagers_accepted",
  "wizard_wagers_declined",
  "sacrifice_order_ready",
  "defiance_order_ready",
  "defiance_refusal_count",
  "fate_hold_used",
  "held_card_id",
  "held_card_return_at",
  "wizard_mark_slots",
  "wizard_mark_consumed_slots",
  "wizard_mark_card_id",
  "wizard_mark_danger_active",
  "wizard_memory_counts",
  "wizard_memory_pending_event",
  "wizard_memory_pending_detail"
]

## Checkpoints and transactions

Confirming protagonist saves an initial Table point. Settled Table and enabled Reward states auto-save on changes; pending offers, slots, wizard flags and reward stage are retained. Table saves immediately before choosing a combat/event. Event `_finish` and final reward completion save after the whole transaction; run end records a terminal snapshot. Intermediate attacks, animation commits and moving units are never saved. An interrupted battle resumes at the pre-choice Table checkpoint. Events saved on their result resume at Table; no event resolver or reward action is replayed by loading. Awaiting rewards resume their phase; the wager relic is stable across reloads.

Pause: ESC is handled after existing modal owners; game tree pauses. Save / Save & Exit are disabled outside safe states. Load restores the validated checkpoint; Main Menu explicitly warns about unsaved changes. Main New Game confirms before replacing any slot; cancellation leaves state/bytes untouched. Corrupt originals are never overwritten implicitly. New Game explicitly archives them before starting over. Missing save disables Continue; corrupt/incompatible data shows a Russian error. Failed writes keep the last valid slot and expose the error; terminal status is not assumed persisted after failure.

Writes: temp + flush/error check + readback validation; backup only of valid previous slot; atomic rename. Header/version, primitive types, all required fields, typed arrays, protagonist/party/card/artifact/upgrade/encounter IDs and history references are validated. Unknown schema rejects wholly. No partial application.

## Permanent memory and rollback

Separate persistent memory profile now retains a random run token and monotonic processed-action/earned ledger. Run snapshot stores only this token, never the collection. Loading selects the profile's latest ledger for that run; earned counts and unlocked IDs never roll back. New run generates a new token while preserving all fragments. This closes checkpoint farming of alternative fragments at the same resolution.

## QA and local check

Local Godot4.7.2 full238-test suite passed before final additional regression cases; focused tests cover all fields, three heroes, trio/relics/upgrades/hold/wizard debt and facts, damaged files/backups/terminal status, rewind protection, stable reward phase, cancellation. Final CI counts are in the PR checks. Native `scripts/dev/run_save_capture.gd` renders original main with/without Continue and pause at1280×720; two actual Moon Seal/Echo Crypt resolutions, then Save & Exit, followed by a separate Godot process pressing Continue and verifies identical offers/resources/trio/Jack. All fixtures use injected paths; developer profiles are untouched. RELEASE includes existing Intro/ClassSelect, battle/reward/table, Jack, A1V2 and visual/animation routes. Known Windows certificate/user-log permission and route shutdown ObjectDB diagnostics remain documented rather than hidden.

F5 → New Game → confirm protagonist → play → ESC → Save & Exit → restart → Continue. Check same offers, gold/party and held card; inspect M after new run. Mid-battle closing returns to the last safe point. Win/defeat disables Continue only after terminal write succeeds. Before updating a separate checkout use `git status -sb`, then `git pull --ff-only` on clean main; preserve local Godot changes.

Delivery: [PR94](https://github.com/zampolit73/Misdeal/pull/94); [current-head RELEASE checks](https://github.com/zampolit73/Misdeal/pull/94/checks). Final checks are authoritative for merge.
