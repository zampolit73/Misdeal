# Last Battery 6.19 — measured ready resource reuse

2026-12-08. Parent 3b5c67e (6.18). **Resource optimization PASS in inspected headless scope; full-frame and actual native gate still open.** No art pixels, tactical rules, RNG, save schema, pool admission, scene loader selection or main merge changed.

## Measured source and changes

Split Battle ready into UI, encounter/audio, backdrop, spawn (heroes, enemies, special), target, planner build/hero rows and final work; Battery role load/clock/installation separate. Table distinguishes UI, controls, navigation, memory and refresh. Emit only in the exact 6.18 disposable natural profile driver. Existing raw performance/semantics verifier extended with independent phase ledger validation.

- Table reloaded the same 1122×1402 imported memory-glass image twice per Table (the second reference already cached within the scene). Retain just this immutable texture across repeated scenes, with normal load on first use. No different artwork or geometry.
- Reuse read-only SystemFont by exact weight AND italic variant; the Wizard had a caller that formerly set italic on its newly created font. Change that caller to request a variant, never mutate the shared resource. Font names, weights, geometry, copy and focus unchanged. Do not claim general UI speed from minor sample variation.
- Battery's two role packs remain data-driven and immutable after construction. Before: per-load decode and full validation of 25 visible cels, empty padding, unique fingerprints and bounds; then read texture images back for overhead labels. Keep validated bounds on each tile, avoid repeated GPU readback for the known roles, and cache only the two role packs after successful loading. For the exact approved WebP bytes, use SHA-256 pinned bounds generated from the 50 cels; digest/invalid geometry mismatch uses original full strict validation rather than trusting the receipt. Preserve original dimensions, RGBA pixels, timing, loop flags and contact heights. The original loader with no receipt retains the full strict path for Armory and all other callers. No newly authored or imported art.

## Local before/after

Two preselected fixed actual off-deck boot routes from 6.18 (Knight 29602 VI and Mage 29604 VIII). Both each arm clean, actual victory, reward and Table Continue; **entire terminal semantic result dictionaries equal across arms** (105 checks per arm). Same chosen prefixes/party, HP/damage, reward checkpoints and discharge ledgers. This is an observed match, not a new exact legacy-RNG contract.

| Measured wall-time | Knight before → after | Mage before → after |
| --- | ---: | ---: |
| Last Battery add_child including ready | 196.848 → 195.748 ms | 221.759 → 157.186 ms |
| Median full Table ready | 169.268 → 121.206 ms | 151.946 → 120.869 ms |
| Median repeated Table memory setup | 59.293 → 4.607 ms | 36.428 → 4.711 ms |
| Battery role atlas loads combined | 45.158 → 28.592 ms | 28.837 → 18.616 ms |
| Role install/bounds | 1.347 → 0.223 ms | 1.521 → 0.150 ms |
| Planner build | 49.658 → 42.091 ms | 49.861 → 44.068 ms |
| Whole-process peak RSS | 378748 → 378764 KiB | 420232 → 420392 KiB |
| Maximum process interval | 362.514 → 379.996 ms | 482.995 → 473.249 ms |

Five paired independent fresh loader calls per role within targeted GUT (no timing assertion): operator strict median 13.360 ms vs pinned 4.580 ms; sentry strict 12.821 vs pinned 3.446 ms. Per-run peak RSS essentially unchanged on these cases. Full-frame gate still FAIL; one observed worst interval worsened. Do not promote boot or claim native/hardware FPS. Local before/after samples small and timings noisy; the repeated memory and atlas work reduction is the strongest evidence.

GUT seven targeted suites **46/46 (1,274 assertions)** including fresh strict vs pinned exact bytes/bounds/frames for all 50 cels, wrong digest and malformed geometry fallback, missing file, exact fonts and Wizard variant isolation, HUD/plan/Memory/reward checks. Godot import clean. Canonical staged four fresh boot cases strict **80/80**, actual wins, defeat/Last Deal and reject, no engine diagnostics. Ordinary opt-out campaign Knight 29602 with the normal 47-deck (no append, no warm/phase receipts): all 12 resolved and Warden victory, ended exit 0; 73 ObjectDB exit warning still observed, so NOT a clean production exit claim.

[Receipts](qa/combat_diversity_619/ready_resource_receipts.json) preserve raw log hashes, phase/host and full terminal receipts, and stage/GUT data.

## Native dependency and next

#162 exact fc76fdf Mage and Ranger native ZIPs downloaded, digest/revision verified and all per-case strict existing verifier checks recomputed on each role shard (aggregate contract intentionally not evaluated on incomplete shards). **20/20 clean, nine victories, 58 actual target pointer presses, 45 stage PNGs (unique within each victory), 319 checks**; Knight shard and aggregate pending. 6.18 native profile still queued at checkpoint. New exact 6.19 workflow: two natural native boot routes plus canonical native staged win/loss and strict headless. Need review exact artifacts; native display not tested locally. Next focus remaining planner/scene child setup, first usable startup and real full-frame performance. Owner card approval, rights and #162 aggregate/dependency remain. Normal loader unchanged and Battery still off-deck.

## 6.19a — independent exact native Kennels aggregate

After the 6.19 source commit, all three #162 native shards completed successfully. Downloaded Knight ZIP (16171546597), verified its advertised digest and revision fc76fdf, joined all 30 raw route logs/exit files and distinct captures with the two previously verified archives. Ran the **unmodified complete original strict verifier**: 30/30 clean, 12 genuine wins, 18 no-offer, both positions and formations, all three protagonists, 435 checks, 78 physical target input events and 60 stage captures. Official GitHub aggregate job was still queued at this checkpoint; the independent complete raw evidence is PASS.

Additional shared-loader regression on the exact 6.19 source: Armory plate/armorer/watchman actual headless galleries each 1,635/1,635 checks (4,905 total), 25 cels/five states/four sprites, continuous playback and controls, clean exits. No native rendering claim for these local galleries.

[Aggregate evidence](qa/combat_diversity_619/kennels_native_aggregate.json). This closes the observed #162 native candidate coverage/lifetime blocker, **not** production loader/readiness or PR merge permission. Both PRs still draft; ordinary loader and live deck unchanged, owner/rights and performance gates remain. Next 6.19 CI 48068588316 and 6.18 native profile 48065538942.
