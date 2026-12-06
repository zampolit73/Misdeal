# 14.0 — Measured offline-source exclusion and packed runtime gate

[Evidence ledger](export_trim140.json). Local actual Godot 4.7.2 stable official ed1daf0bf, source `8d2df3153bf06dfe50df052dc29a966509dbeab2`. No gameplay, approved media, VFX or rights status changes. All original files remain in Git.

## 13.9 actual CI, not a green job

[Run 47580337527](https://github.com/zampolit73/Misdeal/actions/runs/47580337527) failed; [Smart QA 47580337428](https://github.com/zampolit73/Misdeal/actions/runs/47580337428) succeeded. Downloaded original 12-file artifact, published SHA-256 and CRC match; all member hashes retained. CI actual raw archive 1,106,120,634 bytes / 5,960 entries; 1007/1007 exact raw, 380/380 text, 15 OGG and three image probes; Travel 7588/7588, Ranger I four victories, II to City 126/126. Runner failure after terminal II marker: `ERROR: 1 resources still in use at exit (run with --verbose for details).` Old grep required literal backticks around --verbose. Replay original log reproduces old rejection. New exact terminal message/location parser accepts either observed spelling only after a valid completion marker and records OPEN diagnostics; rejects earlier teardown, unrelated errors, malformed/missing markers and non-campaign resource errors. The actual previous job remains FAILURE; corrected replay is not a re-run. No claim that leaked resources/objects are fixed.

## Actual duplicate inventory, before trimming

C paired: 837/1007 raw originals also have actual import targets, 409,304,961 compressed raw bytes + 387,546,668 compressed unique imported payload bytes (plus 137,062 sidecar bytes); 170 raw paths without present import targets. This coexistence is not equivalence. 20 paired paths have positive static imported-resource references, 817 lack detected literal references but dynamic paths remain; none is removal-authorized by absence. SHA-confirmed exact duplicate groups: 54 / 140 members, theoretical 22,717,907 compressed bytes if all paths could be aliased. No alias scheme implemented. Largest paired families: Final Five, Travel batch_02, Travel pilot_01, last_dressing_station, campfire_without_master. [Analyzer](../../../scripts/ci/audit_raw_duplication.py) measures actual ZIP compression, unique actual import targets, and conservative positive static references; no deletion recommendations based on absence.

## Narrow D profile

The largest confirmed offline namespace is `assets/pixel/events/final_five/sources/`: 40 PNG working/approved masters and two authoring prompts, referenced in the offline `pack_final_five_assets.gd` and installation PowerShell; actual card catalog and Act I event scene use finished WebP card/backdrop/event/choices under per-ID folders. F6 Final Five selects the actual event/table, not the authoring tool. Preserve source artwork in Git, do not re-encode; use a separate diagnostic preset and manifest profile, with conservative C still reproducible. New source-reference guard fails on observed direct or obvious composed family references outside the two offline authoring tools; dynamic closure is not guaranteed. Excluded source metadata is not lost from the repo.

Actual same-checkout C/D exports:

| | Conservative C | Trimmed D |
|---|---:|---:|
| Archival bytes | 1,106,120,617 | 926,622,880 |
| Members | 5,960 | 5,838 |
| Exact original raw files | 1007 | 967 |
| Exact original text files | 380 | 378 |
| Paired raw/import paths | 837 | 797 |
| Raw manifest bytes | 444,307,246 | 337,516,272 |

**179,497,737 bytes saved (16.23% vs C)**. Both real ZIPs CRC pass. Removed only 122 members: 40 original PNGs, 40 .import sidecars, 40 actual import targets, two source prompts. No new members. All 5836 non-cache common member SHA-256s identical, including compiled scripts, existing game media, and project.binary. Two engine metadata members differ in bytes, semantically checked: all 27 global class records identical (order only); only 40 source UID bindings removed, all 1886 retained UID→path mappings identical. No shared retained import target removed. Strict comparison fails on any other unexpected addition/removal or retained payload change.

## Actual mounted D checks

Fresh profiles, empty CWD, real ZIP mounted, no source fallback.
- 967/967 exact direct FileAccess, 378/378 text, all 15 OGG + three image probes.
- Final Five 59/59: four representative source paths unavailable via both loader APIs; 30 finished WebP decode with expected dimensions, five actual card catalog textures, five production Act I backdrop textures and all 15 production choice texture dimensions. C same 55/55 without source absence checks. Initial local external-probe early preload compile error fixed by loading actual event scene after autoload initialization; both packs retested.
- Travel 7588/7588 (63), real Ranger seed 29002 terminal I four of four victories, same saved profile natural II seed 713, 126/126 through City. No media/script errors. ObjectDB shutdown warnings remain (C I/II/five 58/42/2; D 59/42/2). No human/native audiovisual acceptance.
- Eight Python unit tests pass (guard, strict log diagnostics, duplicate accounting/shared targets, paired byte/UID/class cache comparison, existing manifest/audit checks).

Updated [internal workflow](../../../.github/workflows/demo-raw-export.yml) default paired candidate D (optional explicit `conservative` argument to runner), recreates both ZIPs, exact member comparison, raw probes, five event fixture, Travel and campaign; uploads logs/JSON only and deletes packs. New CI pending; actual full runner wrapper not locally repeated end-to-end after edits (equivalent stages independently executed against actual packs). Strict rights gate ten errors, no executable/public package, cleanup defects remain, no VFX approval. Next verify new CI artifact; then audit next source-only family, especially Travel source layers vs live/QA dynamic references. Do not remove remaining paired resources or all dev routes without proof.
