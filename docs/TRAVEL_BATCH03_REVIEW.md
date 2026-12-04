# Cinematic Travel Batch 03 · production and QA

Released in `main` at `084c09a` through [PR #119](https://github.com/zampolit73/Misdeal/pull/119). Art package [PR #118](https://github.com/zampolit73/Misdeal/pull/118), frozen source `6ab57186f12b6550be1fa568ab004162efdb5af7`. The production build uses 10 locations, 72 outcomes and 98 runtime plates derived from that package. The large reference sheets and production sources remain in the art package. [Native scale review gallery](qa/travel_batch03_review/README.md) includes ten before-and-after comparisons and 23 outcome frames.

## Review in Godot 4.7.2

Open `scenes/dev/qa_hub.tscn` with F6. Under Travel select **Batch 03 — 72 исхода** or search by the individual location name. Left and right change the outcome, 1/2/3 select a valid party configuration, P pauses and R replays. The launcher displays the resulting party and action. Some outcomes constrain the available party, such as Jack requiring Ranger and recruitment requiring the joining role.

F5 on `main` uses the live Event → Travel → Table path for all ten cards. Verify one rescue (the waiting actor disappears as the active hero joins), Jack (one companion behind Ranger), the Well (coin, gift, or departure), and a Faceless Card outcome. Esc skips the scene.

## Faceless Card D native verification and promotion — 2026-12-04

[Focused native run 47324704724](https://github.com/zampolit73/Misdeal/actions/runs/47324704724) succeeded at `98eed9da`: all 72 actual Event → Travel → Table routes, 288 legacy V4 and 576 live V5 samples, 360 original 1280×720 JPGs. [Original artifact 15836684106](https://github.com/zampolit73/Misdeal/actions/runs/47324704724/artifacts/15836684106), 78,507,202 bytes, SHA-256 9bc609e7b409c7aa4cbc10dce61c29280344c539b280e5df30acadbb1898032e. Rechecked baseline A, C and D archives: all 1,080 frame hashes and dimensions verified; each archive revision matched, and 16 auxiliary source hashes verified in each C and D. All 285 non-Faceless JPGs byte-identical between main A and D. Inspected all 75 D tabletop crops at native pixel scale, across all 15 actions × five times, and compared selected A/C/D crops at 3.55s (gold, small bribe_scar payment, burned debt, leave). D removes the legacy cloth polygon and the conspicuous C candle-side patch; no visible duplicate blank card, missing reward or rim fragment in these sampled frames. The local donor is still a compositing repair, not a newly authored texture or proof of perfect alpha. Accept D for this specific defect; retain exact tested renderer and shader bytes, including the historical shader filename, and promote to main. All original art, other scenes, rules, event timings and save behavior remain unchanged. No full-rate playback/audio or human F5 acceptance inferred from stills. Integrated main CI pending.

**Next:** stop iterating on individual approved card stills absent a concrete defect. Audit full-rate motion/contact and audio on representative native gameplay and Travel routes, especially trio movement, weapon/footfalls, hero/pet interaction and boss feedback. Use actual game scenes and actual event/attack timings; keep silent frame evidence distinct from stereo capture and human listening. Investigate existing Godot teardown warnings separately from visual acceptance. Use F6 and F5 for player review; do not rebalance or regenerate approved artwork without evidence/approval.

## Faceless Card C review and local-cloth candidate D — 2026-12-04

Candidate C `b01368a` [native run 47322259977](https://github.com/zampolit73/Misdeal/actions/runs/47322259977) completed success. [Original artifact 15834901343](https://github.com/zampolit73/Misdeal/actions/runs/47322259977/artifacts/15834901343), 78,501,169 bytes, SHA-256 c4e6c9419615a00352576ad8cbaddecea30fec99d626c778169d2e8b5d015fae. Verified baseline/C archives, 720 JPG hashes and dimensions; all 285 non-Faceless JPGs byte-identical. Verified all 16 auxiliary source hashes (15 exact outcome PNGs and current plate.webp). Inspected the 15 resolved-state paired tabletop crops at 3.55s: C removes the old cloth and restores the small bribe_scar coin pile; original card, detached payments and burned fragments remain visible. C retains an objectionable warm, roughly quadrilateral cloth patch due to sampling too close to the candle. Do not promote C yet.

D changes only the cloth reconstruction portion of the C shader; all object-alpha, transforms, action IDs, original source bytes and event/timing logic are unchanged. Several offline reconstructions from the exact 1280×720 source plate were compared (same-row interpolation, Poisson/NS repair, local donor). Select the local cloth donor x=785+(x-875)*0.62, y=320+(y-320)*0.84, small restrained RGB warmth, expanded exact baked-card footprint and rim-side fade. At source-pixel centers, all 3,264 bright pixels in the card ROI (x 811..974, y 311..367; RGB > .39/.29/.17) have full replacement opacity; the donor samples for the active mask contain no red-channel values > .39. This is a diagnostic threshold, not a proof of perfect alpha. Offline CPU composites using the actual source art and the C prop equations inspected all 15 outcomes, with no bright candle patch or obvious duplicate card; no runtime grade/camera/audio simulated. D must still pass the focused native gate and all 75 paired Faceless frames at the five original times; if accepted, promote exact renderer and record evidence. Main remains green at `61a9bda`, Smart QA 47316245818; no changes to main yet.

## Faceless Card A/B rejection and candidate C — 2026-12-04

Main `61a9bda` Smart QA [47316245818](https://github.com/zampolit73/Misdeal/actions/runs/47316245818) completed success, including all native Travel gates. Candidate B `ab15a11` [47318601083](https://github.com/zampolit73/Misdeal/actions/runs/47318601083) also passed 72/72 live routes, 288 V4/576 V5 samples, 360 actual JPGs. Downloaded both archives (baseline 15831289299 SHA-256 f9d684a980d11996e7bbceb2ed27b6045d2fb21a524f261fd7f4363e7e1379dc; candidate 15832094066 SHA-256 a8c86e75f72c7ace5ff8b74a755e96906c01c1e80e4632081bd66c8e2b6c3e10). All 720 hashes and 1280×720 sizes verified; every non-Faceless frame (285) is byte-identical. Reviewed all 75 paired tabletop crops at native scale. B removes most of the large legacy cloth polygon but still has a dark quadrilateral around the card/ash, a pasted fragment of the tabletop rim from the -105px sample, and clips the small bribe_scar coin pile. **Reject B visually despite green technical CI.** Existing 305 ObjectDB/one resource exit warnings unchanged.

Candidate C remains QA-only: retain original blank and result sprite scale/position and impact time (using the larger baked white card before impact would change apparent size), derive detached reward coverage from actual blank-layer alpha rather than an arbitrary right cutoff, restrict opaque card interior to the measured tight quad and exclude that core for fragmented outcomes, use local source material colour for edge/fragment coverage, and sample only inside two neighboring purple-cloth regions of the current plate. Preserve original alpha/RGB sources, all 15 action IDs, and gameplay. This is a source-informed shader candidate, not a proven cutout; verify no dark fringe, visible underlying card, rim fragment, lost coins/embers, or objectionable cloth patch in all 75 frames. Include exact source PNGs/plate and hashes as auxiliary focused QA evidence to support offline per-pixel refinement if needed. No native acceptance for C yet; main stays on green baseline.

## Batch 03 integrated native still review — 2026-12-04

Baseline `61a9bda`, [focused native run 47316245791](https://github.com/zampolit73/Misdeal/actions/runs/47316245791) success. [Original archive](https://github.com/zampolit73/Misdeal/actions/runs/47316245791/artifacts/15831289299), 77,690,751 bytes, SHA-256 f9d684a980d11996e7bbceb2ed27b6045d2fb21a524f261fd7f4363e7e1379dc. Verified revision, all 360 SHA-256 entries, actual 1280×720 JPG size, 72 distinct routes × five times (0.65/1.15/2.50/3.55/5.12s), 288 V4/576 V5 samples. Reviewed all 360 stills in 12 contact sheets; 1× checks for Well, Ash Rest and Faceless Card. No blanket art replacement indicated. Well recovery contact at 3.55s and Ash Rest recruitment/readability acceptable in sampled stills; Jack native trio comparison already recorded. Still review is not full-rate playback, audio or human F5. Existing 305 ObjectDB/one resource teardown notices remain.

**Confirmed Faceless Card composition seam (P1 visual, not gameplay):** `45_faceless_card_reveal_gold_355.jpg` shows the dark polygon of the older Batch 03 tabletop pasted onto the newer V5 purple cloth. Source `final_polish_props_v5.gd` loads the original alpha outcome with cloth still attached; V5 plate itself contains a painted blank card. Removing the legacy cloth without hiding the painted card would expose a second card. Preserve all 15 action IDs, reward art, size, positioning, 3.22s impact and original source hashes. QA candidate masks the old cloth outside the source card/reward envelopes, replaces only the baked card footprint with a feathered neighboring sample from the current plate, and retains exact source props within the mask. Candidate shader uses no new raster art or gameplay change; needs native A/B inspection for ghost card, clipped rewards/embers, new seam and consistency. Do not promote until the 75 Faceless Card frames (all 15 actions × five times) have been reviewed against baseline. Other scenes unchanged.

## Current checkpoint — 2026-12-04

On baseline `8391428`, [Smart QA 47310996432](https://github.com/zampolit73/Misdeal/actions/runs/47310996432) completed steps 1–32 successfully, including GUT 481/481 and native Batch 02 31/31. Batch 03 printed its full 72/72, 288 V4, 576 V5, 360-frame pass marker at 10:25:21Z; the job was canceled immediately afterward at the 30-minute limit (runner start 09:55:10Z), before the independent file count/hash/upload step completed. Overall status canceled, not green; combined archive 1,063,727,413 bytes exceeds connector download limit. Batch 03 exit warnings: 305 ObjectDB instances and one resource still in use, separate cleanup follow-up. Extend main job budget to 45 minutes without relaxing individual timeouts or assertions; share the exact Batch 03 native gate with a path-scoped independent workflow so its evidence is available without waiting for the full release matrix.

Promote the exact native-verified Jack renderer and regression from `d3a6db92`/`cbb17e8` to main; no new renderer edits, approved art, game rules, camera, interaction, audio or save changes. [Native A/B 47312968592](https://github.com/zampolit73/Misdeal/actions/runs/47312968592) passed, original archive and 416 hashes verified; sampled native frames demonstrate the specific crossing correction. Full-rate playback/audio and human F5 remain open; integrated full and focused CI are pending.

## Jack group approach — QA candidate

Baseline main `839142856efa470125bfbbf64ff3fbb21075c8e2`, Godot 4.7.2. Four priority scene families screened using real event buttons and production V5 at 30Hz plus 3.21/3.22s: 33 ordinary and 32 additional maximally populated legal rosters (witnessless stays solo), 13,065 time samples; 26,959 visible actor/companion samples. Max nominal sole error 0.000044px, max adult projected reference 370.35px. The Faceless Card shadow offset agrees with the authored light direction. Well and Altar recovery anchors change discretely with approved pose changes (up to 72px and 60px respectively), flagged for actual motion review rather than blindly interpolated.

Jack trio approach crossed: in the actual Ranger/Knight/Mage recruited route, all heroes start behind Ranger but wait to his right. At 1.00–1.30s they converge as companions overtake. Offline compositions reconstructed from the actual visible Godot sprite layer textures, transforms, flip, grade and depth (no native shader, UI or audio) demonstrate the defect: alpha >=128 of on-screen pixels for Ranger covered by later-drawn heroes = 79.1% at 1.133s, Knight 76.3% at 1.00s. Adjacent bounding envelopes overlap up to 99.75% on the same time grid. These diagnostics are not a native visual pass.

The candidate preserves original solo entry, final stop points, exit routes, companion handoff, camera, scale, all art/audio and state. For group arrivals companions start ahead in their final longitudinal order and travel ground lanes; Ranger approaches the shelter last. Signed minimum adjacent x gap -180 → +180px; on-screen adjacent bbox overlap max 99.75% → 6.08%. In nine sampled approach compositions at 0.70, 1.00, 1.133, 1.167, 1.20, 1.30, 1.50, 2.00 and 2.50s, actual projected alpha overlap by later heroes is 0% with candidate (other visual effects not included). At 4.833s Ranger/Jack layering unchanged. Do not use bbox intersection alone to judge occlusion. No need to regenerate any raster asset.

- Red/green targeted GUT: baseline failed with 499/1435 assertions passing, candidate 1435/1435. 12 group contexts (both duo companions, two trio orders, all three committed outcomes), 75 time samples each, positive spacing and exact old stop/contact state; original Ranger solo checked.
- Final targeted GUT file 7/7 (1601 assertions), Rescue V5 component 128 contexts / 21,490 checks, live router 86 contexts / 1,360 checks, 0 failures. Full local Batch 03 logic-only route gate 72/72, 288 V4 and 576 V5 samples; import exit 0, no script/parse/assertion errors. Existing teardown warnings (17 ObjectDB instances and 3 resources in the Batch 03 run) retained.
- Matched actual recruited-trio Event → V5 → Table and save/reload capture driver ran both variants headless: 199 time samples each, same camera, party and dog visibility in all 199; exact hero and dog feet in all 125 samples after arrival; 175 gold, one resolution and one finish each. No native frames claimed. Existing teardown notices remain.
- [Focused native A/B workflow](../.github/workflows/jack-staging-native.yml) captures both pinned renderer baseline and candidate with the same real event, fresh isolated profiles, 199 native 1280×720 frames and seven lossless key frames per variant, 30fps silent MP4 and SHA-256/telemetry. This branch-specific CI is independent of the currently running main Release. The workflow passed on `d3a6db92`: [native run 47312968592](https://github.com/zampolit73/Misdeal/actions/runs/47312968592) · [original A/B artifact](https://github.com/zampolit73/Misdeal/actions/runs/47312968592/artifacts/15829399897). The verified candidate is now promoted; the baseline main run ended at the job limit (see current checkpoint).

### Focused native verification — 2026-12-04

Downloaded the 131,312,884-byte original archive, verified its GitHub SHA-256 and all 416 evidence manifest entries. Both variants have 199 original 1280×720 JPGs, seven lossless PNG keyframes and 199-frame H.264 30fps silent videos. Exact matched telemetry: 199 camera/party/dog visibility samples, 125 post-arrival hero and dog positions, 175 gold, one choice and one finish each. Minimum signed approach gap −180 → +180. Post-arrival only 54 JPGs are byte-identical; do not infer identical rendered poses from equal feet. Both software-rendered runs retained V-Sync and teardown warnings (21 ObjectDB instances and one resource each), no script/parse/assertion errors.

Reviewed native A/B frames 15–195 at selected approach/interaction/exit times, including the original lossless 1.133s keyframe; also inspected candidate frame sequences every 0.1s during approach and 0.2s after arrival. Baseline silhouettes overlap severely at 1.0–1.3s, candidate companions enter in final order with Ranger behind, approach clear; the shelter interaction and shared exit remain coherent in the inspected frames. This establishes the specific staging fix, not a human F5 artistic signoff or a full-rate audiovisual review. Native A/B used the recruited Ranger/Knight/Mage trio only; other legal rosters remain covered by the earlier logic regressions. [Verified ledger](qa/travel_batch03_review/jack_staging_native_verified_47312968592.json) · [Native 1× comparison crop from both original keyframes](qa/travel_batch03_review/jack_staging_native_crop.jpg).

Well and Black Altar follow-up: actual live `rescue_gold` trio scenes replayed headlessly 201 samples each at 30Hz plus boundary samples; visually inspected offline actual sprite/transform/depth compositions at 17 times per scene from 2.667–5.167s. Discrete recovery anchors coincide with authored changes in pose: Well both hands on rim → leg over rim → seated → feet on adjacent stone → crouched landing; Altar propped-up → sitting on edge → feet descending → crouched on step → standing → ground. No clear contact defect in those sampled composites; retain approved assets and pose timings. This is not a native framebuffer, continuous motion or audio review. Do not interpolate recovery positions solely to reduce anchor jumps.

Reproduce the headless matched route with the chosen renderer revision and a separate output directory:

```sh
XDG_DATA_HOME="$(mktemp -d /tmp/misdeal-control-jack-XXXXXX)" godot --headless --path . \
  --fixed-fps 30 --script res://scripts/dev/travel_jack_staging_capture.gd -- /tmp/jack-staging candidate
```

## Native gate checkpoint — 2026-12-04

On `4f31303`, [Smart QA 47305789229](https://github.com/zampolit73/Misdeal/actions/runs/47305789229) passed steps 1–31, all step 32 drivers through Pilot Batch 01 (11/11), and the independently executed Batch 03 step 33. Only step 32 Batch 02 failed: GDScript could not infer `waiting` from a dynamic Node2D property. Batch 03 passed 72/72 real V5 routes, 288 separate V4 and 576 V5 samples, 98/98 provenance and the exact 360 actual 1280×720 JPG frame gate. Overall CI remains red.

Explicitly type the Batch 02 bridge predicate as bool; provide the same strictly headless-only draw-completion signal as Batch 03, skipping only image I/O in headless, with distinct pass markers. Retain all 31 actual route, economy, repeated input, save/reload, pause/skip/natural finish and separate V4/live V5 bridge assertions. Native requires all 93 original 1280×720 PNGs plus its contact sheet. Godot 4.7.2 local import and 31/31 logic-only replay passed (exit 0, no script/parse/assertion failures; teardown 12 ObjectDB and one resource still in use); 279/279 Batch 02 asset hashes and 21/21 selector tests. Native Batch 02 rerun pending.

The [combined native evidence](https://github.com/zampolit73/Misdeal/actions/runs/47305789229/artifacts/15827547709) ZIP is 925,085,916 bytes, above the connector’s 512 MiB download limit; the original pixels have not been reviewed in this session. Keep the combined artifact and additionally upload only the Batch 03 directory with the exact frame count, native log and SHA-256 manifest. This is evidence access, not a relaxed gate. Native still review (Well, Jack, Altar, Faceless Card first), full-rate motion/audio and human F5 remain separate. No production code, artwork or gameplay changes.

Local Batch 02 logic-only reproduction (fresh isolated profile):

```sh
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path . \
  --script res://scripts/dev/travel_batch02_capture.gd -- /tmp/misdeal-batch02
python3 scripts/ci/verify_travel_batch02.py
```

## Live V5 gate repair — 2026-12-04

Baseline `4b7f840`, Godot 4.7.2. Original driver reproduced `_check_frame:165` because the live SceneRouter opts into V5 and never constructs V4 role_ids/panorama; local standalone startup also reproduced the premature SAVE preload error in RunMenu. No gameplay defect was established. Do not force production back to V4 or accept a fallback as a V5 pass.

- Real event buttons still resolve all 72 outcomes across 10 cards, check original gold/HP/damage/relic/upgrade/scar and progression deltas, repeated choice/continue, pause, Escape/button/timeout, exact saved state, reload and one Table transition.
- The separate direct legacy view receives the same committed context, does not re-resolve the event or navigate, and retains all original actor-count, 76–290px adult scale, Well landing, Jack ratio, sole and foreground-order assertions at 0.65/1.15/2.50/3.55s (288 samples).
- Real V5 requires Rescue (Altar, Prisoner, Jack), Road (Well), Camp (Last Camp, Ash Rest), Ritual (Bone Tax, Moon Seal, Echo Crypt), and Final (Faceless Card) as explicitly mapped, never fallback. Eight samples per outcome at 0.65/1.15/2.50/3.21/3.22/3.55/5.12/6.20s verify committed action and exact visible identities, joining/present actor distinction, camera coverage, metric ground-plane projection, authored scale, soles and depth, including Jack's 0.95m stature and Well's elevated Mage anchor. Adult projected envelope <=390px, with >=76px at the two interaction samples for visible actors. V4 thresholds remain unchanged.
- Preserve native stills at 0.65/1.15/2.50s and add 3.55/5.12s: 360 total actual 1280×720 JPGs. CI requires the full native pass marker, exact still count and no script/parse/assertion/shader compilation error. Headless never writes images or claims a native pass.

Local reproducible logic-only command (fresh isolated profile):

```sh
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path . \
  --script res://scripts/dev/travel_batch03_capture.gd -- /tmp/misdeal-batch03
python3 scripts/ci/verify_travel_batch03.py
python3 -m unittest discover -s scripts/ci -p test_smart_qa_select.py
```

Two full logic-only passes; final process exit 0, 72/72 routes, 288 legacy samples, 576 live V5 samples, 0 native frames; no script/parse/assertion errors. Final shutdown reported 16 ObjectDB instances and 3 resources still in use (separate cleanup concern). Asset verifier: 98 files, 51 scale revisions over frozen source; selector 21/21; workflow YAML and Bash syntax pass. Headless supplies only draw-completion signaling (same established route-harness pattern). The environment lacks Xvfb, so actual graphical CI, still inspection, motion/audio and human F5 remain pending. No production code, art, gameplay, state schema or permissions changed.

## Historical runtime and QA contract

- Events hand the exact committed action to the existing Travel catalog. The normal resolvers remain the authority for prices, artifacts, upgrades, RNG and party recruitment. The Well retains its existing delay and uses the same SceneRouter as the other events.
- Travel V2 owns the clock, caption, skip, pause and route back. Batch 03 adds manifest-driven scenes and uses existing hero walk frames and the Jack atlas. The handoff, copy of party roles, and Jack display are presentation-only.
- `python3 scripts/ci/verify_travel_batch03.py` verifies all 98 assets against the frozen artwork and the recorded scale corrections. `scripts/dev/travel_batch03_capture.gd` drives real event buttons for all 72 outcomes and checks rewards, party, saves, skip, pause, reload and transition counts. The graphical CI retains captures at 0.65, 1.15 and 2.50 seconds.

The release tree matches the tested review revision `3558db1`. [RELEASE CI](https://github.com/zampolit73/Misdeal/actions/runs/44551061968) passed the native route and integrity checks for all 72 outcomes and 98 assets. [216 frames on final artwork and route log](https://github.com/zampolit73/Misdeal/actions/runs/44551061968/artifacts/14544286966).

## Historical V4 scale review

Adult Travel sprites use the scene-specific ground and architecture reference below. The listed height is the adult silhouette at the entry ground plane in a 1280×720 frame. The route's perspective reduces stature with depth.

| Scene | Entry height | Visual reference |
| --- | ---: | --- |
| Black Altar | 232 px | Altar top and landing |
| Chained Prisoner | 224 px | Cell threshold and crouching prisoner |
| Jack | 226 px | Shelter beam and Ranger |
| Whispering Well | 228 px | Well rim and adjacent landing |
| Last Camp | 220 px | Lean-to and low bench |
| Ash Rest | 216 px | Seated Ranger and fire-ring stones |
| Bone Tax | 234 px | Toll counter and skeleton guard |
| Faceless Card | 246 px | Table rim and the floor under it |
| Moon Seal | 234 px | Bowl stand and side table |
| Echo Crypt | 238 px | Sarcophagus lid and doorway |

Jack's walk atlas is staged at 34% of adult height at the same depth. His resting or bandaged plate occupies a 114×64 placement on the shelter floor. The Well handoff uses the height implied by its landing while the front rim conceals the lower body. The scale review also resized seated or fallen NPCs, tabletop cards, the seal and crypt props. The resized art is composited from the original transparent cutouts. All ten master backgrounds and combat atlases retain their original hashes.

The frozen runtime art hashes remain under `sha256` and revisions are recorded under `scale_review_sha256` in `provenance.json`. The baseline review revision is [574e117](https://github.com/zampolit73/Misdeal/commit/574e11767feddc0a767375cf347d1bcfc0b42084).

## Initial native preview checkpoint

Windows Godot 4.7.2 / Compatibility passed 72 of 72 real routes in the isolated test checkout, including the remapped well rim and elevated altar exit. The run captured 216 frames. For that local run, five masters use earlier exports of the same compositions and all corresponding PNG overlays match the package. The initial integration revision used the exact 97 art blobs and its graphical CI verified those bytes. The engine emitted the existing root-certificate and shutdown notices.
