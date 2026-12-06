# Demo readiness 14.1 — Travel Batch 02 authoring-only export trim

Date: 2026-12-06. Tested source: `56c2f531b40decbe8faf0ed3e8fba945a2b30e03`, Godot 4.7.2. [Machine-readable evidence](export_travel141.json). Internal data ZIP only; no player package or active project preset.

## 14.0 actual CI
[Paired export 47634043374](https://github.com/zampolit73/Misdeal/actions/runs/47634043374) and [Smart QA 47634043325](https://github.com/zampolit73/Misdeal/actions/runs/47634043325) succeeded. Artifact 15981037355 SHA256 `8cd9d286165199908554aaafa04919ab21fee47f7311123b270d40b7d152c47d` matches published digest; all 31 members CRC and SHA checked, raw and runtime gates independently replayed. C 1,106,120,443 → D 926,622,733 bytes. Final Five and both acts pass; terminal leaks remain explicitly OPEN.

## Same-revision D → E proof
| | D | E |
| --- | ---: | ---: |
| Data ZIP bytes | 926,622,887 | 877,523,685 |
| ZIP members | 5,838 | 5,804 |
| Exact raw originals at runtime | 967 | 956 |
| Exact bundled text | 378 | 377 |

Savings 49,099,202 bytes (5.30%), of which 28,583,050 are compressed raw originals and 20,505,244 imported counterparts; the balance is sidecars, prompt and cache/ZIP overhead. Both CRCs pass. No added members; 5,802 common members are exact SHA256, remaining two engine caches are checked semantically (1,875 retained UID bindings and 27 unchanged global class records). Removed 11 original PNG, 11 import sidecars, 11 import targets, one prompt JSON. No underlying tracked file was deleted.

Only eight reviewed source directories within the seven Travel Batch 02 IDs are omitted, in addition to previous Final Five trim. Legacy `batch_02_panorama.gd` and seven location TRES use staged layers; Broken Crown uses `small_props/layers`. The only positive source references are the Crown packing tool and two lineage JSONs (retained). The manifest guards unexpected files and obvious direct/composed new runtime references. The three Pilot 01 and ten Batch 03 masters are actual TRES background inputs and **must not** be trimmed. Shared payloads and other runtime/dev paths remain exact; no generalized dedupe or complete dependency closure asserted.

## Actual mounted-pack checks
- Raw originals and text SHA exact; all 15 original OGG decode/ResourceLoader checks plus three image probes.
- Both D and E: 31 actual F6 outcomes × seven party combinations, 217 contexts and 3292/3292 checks, contact, visible Ranger uniqueness, pause, one finish and unchanged run snapshot. Source presence/absence checked including imported texture and prompt.
- E: actual Final Five 59/59; Travel II motion 7588/7588 (63); natural solo Ranger I 29002 four victories, same saved profile II 713 126/126 through City. This is a functional run, NOT a bit-identical campaign replay; profile/seed alone did not fix all choices between separate runs.
- Supplemental ordinary V5 fixture D/E results: road 2207/2207 (112), relic 1017/1017 (39), ritual 1407/1407 (54); merchant 1589/1596 (69), seven “normal narration retained” failures in BOTH; forge 228/229 (19), one “other event remains V4” failure in BOTH. The latter two likely reflect stale expectations (Blood Ledger blood cue-dependent caption and Debtor Bones routed to V5) but require direct investigation. They are NOT passing tests. Exact diagnostics logged; teardown issues on relic/forge vary and are open, as are Final Five and campaign teardown warnings. The new paired packaging gate uses the exact F6 and raw/campaign regressions, not an allowlist for V5 failures.

## Reproduce / next
Run `GODOT=/path/to/godot bash scripts/ci/run_demo_raw_export.sh /tmp/misdeal-export trimmed-travel-02` in a clean disposable checkout. Default E compares with D; C and D remain selectable. Eleven Python tests pass. New CI pending; archive never uploaded, text evidence only. Next verify CI artifact; inspect actual Merchant caption/Forge routing and amend outdated tests only with positive evidence, then pursue targeted shutdown diagnostics and native/human verification before additional removal. Ten strict legacy release rights errors still block distribution.
