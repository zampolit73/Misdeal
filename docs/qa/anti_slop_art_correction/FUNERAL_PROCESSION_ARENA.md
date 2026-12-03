# Art Correction 8.5 — Funeral Procession story arena

2026-12-04 · baseline `2467bcad77eb2b9d5cfa826de11ff98a776ff418` · DARK FORGE Artist / Anti-Slop Inspector / Developer / Technical Artist / QA (self-review, not independent acceptance).

## Finding and scope

AS-ART-05 (P2): `funeral_procession` is a distinct D151 fight with one Funeral Priest, two Pallbearers and the Last Rite resurrection mechanic; the approved card depicts a coffin procession on wet stones, under candlelight, near ruined cathedral architecture. The current shared graveyard A is coherent in isolation, but its dominant tree and generic gravestones also identify Graveyard Ambush and Bone Shepherd. This is a context/identity opportunity, not a gameplay defect. D151 explicitly requires a bell-free encounter; keep the approved card, sprites, role identity, formation data and Last Rite controller unchanged. Grave Bell B is already approved and is not touched.

[Comparison of exact A/B/C runtime exports and unchanged D151 card](funeral_procession_abc.jpg) (source contact sheet, not framebuffer).

| Variant | Story motif | Selection state |
| --- | --- | --- |
| A | Shared graveyard, chapel/tree, graves | Original shared painting; restores existing living mask in QA |
| B | Open iron mourning gates, two chapels, oxblood drapes, cathedral beyond | **User-selected B, 2026-12-04; exact export live only for Funeral Procession** |
| C | Low ruined funerary arcade, vaulted mausoleum portal, small candle clusters | QA-only; distinct quieter horizontal silhouette |

B and C deliberately do not paint a coffin or combatant (actual sprites carry the identity), do not borrow the Grave Bell bell/tower, and omit a new ground glyph. Both broadly preserve A's wet flagstone staging and shallow camera. Rear architecture and light placement change; actual contact, tactical readability and rear-depth fit at 1280×720/1× require native review. The side/rear props and brighter gate reflection are the main items to watch. No new floor mechanics are inferred from the art. Do not blanket-replace shared arenas.

[Exact prompts, immutable source references and hashes](../../../assets/source_archive/art_correction_85/README.md). Original 1672×941 PNGs retained; 1280×720 RGB WebP Q91 exports. B/C static only (the original traced mask does not match), A uses its original living shader. On explicit user selection B was promoted by one encounter-local backdrop branch, with unchanged `graveyard` arena ID; the F6 comparison script mounts only for the exact D151 encounter and restores A without the encounter override.

## Manual review

F6 → Act I → БОЙ → **ПОГРЕБАЛЬНАЯ ПРОЦЕССИЯ · A/B/C (QA)** (search `art85`). «Оформление арены (QA)» chooses initial B/C/A, G cycles A→B→C→A in the same battle, F9 repeats the selected starting variant, F10 returns. Compare solo and trio, both formations, and the normal **ПОГРЕБАЛЬНАЯ ПРОЦЕССИЯ** route (B only). At 1× inspect Last Rite telegraph and actual resurrection, coffin/feet contact, text readability and silhouette. User selected B on 2026-12-04; keep A for remaining shared encounters and comparison, C remains QA-only.

## Pre-promotion verification (435ce866)

- Godot 4.7.2 editor import exit 0, no script parse failures. Exact dimensions and source/export SHA-256 verified; no candidate source replaced.
- Targeted GUT: **19/19**, 1771 assertions, including existing Last Rite lifecycle and QA isolation. New regression exercises both authored formations, B/C initial selection, exact decoded pixels, G-compatible reversible variants, restored living mask, pause/finish flags, unchanged bounds/positions/HP/RunState, and the same Last Rite controller with unchanged controlled telegraph state.
- Full GUT: **479/479**, 103411 assertions across 90 scripts, exit 0, 20 existing framework warnings.
- Real QA Hub routes: **393/393** Act I; **1475/1475** full (46 II offers and cards, 22 battle layouts, 63 film outcomes and eight direct screens). Uses actual G key route and verifies ordinary production A; Act I run has two existing ObjectDB teardown warnings. Catalog: **431** routes, controls/paths valid.
- License inventory: **758/758**, 0 errors, 8 legacy-review warnings. Release rights gate remains open.
- Native framebuffer/audio/motion: **NOT RUN** for these new candidates; no display server available in this workspace. Source contact sheet is not a native capture. At that checkpoint B was recommended; later selected as above. Full local regressions are headless, not human playtest.

