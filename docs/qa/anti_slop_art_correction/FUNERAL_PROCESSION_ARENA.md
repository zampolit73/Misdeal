# Art Correction 8.5 — Funeral Procession story arena

2026-12-04 · baseline `2467bcad77eb2b9d5cfa826de11ff98a776ff418` · DARK FORGE Artist / Anti-Slop Inspector / Developer / Technical Artist / QA (self-review, not independent acceptance).

## Finding and scope

AS-ART-05 (P2): `funeral_procession` is a distinct D151 fight with one Funeral Priest, two Pallbearers and the Last Rite resurrection mechanic; the approved card depicts a coffin procession on wet stones, under candlelight, near ruined cathedral architecture. The current shared graveyard A is coherent in isolation, but its dominant tree and generic gravestones also identify Graveyard Ambush and Bone Shepherd. This is a context/identity opportunity, not a gameplay defect. D151 explicitly requires a bell-free encounter; keep the approved card, sprites, role identity, formation data and Last Rite controller unchanged. Grave Bell B is already approved and is not touched.

[Comparison of exact A/B/C runtime exports and unchanged D151 card](funeral_procession_abc.jpg) (source contact sheet, not framebuffer).

| Variant | Story motif | Selection state |
| --- | --- | --- |
| A | Shared graveyard, chapel/tree, graves | Original production painting; restores existing living mask |
| B | Open iron mourning gates, two chapels, oxblood drapes, cathedral beyond | QA-only; recommended for stronger continuity with D151 |
| C | Low ruined funerary arcade, vaulted mausoleum portal, small candle clusters | QA-only; distinct quieter horizontal silhouette |

B and C deliberately do not paint a coffin or combatant (actual sprites carry the identity), do not borrow the Grave Bell bell/tower, and omit a new ground glyph. Both broadly preserve A's wet flagstone staging and shallow camera. Rear architecture and light placement change; actual contact, tactical readability and rear-depth fit at 1280×720/1× require native review. The side/rear props and brighter gate reflection are the main items to watch. No new floor mechanics are inferred from the art. Do not blanket-replace shared arenas.

[Exact prompts, immutable source references and hashes](../../../assets/source_archive/art_correction_85/README.md). Original 1672×941 PNGs retained; 1280×720 RGB WebP Q91 exports. B/C static only (the original traced mask does not match), A uses its original living shader. No production selector changes; F6 comparison script mounts only for the exact D151 encounter.

## Manual review

F6 → Act I → БОЙ → **ПОГРЕБАЛЬНАЯ ПРОЦЕССИЯ · A/B/C (QA)** (search `art85`). «Оформление арены (QA)» chooses initial B/C/A, G cycles A→B→C→A in the same battle, F9 repeats the selected starting variant, F10 returns. Compare solo and trio, both formations, and the original normal **ПОГРЕБАЛЬНАЯ ПРОЦЕССИЯ** route (A only). At 1× inspect Last Rite telegraph and actual resurrection, coffin/feet contact, text readability and silhouette. No promotion until user selects exact B/C; keep original A regardless.

## Verification

- Godot 4.7.2 editor import exit 0, no script parse failures. Exact dimensions and source/export SHA-256 verified; no candidate source replaced.
- Targeted GUT: **19/19**, 1771 assertions, including existing Last Rite lifecycle and QA isolation. New regression exercises both authored formations, B/C initial selection, exact decoded pixels, G-compatible reversible variants, restored living mask, pause/finish flags, unchanged bounds/positions/HP/RunState, and the same Last Rite controller with unchanged controlled telegraph state.
- Full GUT: **479/479**, 103411 assertions across 90 scripts, exit 0, 20 existing framework warnings.
- Real QA Hub routes: **393/393** Act I; **1475/1475** full (46 II offers and cards, 22 battle layouts, 63 film outcomes and eight direct screens). Uses actual G key route and verifies ordinary production A; Act I run has two existing ObjectDB teardown warnings. Catalog: **431** routes, controls/paths valid.
- License inventory: **758/758**, 0 errors, 8 legacy-review warnings. Release rights gate remains open.
- Native framebuffer/audio/motion: **NOT RUN** for these new candidates; no display server available in this workspace. Source contact sheet is not a native capture. B recommended, not approved. Full local regressions are headless, not human playtest.

```sh
godot --headless --editor --path . --import
godot --headless --path . -s addons/gut/gut_cmdln.gd -gconfig= -gtest=res://tests/unit/test_art_correction_8.gd,res://tests/unit/test_last_rite.gd,res://tests/unit/test_qa_hub.gd -gexit
godot --headless --path . --fixed-fps 120 --script res://scripts/dev/qa_hub_routes_smoke.gd -- --act1-only
godot --headless --path . --fixed-fps 120 --script res://scripts/dev/qa_hub_routes_smoke.gd
python scripts/dev/check_licenses.py --inventory
```
