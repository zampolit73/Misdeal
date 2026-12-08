# 6.9j — isolated engine-exit reproduction

No gameplay, art or RNG changes. This is a diagnostic matrix only and cannot promote the rejected 6.9i tactic.

Five frozen ordinary/verbose pairs: 29402 default and resumed late-support; 29525 probe; 29823 frozen wounded layout-1 probe only; 29851 prior failing no-offer probe. No target fight on either independent holdout. Use disposable profiles, exact 4.7.2 headless driver, fixed 60 Hz, same input and mode, varying only the logging flag. Store both complete logs, process exits, exact revision, individual marker counts and canonical digest comparisons. Require clean teardown independently of matching gameplay. Compare all BATTERY markers (including RNG, checkpoint, plans, attacks, probe) and the final CONTROL summary excluding only its outer scheduling frame; no receipt-normalizing after the run. A changed marker or missing terminal receipt is a failure.

Reference receipts:
- Four cases from 6.9i CI 47999840941, artifact 16140848545, SHA-256 e1b045bd53746601a8d02b3ede2079a327d5469f2d8afe63ab2553e89ec19090.
- 29851 from 6.9h CI 47994151879, artifact 16139246422, SHA-256 2310d0190fc9ae92edb8b907476a187a29470669a9099e614a1f287080bbc1db. Reinspection confirms a separate live headless texture error on Moon Seal before target: `ERROR: Parameter "t" is null`, dummy texture_storage.h:85, backtrace `act_choice.gd:383 _apply_choice_texture_set` → `act_choice.gd:162 _apply_approved_choice_art` → `act_choice.gd:96 _ready` → `scene_transition.gd:184 change_to`. Later 106 ObjectDB instances and 3 resources at exit. Do not equate the two defects without evidence.
- Existing drivers call SceneTree.quit immediately at ordinary summary / probe stop. This is an investigation lead, not a proven cause. Do not modify production texture paths, or blanket-clear shared caches/suppress logs.

Local static checks: Python compile, shell syntax and YAML matrix validation; actual archived log scanner rejects the matching-but-leaking pair and a deliberate changed combat RNG receipt; all five reference marker sets generated from the downloaded exact artifacts. Fresh Godot matrix required before any cleanup patch. Analyze verbose object types, script/resource paths and call stack; then test one bounded change with identical receipts and zero runtime/teardown errors. Later independent full acceptance and native/owner review are still required.

## Exact remote reproduction and local bounded QA cleanup (2026-12-08)

CI 48011532890: five ordinary/verbose pairs, all archived marker digests
matched, all process exits zero, no mid-run errors on this rerun; all five
strict engine-exit gates failed. Verbose reports show RefCounted rc0 plus
WAV/OGG playback and named Resource errors. The 29851 historical texture
error did not reproduce; it is not claimed fixed. See local_review.json
for stage-by-stage digest and warning counts.

The headless Battery driver now stops mounted audio and gives the mixer
a bounded wall-clock drain after the final recorded action; pauses
gameplay and preserves the pending same-frame no-offer receipt. It is
not enabled in ordinary F5/native or unrelated base-driver QA.
With ordinary threaded loading, all five pairs retained exact markers
and resource errors vanished, but RefCounted warnings persisted. The
known independent threaded-loader repro is documented in
[14.3](../anti_slop_demo_readiness/SHUTDOWN_TRIAGE_14_3.md).
An explicit, debug + disposable headless Battery script + valid resolver
only direct-load opt-in removes the threaded references: four of five
pairs strictly clean with either 1s/2s drain; the historical 29851 no-offer
probe retains two WAV objects in verbose (and intermittently ordinary).
2s, clearing stopped streams, always-processing stopped voices, and
5ms frame-delay did not reliably remove it. No warning filtering or
production audio/loader behavior changes. The updated dual loader CI
matrix preserves standard threaded evidence and independent strict
exit failure; direct mode is a QA experiment, not a production fix.

10/10 fresh 6.9k routes and 10/10 fresh 6.9l pilot routes completed cleanly
with exact replay and mounted data; the 29851 residual is still OPEN.
Full GUT: 491/492, 106453/106455, one pre-existing blocked card gallery
count test (47 draft ordinary cards vs 46 expected; do not change test).
New isolation gate tests 4/4.