```sh
godot --headless --editor --path . --import
godot --headless --path . -s addons/gut/gut_cmdln.gd -gconfig= -gtest=res://tests/unit/test_art_correction_8.gd,res://tests/unit/test_last_rite.gd,res://tests/unit/test_qa_hub.gd -gexit
godot --headless --path . --fixed-fps 120 --script res://scripts/dev/qa_hub_routes_smoke.gd -- --act1-only
godot --headless --path . --fixed-fps 120 --script res://scripts/dev/qa_hub_routes_smoke.gd
python scripts/dev/check_licenses.py --inventory
```


## Promotion — 2026-12-04

User replied **B**. No new generation or re-encoding: the runtime WebP is byte-identical to QA B (SHA-256 `693278c457cc9bbe389fa5a3346cfc1e962e7f3e0dff17d5402bf559d1a0707a`). Normal battle selects it only for `funeral_procession`; original `graveyard` remains the arena/FX classification and the old mask is omitted. The preview verifies exact production B pixels before switching, restores A through its shared arena ID and keeps C isolated. Real combat position, HP, controlled Last Rite telegraph and persistence invariants are retained. Graveyard Ambush, Bone Shepherd, Grave Bell B, Last Bell and Laboratory B remain unchanged.

### Post-promotion verification

- Godot 4.7.2 import exit 0; exact existing WebP SHA-256 verified.
- Full GUT **479/479**, 103423 assertions across 90 scripts, exit 0; 20 existing framework warnings. Art Correction regression 11/11; the real battle equivalence test covers all authored encounters with FX on/off; Last Rite lifecycle 5/5.
- Full QA Hub routes **1475/1475**, exit 0; verified ordinary exact B and live A/B/C G cycling. Two ObjectDB teardown warnings.
- License inventory **758/758**, 0 errors, 8 legacy warnings.
- Native framebuffer, animation and audio review **NOT RUN** in this workspace; user selected B from the candidate artwork. Inspect normal F6 and campaign F5 when available.


## Native capture follow-up — 2026-12-04

D151 legacy diagnostic reproduced a false failure on the fixed 37-card pool assertion (current live pool is 45). The contract now requires released membership of D151/D152/D153, exact D151 combat target and unchanged art/formation/roster/animation; opt-in `--ci-exit` emits a result and exits with a real status while interactive F6 stays open. Local fixed-120fps matrix: **54/54**, 54 wins, 55 warnings, 43 revives, 8 furies (diagnostics, not balance statistics).

A [targeted native lane](../../../.github/workflows/funeral-procession-native.yml) opens the ordinary `card:funeral_procession` F6 entry (not the A/B/C preview). Isolated QA profile per case; set authored formation index before loading the normal Battle; no upgrades or changed gameplay, starts the real Combat Planning button. Verifies exact approved B pixels and absence of unrelated A mask, roster, Last Rite, authored formation and floor bounds. Real AI completes each battle; no forced damage, teleport, revive, outcome or warning. Capture exact 1280×720 PNGs for deployment, plan, start, motion checkpoints, observed ritual warnings/revives/fury/cancellation, result; 15fps H.264 silent recording from original framebuffer JPEG sequence; per-frame actor position, pose, sole error, name rect, phase and counters. Raw intermediates removed only after video/frame validation. This is automated native observation, not human input or audio.

Local Godot 4.7.2, seed 713, fixed 30fps explicit `--logic-only` (zero framebuffer images): all four cases produced real victories with one warning and one revival each, solo 356/356 combat frames and trio 242/260 (formations 0/1). Local import and YAML/Bash parse passed; targeted GUT 16/16 (517 assertions). CI is required for real visuals; no renderer in local sandbox. Inspect native sequence and original keyframes at 1× before proposing changes; no blanket new art. Distinguish genuine missed ritual from a failed technical capture.

Manual F6: search **ПОГРЕБАЛЬНАЯ ПРОЦЕССИЯ** (ordinary card, not suffix A/B/C). Full plan, start, watch the actual warning and Pallbearer revival. Other routes unchanged. For local graphical Linux reproduction:

```sh
P=$(mktemp -d /tmp/misdeal-control-d151-native-XXXXXX)
XDG_DATA_HOME="$P" godot --path . --audio-driver Dummy --resolution 1280x720 --fixed-fps 30 \
  --script res://scripts/dev/funeral_procession_native_capture.gd -- "$P/capture" trio 1
```


