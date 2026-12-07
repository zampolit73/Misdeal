# Combat Diversity 5.5 — Guard Kennels isolated campaign trial

2026-12-07 · Godot 4.7.2 · developer gate, **not** production promotion.

## Actual manual route

F6 → Act I / БОЙ → search `diversity55`. Four entries: III and IV fresh run and corresponding Continue. Start chooses either first hound on upper or lower line, normal HP or a deliberate 1 HP stress fixture. Hero composition, recruitment option, gold, upgrade and seed use the QA Hub controls. F9 repeats the selected route (a fresh-run entry resets only that slot's QA files; resume reopens its checkpoint); F10 returns to QA Hub. Resume works after closing Godot: reopen F6, select the matching Continue entry, then press ПРОДОЛЖИТЬ in the actual main menu. Not a personal save, and not a naturally played pre-slot history.

The card on the real table uses the exact owner-selected B illustration from 5.4. Shorten only QA card/encounter copy to "Псарь поочерёдно направляет рывки гончих." because the old string was clipped by the real DS3 ink well. Full RMB reader uses the same texture and copy, subtype БОЙ • РЫВОК. LMB selects the actual card; planning uses authored warning/interception hint. Battle reuses the selected B courtyard, original two hounds and handler, selected B sequential fixed-path attacks, existing living shader and normal combat/result/reward systems. Restored Last Deal result freezes the courtyard and stops tactics. No stats, art files, save schema or existing F5 card resources changed.

## Isolation

The dedicated `kennels_campaign_v1/slot_3` and `slot_4` directories under `user://qa_hub/` own three services: current run, Memory Glass, Wizard Archive. As in Armory 4.9, the candidate temporarily borrows a registered neutral tier-0 control identity `bone_swarm` (also two formations) in *this* owned debug profile only; copies the distinct QA resource rather than mutating it, retaining the canonical control encounter path for save validation. Battle redirect also requires exact card/path/slot and owned QA services. The actual loaded Kennels EncounterData still has its original QA id and roster; only registered cache/memory lookup uses the control id. No new card in CARD_PATHS/ACT1_CARD_IDS. No replacement of ordinary Bone Swarm or of promoted Armory in F5. The ordinary control name/art are restored on F10. New profile resets only explicitly scoped QA files; continuation validates schema, prefix, target and cached formation. Intended for Act I trial only (not Act II campaign migration).

Synthetic prefix: lost_purse, bone_patrol, and (for IV) candle_seller. One candidate offer avoids fixture-specific two-card Wizard interventions; later offers and ordinary reward flow remain real. The source of pressure comparisons remains 5.3's authentic pre-slot cohort, not this synthetic fixture.

## Evidence

Local exact working-tree Godot 4.7.2 headless: [raw phase ledger](qa/combat_diversity_55/headless.json). Ten independent processes, 226/226 assertions, 0 functional failures:
- III upper: real offer, RMB reader, unchanged save; restart before selection; natural win and reward save; independent reward Continue and reward selection; restart at post-reward table.
- IV lower: natural win, reward and post-reward Continue while III checkpoint remains separate.
- IV lower 1 HP: natural loss, persisted Last Deal pending; independent process restores actual defeat UI, accepts 15 HP penalty, restores same-card/formation preparation; third process resumes paid retry, natural second defeat, no second free deal, run end.
- All ten processes check untouched sentinel save/memory/archive files; ordinary card identity restored on F10. No forced results or mock table/reward.
- QA hub 501 routes, including four new entries, 19/19 selected-card gallery; 22/22 unchanged Armory manual offer control. Exact prior 5.4 CI [47847386182](https://github.com/zampolit73/Misdeal/actions/runs/47847386182): headless and native gallery jobs success. QA hub search issue repaired: the selected living route description mentioned diversity50, so the search matched four instead of the intended three static arena entries; remove redundant numeric cross-reference, preserve both routes.
- Godot process teardown reported ObjectDB/resource warnings (see per-case flags); functional assertions passed, not a clean-shutdown or distribution claim.

New workflow `.github/workflows/kennels-manual-trial.yml`: headless and native separate processes, captures table, reader, prep, reward, defeat, Last Deal, post-reward table. **Native pending** for this exact revision; no claim of human moving-art/counterplay approval.

## Next gate

5.6: assess natural route III/IV placement against a matched original control with actual earlier campaign history, downstream carry-over and tier composition; inspect native 5.5 frames and independently verify outcomes. The earlier 5.3 60/60 wins and 15.008% early carried HP loss suggest early placement but do not establish final deck identity or rank. No permanent slot/registration or balance change until evidence and owner review. Preserve other current lanes, including 14.4 and strict commercial rights gate.
