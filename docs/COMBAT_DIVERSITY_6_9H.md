# Combat Diversity 6.9h — late ranged finishing: diagnostic REJECTED (2026-12-08)

**Exact Reward CI verified green:** [47992854839](https://github.com/zampolit73/Misdeal/actions/runs/47992854839), exact code 7977370, artifact 16137312932 independently downloaded with SHA-256 6bdc711d4bb363f22fd2ab8996b324d0784d377bf2c12e5e666481585724bba6. Full raw logs rechecked identical results (60 fixture processes, 8 natural routes, 1610+807 checks, six negative rejects, GUT 21/21 1417); all 35 exact process receipts and four natural matched trajectories also equal local gameplay/state receipts. [Remote evidence](qa/combat_diversity_69h/reward_remote.json). Native/pilot exact next [47994151790](https://github.com/zampolit73/Misdeal/actions/runs/47994151790) / [47994151879](https://github.com/zampolit73/Misdeal/actions/runs/47994151879) pending; tactical REJECTED, both drafts held, no live RNG migration.

Keep #163 stacked on unmerged draft #162. [Separate Reward repair](COMBAT_DIVERSITY_6_9H_REWARD.md), commit `7977370ae44a7c24d2bb3482a069e78283f1e758`, 60 fixtures/10 cold pairs/8 natural runs, locally green; exact new [CI 47992854839](https://github.com/zampolit73/Misdeal/actions/runs/47992854839) verified green (remote receipt above). No live RNG migration. Approved A roles, B arena/lane and 1.35 unchanged.

## One-axis actual plans

New QA-only `guarded_late_finish` changes only Mage/Ranger second ASSAULT priority nearest→weakest in healthy guard branch. It retains depth40 (original rear +25 px x, lateral separation, front and Jack untouched), nearest first DEFEND, front 2s / rear 4s, unchanged Knight orders, unchanged solo/spacing fallback. Uses existing player-visible plan priority, no forced operator focus, HP injection, changed damage or targeting algorithm. Full plan/placement and actual stage/event journal independently verified. No live combat, art, card registration or stats change.

Prior 6.9g already rejected all 66; run a diagnostic **fail-fast subset**, not the full acceptance gate. Freeze five previously studied cases: three former casualties 29402/29419/29706, and real layout-1 wounded Ranger 29525 (38/108) and Mage 29602 (43.2/96). Fresh all six audited controls and candidate, plus actual table Continue candidate for each, real pre-target probe; no old raw controls substituted.

## Local actual evidence (Godot 4.7.2)

[Compact receipts](qa/combat_diversity_69h/pilot_results.json). 5 matched groups, 0 replay rejects, **4,683 strict checks**, 40 terminal routes (5×8), 5 actual Continue pairs / 232 full gameplay RNG receipts per arm; all 30 fresh old control arms match 6.9g exact gameplay, RNG, prep/journal and terminal summary. Raw canonical phase verified on current code. Four deliberate wrong stage/coordinates/RNG/blank phase mutations rejected. All 5 first fights win.

| First fight | Mean carried HP lost | Total human downs | Real bolt contacts |
|---|---:|---:|---:|
| Default | 48.847% | 5 | 20 |
| Spread | 62.618% | 6 | 32 |
| Healthy guard | 57.175% | 4 | 20 |
| Front 4s | 50.885% | 3 | 21 |
| Depth40 | 48.254% | 3 | 21 |
| First DEFEND weakest | 48.254% | 3 | 21 |
| Second ASSAULT weakest | 46.299% | 2 | 14 |

**REJECTED**: 29402 and 29706 still new Knight downs vs default, regardless of aggregate gains. 29419 survived at only **0.15 HP** (not reliable protection). Two nonfatal >5pp comparisons: 29706 vs front4 +10.839pp, 29602 vs default +13.554pp. Both naturally wounded rear cases survive; no universal protection/pressure claim. Legacy campaign verifier's existing sole known resource-exit exception remains unchanged; 15/40 terminal routes and 6/60 blind probe resource-exit errors are retained as separate shutdown debt (not a fully clean engine run), no new runtime-error waiver. Full 66+ new cohort coverage and native gate not run/passed; no need to spend held outcomes accepting a candidate already strictly rejected.

### Actual ordinary + bolt damage

- 29402: earlier ranged acquisition of operator in stage 2 shortens 13.333→9.167 seconds and reduces total bolt contacts 5→2. Knight received 104.95 ordinary+44.55 bolt → 134.65 ordinary+14.85 bolt, still dies on 149.5 carried HP. Mage remains 78 vs 63.15; no sacrificial-guard waiver.
- 29419: 12.167→7.783 seconds, Knight ordinary 83→109 and bolt 41→14.85, barely survives 0.15 of 124 HP. Do not treat this as robust.
- 29706: first battle remains 12.117s, Knight 76.3 ordinary +29.7 bolt =106 carried HP; same downs/contacts.
- layout1 wounded Ranger 29525: 38/108 entry, stays 38; Knight 24.3; unchanged.
- layout1 wounded Mage 29602: 43.2/96 entry, ends 28.35; Knight 62.45→64.3, ordinary 107→120 and bolt 44.55→29.7. Fewer bolts does not imply less ordinary pressure.

## Blinded next holdout

Predeclared 29801–29860 alternating VI/VII natural recruit, counterpart policy (no forced offers/HP/target outcomes). [All 60 probes](qa/combat_diversity_69h/probes.json) validated before target Start; [all 9 qualified selected](qa/combat_diversity_69h/selected_inputs.txt) healthy Knight + Mage, 6 layout0 / 3 layout1, independent wounded Ranger layout1 **29823**, no target fights on this group. Retain as blind frozen evidence for the next predeclared one-axis candidate, do not select only favorable outcomes. No full acceptance from probes.

## Remote native: actual source of new blocker

[6.9g run 47988831138](https://github.com/zampolit73/Misdeal/actions/runs/47988831138), artifact 16135579830, SHA-256 `42ccc4311d66dd9dcadae79d753e5f4aaef94bf69531cdcf7b36dbe6660e368a`, independently downloaded verified and all 17 native 1280×720 PNGs decoded; [review receipt](qa/combat_diversity_69h/native_review.json). All three real drag/start/warning/discharge/result/Reward Continue succeeded. Strict 1/3: 29525 complete matched 55 checks with six exact PNGs; 29511 stops after major reward opens, 29502 goes through reward + table after then stops at checkpoint frame 6322 (600s command budget, no terminal). Both rejected.
- QA driver previous physical pointer warp waits three frames, but parent reward loop tries every available button within a frame. Prevent other eligible choices stealing a live pending pointer owner; release dead/disabled/hidden owner. Genuine viewport pressed signal and physical pointer checks unchanged. New regression checks owner/candidate/disabled/hidden/freed. GUT 7/7, 1,211 assertions. Still require actual X11 full terminal/capture proof; headless cannot certify native.
- Allow 1200s native wall budget on software renderer, keep exact full campaign/500000-frame and visual/pressed/strict verifier gates. 29502 timeout inferred from job timing, not proven root. No rendering or gameplay workaround.
- Original 6.9g headless job still running at check. #162 current head 43dacb1 push 47871182447 and PR smoke 47871197963 red, main 1bf5a96 unchanged. #163 both drafts held.

## Next

Late finishing reduced bolt contacts but brought more ordinary hits to the front. Investigate actual early ordinary attack timing and guard exposure on 29402/29419 (near zero HP)/29706 before another isolated one-axis policy using existing player plan/placement controls; test reducing ordinary pressure without forced operator focus or swapping a wounded rear into guard duty. Freeze change before exercising all 9 blinded profiles; full 66 historical + 9 natural, including both wounded roles/layouts, strict no new downs vs every previous control, exact RNG/Continue, mean/contact/coverage and native/player review. Need exact Reward CI + native retry results, intermittent RID/audio debt and separate live RNG migration/F5/registration. Keep both drafts and main unchanged.

## Remote pilot rerun note (2026-12-08)

The exact [6.9h remote pilot run 47994151879](https://github.com/zampolit73/Misdeal/actions/runs/47994151879) reproduced the tactical rejection: 29402 and 29706 still introduce new Knight downs; 29419 remains a 0.15-HP near-death. Its 60-profile independent probe sweep also encountered an unselected seed 29851 that reached a no-offer terminal checkpoint but exited with 106 ObjectDB instances leaked and 3 resources still in use. The strict verifier correctly rejected this run; this is recorded as engine/resource-exit debt, not waived. The nine previously selected holdouts from the earlier successful blind selection remain frozen and untouched.
