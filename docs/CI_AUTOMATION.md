# Misdeal — developer tools and CI

[Workflow and script inventory](DEV_TOOL_INVENTORY.md) · [QA Hub](QA_HUB.md) · [GUT](GUT_TESTING.md) · [Licensing](LICENSE_POLICY.md)


## DARK FORGE 2.5 · 2026-12-21

[Smart QA](../.github/workflows/godot-pr-smoke.yml) keeps the godot-pr-smoke result as the final gate. After select, native and unit-travel run independently on the same revision. Both must pass on game changes. Only docs mode accepts two skipped lanes. The separate coordination workflow checks board-only pushes. Re-run failed jobs for transient failures on identical inputs. Reproducible defects require a fix and a fresh check. For timing, compare like-for-like scenarios from the start of select through the end of the gate. Record cache status and queue delay.

The shared [import step](../.github/actions/forge-import/action.yml) always runs the checksum-verified engine and parses the current checkout. Only native on main push seeds the exact import cache. The [key](../scripts/ci/import_cache.py) includes installer, project, addon, asset, import sidecar and resource identities. Ordinary game/test GDScript is parsed anew. A missing or damaged cache is discarded. Release always imports cleanly.

See misdeal-smart-qa-evidence for native output, misdeal-gut-evidence for GUT and its import log, and misdeal-travel-batch03-native for the 360-frame Travel evidence. The [coordination guide](forge/README.md) covers the revision-specific forge-index.

## Current Travel timeout and focused native gate — 2026-12-04

