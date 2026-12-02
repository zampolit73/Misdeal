# Campaign I → II · production F5 / save v4

## Player review

1. `git pull`, open project in Godot 4.7.x and run F5.
2. A legitimate completed I save is eligible in Main → «ПРОДОЛЖИТЬ». On a fresh run, after actual victory over XIII, RunEnd shows «НА ЮЖНУЮ ДОРОГУ» instead of starting another run. Defeat is unchanged. On the comic's landing frame, confirm «НА ЮЖНУЮ ДОРОГУ».
3. Verify actual inherited hero, party, HP, gold, build, relics, Jack and old one-use flags, without free heal or 40-gold reset. Resolve one event and one battle.
4. ESC → main menu, Continue; the active card or exact next offers and gold/HP/outcomes persist. No new comic, reroll, duplicate cost/reward, or duplicate film. On a pending Last Deal the price survives reload; after acceptance, no second payment and no second resurrection.
5. If the actual run ends at Gart XIII, choose an ending; terminal Continue is disabled. Existing New Game confirmation stays unchanged.

## Save contract

- Single `user://current_run.json`. Before real landing the slot remains v3. v4 copies the whole v3 source, uses its run UID, saves normalized live fields plus road seed/RNG state, remaining cards, exact offers and active ID, history, facts, debt, defeat/boss/ending. Canonical content is resolved by ID, not serialized scene objects. Legacy 1/2 migrations and v3 reader/writer still work.
- Stable checkpoints: first deal, card choice, confirmed formation before entering combat, event result/next offer, victory/next offer or epilogue, defeat/Last Deal with exact price, paid retry, refusal or final defeat, ending. A partial fight restarts from the committed card; already resolved film is presentation-only and can be skipped on reload. No partial animation/combat capture and no extra health grants.
- Validated temp file + SHA256 envelope + previous generation .bak + atomic rename. Old Act I writes and stale v4 owners cannot replace current v4. On IO failure state and route/RNG roll back; retry is visible. A complete immutable I checkpoint is embedded even after .bak advances. No automatic conversion of corrupt or unverified historical HP.
- Run-wide flags / oath identity and existing effective stats carry. No new prices/mechanics for the II authored content; inherited wizard wager settles at first positive paid fight, separate road debt. Last Deal offered once across both acts; actual existing relic or HP price, same pending choice on restart, committed payment before retry. Refusal/second defeat terminal. Existing I achievements remain; nested II progress/result stored under same UID in archive. Current archive presentation is still I-oriented.

## Evidence

Godot 4.7.2, QA-only temporary paths, never player's current_run.

| Runner | Result |
|---|---|
| `scripts/dev/act2_campaign_save_smoke.gd` | 351/351: real normal victory and Main/Pause navigation, exact persisted source/route and resume, event and fight save failure/retry, stale v3/v4, invalid HP/ID/duplicate card, controlled fight results across XII + XIII, terminal ending, Last Deal resume/payment/refusal, same UID archive. |
| `tests/unit/test_run_save.gd` (GUT) | 12/12, 232 assertions; I save/load/migrations/new game/Last Deal. |
| `scripts/dev/act2_campaign_handoff_smoke.gd` | 709/709, 7 rosters; original isolated review unchanged. |
| `scripts/dev/act2_gateway_handoff_smoke.gd` | 193/193. |
| `scripts/dev/act2_travel_batch8_deck_smoke.gd` | 466/466. |
| `scripts/dev/act2_southern_road_deck_smoke.gd` | 3157/3157 natural standalone route, Ranger 20.125 HP on XIII. |

Run: `godot --headless --path . --script scripts/dev/act2_campaign_save_smoke.gd`.

Production smoke uses controlled legitimate Act I checkpoint and controlled native battle results, not a claim of two consecutive natural wins. Headless rapid scene teardown reports 40 ObjectDB cleanup warnings/instances at exit (zero failed assertions and exit 0); an earlier run also retained a defeat SFX resource. Monitor native scene unload. Native F5 visual/audio acceptance remains open. The separate natural campaign run is recorded below. Jack is in state, comic and battle, not yet present in current II Travel films; no visual replacements made.

Full GUT supplementary run: 413/418 passed (99,279/99,288 assertions). The same five failures reproduced against the unchanged pre-feature runtime at 0e79c1d: D413 squad dossier, D414 relic display, living-arenas coverage counts/encounter fixtures, QA Hub catalog count (29 vs 28), visual-polish old victory-button position. Targeted save suite is entirely green; no new failures were identified.

## Natural campaign control run

Baseline `f34c285a`, Godot 4.7.2 Linux headless at fixed 60 fps. The existing driver won Act I from Main New Game as solo Ranger with seed 29002. A fresh process used Main Continue on that exact v3 slot, played the gateway, then ran Southern Road seed 713 in production scenes. The run picked events when offered and preferred the largest available heal. The second Gart wave used the existing Formation counterplay and legal placement in the player zone. The game produced all eight victories. The runner skipped the remaining Act II films after checking the first real Travel handoff.

| Checkpoint | Observed |
| --- | --- |
| Act I end / Act II landing | 12 cards; 4/4 fights including the Bone Warden; identical Ranger, 131.11 HP, 55 gold, relics and upgrades |
| Act II reloads | Event saved before Travel; Main Continue after the first real battle restores the exact next offers and state |
| Act II end | 12 cards; 4/4 fights including Gart; 28 gold, 134.2 saved HP; City ending and both wins under one archive UID |
| Automation | 126/126 assertions and exit 0; native window, visuals and audio remain open |

One successful solo route demonstrates campaign continuity for this build. Headless teardown still logged ObjectDB and resource cleanup warnings at exit.

```bash
profile_dir=$(mktemp -d /tmp/misdeal-control-campaign-XXXXXX)
XDG_DATA_HOME="$profile_dir" godot --headless --fixed-fps 60 --path . --script scripts/dev/act1_control_run.gd -- ranger 29002
XDG_DATA_HOME="$profile_dir" godot --headless --fixed-fps 60 --path . --script scripts/dev/act2_campaign_natural_smoke.gd
```
