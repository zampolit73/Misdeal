# Q08 — Commercial readiness

2026-12-10. Preparation only while Q07d is still pending; reviewed base 052ec6536281292e01959d8742b0919d60a1378d.

## Current release verdict

Internal development is not public distribution. Main runtime is playable across the two acts in historical evidence; no new complete natural-playthrough claim. Last full selected regression 492/492 at 0982b32. Q07c independently 92/92. Q07d pending. Public release NO GO.

Existing rights policy and strict checker remain unchanged. Current registry: 133 registered batches, seven legacy groups documented but unresolved, audit completed=false/report=null, actual Godot export license bundle and package review report null. These yield at least ten expected strict blockers; current fresh runner must confirm actual count, not infer a pass. No license status changes, asset deletion, new dependencies, or publication.

| Gate | Current repository evidence | Next completion criterion |
|---|---|---|
| Legacy Act I audio / combat audio V2 / combat hotfix | docs/audio/THIRD_PARTY_AUDIO_LICENSES.md | Verify exact distributed works, original grants, edit/credit notices; archive evidence; retain approved audio unless a separately reviewed replacement is necessary. |
| D373 ambience | docs/D373_RECORDED_FOLEY_CREDITS.md | Prove physical exclusion or ship verified credits; disabled playback is not exclusion. D374 quiet-first preserved. |
| GUT / bundled GUT fonts | docs/GUT_TESTING.md, addons/gut/LICENSE.md, addons/gut/fonts/OFL.txt | Verify repo redistribution and actual pack exclusion; old internal E data ZIP excluded developer GUT, not final package proof. |
| Godot | docs/LICENSE_POLICY.md | Obtain exact actual Windows export template version and full engine/third-party copyright bundle, review shipped files. |
| Legacy audit | THIRD_PARTY_ASSETS.json | Complete exact source/license inventory (including generated/reference provenance), evidence and notices; do not convert documented into verified merely to pass. |
| Player package | docs/qa/anti_slop_demo_readiness/DEMO_EXPORT_TRAVEL_14_1.md | Reuse tested internal raw exporter, check actual new revision, then Windows executable/pack in clean environment and review all bytes and notices. No bulk dev removal: production Act II shares dev scripts. |
| Human acceptance | docs/qa/anti_slop_demo_readiness/PLAYER_ACCEPTANCE_10.md | Real F5 normal-speed combat/audio, full route, save/relaunch, windowed/fullscreen on target hardware. |
| Lifetime | docs/qa/anti_slop_demo_readiness/F5_LIFETIME_14_4.md | Preserve known engine threaded load diagnostics separately from real scene/audio ownership; investigate actual quit warnings, no blanket allowlist. |

Previous actual D/E internal export at older revisions: E about 877.5 MB, raw data ZIP not Windows executable. Historical actual mounted campaign and raw evidence exists. Do not restart all work or infer current size. See 14.1 and 14.4. Existing source-first art locks, open Q03/Q04 and human acceptance stay binding. Q07e atmosphere should reuse existing native Travel evidence and original art; no new full repaint/audio pass without observed defect. Q08 first independent current rights preflight uses exact existing release checker with full history in separate QA branch, expected strict failure retained; no release deployment. After Q07 integration rerun current pack and targeted F5 gates, then resolve individual rights findings from original sources.

## Current preflight outcome

**Q07d retry / Q08 current rights preflight (2026-12-10):** Q07d [48535077950](https://github.com/zampolit73/Misdeal/actions/runs/48535077950) imported successfully but native fixture failed at parse (dynamic cart result assigned with := could not infer type); no native frames or behavior verdict. Corrected test-only String annotation on [ca88531](https://github.com/zampolit73/Misdeal/commit/ca88531e21f34fd66565ab3bd1f2c4591cde1c61); exact production candidate unchanged; retry [48535967816](https://github.com/zampolit73/Misdeal/actions/runs/48535967816) queued at checkpoint. Do not promote before native evidence. Q08 preparatory [rights check 48535857130](https://github.com/zampolit73/Misdeal/actions/runs/48535857130) on [9f33bb0](https://github.com/zampolit73/Misdeal/commit/9f33bb0aff3c651b07e811deef342e34ecb6bf2d) reused unchanged existing checker with complete Git history, no new assets or status changes. Actual logs: DEV 861 changed / 861 registered, 8 warnings, 0 errors, exit 0; RELEASE 10 errors, exit 1: 7 legacy groups unresolved, audit incomplete and 2 missing release evidence fields. 133 batches, no active export preset. See [Q08 release gates](qa/QUALITY_COMMERCIAL_READINESS_Q08.md). Historical internal E pack ~877.5MB only, no current Windows export. Public release NO GO. Q07e bounded atmosphere review remains open; preserve previous 72 actual Event→Travel→Table routes and source art, no blanket repaint. Main smoke 48535216204 was docs-only, not a new runtime regression. Next verify Q07d retry, finish Q07e using existing evidence, then current internal pack and actual Windows template/rights/package review. No release gate bypass, no deployment.