On baseline `8391428`, [Smart QA 47310996432](https://github.com/zampolit73/Misdeal/actions/runs/47310996432) completed steps 1–32 successfully, including GUT 481/481 and native Batch 02 31/31. Batch 03 printed its full 72/72, 288 V4, 576 V5, 360-frame pass marker at 10:25:21Z; the job was canceled immediately afterward at the 30-minute limit (runner start 09:55:10Z), before the independent file count/hash/upload step completed. Overall status canceled, not green; combined archive 1,063,727,413 bytes exceeds connector download limit. Batch 03 exit warnings: 305 ObjectDB instances and one resource still in use, separate cleanup follow-up. Extend main job budget to 45 minutes without relaxing individual timeouts or assertions; share the exact Batch 03 native gate with a path-scoped independent workflow so its evidence is available without waiting for the full release matrix.

Both workflows call `scripts/ci/capture_travel_batch03_native.sh` from the repository root, retaining the exact route/provenance/frame count, strict error scan and manifest. The independent workflow triggers on its own files, the capture driver and Rescue V5, or manual dispatch. The full Release job retains every existing step; no gate is removed. Static workflow review only; the integrated run is pending.

## Travel native gate checkpoint — 2026-12-04

On `4f31303`, [Smart QA 47305789229](https://github.com/zampolit73/Misdeal/actions/runs/47305789229) passed steps 1–31, all step 32 drivers through Pilot Batch 01 (11/11), and the independently executed Batch 03 step 33. Only step 32 Batch 02 failed: GDScript could not infer `waiting` from a dynamic Node2D property. Batch 03 passed 72/72 real V5 routes, 288 separate V4 and 576 V5 samples, 98/98 provenance and the exact 360 actual 1280×720 JPG frame gate. Overall CI remains red.

Explicitly type the Batch 02 bridge predicate as bool; provide the same strictly headless-only draw-completion signal as Batch 03, skipping only image I/O in headless, with distinct pass markers. Retain all 31 actual route, economy, repeated input, save/reload, pause/skip/natural finish and separate V4/live V5 bridge assertions. Native requires all 93 original 1280×720 PNGs plus its contact sheet. Godot 4.7.2 local import and 31/31 logic-only replay passed (exit 0, no script/parse/assertion failures; teardown 12 ObjectDB and one resource still in use); 279/279 Batch 02 asset hashes and 21/21 selector tests. Native Batch 02 rerun pending.

The [combined native evidence](https://github.com/zampolit73/Misdeal/actions/runs/47305789229/artifacts/15827547709) ZIP is 925,085,916 bytes, above the connector’s 512 MiB download limit; the original pixels have not been reviewed in this session. Keep the combined artifact and additionally upload only the Batch 03 directory with the exact frame count, native log and SHA-256 manifest. This is evidence access, not a relaxed gate. Native still review (Well, Jack, Altar, Faceless Card first), full-rate motion/audio and human F5 remain separate. No production code, artwork or gameplay changes.

## Travel Batch 03 capture repair — 2026-12-04

On `4b7f840` Godot 4.7.2 reproduced the stale V4 role_ids assertion and early save-service preload compile error. The QA-only driver continues to resolve every actual event through SceneRouter. Separately instantiate the original V4 view with the committed context (288 original scale/sole/ordering samples). Require the explicitly mapped production V5 film (no fallback), 576 samples including both sides of the 3.22s handoff, exact party/companion, metric projection from the authored ground plane, camera coverage, soles, depth order and single completion. Preserve all economy and save/reload assertions. In headless only, supply the existing synthetic draw-completion signal to let the actual SceneTransition finish; no native render is claimed. Two full headless 72/72 runs, final exit 0, no script/parse/assertion errors; shutdown notices remain. Provenance 98/98 incl. 51 scale revisions; selector tests 21/21; workflow YAML and step Bash syntax pass. Existing CI retains its real renderer and timeout and now requires 360 actual 1280×720 stills (original 216 plus 144 after handoff). Native CI and visual review pending. No production files changed. [Details](TRAVEL_BATCH03_REVIEW.md).

## Release Travel gate follow-up — 2026-12-04

On `6a0ae29`, [Smart QA 47268946578](https://github.com/zampolit73/Misdeal/actions/runs/47268946578) passed steps 1–31 (including import, full GUT, native saves and release visual/animation matrices). Step 32 failed on premature SAVE preload in travel_capture and posthouse_route_smoke, followed by a stale V4 panorama reaction assertion in live V5 Posthouse (timeout 124). Batch 03 was skipped; no new V5 Batch 03 stills exist. Follow-up: defer SAVE loading in the seven affected/similar drivers, inspect actual Final V5 Posthouse reaction and preserve legacy launch check in its direct capture; inspect the actual Road V5 Ranger handoff while retaining the old bridge geometry check in a separate direct view. Explicitly fail Travel steps on matching error logs (standalone `! grep` is exempt from Bash errexit). Run Batch 03 independently of a preceding failure after successful import; earlier failures still fail the job. Static source review only on this revision; Godot unavailable in this chat runtime. All existing scenarios/price, progression and save checks retained; no runtime game code/art changed. Native rerun and frame review pending.

## Funeral Procession native and Smart QA status — 2026-12-04

[Run 47206630025](https://github.com/zampolit73/Misdeal/actions/runs/47206630025) on `6538990` green, all four real B cases. 32 keyframe PNGs, 727 H.264 frames, four authentic warnings/revivals. Native 1× warning overlap identified; corrected encounter-local readout, exact battle trace preserved. [Evidence](qa/anti_slop_art_correction/FUNERAL_PROCESSION_ARENA.md#last-rite-readability-correction--2026-12-04). Revised native gate pending.

[Smart QA 47206629920](https://github.com/zampolit73/Misdeal/actions/runs/47206629920) passed through step 21 and selected UI/native checks, failed step 33: repeated `SCRIPT ERROR: Assertion failed` at `travel_batch03_capture.gd:165` on `view.role_ids == context.party_roles`. Current `travel_transition.gd` first constructs production V5 then returns before legacy panorama `role_ids` creation. The legacy fixture must be distinguished from real V5 capture and still test both actual outcomes and geometry. No new player failure established here. Keep separate triage; do not skip existing Travel assertions.

## Native F5 and Court follow-up — 2026-12-04

[Actual native run 47203111431](https://github.com/zampolit73/Misdeal/actions/runs/47203111431) on `7ae8007`: Ranger and Mage each passed 67/67 native actual-input checks, 22 original 1280×720 PNGs, and 126/126 natural Act II through City. Knight 29004 lost XIII twice; genuine finished defeat, not a renderer failure. The lane covers protagonist checkpoint reachability, not deterministic single-seed balance. Knight's predeclared ordered seed set is 29004 → 29009 → 29011 → 29010 (local sweep four victories/four defeats; all three alternatives cleared II too). Each attempt uses an independent new profile; only an exit-zero, unique, matching, completed defeat permits another attempt. Engine/script errors, timeout, malformed or mismatched result, exhaustion all fail. Winning profile alone is copied to both continuation profiles; native/II gates unchanged. Full per-attempt logs and parsed summaries, selected seed and same frame artifacts retained. Parser checked with all eight actual summaries and rejected missing/duplicate/malformed/wrong-seed summaries; YAML and Bash syntax checked. [Evidence ledger](qa/anti_slop_demo_readiness/native_ci_47203111431.json).

Court failures from [D263](https://github.com/zampolit73/Misdeal/actions/runs/47200959885), [D265](https://github.com/zampolit73/Misdeal/actions/runs/47200959897), [D268](https://github.com/zampolit73/Misdeal/actions/runs/47200959845) reproduced locally on Godot 4.7.2. The archive plate checks incorrectly required Court absent from Act I; D273 release is already live. Both archive checks now require the live route and protect the actual historical plate plus approved D271 runtime mapping, rather than undoing the release. D262 tests all six startup configurations against the actual visible compact preparation field (top y=670 at 1280×720), keeping original floor/placement bounds and 56px actor/marker envelope, and verifies full plan → field preserves positions. The old y=574 assertion applied to a retired panel. Local D262 6/6 and verdict contract, D263/265 preview/static guards, D268 54/54, D269 approved artwork/inputs, D267 animation, D272 75 exported frames, D273 full live route, Black Lantern D260 54/54 and campaign planning passed. No production changes or frame injection; CI verification of these fixes and human Court native review still pending. Travel Batch 03 remains separate.

## Separate-process save capture follow-up — 2026-12-04

- [Actions run 47191638141](https://github.com/zampolit73/Misdeal/actions/runs/47191638141) on `6770f58a8c6cfc714bf6c5eb8593d48f266c8b1c`: import, GUT 478/478 (103293 assertions) and all steps through D418 Jack passed; step 23 failed with `Identifier not found: RunState` in `run_menu.gd:23`, followed by missing RunMenu and timeout 124. Later Release checks were skipped, not passed.
- Reproduced on Godot 4.7.2 with `godot --headless --path . --quit-after 180 --script res://scripts/dev/run_save_capture.gd -- /tmp/misdeal-save-repro write`. The standalone capture script preloaded SAVE, whose dependencies resolve RunState before autoload registration. Defer load of SAVE/MEMORY into the existing deferred run (same pattern as `qa_hub_capture.gd`); explicit type on the dynamically created memory instance. No change to the production save service or workflow.
- Local exact startup of the corrected script no longer reports any compile errors. A local-only copy replayed the same assertions in three independent headless processes: replace `snap`'s actual rendering/capture with `await process_frame` and drive the existing transition wait via `process_frame.connect(func(): RenderingServer.frame_post_draw.emit())` before deferred run. Modes `write`, `read`, `new-game` all exited 0 and emitted their expected pass markers, with existing ObjectDB/resource teardown warnings. This is not rendered evidence; the tracked native script is unchanged apart from service-loading setup.
- Auto impact selection for `scripts/dev/run_save_capture.gd` is Release. Its next run must complete the original native save gate and remaining Release steps; no gate is skipped or relaxed.

- On the corrective main commit `2467bca`, [Actions run 47196234735](https://github.com/zampolit73/Misdeal/actions/runs/47196234735) confirmed the **native write/read/new-game step passed** (step 23); the remainder of the Release run was still in progress when checked during Art 8.5.

## Native F5 campaign lane — 2026-12-04

[Workflow](../.github/workflows/f5-campaign-native.yml) is a narrow additional lane (manual dispatch and main pushes affecting its own file or three existing drivers), not a change to Smart QA or its release gates. Three non-fail-fast matrix cases: Knight 29004 recruit/staged, Ranger 29002 baseline/assault, Mage 29003 recruit/staged. Require an actual XIII victory before copying its isolated profile, run the existing graphical actual-input checkpoint under Xvfb (67/67, 22 PNGs at 1280×720), then finish II seed 713 in the original isolated profile (126/126), even after a native failure when the I source succeeded. Upload each case's logs, frame ledger and stills, including on failures. No developer/user save or game logic changes. YAML, shell syntax, summary parsing and positive/negative frame-validator fixtures passed locally; actual graphical workflow pending on initial push. [Fresh headless evidence](qa/anti_slop_demo_readiness/control_runs_8_5.json). Prior 33-workflow inventory is a historical baseline; this adds one. The [initial run 47202842884](https://github.com/zampolit73/Misdeal/actions/runs/47202842884) on `e239fa26` was rejected before jobs were created. Job-level env incorrectly referenced runner.temp, which is unavailable at that workflow key ([GitHub context availability](https://docs.github.com/en/actions/reference/workflows-and-actions/contexts#context-availability)). The corrected workflow initializes OUT from RUNNER_TEMP on the runner in the first shell step and writes all three paths to GITHUB_ENV; no gates or gameplay changed. Await actual new jobs.

## CI layout by purpose

| Lane | Current execution | Evidence and next boundary |
| --- | --- | --- |
| Quick checks | [Smart QA](../.github/workflows/godot-pr-smoke.yml) on PR, main push and manual dispatch. The selector verifies its own rules. Non-doc scopes import and check scripts, then run the selected Godot smokes plus established common gates. | Keep this stable job name and check contract. Docs-only scope completes without Godot. Fast currently also runs full GUT and the Batch 03 gate. |
| Full GUT | The unit-travel job runs the entire `tests/unit` directory, rejects parse and collection errors and requires at least 614 passing tests with no failures. | Keep the aggregate gate and explicit count check. Review any intentional removal of tests. |
| Automated playthroughs | Smart QA runs campaign combat planning, the selected Battle→Reward→Table route and always checks Batch 03 on non-doc changes. Release adds gameplay checkpoints, real XIII progression and separate-process Continue. [Act II natural and save runners](qa/act2_gateway_handoff/CAMPAIGN_SAVE_V4.md) remain usable on demand. | Give deterministic campaign runners a separate label when scheduling is agreed. Keep fixtures, full routes and QA Hub checks distinct. |
| Visual regressions | Smart QA Visual/Release uses Xvfb and native captures. CI3, CI4 and CI5 remain manually dispatchable. Numbered gates such as D315 keep their specific artifacts and triggers. | Confirm frame lists, runner flags, outputs and artifact consumers before sharing capture jobs. Visual capture establishes technical evidence for its exact run. |
| Balance research | [D260 diagnostics](../.github/workflows/d260-balance-diagnostics.yml) runs on relevant pushes or by dispatch. [Act I/II combat audit](qa/combat_gameplay_audit_2026-12-02/README.md) and [relic follow-up](qa/relic_build_audit_2026-12-03/README.md) document ad hoc experiments. | Keep seed, checkpoint, policy, mode and full results together. Share infrastructure only after comparing scenario matrices and their assertions. |
| Licenses and assets | Numbered asset/source checks and the Travel provenance verifiers are in Actions. [License preflight](LICENSE_POLICY.md) is explicit local `--inventory` and `--release`. | Treat the project inventory and distribution rights gates as separate outcomes. Integrating a new license workflow requires checking base history and how to surface the existing release block. |

The lanes describe ownership and execution intent. This pass keeps all 33 workflow files, their job identities, triggers, commands, timeouts, pass/fail expressions and evidence artifacts. No independent job split is required to use the lanes.

## Baseline before changes

Baseline on 3 December 2026 was [`09644e20`](https://github.com/zampolit73/Misdeal/commit/09644e2091bb70f39acb7d3b021a64991654d07a). The [push run](https://github.com/zampolit73/Misdeal/actions/runs/47094624252) passed selector checks in docs-only scope. The previous runtime at [`c8f51160`](https://github.com/zampolit73/Misdeal/commit/c8f5116041317016c5ef0d6684fd56f617f07fa1) is identical for game and test files.

| Baseline Actions run | Observed status |
| --- | --- |
| [Smart QA at c8f51160](https://github.com/zampolit73/Misdeal/actions/runs/47088896872) | Import, GUT, selected smokes and visual steps passed. Cinematic Travel Batch 03 failed. |
| [D291 at c8f51160](https://github.com/zampolit73/Misdeal/actions/runs/47088896948) | Success. |
| [D262 at c8f51160](https://github.com/zampolit73/Misdeal/actions/runs/47088896938) | Marked-target contract passed. The real Court battle step covering six party/formation cases failed. |
| [D263](https://github.com/zampolit73/Misdeal/actions/runs/47077822756) · [D265](https://github.com/zampolit73/Misdeal/actions/runs/47077822897) · [D268](https://github.com/zampolit73/Misdeal/actions/runs/47077822789) | Prior main push recorded D263/D265 preview-step failures and a D268 Court battle-contract failure. |
| [Manual Visual on the baseline](https://github.com/zampolit73/Misdeal/actions/runs/47097669903) | GUT and visual steps before Batch 03 passed. Batch 03 ended with `_check_frame` assertions in `travel_batch03_capture.gd:165`. |

## Old-to-new verification map

| Before | After | Coverage check |
| --- | --- | --- |
| 21 equivalent inline installs, three destination directories | One [installer](../scripts/ci/install_godot_linux.sh), called with the previous directory | Same official Linux 4.7.2 archive, SHA-256, download retry options, unzip, chmod and binary name. The existing alias installs in D258/D259 remain separate. |
| Versions and checks repeated in YAML | The 33 workflow job/trigger contracts remain. Download and extraction lines reduce by 82 net, including the shared helper | Exact workflow diff outside the 21 setup bodies. No change to report formats, gates or executable test invocations. |
| Travel/arena names in Markdown could promote a docs-only or mixed diff to Release | Smart QA excludes `docs/**/*.md` from the auto release-name heuristic | Comparison over 26,448 single-path/mode combinations. All 45 changed decisions were standalone Markdown auto selections, from Release to docs. Explicit Release, matched runtime paths and non-Markdown fixtures retain their previous selection. Mixed-diff regression checks cover runtime scopes. |
| Existing Smart QA GUT, native smokes, playthroughs, visual captures, provenance checks and numbered suites | Same suites and steps | Existing selector tests plus two regression cases. No GDScript, scenes, tests/unit, fixtures, QA Hub or assets changed. |

## Verification

- Windows/Godot 4.7.2 at the baseline passed import without parser errors and full GUT with **450/450 tests in 88 scripts** and **102,283 assertions**. Both CI revisions use those same test and runtime files. Selector tests went from 19/19 to 21/21, and Bash syntax passed.
- The separate Act II save smoke on the unchanged Windows checkout returned **368/369** twice using distinct isolated profiles. The failure is `no relic preserves HP price` in [the Last Deal scenario](../scripts/dev/act2_campaign_save_smoke.gd#L260). Demo Readiness 6.0 reproduced the 368/369 result on Linux and identified an outdated fixture: the shared handoff granted five relics, but no-relic setup removed only one. Clearing all via production API restored the intended zero-relic boundary, 373/373. No live save/payment logic changed. [Evidence](qa/anti_slop_demo_readiness/README.md).
- Linux Actions verified the shared installer in all three previous destination directories. [D260 on the candidate](https://github.com/zampolit73/Misdeal/actions/runs/47098518949) passed the real combat diagnostics. [D262 on the candidate](https://github.com/zampolit73/Misdeal/actions/runs/47098524291) passed installation, import and the marked-target contract, then failed at the same pre-existing battle step as D262 at c8f51160.
- The [candidate Visual run](https://github.com/zampolit73/Misdeal/actions/runs/47098512172) passed full GUT, native captures and QA Hub route/profile checks, then reached the same Batch 03 failure as the [baseline Visual run](https://github.com/zampolit73/Misdeal/actions/runs/47097669903). The Release-only steps were compared structurally in this pass. Keep the known failing steps visible.
- All seven licensing fixture tests passed. The existing Windows checkout preflight reported 37 SHA-256 differences, all attributable to line endings. Every one of those baseline Git blobs matches its registered hash. Strict release also reports the outstanding legacy rights review and missing release evidence. Both preflight commands and their enforcement remain as before.

## Candidates needing evidence or owner review

| Candidate | Why it remains separate | Evidence needed before changing it |
| --- | --- | --- |
| D279, D285, D289, D291 and D315 overlapping with Smart QA | Shared smoke scripts, distinct path triggers, timeouts and artifacts. D315 adds 20 native frames and six focused test files. | Reconcile paths, flags, failure behavior, check names, frame lists and artifact consumers. |
| Court D262/D268 and old Black Lantern jobs | Similar routes appear across pilot and release generations, with distinct formations, rosters, observer/route assertions and presentation fixtures. Several are currently red. | Establish deterministic per-case baseline and map the 6/54-case checks before extraction. Fix legacy failures in their own issue. |
| CI3/CI4/CI5 and Smart QA captures | Shared renderer/scripts with different input sets, output shapes and publication. | Parameterize a capture runner only after artifact and per-scene parity. Keep the manual entry points until consumers are mapped. |
| Thirteen unreferenced Travel V5 tools | No incoming static references were found. Most still open real scenes or verify live handoffs. | Inventory manual usage and run on isolated fixtures before regrouping or retirement. [Exact list](DEV_TOOL_INVENTORY.md#review-usage-13). |
| Asset and licensing scheduling | The existing selector has broader docs/ and text heuristics outside this correction. Smart QA Release is a technical mode. | Inventory test fixtures and encoded text-backed assets, prove routing, then decide where inventory and strict release rights checks belong. Validate license hashes on a checkout preserving Git bytes. |

The [inventory](DEV_TOOL_INVENTORY.md) contains 325 tools and 142 UID sidecars, including specialized and historical entries. Dynamic and off-repository use remains an audit gap. The earlier Windows hardware, teardown, human acceptance and distribution limitations still apply.

<details>
<summary>Earlier CI1–CI5 and OPT1/OPT4 milestones</summary>

# Misdeal — Cloud Godot QA (CI1)

## Goal

Keep development in the ChatGPT project + the connected GitHub repository. Let GitHub Actions run **real Godot 4.7.2 headless checks on each pull request**, before code is merged to `main`. This complements (not replaces) a local visual F6/gameplay review.

## Existing checks

Stage-specific workflows under `.github/workflows/d*.yml` run on relevant `main` pushes and often support `workflow_dispatch`. Do not remove or silently replace them; in particular `d315-card-ds3.yml` verifies approved card assets and surfaces.

## Unified pull-request gate

`.github/workflows/godot-pr-smoke.yml` is an additional, read-only, no-secret workflow:

1. GitHub Actions checks out the PR and downloads official Godot **4.7.2 Linux**, verifying the existing pinned SHA-256.
2. Headless editor import checks the full project for resource and GDScript parse errors.
3. Native script smokes verify **class selection (D279), DS3 Table (D289), DS3 Battle (D291), Wizard side objective (D306), Wizard F6 preview (D308), card/catalogue (D315), and card surfaces (D316)**. Each test requires a specific PASS sentinel and fails on nonzero exit/parse/FAIL markers.
4. Every run writes a concise **GitHub Job Summary** and uploads `misdeal-pr-godot-logs` logs (14-day retention), including on failure. These are accessible to the connected GitHub integration for diagnosis.

How to use: open a pull request for code changes and wait for the **Misdeal Godot PR smoke** status. If it fails, share the PR or run link in chat; the connected GitHub tools can read the job logs. Fix errors on the PR branch before merging. Workflow may also be run manually from the GitHub Actions tab once merged to `main`.

Notes:
- Headless native PASS is **not visual approval**. Lighting, text positioning, animation, and art still require actual Godot 1280×720 captures or user F6 review.
- No third-party Godot add-on, Codex installation, new backend, local webhook or Windows self-hosted runner is required.
- Keep `main` merge approvals and branch restrictions as a separate administrative decision. The workflow is a gate for review, but does not itself enable repository branch protection.
- Godot Actions runners are disposable; they **cannot control the user's local Godot Editor**. Never claim otherwise.
- This PR workflow deliberately runs for every PR; narrow it only if the compute cost becomes an issue.

## Proven results (2026-10-23)

- Unified [PR #3 Godot native run](https://github.com/zampolit73/Misdeal/actions/runs/39933674652): **7/7 PASS**.
- Independent [D291 specialized main-branch native run](https://github.com/zampolit73/Misdeal/actions/runs/39933807515): **PASS**, including D306/D308.
- D306 logs exposed a real UI layout issue: Godot's Label intrinsic minimum heights were greater than authored sizes, so the painted Wizard plaque's reward crossed the D313 limit. See `scripts/battle/battle_ds3_pass.gd` y38/y73 and the D306/D308 `Rect2` checks. The user's Godot F6 visual judgment is still needed for subjective typography.


## CI3 — Real rendered scene previews (opt-in)

`.github/workflows/godot-render-previews.yml` renders **actual** Godot 4.7.2 frames with Ubuntu + Xvfb + Mesa software OpenGL and the real Misdeal game/QA scene scripts. A native `SceneTree` helper `scripts/dev/ci3_capture_rendered_scene.gd` waits for `RenderingServer.frame_post_draw` before reading the root `Viewport` and writing 1280×720 PNG files.

Scenes included:
- `01-class-select.png`: production class choice, Knight selected
- `02-table.png`: production cursed table with real game state and cards
- `03-wizard-prep.png`: original D308 Wizard optional objective preview in preparation phase, with D311 painted plaque
- `04-card-gallery.png`: production D315 Card DS3 gallery (first visible row)

The run checks each source PNG for dimensions, nonblank buffer and unique contents, archives individual diagnostic logs + PNGs in `misdeal-ci3-real-rendered-scenes` for **14 days**, and prints their file paths in GitHub Actions. Screenshot inspection is a visual review aid, not a license to overwrite user-approved artwork or proof of perceptual perfection.

**How to use:** GitHub → Actions → **CI3 real Godot scene screenshots** → **Run workflow** on `main` (after this workflow has been merged); open completed run → Artifacts → `misdeal-ci3-real-rendered-scenes` to view PNGs. The workflow also runs on PRs that modify its own capture script/workflow; it does not consume compute on every card-art commit. ChatGPT can inspect run status/logs **and download the screenshot artifact ZIP directly via the connected GitHub app**, then inspect its real PNG contents in-chat; this was demonstrated on CI3's first native run (artifact 12493421005). You need not take and send manual screenshots for these covered scenes. Arbitrary local Godot scenes still require a suitable capture scene/runner or a user-provided screenshot.

Keep these shots clearly labeled **Linux software OpenGL**; text rasterization, font differences and contrast may differ slightly from the user's Windows GPU/editor. When objective text positioning or sprite motion matters, corroborate with local Godot F6.

## CI4 — Genuine production Battle screenshots and motion evidence

`.github/workflows/godot-battle-frames.yml` runs only on changes to its own script/workflow in a PR, or manually from **Actions → CI4 native Battle motion frames → Run workflow** on `main`. It downloads verified official Godot 4.7.2 and uses Xvfb + Mesa to **actually render** the original shipped `graveyard_ambush` encounter using `scenes/battle/battle.tscn`: a Knight versus two skeletons and one bone archer. No reauthored UI/sprites, no gameplay mutation.

`scripts/dev/ci4_capture_real_battle.gd` checks original `BattleUnit.sprite_frames`, the authentic Fight-button signal, then captures seven complete 1280×720 framebuffers after `RenderingServer.frame_post_draw`:

- `00-preparation.png`: live preparation/tactics, before fight
- `01-intro.png`: production battle intro
- `02-live-0000ms.png`, `03-live-0300ms.png`, `04-live-0650ms.png`, `05-live-1050ms.png`, `06-live-1600ms.png`: timed live autobattle frames

Each run validates count, PNG signature/resolution/nonblank images and frame distinction, checks the actual unit displacement (must exceed 2px), logs the original `battle-frame-metadata.csv` and records images in `misdeal-ci4-real-battle-motion` for **14 days**. It also uses ffmpeg (installs if absent) to create `battle-review-flipbook.mp4` at **3 fps** from *these exact seven frames*. The flipbook is a review aid for spatial changes and is **not** continuous gameplay footage or evidence that all individual 25-frame animations are smooth.

The GitHub connector lets ChatGPT retrieve artifact ZIPs and inspect original PNG frames directly. The first [native 7-frame CI4 run](https://github.com/zampolit73/Misdeal/actions/runs/39937515858) passed and reported ~183.6px original BattleUnit movement; the images were retrieved and visually inspected. [Original seven native functional smoke tests](https://github.com/zampolit73/Misdeal/actions/runs/39937515794) also passed. Visual opinions are still separate from CI PASS, and Linux Mesa/OpenGL screenshots can differ from Windows hardware. 

## Next safe enhancement

Add opt-in coverage for representative arena/party combinations (including Court and Black Lantern) and sampled animation states/frames, validating authored actor bounds and soles. Do not switch approved gameplay sprites or reinterpret a slideshow as accepted 25-frame motion.


Add an **opt-in visual preview** workflow on Linux with a virtual display (or a Godot scripted Viewport render), producing labeled PNG artifacts from **specified stable dev scenes**. Do not use headless logs as evidence that sprites look correct. Validate any preview against a real Godot session before calling it an approved visual checkpoint.

## CI5 — Two additional live Battle scenes and authored source-frame audit

`.github/workflows/godot-ci5-battle-and-animation.yml` is a no-secrets, **workflow_dispatch** or own-code-PR triggered Godot 4.7.2 QA, preserving the usual seven core PR smokes. It renders actual production `scenes/battle/battle.tscn` using original resources under Xvfb/Mesa. Scenario `court-trio` starts a real Knight/Ranger/Mage trio versus Magistrate, Scrivener and two Bailiffs and checks the real Court verdict controller. Scenario `grave-bell-duo` uses Knight/Ranger versus two Skeletons and Bellkeeper, validating `bell_first` side objective. Original full 1280×720 frames are captured at preparation and 0/600/1200ms after genuine battle intro for each scene (8 PNGs total), with measured unit motion in scenario CSVs.

Separate native Godot `scripts/dev/ci5_animation_frame_audit.gd` loads **original runtime** `SpriteFrames` of `mute_magistrate`, `ash_scrivener`, `bone_bailiff` from `MisdealUnitAnimationLibrary` and validates the authored 25-pose per-role contract: idle4/walk6/attack6/hit3/death6, exactly 96×96, no empty/repeated/cropped active frames, five transparent unused atlas cells. It exports the **actual original** 576×480 atlas PNGs and `pose-foot-and-edge-audit.csv` (75 frames) without regenerating any art or switching any runtime sprite. Legacy fallback/static roles are deliberately outside this 25-frame strict validation, not called broken.

Observed [CI5 native **PASS**](https://github.com/zampolit73/Misdeal/actions/runs/39939170351) and [seven core smoke **PASS**](https://github.com/zampolit73/Misdeal/actions/runs/39939170283); attached artifact `misdeal-ci5-battle-matrix-and-poses` (ID `12495301677`, retained 14 days) was downloaded and reviewed. Screenshots/alpha metrics reveal some technical problems but cannot prove artistic quality, true 60fps smoothness or correct facing in every dynamic case. This extends, not replaces, CI3 four UI screenshots or CI4 Graveyard Ambush motion. Run manually from GitHub Actions → `CI5 battle matrix and authored sprite frame QA` → Run workflow on main.


## OPT1/OPT4 — Impact-aware GitHub CI and developer QA Hub (2026-10-23)

**Current PR entrypoint:** `.github/workflows/godot-pr-smoke.yml`, with `scripts/ci/smart_qa_select.py` + pure selector unit tests. It detects changed paths: strictly docs-only skips the Godot runtime; FAST runs imported project and relevant native smoke scripts; VISUAL also takes original renderer screenshot(s) for relevant real scenes; unknown code paths trigger fail-safe full smokes/visual. Manual **RELEASE** runs all eight native tests + five original screen captures + existing CI4/CI5 scripts for 3 actual battles and 75 authored animation poses. The combined RELEASE mode is configured but has not yet been manually exercised as one workflow run. Single PR gate preserves previous workflows CI3/4/5 as **manual dispatch** only, to prevent duplicated PR jobs.

**Developer QA Hub:** open `scenes/dev/qa_hub.tscn` and run F6. Select Game/Cards/Battle/Animation/UI category, select a live scene and press Launch. Original F5 entrypoint unchanged. More instructions: [QA Hub](QA_HUB.md). [Verified native PR test and QA Hub screenshot](https://github.com/zampolit73/Misdeal/actions/runs/39944961444): 8/8 native PASS, 5/5 actual 1280×720 captured frames. No visual-art approval implied.

</details>
