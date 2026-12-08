# Guard Kennels 5.11b — native coverage and lifetime candidate

2026-12-08. Branch `qa/kennels-live-deck`, draft #162. **Warm headless PASS; exact native CI pending.** Separate blocker for Last Battery #163; main remains 46 cards and #162 candidate 47. No admission, merge, deck, scene art, combat data, save schema or RNG migration.

## Correct diagnosis

Downloaded exact run [47871182447](https://github.com/zampolit73/Misdeal/actions/runs/47871182447), both raw ZIPs (head 43dacb1, published SHA-256 verified). Re-ran original verifier: native fails `minimum six genuine target victories` (5 wins/10 no-offer); all wins layout 1, so layout 0 also missing. All 15 native logs have 90–112 ObjectDB exit warnings and three resource exit diagnostics **in addition** to the coverage failure, which the old verifier recorded rather than rejected. Headless original 15/6/9/133 matches, but all 15 also show exit warnings. Prior overall green headless is semantic only, not engine hygiene.

Keep original 15 inputs and frozen headless result gate. Add 15 predeclared native/candidate headless cases (seeds 6–10 per protagonist), no search by outcome or forced offers. Still require at least six real wins, both positions III/IV, both layouts, all three protagonists. Actual native distribution differs from headless under legacy global RNG and real viewport input; no seed replay promise.

## Narrow repairs

- `qa_kennels_scene_loader.gd`: exact debug driver, headless/X11, disposable simplified profile prefix, explicit `MISDEAL_QA_KENNELS_WARM_SCENE_SCRIPTS=1`, one unambiguous --script. Traverse and retain recursive external script dependencies on the main thread, then one background scene request without subthreads. Ordinary F5/F6/release retain existing loader; cold main-thread preparation is not production-safe.
- Candidate-only terminal mixer drain after receipt, no further gameplay. Native render frames are real; only headless manually emits the render synchronization signal. Original F5 control without opt-in unchanged.
- Headless first expanded warm pilot 30 semantic routes, 12 wins/18 not offered, both layouts, 267 checks; 14 routes still leaked exactly two objects. Verbose Knight 1 and Ranger 3 identified pathless AudioStreamWAV and AudioStreamPlaybackWAV. Backport *exact* already tested SoundDirector two-persistent-voice card lift/lay repair and existing unit regression from Battery branch 5b85fe2. Both approved WAV cues, shared 150ms throttle, UI bus and -22dB preserved. No new audio assets. Never replace the running stream in the shared player.
- Native candidate uses actual window pointer warp, waits for settled button (accounts for hover movement), dispatches Godot viewport mouse motion/buttons, verifies real pressed signal. Target card choice, combat start/continue, reward/receipt and both Main Continue are actual native input. Normal prefix uses old signal-driven control. Five actual 1280x720 unique frames per real win required. No fake click fallback. All target actions reconciled to pointer receipts.

## Local results (Godot 4.7.2)

- **Final warm 30/30, zero engine errors/exit warnings, strict 266 checks, 396 loaded transitions.** 12 natural wins, 18 no-offer; wins Knight 2/Ranger 6/Mage 4, formations 0:4 / 1:8, slots III and IV. No forced offer or outcome. 27/30 gameplay receipts match pre-audio warm pilot exactly; global RNG/timing changes 3 (two swap offer outcomes, one changed win receipt), no replay/unchanged outcome claim for this arm.
- Legacy opt-out 15/15: all 15 old semantic receipts match previous exact remote artifact, including six real wins and both Continue checkpoints, 133 checks. Existing opt-out engine exit warnings remain explicitly reported; **not** production hygiene clearance.
- GUT 8/8 (80 assertions). Strict reader rejects injected absent warm receipt, subthreads, absent terminal drain, gameplay after terminal, engine leak and failed process separately. Max observed cold synchronous preparation 790.444ms; candidate is diagnostic only.
- CI preserves legacy headless and model gate, separate warm headless 30-case strict gate, three native shards of 10 all cases, aggregate matches exact revision and controls, requires complete native input/captures and strict engine diagnostics as well as coverage. No local X11 proof: local AF_UNIX virtual display bind is unavailable; use real X11 GitHub Actions.
- [Compact independently reproducible receipts](qa/combat_diversity_511b/evidence.json).

## Hold and next step

Inspect exact new native shards, aggregate, headless and any red diagnostics. Do not lower coverage or hide warnings. Port the narrow QA-only integration into the stacked Battery branch without replacing its existing distinct loader gates; no changes on main. Both PRs remain draft, owner review/F6, ordinary production loading/performance and release rights remain separate.