## Last Rite readability correction — 2026-12-04

**Baseline:** [Actions 47206630025](https://github.com/zampolit73/Misdeal/actions/runs/47206630025) on `6538990f`, artifact 15775906072. Native 1280×720, software GL, silent 15fps encoded sequence, four ordinary B cases: 32 original PNGs, 727 video frames, four genuine wins, warnings and revivals. Contact sheets and selected original 1× stills inspected. [Baseline crop, 1× pixels](funeral_rite_baseline.jpg) (trio formation 1, warning and revival; crops only, not a composited proposed design) · [exact original hashes and measured comparison](funeral_rite_native_baseline_47206630025.json). Sampled 4,837 alive pose/contact readings; max sole error 0.377px relative to authored contact; no evidenced scale/grounding defect from this sample. Silhouette clusters naturally in melee; do not move actors to solve a caption problem. No independent full-rate playback, audio or human approval.

**P2 confirmed:** legacy red warning flame/pentagram crossed the priest HP bar in several configurations; thin rust lines lost contrast on the painted flagstone/reflections. Revival is visible in actual state/standing pose and HP but lacked a distinct cue. Preserve the approved B, actors and existing Last Rite gameplay. The warning now uses the current small caption allocator: dark 30px-high plate with existing pentagram and legible Russian title, anchored above the *actual* health bar, with countdown strip draining from the unchanged ritual clock. Reserve this rect after persistent HP/names and before transient numbers. On actual successful pallbearer revival, emit the existing transient system only (`ВОСКРЕШЁН`, 0.85s). No added particle sprites, new assets, tuning, pause, movement, target, progression, damage or other encounter behavior.

**Verification:** four isolated fixed-30fps logic-only cases at seed 713, all won with actual warning/revival. 124 warning samples and 88 revival readout samples without intersections in real Battle's current caption layout. 1,218 rows aligned after first live combat frame (native intro has one extra sample): zero discrete phase/outcome/role/pose/alive differences, zero HP and position differences, max contact difference < 0.001px. Original D151 diagnostic remains 54/54, 55 warnings, 43 revivals, 8 furies. Targeted GUT 7/7 (40 assertions), full GUT 481/481 (103440 assertions across 90 scripts; 20 existing warnings), import passed. Updated native runner asserts bounds, clear warning vs HP/names/transients and revival vs other readouts, no stale warning outside phase; native rerun required for actual appearance. Existing teardown warnings retained. License inventory replay is blocked by shallow local history (required historical ancestry absent); no new runtime assets or upstream dependencies.

**Next:** open ordinary F6 «ПОГРЕБАЛЬНАЯ ПРОЦЕССИЯ», compare both authored formations solo/trio from authentic warning through revival. Reinspect revised native frame and motion artifact before declaring artistic acceptance.


## Revised native verification — 2026-12-04

[Native run 47210504236](https://github.com/zampolit73/Misdeal/actions/runs/47210504236) on `8aa5109` passed 4/4 ordinary B cases and the unchanged 54/54 matrix. Downloaded both original artifacts, compared 1,314 complete native telemetry rows (including 1,214 live combat rows): zero role/team/alive/HP/position/pose/phase/counter differences and zero sole-error delta. All 124 warning and 88 revival samples clear of visible HP/name rectangles. 32 original 1280×720 PNGs and four silent 15fps videos (727 frames); selected warning/revival stills inspected at 1× against baseline, readable without the priest HP overlap. Human full-rate motion/audio and dense silhouette/contact review remain open. [Verified ledger](funeral_rite_native_verified_47210504236.json).

Artifact [15776413995](https://github.com/zampolit73/Misdeal/actions/runs/47210504236/artifacts/15776413995), SHA-256 `178b67efa3cb4be687ab06f19f5e4f88cbf8b30db36f04f983805b2d8db648be`. Original baseline artifact fetched again and native actor rows aligned directly by frame; IDs are per-process, excluded. Header, floor and locked B art unchanged. Warning title and revival cue read clearly in sampled frames; crowded melee silhouettes remain a distinct presentation issue. No production changes in this evidence checkpoint. Smart QA [47210504270](https://github.com/zampolit73/Misdeal/actions/runs/47210504270) remains red at the separate legacy Batch 03 gate. D291 and D262 native jobs succeeded on this same revision.
