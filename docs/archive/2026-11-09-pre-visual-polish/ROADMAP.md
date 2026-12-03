## D414–D417 integration checkpoint (2026-11-09)

User authorized full autonomous visual-polish delivery. PR84/D415, PR85/D416 and PR86/D417 merged sequentially into main using merge commits, preserving dependency ancestry (latest `6c467d5f`). D414/PR83 now merges this exact main; conflicts were documentation-only, dossier helper and motion hooks combined. Fresh final-head CI required before PR83 merge. Prior phase-specific pending text below is historical. Integration order avoids repeatedly resolving the same document headers; reviewed PR diffs contain only each phase's changes.

Next: complete PR83 green CI, then broad native visual matrix/audit and conservative VP1–VP7 polish. Preserve all approved source art, D412 frames, mechanics and player-local metadata/project.godot changes. See user brief `Misdeal_Codex_Visual_Polish_Autonomous_Plan.md` and forthcoming `VISUAL_POLISH_AUDIT.md`.

## D417 — restrained UI motion (2026-11-09)

User requests smooth window entrances, slight card hover lift and pleasant button press feedback. Branch `codex/d417-ui-motion-polish` follows D416/PR85. Adds opt-in presentation helper, smooth/interruptible ClassSelect and Reward hover, gentler Table hover, fade/10px entrance for dossier/Fate/lore, and subtle press/release on primary Table actions and popup/confirm buttons. No gameplay, art, transition/deal/choice timing changes. Opening/closing races guarded.

Local Godot4.7.2 **215/215 GUT**,49 scripts,47,138 assertions; new stress/disabled-button/modal-close checks. Native20fps frame sequence covers real Table hover, press, dossier/Fate/lore; offer IDs unchanged. [QA and native motion review](../../D417_UI_MOTION_QA.md). Next: CI, then F5 check hover/click/TAB/R/RMB and new-run choice; prior PR83/84/85 remain separately reviewable.

## D416 — remove baked encounter cards from Table background (2026-11-09)

User screenshot shows two obsolete cards visible underneath live offer selection. Root cause: they are painted into `approved_variant_c/table_exact.webp`, not extra gameplay offers. Production Table now loads `assets/pixel/table/d416_clean_center/table_clean.webp`; restores only central tabletop and erases baked cards/Hold/+ labels. Original source retained; all decoded pixels outside Rect(380,316,520,340) match exactly. No gameplay/card/timing changes.

Branch `codex/d416-clean-table-backdrop` follows D415/PR84 to keep the current selection-screen work. Native capture checks exposed tabletop, two offers, hover, choice motion and actual event navigation. SHA256-region regression guards the live asset path and untouched surroundings. Full native Godot4.7.2 GUT212/212,48 scripts,47,116 assertions; D289 Table smoke PASS. [D416 QA and prompt](../../D416_CLEAN_TABLE_QA.md). Next: CI and player F5 offer selection; no obsolete painted cards should remain behind moving live offers. D415 PR84 and D414 PR83 remain separately reviewable.

## D415 — protagonist choice matches squad dossier (2026-11-09)

User requested the same approved dossier portraits on the protagonist-choice screen and a cohesive UI refresh. Branch `codex/d415-class-select-dossier-art` starts from main after merged PR81/82 (`3c364bb4`). Reuses exact D413 portrait thumbnails and panel artwork: no new character art generated. Dark obsidian cards, bronze dossier border, serif hierarchy, larger portrait windows, persistent selected seal, modest dimming and keyboard hint. Selection/confirmation, source unit stats, solo party and routing remain unchanged.

Local native Godot4.7.2: **211/211 GUT**,47 scripts,47,106 assertions; expanded D282 real choice smoke PASS (exact decoded portraits, hover, persistent selection, arrows, solo confirmation). Five native1280x720 frames include actual confirmed Mage→Table. [D415 QA](../../D415_CLASS_SELECT_DOSSIER_QA.md). Next: CI/visual review; F6 actual `scenes/class_select/class_select.tscn`, inspect hover and all three choices, use arrows and confirm, verify solo Table entry. D414 dossier refinements remain in independent open [PR83](https://github.com/zampolit73/Misdeal/pull/83), with green CI; D413 dossier and D412 animations are already merged and approved. Older pre-merge/pending notes below are historical.

## D413 — squad dossier visual upgrade (2026-11-09)

Implemented on `fix/d413-squad-dossier`, stacked on D412 PR81; not merged to main. New portraits match approved D412 figurines, painted obsidian/bronze panel materials, serif type and aligned live stats; development/relic/party logic preserved. Local Godot4.7.2 GUT211/211; existing D285 native dossier smoke PASS. New state-invariance/filled-build/fate/close regressions and native1280x720 portraits captured. F6 `scenes/dev/d413_squad_dossier_preview.tscn`, normal F5 Table→TAB. [Full QA/art provenance](../../D413_SQUAD_DOSSIER_QA.md). New dossier aesthetic acceptance remains pending.

## Editor diagnostics follow-up (2026-11-09)

- [x] Bone Shepherd smoke null-array parser error and stale37-card guard fixed;54/54 native scene completion; regression included in GUT.

## D412 — approved full pack integrated in production Battle (2026-11-09)

Player approved quality, scale and all three animations («отлично», then «продолжай»). Production now loads the exact `hero_c3_d412_polish` 75 poses, with a single rollback flag and validated archived C3 fallback. Old D407–D409 single-frame patches do not overwrite new artwork. D404 travelled-distance gait and D405 attack timing remain. Correct source sole Y90, exact accepted preview scaling (Ranger1.40, Knight/Mage1.47), immediate first-target facing. Local Godot4.7.2 **208/208 GUT**, 45 scripts, 47,059 assertions. Actual Court trio win→Reward→Table route PASS; native GPU real Battle captured. No human F5 navigation PASS claimed. See [D412 QA](../../D412_THREE_HERO_PACK_QA.md). PR81 pending CI/review; no merge to main.

## D412 follow-up — motion accepted, detail and size polish (2026-11-09)

Player explicitly accepts all three animations. Preserve poses, order and timing; no new animation approval gate. Increase displayed size ~9–10% (live common hero scale1.40; role ratios unchanged; new-pack preview Ranger1.40/Knight1.47/Mage1.47). Recover source material detail with premultiplied Lanczos colour sampling while retaining exact accepted nearest-sampled alpha for every pose. New version in `assets/pixel/units/hero_c3_d412_polish/`; baseline source/packed files retained. This is resampling/detail polish, not newly painted models. Full new pack remains QA-only, production uses prior atlases.

## D412 — hero animation batch (2026-11-09)

- [x] Live Mage/Ranger equal art scale; Knight +5%, preserved mechanics/grounding.
- [x] Three newly generated full 25-pose sheets, packed 576x480, 75 unique padded cells, native F6 five states/both directions, GUT205/205.
- [ ] Artistic/native full-motion acceptance and production registration of new pack; QA candidates only. See D412_THREE_HERO_PACK_QA.md.

## D411 — Moderate oversized Knight after real F5 feedback (2026-11-09)

- [x] Accept player's F5 «МОГИЛЬНЫЙ ПЕРЕКРЁСТОК» rejection of D410 1.38 giant Knight scale.
- [x] Use player Knight-only `1.25` visual factor and health bar y -112..-105; leave Ranger/Mage and mechanics/animated source assets untouched.
- [x] Adjust live three-hero GUT to demand same painted height class as Mage, not dominant Knight height, while preserving floor sole and role comparisons.
- [x] [PR #80 merged](https://github.com/zampolit73/Misdeal/pull/80) as `9be4dcb692` after [Godot 4.7.2 CI SUCCESS, 204/204 GUT](https://github.com/zampolit73/Misdeal/actions/runs/42518826899), import and scene smokes passed.
- [ ] Player F5 review of Knight size and HP/head/feet relative to both other heroes. [QA](../../D411_KNIGHT_BALANCED_STATURE_QA.md).

## D410 — Restore the Knight as the largest live battle hero (2026-11-08)

- [x] Inspect native F5 screenshot and actual runtime C3 BattleUnit/UnitData scale path; root cause: Knight art multiplier 0.90 vs Ranger 1.00 / Mage 1.25.
- [x] Change only player Knight art multiplier to 1.38 and lift his HP bar; keep visual sole alignment via existing baseline, physics, source art, D404 walk and D405 attack unchanged.
- [x] Add GUT validating actual C3 opaque idle image heights, all five states, hero art scales, fixed ground feet and no mechanics/UI changes to other roles.
- [x] [PR #79 merged](https://github.com/zampolit73/Misdeal/pull/79) as `a0f6f865e2` after [Godot 4.7.2 CI SUCCESS, 204/204 GUT](https://github.com/zampolit73/Misdeal/actions/runs/42516842764), import and scene smokes green.
- [ ] Obtain user native F5 «КОСТЯНОЙ ДОЗОР» acceptance (largest imposing Knight, HP bar clear, feet planted during movement and attack). [QA](../../D410_KNIGHT_COMBAT_STATURE_QA.md).

## D409 — fix Knight C3 forward-hunched WALK artwork (2026-11-08)

- [x] Inspect user F6 screenshot and actual six D406 Knight walk poses; forward lean is source pose, not merely world-space y offset.
- [x] Create six real 96px lossless source walk-cel corrections, gently move shoulders back with identical soles/boots from rows67–95 and original cape/shield/sword source identity.
- [x] Use only live C3 Knight WALK overrides with per-cel original D406 fallback; D404 12px-per-frame gait/stopping, other roles, attack states and combat mechanics remain unchanged.
- [x] Add actual C3 texture and BattleUnit GUT; native D398 F6 WALK preview updated.
- [x] [PR #76 merged](https://github.com/zampolit73/Misdeal/pull/76) after [native Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/42464688752): 202/202 GUT, import and scene smokes.
- [ ] User native F6 WALK and F5 actual Knight combat posture acceptance; if he still looks back-turned, artwork perspective retouch (not global sprite offsets).

## D408 released — 2026-11-06

- [x] [PR #75 merged](https://github.com/zampolit73/Misdeal/pull/75), [native Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/42231056235), **200/200** real GUT + import/scene smoke.
- [x] Ranger 3 HIT bow restores, Mage 2 HIT staff restores; Knight already keeps sword+shield. Source C3 art style and accepted motion remain.
- [x] C3-only HIT no rubbery zoom/full costume recolor; lethal HIT to DEATH transition resets leftover pose transforms.
- [ ] User single F6 HIT/DEATH art review and F5 real encounter check. D409: fix remaining real-battle visual issues only, then return to vertical slice.

## D408: [x] all three HIT/DEATH source sequences audited; [x] 3 Ranger bow + 2 Mage staff HIT frames restored as actual 96px source images; [x] C3 HIT/death transitions no longer magnify/recolour sprites; [x] GUT for live frames and old-enemy behavior; [ ] Godot native CI and merge; [ ] single F6 HIT/DEATH and F5 battle QA.

## D407 — death-state light consistency based on native 17-13-13.mp4 (2026-11-06)

- [x] Inspect user's full 22.53s real F6 recording; identify dormant Mage corpse with anomalously bright live spell glow at staff tip.
- [x] Darken only C3 Mage DEATH final 96px crystal material, leave its alpha, staff, robe and entire 29-cel D401 Mage source unchanged.
- [x] Load one image override in C3 Mage SpriteFrames with fallback and no change to Knight D406, Ranger D401, accepted D404 walk or D405 attack pace.
- [x] Add scoped pixel/brightness and real BattleUnit GUT, amend historical type assumption on one Mage DEATH cel.
- [x] [PR #74 merged](https://github.com/zampolit73/Misdeal/pull/74) after [Godot CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/42227335330): **197/197 real GUT**, import and scene smokes.
- [ ] Local F6 DEATH Mage visual approval, then continue actual source-art review of hit/death/hand continuity where evidence warrants.

## D406 — focused Knight ATTACK grip source correction (2026-11-06)

- [x] Player accepted D405 attacks («все ок») and D404 walking; both gameplay presentation paths now frozen.
- [x] Inspect real D402 Knight and D401 Ranger/Mage attack pose imagery at 96px: one concrete Knight sword-hilt/hand disconnection confirmed; Ranger bow and Mage staff still visibly present.
- [x] New versioned D406 Knight RGBA WebP with 125 edited pixels, only ATTACK row2 col3 inside native gauntlet/hilt 16×12 box. All other 29 cels unchanged, including approved walk.
- [x] Live C3 Knight loader prioritizes D406 with D402 fallback; Ranger/Mage and combat mechanics untouched.
- [x] Add live atlas and pixel-scope GUT, preserve historical D402 shield regression; F6 D398 shows D406 Knight.
- [x] [PR #73 merged](https://github.com/zampolit73/Misdeal/pull/73) with [Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/42223188259): 195/195 real GUT, import and scene smokes.
- [ ] User F6 Knight ATTACK/AUTO and real F5 fight inspection; further original source-artist work Ranger/Mage hand/prop animation, hit/death remains.

## D405 — attack key-pose timing, preserve approved D404 gait (2026-11-06)

- [x] Preserve confirmed D404 WALK cadence and all live D402 Knight + D401 Ranger/Mage illustrated source cels.
- [x] Add per-role C3 attack staging weights: longer guarded Knight anticipation, Ranger bow-draw and Mage staff-channel holds, without new sprites or frame repeats.
- [x] Keep exactly 6/fps total visual attack duration, existing instant damage/attack cooldown/FX/one-shots, original enemy/legacy-v2 animation and all other state timing.
- [x] Add native real BattleUnit F6 two-up uniform-vs-staged comparison for all three heroes with pause/slow/step/restart and small viewport fit.
- [x] Native GUT for exact six source cels, total duration, live texture mapping, accepted gait and preview behavior.
- [x] [PR #72 merged](https://github.com/zampolit73/Misdeal/pull/72) after [Godot native CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/42218204484): 193/193 GUT, import/scene smokes.
- [ ] Player native F6 attack visual and real F5 battle aesthetic acceptance; genuine hand/weapon/staff source-pose retouch still open.

## D404 walking acceptance and D405 next gate (2026-11-06)

- [x] Player directly accepted D404 character walking («по ходьбе все ок»). Freeze WALK cadence/stop/reversal behavior; no unnecessary redrawing.
- [ ] D405: inspect C3 Knight sword+shield attack continuity, Ranger draw/release and Mage staff/glow through **real** six-frame attack sequences; prioritize gameplay-scale quality over procedural re-colors.
- [ ] Ensure animated attacks/deaths are artistically coherent at 1× without altering damage, weapons, DS3 or waves. Do not claim unfinished 75-cel original repaint complete.

## D404 — C3 actual distance-driven walk footfalls (2026-11-06)

- [x] Inspect live D402 Knight, D401 Ranger/Mage native 75-pose image data; verify 18 WALK alpha soles at Y87–90, no indiscriminate removal of transparent RGB matte.
- [x] Drive ONLY active C3 hero WALK cels by travelled distance (~12px/frame), cap displacement spikes; no extra footsteps while blocked or standing during the existing 0.18s hysteresis.
- [x] Preserve old v2 fallback/enemy clock, attack/hit/death timings, physics and author-approved style untouched.
- [x] Add genuine 3× BattleUnit F6 motion preview at 72/84/108px/s and GUT for gait, restart, teleport cap, attack and enemy regression.
- [x] [PR #71 merged](https://github.com/zampolit73/Misdeal/pull/71), [native Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/42202540394): 186/186 real GUT, GDScript import and scene smokes. The new test collection parse guard also passed.
- [ ] Local F6 motion + F5 combat subjective review.
- [ ] True high-quality independent 75-pose C3 source repaint, shield-hand articulation, Ranger bow release, Mage staff/glow and death anatomy. D404 is motion cadence, **not** a fully repainted art batch.

## D403 — align actual C3 battle motion with authored poses (2026-11-06)

- [x] Find live F5 vs F6 foot baseline discrepancy: old v2 offsets lift Knight 8px, Ranger 6px, Mage 4px despite C3 source sole Y92.5.
- [x] Gate removal of those offsets on the actual live C3 SpriteFrames (not role alone), leaving v2 and enemies unchanged.
- [x] Stop extra whole-body C3 attack stretching/rotation and Mage robe tint, retain attack Fx/trace and same hit timing; older animations unchanged.
- [x] Add native BattleUnit test for 3 hero sole shadows, 3 fallback offsets, enemy, 3 attack poses.
- [x] [PR #70 merged](https://github.com/zampolit73/Misdeal/pull/70); [Godot 4.7.2 native CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/42199566582): 180/180 GUT, import and scene smoke green.
- [ ] User F5 real-arena Knight/Ranger/Mage visual playtest: feet, attack cadence, shield-hand and Mage staff/glow.
- [ ] Finish 75 independently authored C3 source poses later; D403 addresses **presentation**, not sprite-art quality.

## D402 — Knight attack-shield continuity from player video (2026-11-06)

- [x] Review `01-07-47.mp4`: 18.63s F6 video, 3 heroes visible, D401 swords/bows corrected, but Knight shield disappears in four attack poses; video is not F5 combat.
- [x] Restore the exact approved Knight's shield from his existing C3 WALK art into four missing ATTACK cels, preserve sword/cape/body and all untouched cels.
- [x] Version one D402 Knight-only alpha atlas; keep D401 Ranger/Mage and all earlier art as rollback. Fall back from invalid D402 Knight to D401 before older v2.
- [x] Add regression verifying 25 unique 96px pose cels / 5 transparent spares, ONLY four changed atlas cells, non-erasing shield alpha and live SpriteFrames source.
- [x] [PR #69 merged](https://github.com/zampolit73/Misdeal/pull/69), [Godot native CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/42113254466), 178/178 GUT, 9599 assertions and scene smokes.
- [ ] Player native F6/F5 quality verification, especially shield offhand grip, cadence, Mage staff, feet and death.
- [ ] Complete true individually painted C3 character animation refinement later; D402 is a targeted art repair, not final animation acceptance.

## D401 — address class-weapon identity errors exposed by player F6 (2026-11-06)

- [x] Inspect real 14.37s `00-33-27.mp4` clip; 3 C3 classes show all five states in a cropped desktop recording but the Godot viewport and pairs are fully visible; F5 is not shown.
- [x] Identify a C3 Knight axe/halberd appearing in attack frame2/3 despite sword+shield identity; Ranger final release pose loses his bow.
- [x] Make surgical C3 source corrections: steel sword/hilt for the two Knight attacks and Ranger original C3 bow restored near hand; Mage asset stays byte-identical.
- [x] Keep D401 image assets in new versioned 576×480 WebP text files; active live C3 loader points D401, retains D400, D398 and v2 fallback.
- [x] Add dedicated Knight blade silhouette / Ranger bow-present regression and keep archived D400 alpha tests independent of live path.
- [x] [PR #68 merged](https://github.com/zampolit73/Misdeal/pull/68), [Godot 4.7 native CI 176/176 GUT PASS](https://github.com/zampolit73/Misdeal/actions/runs/42107654330), import + scene checks green.
- [ ] Player native F6 ATTACK/AUTO and real F5 Knight/Ranger/Mage art QA.
- [ ] Remaining genuinely authored C3 motion: Knight off-hand shield consistency, Mage staff/glow continuity, grounded foot cycles, and 25 independently hand-drawn frame polish. Do not mark entire C3 set production-final on weapon-only fix.

## D400 — specific player-video animation-art defects (2026-11-06)

- [x] Inspect user `23-58-12.mp4` F6 video; D399 framing successful, 3 classes all visible, real F5 gameplay still unverified.
- [x] Audit C3 atlases beyond frame counts; discover secondary orphan cape/weapon/robe components in some attack/death tiles (8–38% of pixels).
- [x] Version and commit three isolated corrected C3 atlases in `hero_c3_d400/`, preserving D398 source and C3 approved costumes; salvage Ranger final death head/body.
- [x] Point live role-limited C3 loader at D400; retain automatic original-v2 fallback and easy D398 art rollback.
- [x] Add alpha connectivity GUT for defect cells and full-state count checks.
- [x] [PR #67 merged](https://github.com/zampolit73/Misdeal/pull/67), [native Godot 4.7 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/42101777782), 172/172 GUT and scene smokes.
- [ ] Actual F6/F5 user inspection to assess motion pacing, feet planting, grip, cloth continuity.
- [ ] Later real hand-drawn pose improvements if dynamics still read poorly; don't mistake a cleaned alpha atlas for a final 75-frame original animation set.

## D399 — real player F6 recording and preview fit (2026-11-05)

- [x] Inspect user-supplied 11.13s/952×596 F6 video of D398 state cycling; C3 Knight/Ranger appear, Mage far right cropped by the recorded viewport (not evidence of Mage animation missing).
- [x] Identify D398 preview's fixed 1280×720 layout as the source of clipping for both Mage pairs, AUTO and bottom caption.
- [x] Uniformly letterbox/scale the WHOLE 1280×720 preview stage for smaller window sizes, not per-actor scaling that changes feet or class proportions; 1× native composition remains unchanged.
- [x] Add Godot GUT viewport regression at 952×596 and 1280×720.
- [x] [PR #66 merged](https://github.com/zampolit73/Misdeal/pull/66), [Godot native CI 170/170 PASS](https://github.com/zampolit73/Misdeal/actions/runs/42095189147); preview scaling validated at captured 952×596 and 1280×720.
- [ ] Human F6 recheck narrow-window with whole Mage+AUTO visible; F5 battle and final motion-art QA remain open.
- [ ] Prioritize real sprite-art fixes only after whole-character Mage actions and normalized body/weapon contact can be viewed; do not mistake a video crop for a missing sprite.

## D398 — C3 genuine new image-source hero animation PILOT (2026-11-05)

- [x] Player explicitly rejected D397 old-v2 recolor and asked to deploy visually different approved C3 Knight/Ranger/Mage.
- [x] Source a genuinely separate C3 multi-pose illustration; isolate and pack three new 576×480 transparent WebP atlases with 25 different pose images per hero and five zero-alpha spare cells.
- [x] Hook C3 visual pilot into real hero animation loader (enabled; role-limited), retain previous v2 for automatic fallback; six C3 Mage body frames vs old v2 five-body-frame skip.
- [x] Provide F6 old-v2 vs current-live-C3 five-state AUTO comparison and GUT guarding alpha, original identity, BattleUnit and playback.
- [x] [PR #65 merged](https://github.com/zampolit73/Misdeal/pull/65) `8c513f03` after [Godot CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/42050260167): **168/168 GUT, 9402 assertions**, import and scene smokes.
- [ ] Player F6/F5 motion-art QA at gameplay scale after git pull.
- [ ] Fix any extraction halos, weapon/hand grip errors, feet-height jitter or inconsistent class scale from actual native motion; do NOT call the illustration-derived frames 75 hand-pixel-painted final art.
- [ ] Only after art QA confirm permanent visual replacement, preserve rollback switch in loader.

## D397 — C3 animation retouch / production Mage casting frame (2026-11-05)

- [x] Inspect current v2 animation loader and genuine Mage attack tiles; identify the projectile-only body-frame regression.
- [x] Change production Mage playback to original full-body columns 0,1,2,3,5 (five actor frames); preserve separate existing projectile FX.
- [x] Add BattleUnit GUT regression and independent real-posed C3 retouch (3 roles; contrast/material/alpha edge) with AUTO and five-state F6 preview.
- [x] [PR #64 native Godot CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/42043287389) (parse/GUT/smokes) and merged `4c07bef1`.
- [ ] Actual F6 scrutiny at gameplay scale: feet, cloak hems, bow/staff grips and death, plus F5 Mage casting.
- [ ] **Create genuinely new pose artwork** for full accepted C3 look (only Knight cape torn; Ranger and Mage intact), including original sixth Mage attack body cel. D397 retouch is NOT a 75-frame new-animation release.
- [ ] After original art acceptance, reversible pilot replacement of live hero art; protect rollback and combat balance.

## D396 — actual existing illustrated movement baseline (2026-11-05)

- [x] Audit original Pack1 v2 Knight/Ranger/Mage animated sheets; actual previous poses outperform one-still D395 procedural motion in anatomical intent.
- [x] Stage separate native F6 comparison showing D395 blocking beside original full-body pose sequences with opt-in Knight burgundy regrade.
- [x] Use **five** Mage attack frames that contain the body, excluding old projectile-only column rather than manufacturing a duplicate or falsely counting it as a C3 pose.
- [x] GUT checks native loading, frame counts, palette change and playback without editing production.
- [x] [PR #63 native Godot CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/42038536533) for import/GUT/routine smokes; NOT a human art pass.
- [ ] Native F6 visual/motion review and fix any crop/foot-contact/weapon grip problems in original pose sources.
- [ ] **New original C3 art remains necessary:** Knight damaged cape and new metal/helmet, Ranger intact cloak/clear bow, Mage intact robe/size; genuinely authored 25 poses each, including Mage sixth attack, before any BattleUnit switch.

## D395 — actual playback of five-state C3 motion BLOCKING (2026-11-05)

- [x] User instructed start animation now, without repeating concept/review gates.
- [x] Implement QA-only 3-hero five-state playback with standard 96px 6×5 frame layout and 25 different rendered draft images per role.
- [x] Add GUT verification of frame counts, raster uniqueness, transparent spare cells and clip playback.
- [ ] CI native Godot parsing/tests and real F6 motion review; compare stride/weapon hand/foot contact, especially Mage and Ranger.
- [ ] **Replace procedural warped stills with genuinely authored 25 separate drawn poses per hero** before production; D395 is timing/blocking, not a game-ready animated sprite pack.
- [ ] After passing F6 art and QA, integrate an opt-in reversible BattleUnit art rollout; until then gameplay uses the old art.

## D394 — art-only C3 concept exploration; do not confuse render labels with proof (2026-11-04)

- [x] Show more substantial C3 Knight, Ranger and male Mage illustration concepts in chat after real D392 small-scale readability failure.
- [x] Record that all new comparisons are background/UI-baked concept boards and contain unverified “96px / approved / animation-ready” render labels.
- [ ] Create/obtain actual three separate RGBA alpha hero source sprites with original anatomical detail, readable hands/weapon and accurately intact Ranger/Mage hems; no UI, castle, baked labels or base. Better silhouettes must survive true F6 comparison at intended size.
- [ ] Only after actual sprite F6 acceptance, hand-author real 25 DISTINCT frames for each role, validate native movement and enable production with rollback.
- [ ] Do not repeat D390 flat polygons or build pretend atlas frames by slicing these concept boards.

## D393 — D392 real F6 verdict / source art correction before animation (2026-11-04)

- [x] Inspect real user 1280×720-ish F6 screenshots at C3 128 source and reduced ~96 display: same floor, good role pairing, source silhouette remains imperfect.
- [x] Identify role-specific art defects: only Knight is nearing parity at 128; Ranger has thin/low-contrast bow and legs, Mage undersized and understated; ~96 display loses quality for all three.
- [x] Correct QA-only candidate label that remained "128px" after switching the button to ~96; assert source→simulated→source captions in GUT.
- [ ] Improve actual C3 hero sprite art source for Ranger/Mage and Knight edge quality; compare at intended target in native game, not just as generated concept boards. Respect approved intact Ranger/Mage wardrobe.
- [ ] Preserve 96px production animation contract until an explicit format decision. NO live sprites or 25×3 animation authoring from present cutouts.
- [ ] Once art really passes the target-scale visual gate, create 25 authored distinct poses for each of three heroes and run native motion QA.

## D392 RELEASED — rich C3 look 128px / simulated 96px F6 checkpoint (2026-11-04)

- [x] User approved chosen first D391 rich C3 look, damaged cape only on Knight, Ranger and Mage robes intact.
- [x] [PR #59](https://github.com/zampolit73/Misdeal/pull/59) merged `01c2123d` with 3 alpha key poses and independent F6 preview; existing 96px BattleUnit animation source/loader untouched.
- [x] [Native Godot CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/41826827622): **152/152 GUT, 8408 assertions**, import and smoke; not an art aesthetic pass.
- [ ] Real player F6 inspect `res://scenes/dev/d392_c3_hero_art_preview.tscn` at both 128 native-source and scaled ~96, compare to current hero art, check alpha/boots/shield/bow/staff.
- [ ] If acceptable, prepare real hand-authored 25-pose character animations (three sets), maintain rollback and only then enable live graphics after native motion/visual QA. Cutouts of concept art are not animation frames.
- [ ] Do not replace combat art or alter gameplay/DS3/waves based on concept stills.

## D392 — Character art approval carried into comparative scale QA (2026-11-04)

- [x] Player accepted rich C3 hero designs with **only Knight's cape torn**; Ranger cloak and male Mage robe intact.
- [x] Isolate standalone alpha pose per approved role from latest high-resolution illustration, **128×128 source-cells**, in a separate text-backed WebP (384×128) for TEST ONLY.
- [x] Stage same-floor F6 comparison against actual current Knight/Ranger/Mage and 128px vs simulated ~96px toggle, preserving all live assets and existing 96px animation contract.
- [x] Add tests for image dimensions/alpha/clean padding/feet and F6 layout. Technical tests do not confer visual approval.
- [ ] Run Godot CI, then actual F6 screenshot at 1280×720 to judge 128px vs ~96px readability, halo artifacts, grounded weapons/legs. If only 128px succeeds, discuss source/renderer scale approach rather than silently change 96px production atlases.
- [ ] After the *actual* sprite style holds up in-game and user signs off, produce unique 25 distinct pose frames for each hero (idle4/walk6/attack6/hit3/death6), independent alpha/motion QA, then opt-in production replacement with rollback.
- [ ] No fake animated storyboard frames, no D390 polygon miniatures, no premature battle renderer changes.

## D391 art lookdev after rollback — actual production gate remains open (2026-11-04)

- [x] Show two new richer visual concept comparison boards in chat after player rejected flat D390 art. They are **not** Godot runtime screenshots or isolated 96×96 source sprites regardless of baked captions.
- [ ] Player visually evaluates whether either painted C3 concept points in the right direction; do not infer approval.
- [ ] Produce clean stand-alone **transparent** source sprite art for Knight/Ranger/male Mage with material detail that survives 1× actual Firing Square display. Verify image alpha and dimensions from real files; never infer technical readiness from labels baked into AI concept art.
- [ ] Only after player F6 visual approval author all 25 distinct frames per class (75 total); existing hero sprite packs and combat remain unchanged.

## D391 — D390 rejected by player; stop flat 96px art route (2026-11-04)

- [x] Real player F6 screenshot of D390 received; player **explicitly rejected** artistic quality; code-drawn flat primitives are not Misdeal art.
- [x] Remove obsolete D390 pilot asset/scene/script/test; preserve history via Git and record aesthetic failure. Existing production BattleUnit art remains in place.
- [x] Retain C3 «Тёмный орден» chosen direction and older D389 reference **only as a lookdev comparison**, not an approved sprite pack.
- [ ] Restore visual richness first: painterly dark-fantasy pixel art with real form, realistic hands/legs, steel/leather/fabric material identity and silhouettes that beat **existing** hero minis at 1× on current arena; no geometric toy-icons or fake AI storyboard animation.
- [ ] Show improved THREE-hero options for player artistic verdict, then source clean transparent full-size figures; choose an actual appropriate source resolution/scale without replacing live art prematurely.
- [ ] Only after real in-arena player art approval create *genuinely distinct* 25-frame animation atlases for all 3 heroes and run native motion QA/CI; no 75-frame work from rejected art.

## D390 RELEASED — Native pixel stills, artistic F6 next (2026-11-04)

- [x] Three truly directly authored 96×96 pixel stills Knight/Ranger/male Mage, merged as lossless 288×96 WebP without generated-concept downsampling. C3 weathered style plus readable shield/bow/staff/boots, no baked scenery.
- [x] [PR #57](https://github.com/zampolit73/Misdeal/pull/57) merged `82630737`; dedicated `d390_hero_c3_native_preview.tscn` F6 compares current and C3 on original Firing Square floor at **native ×1 by default**, with optional ×1.3.
- [x] [Godot CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/41813137412): **152/152 GUT, 8026 assertions**, import/smokes and routine captures; QA is geometric/technical, not a style approval.
- [ ] Receive real user D390 1280×720 F6 screenshot and judge C3 art vs current detail. Tune directly authored pixels if too flat/gamey; preserve selected C3 dark-fantasy look.
- [ ] Only with user art acceptance create 25 distinct authored 96×96 frames for EACH of 3 heroes (three 576×480 6×5 RGBA atlases); view native motion/QA and CI, preserve production rollback.
- [ ] No production sprite/AI/HP/wave change from D390.

## D390 — original native 96px hero key-pose experiment (2026-11-04)

- [x] Create three **direct pixel-authored** 96×96 C3 stills (Knight/Ranger/male Mage), **lossless** 288×96 alpha WebP; no reduced concept art or old 48px cutout reused.
- [x] Standalone original-versus-D390 F6 scene on approved Firing Square with shared foot contact, **×1 native** default and optional ×1.3; production BattleUnit untouched.
- [x] Source-size/alpha/edge/distinctness/Godot floor GUT tests staged, plus precise [D390 artist QA guide](../../D390_HERO_C3_NATIVE_PIXEL_QA.md).
- [ ] Complete GitHub PR native Godot 4.7 CI, inspect/test actual D390 F6 at 1280×720 with player art verdict; no claim of production art acceptance.
- [ ] Iterate native 96px artwork if needed for world-consistent materials, weapon legibility and non-cartoon dark fantasy; only after player approval create full 25 genuinely distinct frame atlas per hero.
- [ ] Keep live sprites, wave combat, UI, XP, sound, XIII unchanged and retain easy art rollback.

## D390 — Art-quality recovery after actual D389 F6 (2026-11-04)

- [x] Real player F6 D389 screenshot received (1280×720, ×1.3); current/C3 paired positioning, floor and alpha successful.
- [x] C3 **concept-downsample stills fail production art gate** on actual Firing Square: weak Knight shield/body mass, low-value Ranger hands/bow/cloak, thin muted Mage staff and cloak.
- [ ] Author, do not simply resize/recolor, fresh per-hero native 96px full-body idle key pose with readable silhouette/prop grip and intentional pixel clusters. Match C3 worn-metal/olive/ash-violet art, but restore important value separation.
- [ ] Compare native ×1 against current hero sprites and background, then get visual confirmation before producing the 75 distinct 96px frames.
- [ ] Existing D389 sample remains optional QA baseline, not runtime or animation input. Do not change live Battle, UI, waves or combat stats.

## D389 SHIPPED — 96px C3 hero stills ready for local review (2026-11-04)

- [x] New 288×96 transparent concept-derived WebP with 96×96 Knight, Ranger and male Mage still cells; no old 48px art reuse.
- [x] [PR #56](https://github.com/zampolit73/Misdeal/pull/56) merged `3bc1dfcd`: independent same-floor F6 D389 current/C3 comparison plus 1× native / 1.3× height toggle, original live BattleUnit unchanged.
- [x] [Native Godot CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/41810323619): editor import, GUT, scene smoke and standard real screenshots. Full 25-frame animation matrix not run.
- [ ] Player F6 visual acceptance on `res://scenes/dev/d389_hero_c3_96_preview.tscn`; reject any fuzzy, matte, limb or weapon issues before animation production.
- [ ] Independently AUTHOR 25 real sprite frames for each approved hero; test every animation and battle scale before replacing live graphics. Concept-derived stills are not proof of complete production sprite assets.

## D389 — New native-cell 96px C3 still review (2026-11-04)

- [x] Produce new still trio from fresh high-resolution C3 lookdev, background masked and reduced to **true 96×96 RGBA cells** (288×96 strip, 3 hero key poses). **Downsampled concept art, not hand-authored pixel frames.**
- [x] Keep old D387 48px samples archived; add opt-in standalone D389 F6 comparison with current Knight/Ranger/Mage on common Firing Square floor, ×1 native / ×1.3 height study.
- [x] Add GUT validating alpha occupancy, atlas dimensions, floor/scale; **not proof of visual quality**.
- [ ] Run Godot native CI and get player's F6 verdict at 1280×720; reject any insufficiently legible equipment or flat/dark limbs.
- [ ] If quality approved, draw all 25 **distinct** frames per hero (75 total), strict 576×480 transparent atlases, independent native unit animation pack preview, native motion/GUT and player test before live rollout.
- [ ] Do not automatically replace live sprites or combat mechanics from a static screenshot candidate.

## HERO-C3 D388 player verdict — 2026-11-04

- [x] User's real F6 screenshot verifies D388 side-by-side **same-floor comparison and scale toggle** work.
- [x] Evaluate C3 48px pose samples: **NOT acceptable for production** (poor Knight armor/shield, Ranger bow and legs, Mage cloak and grip). Keep only as diagnostic art reference.
- [ ] Author **new original transparent 96px sprite stills** for each role, one consistent style/lighting and readable weapon/boots at native 1x. No enlargement of 48px cutouts or sheet mockup crops.
- [ ] Review three genuinely new stills on the real arena, then make all 25 original frames per role as three valid 576×480 atlases with safe fallback and native GUT / visual QA.
- [ ] No production hero sprite change until art works at real scale; no need for further QA scene positioning revisions.

## D388 SHIPPED — Same-floor C3 lookdev QA (2026-11-04)

- [x] Player native screenshot confirmed two different vertical placements (current heroes hovering above actual terrain).
- [x] [PR #54](https://github.com/zampolit73/Misdeal/pull/54) merged `3260d09f`: pair current/C3 hero on the same real stone floor, align contact footprints at y455, offer explicit ×3/×2 nearest-neighbor scale switch. Only QA scene changed.
- [x] [Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/41719054033): **148/148 GUT, 6792 assertions**, parse/smokes and routine captures (no D388-specific capture).
- [ ] Player local F6 inspection of D388 pair alignment, C3 readability and new scale toggle.
- [ ] Replace unusable 48px extracted samples with genuinely authored C3 transparent 96px art; 25 independently authored animation frames per hero only after visual signoff. Do not deploy the 48px placeholders in live Battle.

## D388 — Fix real screenshot defects of C3 QA preview (2026-11-04)

- [x] Inspect actual F6 screenshot: current fighters hover over walls and C3 appears tiny/washed out; D387 art review FAIL.
- [x] Change only standalone C3 QA layout to real floor-aligned side-by-side role pairs; toggle ×3 visual height vs ×2 source-size reference; never affect production sprites.
- [x] Add GUT assertions for common visible foot line, scale toggling and current art preservation.
- [ ] Run native Godot GUT and inspect real screenshot of D388 after PR merge; player F6 subjective review remains separate.
- [ ] Reject 48px extracted storyboards as final art and commission/author clean **original** full-scale 96px C3 sprites before 25-frame animation batch.

## D387 — C3 first playable-size isolated-pose review (2026-11-04)

- [x] Produce three **exploratory alpha-isolated C3 key poses** from selected storyboard; 144×48 strip of 3×48 cells, NOT final hand-authored sprite art.
- [x] Stage WebP in GitHub and add safe independent F6 scene comparing current heroes over real Firing Square artwork; unchanged production renderer.
- [x] Add GUT image decoder/alpha QA; source/Pillow checks pass, **native Godot F6/CI not verified**.
- [ ] F6 assess Knight legs/shield, Ranger bow/feet, Mage staff/grip; reject if dark details vanish.
- [ ] Produce new independent authored 96×96 key poses and complete 75 unique frames (25 per hero), not cropped/duplicated storyboard cells.
- [ ] Native CI/art screenshot review + human F6 approval before opt-in battle replacement with rollback.
- [D387 test guide](../../D387_HERO_C3_KEYPOSE_QA.md).

## HERO-C3 — Approved direction / production pending (2026-11-04)

- [x] User compared C1 and C3 combat concepts and chose **C3 — «Тёмный орден»** for all three player heroes.
- [x] Update [Hero Miniatures Design System](../../HERO_MINIATURES_DESIGN_SYSTEM.md) and design decision, clearly distinguishing concept image from actual transparent 25-frame sprite atlas.
- [ ] Produce clean standalone transparent C3 key pose for Knight/Ranger/Mage with original body proportions, visible separate boots, correct prop grip, **no environmental backplate or display pedestal**.
- [ ] Verify native 96px readability in actual Battle scene; original static Knight v4 and animated Ranger/Mage remain production baseline.
- [ ] Produce full 25 genuinely distinct frames per hero (three 576×480 atlases) in one batch, validate alpha/pivots/leg consistency, preview all states in Godot F6, and only then consider opt-in runtime replacement.
- [ ] Native CI/art screenshot review + explicit human F6 approval required; C3 generated storyboard sheets do not count as frame assets.

## D386 — Two-wave combat fairness and pacing (2026-11-03)

- [x] D385 wave-break UX received positive player feedback («все ок, давай продолжим»); does not imply a measured multi-party balance matrix.
- [ ] Review actual D382 Iron Wall and D383 Firing Square encounter rosters, authored wave spawn points and combat AI; define repeatable solo/duo/trio QA cases and intervention scenarios.
- [ ] Validate carried-over HP/deaths, tactical re-placement, enemy-first-target behavior, no special-order refresh and exactly one final reward through native Godot/GUT where possible.
- [ ] Tune **only** encounters with demonstrated pacing/fairness defects; compare player F6 feel before calling the two-wave experiment balanced.
- [ ] No new wave arena, global AI rewrite or Bone Warden XIII wave expansion without user approval.

## D385 — user screenshot-led intermission readability repair (2026-11-03)

- [x] Player F6 screenshot surfaced clipped left-edge `PlacementHint`, 2-row `OrderDescription` crossing DS3 lower frame and visually stacked trio on Firing Square.
- [x] [PR #53](https://github.com/zampolit73/Misdeal/pull/53) merged `37bfb48c`: move **only wave-break** direction hint to quiet safe upper-left arena sky; show **one row at a time** in existing DS3 command plaque (live first-target projection by default, order explanation on hovered tactic); separate only overlapping living heroes to ≥112 units on legal prep floor.
- [x] [Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/41693963970): **145/145 GUT and 6749 assertions**, native scene smokes and both real 1280×720 Firing Square captures. Final intermission screenshot visually inspected: warning readable on screen, command row fits, 3 miniatures distinguishable.
- [ ] User F6 local final review of screenshot fix for Firing Square and Iron Wall; no change to existing encounter rosters, visuals, HP or global wave scope.

## RELEASED D384 — Make between-wave positioning readable, no new arenas (2026-11-03)

- [x] [PR #51](https://github.com/zampolit73/Misdeal/pull/51) merged `76fb0a73`: update the already-approved DS3 lower order description during **wave intermissions only** with nearest-first-target estimates using authentic future enemy floor spawns. Show **left/right** on Firing Square and **archer/infantry** on Iron Wall; re-evaluate during hero dragging, preserve order hover and real tactic selection. No new UI/FX, enemies, waves or combat buffs.
- [x] Stop overlapping living hero miniatures after separate clamping into the narrow legal wave-intermission placement strip; keep healthy/dead state untouched and only move intersecting survivors.
- [x] [Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/41684975966): 144/144 GUT, 6732 asserts, native smokes and actual Firing Square screenshot captured after moving the three real heroes; image inspected for clean spacing and readable two-line label.
- [ ] User F6 acceptance: `scenes/dev/d383_firing_square_crossfire_playtest.tscn` and D382 Iron Wall, move heroes left/right, verify the predicted first targets switch and order hover remains clear. Fine-tune label only if too small. [Exact checks](../../D384_WAVE_TACTICAL_BRIEFING_QA.md).
- [ ] Keep all other fights single-wave and XIII unchanged. D383 native GUT is released but full human solo/duo/trio fairness matrix is still unmeasured.

## D383 — Shipped to main, awaiting F6 player feedback (2026-11-03)

- [x] User approved left/right crossfire on Firing Square, keeping five original foes across waves 3+2. [PR #50](https://github.com/zampolit73/Misdeal/pull/50) merged, `721ff1f9`.
- [x] Godot 4.7.2 CI PASS: 139/139 GUT, 6667 assertions, 2 real screenshot captures. [Evidence](https://github.com/zampolit73/Misdeal/actions/runs/41680950521).
- [ ] Play in Godot F6 via `scenes/dev/d383_firing_square_crossfire_playtest.tscn`; check left and right archers, reposition, solo/duo/trio, one final reward.
- [ ] Await F6 verdict before changes to another wave arena.

## PROPOSED D383 — Firing Square two-wave crossfire design (2026-11-03)

- [x] User requested designing a distinctive second selective wave arena after positively accepting D382 Iron Wall. Read live Firing Square EncounterData, existing 5 foes (1 Crypt Sentinel, 4 Bone Archers), actual walkable/deployment bounds and tactical orders.
- [x] [D383 concept proposal](../../D383_FIRING_SQUARE_WAVE_DESIGN.md) documented: **3 foes** (Sentinel + 2 Archers) in first right-side firing line; one intermission with telegraphed danger; remaining **2 Archers** on **left and right opposite horizontal flanks**, a real reversal of the front rather than D382's upper/lower counterattack. Same 5 foes, same one reward and persistent HP, no new sprites or UI.
- [ ] **Design approval pending.** Before implementing, confirm rear-left Archer on real floor (x~115, source y~385) and readable two-direction telegraph are wanted. Do not claim D383 shipped or alter Iron Wall.
- [ ] After approval implement data-driven per-encounter wave labels (D382 UI dialogue currently hardcodes Iron Wall), scoped F6 solo/duo/trio playtest, floor/facing/AI checks, native Godot GUT and PR CI, only then merge and request user F6 acceptance.

## ACCEPTED D382 — player confirms wave pilot works (2026-11-03)

- [x] D382 Iron Wall optional two waves shipped via PR #49, Godot 4.7.2 CI 133/133 GUT.
- [x] **User F6 feedback: «все ок»** — pilot accepted. No detailed quantified solo/duo/trio playtest metrics were reported.
- [ ] **Next design gate:** propose a *different* arena with a distinctive tactical reason to move surviving units (not simply more of the same Skeletons); agree on scope before expanding beyond Iron Wall. Maintain short single-wave battles elsewhere.
- [ ] Later tune balancing if real-play feedback reveals a solo/duo/trio outlier; preserve hero HP carryover, special-order single use, and one reward per card.

## RELEASED PILOT D382 — rare two-wave Iron Wall battle (2026-11-03)

- [x] User greenlit trying wave battles on selective arenas, with between-wave unit redeployment. Implement existing **Iron Wall** only as optional `EncounterData.second_wave_*` contract, no global change/no extra card.
- [x] Split two Crypt Sentinels into Wave I; Wave II upper Bone Archer plus lower Skeleton. After Wave I, only living heroes can drag to legal placement region and change **basic** order. One-use orders are not reissued; existing HP/deaths persist. One true victory/reward/Last Deal after the whole fight.
- [x] F6 actual production Battle picker: `scenes/dev/d382_iron_wall_wave_playtest.tscn` for solo/duo/trio, 2 authored enemy formations, battle→reward→table. Complete design and QA notes: [D382](../../D382_IRON_WALL_WAVES_PILOT.md).
- [x] [PR #49](https://github.com/zampolit73/Misdeal/pull/49) merged `6cf25e09`; [Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/41602412061): **133/133 real GUT, 6584 assertions**, import/parse, smokes, existing UI captures. Gameplay regression tests cover no premature victory, HP, reordering, second-wave spawn, single reward transition.
- [ ] **Required human F6**: 1, 2, 3 party members. Do waves make reposition valuable rather than obligatory busywork? Check time to finish, difficulty, HP carryover, one reward/Last Deal. **Do not roll waves out to other encounters yet.**
- [ ] If F6 approved, consider a second strategically distinct arena later, preserving fast ordinary fights and act XII+XIII. If not, revert Iron Wall's second-wave data only, no global engine rewrite.

## RELEASED D381 — Fate Spread screenshot layering pass (2026-11-03)

- [x] Reproduce user's 4/12 F5 card-circle screenshot. Root causes: 96%-opaque header over baked sample counters; independently defined real card positions/masks/thread; original bitmap misprints VI as V; new mini titles wrap below parchment; Roman V crowds IV.
- [x] Keep **approved** `fate_spread_exact.webp` unchanged; central I–XII geometry, correctly sized baked masking, corrected Roman V/VI, opaque compact header, single-line title fit on miniature DS3 cards while XIII keeps original multiline.
- [x] Add **real Godot capture** of 4- and 8-card Fate Spread scenes to Smart QA + new GUT regressions. [PR #48](https://github.com/zampolit73/Misdeal/pull/48) squash-merged `08ccde4d` after [Godot CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/41593955768): **128/128 GUT, 6529 assertions**, import/smokes/two rendered Fate Spread screenshots PASS.
- [ ] Player `git pull`, Godot F5 → press `R` at 4 and 8 resolved; confirm no baked ghost counters, V off IV title, VI printed once, card labels inside gold strip, hover/Close/Hold/XIII intact. [QA details](../../D381_FATE_SPREAD_QA.md).
- [ ] Keep A1M2 memory narrative visual acceptance open; after F5, resume game development with player feedback.

## RELEASED — Windows Git hygiene helper after A1M2 (2026-11-03)

- [x] Confirm user's A1M2 fast-forward succeeded, but local tracked GUT import and project settings modifications + untracked Godot .import/.uid remain; avoid destructive cleanup.
- [x] [PR #47](https://github.com/zampolit73/Misdeal/pull/47) merged `2844ec5309faf9207f00b312bfa707806eabe20b`: read-only audit and explicit backup-before-restore of tracked GUT .import only; Godot metadata tracking rules in AGENTS.md and [local guide](../../LOCAL_GIT_HYGIENE.md).
- [x] [Godot 4.7.2 native CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/41523136441): 124/124 GUT (6475 assertions), import, smoke, screenshots; no gameplay changes.
- [ ] User Windows PowerShell read-only audit / review exact project.godot and theme changes. Opt-in GUT import restore only after local inspection and backup; **do not ignore `*.uid` or blindly clean `*.import`**.
- [ ] A1M1/A1M2 live F5 narrative/readability acceptance still pending before further story or XIII expansion.

## RELEASED A1M2 — Castle Memory expansion (2026-11-03)

- [x] Player requested more linked Act I events. Implement three run-local first-source memories: hidden rations, southern army march, silenced witnesses, from independent successful decisions/battle wins; old A1M1 clues unchanged.
- [x] Bone Tax gold costs 20 with ration proof (25 normal); Last Camp healer costs 30 with march route (35 normal); one getter for UI/affordability/payment, no other choices or enemy/battle changes.
- [x] [PR #46](https://github.com/zampolit73/Misdeal/pull/46) merged `2c12e5cb`, [Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/41518216229): **124/124 GUT, 6475 assertions**, import, relevant scene smokes and screenshots.
- [ ] User F5: compare both new price outcomes and contextual prose; assess that Wizard comments remain restrained. [Details](../../A1M2_CASTLE_MEMORY_EXPANSION.md).
- [ ] Future deeper lore, XIII decisions and cross-run archive require separate design discussion.

## RELEASED A1M1 — Castle Memory story + mechanical pilot (2026-11-02)

- [x] Player selected direction C and authorized implementation. Previous unrelated tasks 1 and 3 treated as closed.
- [x] Implement per-run clues (deduplicated) and two independent order-conflict routes: Echo Crypt after Seal or costly listening, or successful Court of the Mute.
- [x] Conditional Blood Ledger Gold price 35 with evidence / 40 baseline using shared UI+transaction getter; Knight/Ranger/Mage text and low-priority Wizard replies.
- [x] No new cards/encounters/art/sound, no changes to rewards other than 5-gold Ledger cost, hero-party rules, two offers or I–XIII.
- [x] [PR #45](https://github.com/zampolit73/Misdeal/pull/45) squash-merged `503f21f6609fd57878f8a87d50feead1ea1e3ae2` after [Godot CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/41512223357), **103/103 GUT, 6314 assertions**, import/smokes/1280×720 screenshot capture.
- [ ] Player F5 story/UX review: see [A1M1 exact scenario checklist](../../A1M1_CASTLE_MEMORY_IMPLEMENTATION_QA.md), especially role observations, found-order proof, 35/40 Ledger card and no text overflow.
- [ ] If pilot is artistically successful, discuss additional cards or the XIII choice **separately**, without prematurely changing the canonical ending.

## D380 — polish Reward modifier fitting after mixed-party F5 review (2026-10-31)

- [x] Real F5 screenshot confirms D379 action and title improvements; identifies overflow on three-part Ranger Beast Trail modifier and prose near lower frame.
- [x] Keep exact DS3 art and full effect data; show two-line shorthand inside parchment, constrain prose inside ornament-safe area, mask stray background labels beneath CTAs.
- [x] Extend D315 native layout tests to Knight/Ranger/Mage plus exact two-person screenshot combination, and update real 1280×720 capture.
- [x] [PR #43](https://github.com/zampolit73/Misdeal/pull/43) squash-merged `9b7ee44`; [native Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/41194678163): import, 86/86 GUT, D315 real mixed-party checks, 1280×720 Reward screenshot.
- [ ] Local F5 acceptance: mixed Knight + Ranger + Ranger, legible modifiers including −15 HP, no text over bronze ornaments, visible buttons, selections unchanged.

## D379 — urgent Reward/upgrade screen visual repair (2026-10-31)

- [x] Inspect user's actual 1280×720 Godot screenshot and current Reward/DS3 code; root causes are dark reward title ink, hidden ChooseBars, narrow text wells and oversized header/footer.
- [x] Stage Reward-only geometry/contrast/CTA fix without repainting art, changing user-approved DS3 card frame or gameplay selection.
- [x] Add deterministic triple-Knight native layout assertions and a CI3 1280×720 screenshot key `reward-upgrade`.
- [x] [PR #42](https://github.com/zampolit73/Misdeal/pull/42) merged `304d866`: [Godot 4.7.2 native CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/41194050519), 86/86 GUT (6205 assertions), D315 native triple-Knight pass, real 1280×720 Reward screenshot.
- [ ] User F5 regression: all three Knight cards, readable text, unobstructed «ВЫБРАТЬ», correct click; also test one-card loot and a relic/wager reward.

## ACTIVE AFTER D377 (2026-10-31) — identify what the player actually hears

- [x] Code inspection: D374 already disables all environmental location-loop playback by default. Other distinct audio emitters remain active: TableAudio on UI, CombatAudio on Combat; local `git pull` cannot be verified from GitHub alone.
- [x] Ship F5 debug-only channel comparison and visible D377 build ID: [PR #40](https://github.com/zampolit73/Misdeal/pull/40) in main, [Godot native CI 86/86 PASS](https://github.com/zampolit73/Misdeal/actions/runs/41191238662). No unapproved new sound.
- [ ] `git pull`, F5, **Ctrl+Shift+M**; confirm D377 header; compare Original, UI only, Combat only, Ambience only and Silence in the SAME scene. Send which specific sound/channel is irritating; if D377 does not appear, inspect `git pull` and `git log -1 --oneline` before changing audio again.
- [ ] Only after source identification, propose focused adjustment for user approval in F5. Do not resurrect repetitive Castle/Courtyard/Ossuary WAVs.
- [ ] A1P3 real human full 12+XIII and separate RELEASE authored battle/animation matrix.

[Next-chat context](../../D378_NEW_CHAT_HANDOFF.md).

## ACTIVE AFTER D374 RELEASE — restore focus before redesign (2026-10-29)

- [x] Remove rejected location loops from ordinary F5 game: [PR #39](https://github.com/zampolit73/Misdeal/pull/39) **merged**, [Godot 4.7.2 CI 84/84 PASS](https://github.com/zampolit73/Misdeal/actions/runs/40854842019). Keep B Oak and D368 combat; F6 preserved for archive comparison.
- [ ] Local `git pull`, **F5 actual game**: cursed table, encounter, return and ossuary/boss. Confirm no ambient loop is heard and active card/combat cues are intact. The earlier Courtyard F6 partial approval does NOT supersede the in-game rejection.
- [ ] Only after confirming the quiet baseline, sketch **a few brief event-bound audio accents** in isolation and let user choose without affecting the game by default; no new endless recordings, white noise or unapproved soundtrack.
- [ ] A1P3 complete human 12+XIII Act I run and separate full authored RELEASE battle/animation matrix.

[Current handoff](../../D376_NEW_CHAT_HANDOFF.md).

## ACTIVE 2026-10-29 — D374 remove rejected location ambience from gameplay

- [x] User's in-game listening verdict: **all three D373 location loops distract and break atmosphere**; do not rely on earlier Courtyard booth preference or retune recordings blindly.
- [x] Implement a **silent-first production baseline**: default SoundDirector refuses location playback from table, battle or scene transitions, preserving B Oak and D368 discrete cues. F6 archived clips require explicit manual selection and auto-restore original runtime mode.
- [ ] Native Godot CI + PR merge and then user `git pull` and **F5** to check clear cursed-table/card sounds, natural combat focus and no repeating environmental audio.
- [ ] Redesign atmosphere **after confirming quiet baseline**, using 2–3 separately presented *short, contextual, meaningful* non-looping alternatives for explicit user selection; silence is acceptable. Do not ship ambient beds on speculation or add unrequested music.
- [ ] A1P3 human 12+XIII run and independent full RELEASE battle/animation matrix after approved audio direction.

[Sound-design correction](../../D374_SILENT_FIRST_AUDIO.md).

## ACTIVE AFTER D373 SHIPPED — human sound taste gate (2026-10-29)

- [x] Preserve user's **only partly accepted Courtyard** byte-for-byte; replace previously rejected Castle/Ossuary synthesis using properly credited recorded CC BY 3.0/CC0 Foley, [PR #38](https://github.com/zampolit73/Misdeal/pull/38) merged, [Godot 4.7.2 CI 81/81 PASS](https://github.com/zampolit73/Misdeal/actions/runs/40823152431).
- [ ] After `git pull` F6 `scenes/dev/d369_ambience_audition.tscn`, confirm **D373** title; listen full 16 seconds to Castle and Ossuary and compare to **unchanged Courtyard**. Record user ear verdict; do **not** claim acceptance based on native CI.
- [ ] If recorded door sounds too household-like or bone rattle too mechanical, source *different actual recorded material* rather than synthesizing noise; preserve CC attribution and Court.
- [ ] Once approved, F5 real table / courtyard battle / ossuary/boss and B Oak/D368 mix validation; still separately complete human A1P3 12+XIII and independent RELEASE battle/animation matrix.

[Latest handoff](../../D374_NEW_CHAT_HANDOFF.md).

## ACTIVE — D373 Castle/Ossuary real recorded Foley pilot (2026-10-29)

- [x] User ear feedback D372: **only Courtyard sounds more or less suitable**; do not modify that waveform. Licensed CC BY / CC0 recorded door, water drips and bone-like rattles sourced and normalized for Castle and Ossuary; exact source checksums + credit documentation.
- [ ] Finish D373 F6 preview version, provenance GUT, Godot CI, merge only after technical pass. Subjective realism/timbre still open; user full 16s F6 Castle + Ossuary versus unmodified Courtyard.
- [ ] Final ear approval, actual F5 mix, A1P3 human full Act I 12+XIII and independent RELEASE authored matrix.

[Provenance](../../D373_RECORDED_FOLEY_CREDITS.md).

## ACTIVE 2026-10-29 — D372 shipped; player acoustic review next

- [x] Replaced white-noise D371 ambience with three sparse 16-second event-led original synthetic location scenes; [D372 PR #37](https://github.com/zampolit73/Misdeal/pull/37) merged, [native Godot 4.7.2 CI SUCCESS 79/79](https://github.com/zampolit73/Misdeal/actions/runs/40769450969), import/parse/smokes/screenshots.
- [ ] User `git pull`, F6 `scenes/dev/d369_ambience_audition.tscn`. Confirm header **D372**; listen to full 16s for castle (wood, stone, iron), courtyard (wind gust and gate) and ossuary (bone click, drip), comparing against silence. **Is it identifiable atmosphere or still synthetic/noise?** Real ears required.
- [ ] If still artificial, prioritize properly licensed/recorded acoustic Foley; do not endlessly amplify noise or add music without approval. F5 live table / Firing Square / ossuary relative mix after F6.
- [ ] A1P3 actual 12+XIII full player run and separately dispatched full RELEASE authored battle/animation matrix.

[Current continuation](../../D373_NEW_CHAT_HANDOFF.md).

## ACTIVE — D372 replace noise with sparse sound events (2026-10-29)

- [x] After user confirmed "звук появился — но это просто белый шум", build 3 **non-continuous** original synthetic 16s candidate sound scenes with quiet spaces, identifiable creaks/gate/stone/bones/drips; D372 F6 cue descriptions and contrast GUT.
- [ ] **Godot 4.7.2 native CI before merge;** then F6 human full 16s ×3, verify isolated events rather than hiss. Player may reasonably reject still-synthetic timbre.
- [ ] After acoustic sign-off, F5 battle/table subjective check and A1P3 full human Act I 12+XIII and separate RELEASE matrix.

[D372 design](../../D372_SPATIAL_AUDIO_SCENES.md).

## ACTIVE AFTER D371 — verify local code and sound output (2026-10-29)

- [x] Reworked three synthetic 8s location ambiences to audible non-silent RMS and gave F6 scene a visibly distinct D371 version, two routed probe tones, live speaker/bus meter/player status. [PR #36](https://github.com/zampolit73/Misdeal/pull/36) merged, [native Godot 4.7.2 CI 78/78 PASS](https://github.com/zampolit73/Misdeal/actions/runs/40767000965).
- [ ] Player `git pull` in correct Misdeal repo. F6 `scenes/dev/d369_ambience_audition.tscn`: if large **D371** title is not there, confirm Git update/local working tree; if title is present, press **ТЕСТ 1 — MASTER**, then **ТЕСТ 2 — AMBIENCE**, and compare castle/courtyard/ossuary.
- [ ] Real F5 sound/mix acceptance pending. Preserve B Oak and D368 combat and avoid starting soundtrack/visual redesign until the audibility issue is understood.
- [ ] Independently full A1P3 12+XIII and RELEASE authored combat/animation matrix.

[New-chat handoff](../../D372_NEW_CHAT_HANDOFF.md).

## ACTIVE AFTER D370 — verify sound on actual device (2026-10-28)

- [x] Hotfix for D369 effectively inaudible environment, native PR [#35](https://github.com/zampolit73/Misdeal/pull/35) merged, [Godot 4.7.2 CI PASS 75/75](https://github.com/zampolit73/Misdeal/actions/runs/40732846429): -26 dB to -5 dB combined voice + bus attenuation; audible preview signal and auto-start.
- [ ] **User playback:** `git pull` and F6 `scenes/dev/d369_ambience_audition.tscn`; listen to automatically started castle, press **ПРОВЕРИТЬ ЗВУК**. If tone is inaudible, inspect device/master/Godot routing next. If tone audible but ambience not, revise the synth WAVs and mix from evidence.
- [ ] F5 normal table / outdoor fight / ossuary, compare to B Oak and D368 combat; confirm human listening, not only CI.
- [ ] A1P3 full human 12 Fate resolutions + XIII and independent RELEASE combat/animation matrix.

[Continuation](../../D371_NEW_CHAT_HANDOFF.md).

## ACTIVE AFTER D369 RELEASE — sound listening and full Act I QA (2026-10-28)

- [x] D369 muted castle / courtyard / ossuary synthetic loops and 1.6s real-context crossfades merged via [PR #34](https://github.com/zampolit73/Misdeal/pull/34); [native Godot CI 72/72 PASS](https://github.com/zampolit73/Misdeal/actions/runs/40711701797), binary WAV validation.
- [ ] **Human F6** `scenes/dev/d369_ambience_audition.tscn`: three roomtones, silence, smooth transitions and volume over full loop. **F5** table, open courtyard battle and ossuary/boss; listen for masking and artificial repetition.
- [ ] Human D368 battle foley and approved B Oak live-table mix recheck remains open; retune only from actual sound feedback.
- [ ] Independently perform full A1P3 F5 12 resolutions + XIII and the authored RELEASE combat/animation matrix (CI PR smoke does not satisfy these).
- [ ] No new soundtrack/music is approved or queued by default.

[Current continuation](../../D370_NEW_CHAT_HANDOFF.md). Earlier candidate entries are historical.

## ACTIVE 2026-10-28 — D369 atmospheric audio

- [x] D369 three short seamless synthesized roomtones (castle, courtyard, ossuary), venue-driven `SoundDirector` crossfade, F6 preview and regression tests staged on `feature/d369-subtle-ambient-spaces`.
- [ ] Native Godot 4.7.x CI and PR merge after PASS; do not call a prototype acoustically approved without real listening.
- [ ] Local `git pull`, F6 `scenes/dev/d369_ambience_audition.tscn`, F5 table / Firing Square / ossuary battle. Listen for loop seams, mix masking, ambient fatigue; keep table Oak B intact.
- [ ] Finish player D368 combat/ Oak live-table sound QA, A1P3 full 12+XIII run and standalone RELEASE battle/animation matrix.

[Full notes](../../D369_AMBIENCE_PILOT.md).

## ACTIVE 2026-10-28 — D368 merged, audio listening next

- [x] D368 8 synthesized battle SFX, priority-safe anti-machinegun bow mix, F6 audition, 5 GUT regressions; [PR #33](https://github.com/zampolit73/Misdeal/pull/33) and [native CI SUCCESS 65/65](https://github.com/zampolit73/Misdeal/actions/runs/40705404555).
- [ ] **Local ear QA:** `git pull`, F6 `scenes/dev/d368_combat_audio_audition.tscn`, then F5 Firing Square, Iron Wall and Last Bell; assess relative loudness and electronic artifacts. Oak B F5 mix acceptance also remains open.
- [ ] D369 understated castle/courtyard/ossuary ambience after ear check, no constant score.
- [ ] Full human 12+XIII A1P3 and independently dispatched RELEASE combat/animation matrix.

[Current handoff](../../D369_NEW_CHAT_HANDOFF.md). Older `candidate` headings below are historical.

## LATEST 2026-10-28 — D368 battle sound pilot

- [x] Implement eight dry synthesized combat WAV variants, shared archer throttle, priority-aware six-voice mix, fallbacks, audition scene and GUT regressions on `feature/d368-restrained-combat-foley`.
- [ ] **Verify native Godot CI**, merge only after PASS, then perform player **F6 D368 sample listening + F5** Firing Square / Iron Wall / Last Bell and real boss if reached.
- [ ] After real ear approval, D369 low castle/courtyard/ossuary ambience and optional crossfade; no mandatory score.
- [ ] A1P3 human 12+XIII full playthrough and independent RELEASE animation/battle matrix remain open.

[D368 package detail](../../D368_COMBAT_FOLEY.md). B — Oak already shipped, unchanged. D365 battle visual declutter remains locked.

## LATEST 2026-10-28 — Definitive Audio 1 handoff

[Current concise handoff](../../D368_NEW_CHAT_HANDOFF.md). **B — Oak already selected and live in main** via [PR #32](https://github.com/zampolit73/Misdeal/pull/32) `6d39c4e`, [CI success 60/60](https://github.com/zampolit73/Misdeal/actions/runs/40532236638). F5 live audio mix check pending. Next **D368** dry combat sound pilot then **D369** restrained ambient audio. Fate Spread untouched; D365 quiet-combat visual rule locked. Older notes below are historical.

## ACTIVE NEXT — D367B released; F5 ear check then D368 (2026-10-27)

- [x] User selected **B — Oak**.
- [x] D367B live table pack merged via [PR #32](https://github.com/zampolit73/Misdeal/pull/32), [Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40532236638) **60/60 GUT**; selected B WAV on deal + four tactile table cues, fallback, cooldown.
- [ ] Human local F5 listen and assess live volume/repetition of card deal, select, discard, wizard meddling and Fate milestones.
- [ ] D368 sparse layered combat foley, especially Iron Wall / Firing Square / Last Bell, with priorities/cooldowns and no D365 visual clutter.
- [ ] D369 restrained ambience; no constant score.
- [ ] A1P3 human I–XII+XIII and independent RELEASE animation/battle matrix.

[Implementation and check notes](../../D367B_OAK_TABLE_RELEASE.md). Earlier D367B pending-release entries are dated history.

## ACTIVE — D367B approved Oak sound and live table pack (2026-10-27)

- [x] User chose **B — Oak** after D367 F6 audition; choice is locked.
- [x] Build release **candidate**: exact approved B WAV on live deal, four separate oak/paper table cues with procedural fallback and UI anti-spam; add GUT and F6 labels.
- [ ] Verify Godot 4.7.x CI for D367B PR, merge only after green, then F5 live-table auditory acceptance.
- [ ] D368 sparse battle foley, then D369 subtle ambience (no always-on score).
- [ ] Independent A1P3 human 12+XIII, authored RELEASE combat/animation matrix.

Full current scope: [D367B_OAK_TABLE_RELEASE.md](../../D367B_OAK_TABLE_RELEASE.md). Earlier D367 A/B/C selection requests below are historical.

## ACTIVE NEXT STEP — D367 audio audition and sound-selection gate (2026-10-27)

- [x] GitHub Audio 1 D366 mixer and D367 A/B/C audition release; native Godot 4.7.2 CI 56/56 PASS in PR #31.
- [ ] User listens in F6 `scenes/dev/d367_audio_audition.tscn` and chooses A/B/C or requests more natural options; **no choice recorded yet**.
- [ ] Only after approval, implement live D367 full table SFX, then D368 battle sounds and D369 gentle ambience, preserving D365 visual quietness.
- [ ] Human F5 12+XIII and separate RELEASE battle/animation matrix remain unfinished.

Current full handoff: [D367_NEW_CHAT_HANDOFF.md](../../D367_NEW_CHAT_HANDOFF.md). Dated roadmap entries below are historical.

## D366–D369 — Audio 1 status after PR #31 (2026-10-27)

- [x] D366 sound buses UI/Combat/Ambience, SoundDirector mixer, existing voices routed with unchanged procedural content.
- [x] D367 **prototype only**: A/B/C original WAV samples and F6 scene, [CI](https://github.com/zampolit73/Misdeal/actions/runs/40527079810) **56/56 GUT PASS**; merged in `cd487890`.
- [ ] **User listen and select** audio direction after `git pull`, F6 `scenes/dev/d367_audio_audition.tscn`.
- [ ] After selection, make and wire actual table audio bank with procedural fallback, test quiet overlapping effects.
- [ ] D368 combat foley + D369 atmospheric layers and local audio mix listening test. No new music at this stage.
- [ ] Full player 12+XIII run and authored RELEASE animation/battle matrix still open.

## D366–D369 — Dark Forge Audio 1 (2026-10-27)

- [x] D366: native 3-group audio mixer UI/Combat/Ambience, redirect existing procedural TableAudio and CombatAudio, persistent silent ambience crossfade support.
- [x] D367 pilot: three actually importable WAV samples for a single card-deal cue, auditionable via F6 with a 3-channel gain test.
- [ ] PR native Godot 4.7.2 import/GUT smoke, merge and user audition `A / B / C` choice.
- [ ] D367 final after auditory approval: record/author chosen real tactile 4–5 table cues, then connect runtime with procedural fallback.
- [ ] D368 actual combat foley pack; design polyphony/cooldown; D369 three very low atmospheric environments and correct transition routing; validate F5.
- [ ] Separate A1P3 full human 12+XIII and RELEASE battle/animation matrix remain open.

## D365 — merged and CI verified (2026-10-27)

- [x] [PR #30](https://github.com/zampolit73/Misdeal/pull/30) merged `67d5c852`, [CI](https://github.com/zampolit73/Misdeal/actions/runs/40523091071) SUCCESS (51/51 GUT and D291 real Battle native smoke).
- [x] Remove mouse-hover target overlays and ranger/bone-archer long streaks; keep explicit optional pre-fight `ЦЕЛИ` toggle, typed damage and positive-heal links.
- [ ] Human F5: confirm cleaner cursor/archers in Iron Wall/Firing Square, plus genuine bellkeeper heals in Last Bell.
- [ ] Complete separate A1P3 human 12+XIII and authored RELEASE battle/animation matrix.

## D365 — focus on quiet combat readability (2026-10-27)

- [x] Respect user feedback: no hover-drawn targeting arrows/rings, no full-width ranger/archer shot traces; retain explicit pre-fight target toggle, damage indicators and heal connections.
- [x] Replace outdated two hover-only regression tests with D365 opt-in-preview tests.
- [ ] Verify native Godot 4.7.2 CI and merge correction PR into main.
- [ ] User `git pull`, F5: move cursor over fighting actors (no arrows appear), four archers in `firing_square` (no long shot lines), and check heal/HP readability unaffected.
- [ ] Independent A1P3 full F5 12+XIII and standalone RELEASE animation matrix still open.

## D362–D364 — released; visual playtest pending (2026-10-27)

- [x] PR #29 merged to main `00294879`, [Godot CI](https://github.com/zampolit73/Misdeal/actions/runs/40516027761) **SUCCESS** (51/51 GUT; native Battle D291 smoke PASS).
- [x] D362 live hover real target; D363 ally/enemy received damage + straight ranged trace; D364 positive-heal link/ring.
- [ ] **Human F5**: Iron Wall targets, Last Bell double bellkeeper healing, Firing Square simultaneous archer effects and scene transitions, inspect at 1280×720.
- [ ] Separate `release` authored battle/animation matrix and the full A1P3 12+XIII human run still open.

## D362–D364 — combat readability (pilot 2026-10-27)

- [x] Scoped implementation: hovered current enemy target during prep/live combat, clear ally-vs-enemy damage numbers and straight shot accent, real support healing connector.
- [x] Add 2 GUT regression cases for hover-only / live-target lookup.
- [ ] Godot PR CI checks and main merge.
- [ ] Human F5 verify Iron Wall, Last Bell, Firing Square; verify Battle→Reward→Table with leg/floor and no visual clutter. See `docs/D362_D364_COMBAT_READABILITY.md`.
- [ ] Human A1P3 full first-act 12+XIII and standalone RELEASE matrix still pending.

## D361 — released card-art readiness audit; experiential gate open (2026-10-27)

- [x] [PR #28](https://github.com/zampolit73/Misdeal/pull/28) merged `6c61fa2`; [Godot CI](https://github.com/zampolit73/Misdeal/actions/runs/40508157201) SUCCESS: 49/49 GUT, all 40 card/boss images and targets valid.
- [x] 29 specific user-approved card illustrations remain D315-protected; previous gameplay and DS3 unchanged.
- [ ] Human F6 gallery review and complete F5 Knight 12+XIII real playtest through RunEnd.
- [ ] Standalone `release` workflow_dispatch authored Battle/animation matrix remains unrun in D361.
- [ ] Fix reproducible P0/P1 playtest problems before starting A1P4 pacing changes. See `docs/D361_ACT1_FINAL_QA.md`.

## D361 — Act I readiness (2026-10-27)

- [x] PR #28: cover **all 39 dealt cards + XIII** in a GUT catalog/target integrity test; initial official Godot 4.7.2 CI **49/49 tests PASS**, 40/40 art/target records pass.
- [x] D356–D360 final approved art in main; D315 protects 29 exact images.
- [ ] Final PR #28 post-documentation CI and merge to main.
- [ ] Separate manual RELEASE workflow (battle/animation matrix): not yet observed.
- [ ] Human F6 gallery visual review, then **F5 Knight** full I–XII + XIII through RunEnd, real combat and reward choices, report friction points.
- [ ] If practical, separate real defeat / one Last Deal and organic duo/trio recruitment runs. See [D361_ACT1_FINAL_QA.md](../../D361_ACT1_FINAL_QA.md).


## D360 — FINISHED approved card-art passes (2026-10-27)

- [x] D360 exact approved final released to main, PR #27 and Godot native CI PASS.
- [x] D315 29 locked art images, older art preserved, DS3 and mechanics unaffected.
- [ ] Human local F6 gallery review of D360.
- [ ] Full Act1 final visual audit and A1P3 F5 12+XIII human playtest.
- [ ] Standalone authored RELEASE battle/animation matrix not yet executed.

## D360 — final planned card-art pass (2026-10-27)

- [x] Approve option #3, skeletal corpses under fire and final straight-arrow correction.
- [x] Install the exact 448×274 WebP as `firing_square` runtime art and protect it in D315 (29 approved total).
- [x] Update project provenance and handoff in GitHub PR #27.
- [ ] Native Godot CI import/GUT/D289/D315/D316/screenshots PASS before merge.
- [ ] After merge, local `git pull`, F6 `scenes/dev/d315_card_ds3_gallery.tscn` and inspect `РАССТРЕЛЬНАЯ ПЛОЩАДЬ`.
- [ ] Full A1P3 F5 12 resolutions + XIII and final visual consistency audit, including RELEASE matrix as separate gate.

## D359 — VERIFIED: «Последний звон» released to main (2026-10-27)

- [x] User-approved FINAL third D359 Last Bell illustration (two skeletal bellkeepers, central bronze bell, two skeletal sword raiders) was released in [PR #26](https://github.com/zampolit73/Misdeal/pull/26), squash merged `ee0982a98d022779f233f8572ba7f2f875feeb1b` after [real Godot 4.7.2 Actions run 40455007006](https://github.com/zampolit73/Misdeal/actions/runs/40455007006) **SUCCESS** (project import/GDScript, GUT, D289/D315/D316, real scene screenshots and artifact upload). Runtime 448×274 WebP `assets/pixel/card_unification_v1/run/last_bell_d359_approved_option3.webp` verified present on `main`, Git blob `801c513160358a23e9ecce101eee41c8a387f281`, SHA256 `d8ceeaf98209dc097ee8f291b44c81702091f5fb0b2bd54d16291766ed254bc1`. Exact original SHA256 `584ada89fe9f9c280ed6dd1ba0bb921ecda4d04f1f2f002271bc8bef3ef0c9ea`. D315 protects 28 individually selected paintings. No gameplay / DS3 / preceding art changed. Full RELEASE battle-animation matrix NOT run; A1P3 F5 human 12+XIII playtest remains outstanding. User: `git pull`, F6 `scenes/dev/d315_card_ds3_gallery.tscn`, check «ПОСЛЕДНИЙ ЗВОН». Next D360 `firing_square` options-first.
- [ ] User F6 review; D360 art options; A1P3 F5 local run.

## D359 — Last Bell final art release gates (2026-10-27)

- [x] Third option polished and approved by user; preserved exact original and WebP hashes.
- [x] `last_bell` runtime override and D315 28th approved-art guard created; all prior art unchanged.
- [ ] Native Godot 4.7.2 CI, GUT, D289/D315/D316, screenshots green; only then merge PR.
- [ ] Player `git pull`, F6 `scenes/dev/d315_card_ds3_gallery.tscn` inspect «ПОСЛЕДНИЙ ЗВОН».
- [ ] D360 «Расстрельная площадь» options-first, then A1P3 F5 run 12+XIII.

## D358 — RELEASE VERIFIED (2026-10-27)

- [x] PR #25 merged with native Godot CI PASS, D315 now guards 27 selected illustrations.
- [x] Exact user-approved third Iron Wall painting confirmed in main; no gameplay changes.
- [ ] Local F6 user check; D359 Last Bell, D360 Firing Square; full A1P3 F5 12+XIII manual playtest.

## D358 — Iron Wall release gates (2026-10-27)

- [x] User-selected final third standalone verified SHA256 `c29623adbe26853c81bd59191cbda467e33e6ca809bb52e3b9eda39a3bf39a71`.
- [x] Upload binary WebP SHA256 `2d5ece6be4f3c4e4e695ea91899ce92aa6fd83f9d5b5ecd2a749ead91f2e3d99`, map only `iron_wall`, preserve legacy fallback.
- [x] Extend D315 to 27 locked art assets and update handoff/project docs.
- [ ] Native Godot CI green before merge; local F6 gallery review after merge.
- [ ] D359 Last Bell, D360 Firing Square, A1P3 full F5 12+XIII human run.

## D357 — Released and verified (2026-10-27)

- [x] [PR #24](https://github.com/zampolit73/Misdeal/pull/24) merged `578502b2` after [Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40398849776): GUT, D289/D315/D316, screenshot captures.
- [x] Exact standalone user-chosen third Ossuary Gate painting live and guarded as the 26th approved artwork.
- [ ] User local `git pull`, F6 gallery, check «ВРАТА ОССУАРИЯ».
- [ ] D358 «Железная стена», then «Последний звон», «Расстрельная площадь» (3 remaining visual passes); full A1P3 F5 12+XIII playtest outstanding.

## D357 — remaining release gates (2026-10-27)

- [x] Approved final user-selected THIRD standalone artwork identified by source SHA256.
- [x] Exact binary WebP uploaded and mapped as only ossuary_gate card art override.
- [x] Added new D315 26th SHA/WebP/decode/runtime-pixel guard; previously selected paintings unchanged.
- [ ] Native PR Godot 4.7.x CI: GUT, D289/D315/D316, screenshots/evidence; green required before merge.
- [ ] Player `git pull`, local F6 gallery visual check «ВРАТА ОССУАРИЯ»; full A1P3 F5 Act1 12+XIII run remains pending.
- [ ] D358 «Железная стена» → «Последний звон» → «Расстрельная площадь» (three remaining artist reviews).

## D356 — VERIFIED completed (2026-10-26)

- [x] D356 «КАРТА БЕЗ ЛИЦА» user-selected option #5 (round Misdeal Fate Spread with one blank black card) merged in [PR #23](https://github.com/zampolit73/Misdeal/pull/23), squash commit d9727dcc6ecf5b360f25cd926f2e6ee921842c16, after [native Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/40338354135). Verified actual WebP present in main: assets/pixel/card_unification_v1/run/faceless_card_d356_approved_option5.webp, Git blob 9bf6b31e3cd315ad1d27e1001adbb4770ab9bf36, exact SHA256 7f811babefa69692614db472be8233ec70112551324e7774600b74bdc47f925c. CI steps PASS: Godot import/GDScript, GUT, D289/D315/D316 smoke, real screenshot captures, evidence upload. D315 now guards 25 selected illustrations. No gameplay, DS3 or prior imagery modified. Player: git pull, F6 scenes/dev/d315_card_ds3_gallery.tscn and inspect «КАРТА БЕЗ ЛИЦА». Next D357 «Врата оссуария», ART OPTIONS FIRST with guard + bell keeper + archer + thrall; prior doorway-only triptych rejected. Full A1P3 F5 12+XIII local human run still outstanding.
- [ ] D357 Ossuary Gate image options first; further three visual passes; full A1P3 F5 12+XIII playtest.

## D356 — Art integration gates (2026-10-26)

- [x] User chose option #5 on the real round Misdeal table.
- [x] Exact WebP uploaded and runtime map selected, legacy .tres fallback preserved.
- [x] D315 expanded to 25 exact approved images with hash/size/decoded-pixel tests.
- [x] Project documentation and handoff updated.
- [ ] Native Godot 4.7.2 PR CI PASS (GUT, D289, D315, D316, screenshots) REQUIRED before merge.
- [ ] User F6 review after merge and A1P3 F5 12+XIII full run.
- [ ] D357 Ossuary Gate next, three more current-style art passes after it.

## D355 — VERIFIED released (2026-10-26)

- [x] [PR #22](https://github.com/zampolit73/Misdeal/pull/22) squash-merged to main `0304f634` after [native Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40325370134); GUT and D289/D315/D316 and real screenshot artifact upload green.
- [x] User-approved third Death Wager scene is live and D315-protected as the 24th native-file approved illustration; earlier cards and gameplay preserved.
- [ ] Local F6 «СТАВКА НА СМЕРТЬ» user review; A1P3 full F5 12+XIII playtest.
- [ ] D356 next art, 2–3 actual alternatives before replacement.

## D355 — Death Wager art release gates (2026-10-26)

- [x] User chose third final standalone after comparing new DS3-aligned ossuary illustrations.

- [x] Exact WebP 4ee5865a55d8dc0ebc35eb49b6572901dbeec24cf1878efbcf199a4add85ba7b uploaded as binary GitHub blob; card override and strict D315 24th approved asset guard.

- [x] Preserve `.tres` fallback, encounter, special reward, previous art and design system.

- [ ] Verify Godot native PR CI and merge only after PASS; then local F6 visual inspection.

- [ ] A1P3 full F5 manual I–XII + XIII playtest; D356 options-first.

## D354 — VERIFIED released to main (2026-10-26)

- [x] [PR #21](https://github.com/zampolit73/Misdeal/pull/21) squash-merged `631e16a142b863e19e4be82a37aa284119c8470d` after [native Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40315124428) on head `0ba96e9da94995d6efa27a48aab5827a0c713314`: **48/48 GUT**, D289 Table, **D315 Gallery including exact user-approved 23rd `grave_bell` image**, D316 Card Surfaces and authentic 1280×720 Table/Gallery screenshot captures, evidence uploaded. Live WebP `assets/pixel/card_unification_v1/run/grave_bell_d354_approved_tower.webp` SHA256 `9eb40f8db8cb734a1283a90fc746d1b4d358f28ab27824394d803cb3a1c9cbef`. User-chosen standalone #2 (skeletal ringer pulling rope of giant cracked hanging bell); no change to Grave Bell fight/healing, DS3 or other locked paintings.
- [ ] User local F6 artistic review «МОГИЛЬНЫЙ ЗВОН»; A1P3 normal F5 I–XII+XIII full human run.
- [ ] D355: next unapproved card, 2–3 independently rendered options before implementation.

## D354 — Grave Bell visual gates (2026-10-26)

- [x] Approved second cracked-bell tower scene and captured precise original hash.
- [x] Save original approved 448×274 WebP in GitHub and map grave_bell without changing old Resource.
- [x] D315 strict SHA/size/WebP/pixel protection, now 23 illustrations.
- [x] Update state, registry, decision, changelog and handoff.
- [ ] Real native Godot CI PASS required before PR merge; local F6 gallery acceptance separate.
- [ ] A1P3 full F5 12+XIII run still open; D355 next card art options-first.

## D353 — VERIFIED shipped (2026-10-26)

- [x] [PR #20](https://github.com/zampolit73/Misdeal/pull/20) merged `3144899a` after [native Godot CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40239294144): GUT 48/48, D289/D315/D316, native screenshot capture and artifact upload.
- [x] User-locked Crypt Guard option 2 WebP displayed in card catalog and protected as approved scene #22.
- [ ] User F6 review «СТРАЖ СКЛЕПА»; A1P3 human F5 full Fate Spread I–XII + XIII playthrough.
- [ ] D354 next unapproved art, offer real render choices before installing.

## D353 — Crypt Guard visual release gates (2026-10-26)

- [x] User picked second composition and approved standalone armoured crypt elite with exactly two bone thralls.
- [x] Export locked 448×274 WebP, connect live `RUN_CARDS["crypt_guard"]` with old atlas fallback unchanged.
- [x] Extend D315 artwork regression to 22 scenes with D353 SHA/decode/size/catalog pixel guard.
- [x] Record decision, registry, state, changelog and new-chat handoff.
- [ ] Observe actual PR native Godot 4.7.x CI; merge only after PASS (48 GUT, D289/D315/D316 plus screenshot capture).
- [ ] Local user F6 check «СТРАЖ СКЛЕПА»; full A1P3 F5 12+XIII human run remains open.
- [ ] D354 next unapproved card art options-first.

## D352 — Verified main release (2026-10-26)

- [x] https://github.com/zampolit73/Misdeal/pull/19 merged `a5290fa` after [Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40237209321): 48/48 GUT, D289/D315/D316 native PASS, 2 authentic screenshots.
- [x] Exact revised hooded/no-crown Wizard Tithe artwork installed as 21st D315-guarded scene, with legacy fallback and gameplay preserved.
- [ ] User F6 visual review of «ДЕСЯТИНА ВОЛШЕБНИКА»; A1P3 human F5 12+XIII full playthrough.
- [ ] D353 next scene, options-first and no autonomous replacement of approved art.

## D352 — Wizard Tithe final approved artwork (2026-10-26)

- [x] User selected option #2 «Алтарь десятины» and approved final revised render with the wizard's crown REMOVED.
- [x] Original approval preserved, WebP 448×274 uploaded as binary; `RUN_CARDS["wizard_tithe"]` uses it and retains previous fallback.
- [x] D315 regression extended to 21 accepted scenes with exact D352 SHA256/decode/dimensions/catalog pixel guard.
- [ ] Review real Godot 4.7.x PR CI before merging; local F6 inspect «ДЕСЯТИНА ВОЛШЕБНИКА» after `git pull`.
- [ ] A1P3 full 12+XIII normal F5 human playthrough still needed; next D353 art options only after D352 verified.

## D351 — VERIFIED release (2026-10-26)

- [x] [PR #18](https://github.com/zampolit73/Misdeal/pull/18) merged `968fd0f` after [native Godot 4.7.2 CI green](https://github.com/zampolit73/Misdeal/actions/runs/40234667983): 48/48 GUT, D289/D315/D316 native smokes, screenshot steps PASS.
- [x] Binary approved `bone_tax` image guarded as 20th scene; original fallback, events and older art untouched.
- [ ] User F6 gallery art check, A1P3 human F5 12+XIII full playtest.
- [ ] D352 next card unapproved artwork options-first.

## D351 — Bone Tax portcullis artwork (2026-10-26)

- [x] User selected option 1; preserve subsequent single standalone skeleton tollkeeper scene.
- [x] Commit binary 448×274 WebP directly to GitHub with native `RUN_CARDS["bone_tax"]` mapping, keep previous fallback.
- [x] Add 20th exact approved card image SHA256/WebP decode/dimensions/catalog pixel equality to D315.
- [x] Record visual lock, design state, changelog and handoff.
- [ ] Verify actual post-D351 Godot 4.7.x CI before merge; do not infer results from D350.
- [ ] User F6 gallery review of «КОСТЯНАЯ ПОШЛИНА» and A1P3 full F5 12+XIII human playtest.
- [ ] D352 next unapproved card image, 2–3 actual rendered choices before integration.

## D350 — VERIFIED release (2026-10-26)

- [x] [PR #17](https://github.com/zampolit73/Misdeal/pull/17) merged to main as `fa03cbf` after [real Godot 4.7.2 native CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40232179481): 48/48 GUT, D289/D315/D316 smokes, 2 actual native screenshots.
- [x] Approved `debtor_bones` WebP embedded as exact UTF-8 Base64 (no user transfers) and visible through production CardArtCatalog.
- [ ] User F6 review of «КОСТИ ДОЛЖНИКА»; independent full F5 12+XIII human playtest.
- [ ] D351 artistic choices first; no autonomous repaint of locked art.

## D350 — Debtor Bones approved scene (2026-10-26)

- [x] User selected #3 skeletal hand / three bone dice and approved standalone image.
- [x] Export 448×274 WebP and publish losslessly encoded exact bytes to repository in `.webp.b64`.
- [x] Wire live `debtor_bones` through existing card catalog, without changing event or card Resource.
- [x] Extend native D315 regression to 19 approved individual images (D350 exact raw SHA/decode/size/catalog pixel equality).
- [ ] Verify real Godot 4.7.2 PR CI result before merging and claiming success.
- [ ] User F6 gallery check of «КОСТИ ДОЛЖНИКА»; full A1P3 human F5 12+XIII playtest remains pending.
- [ ] D351 — next unapproved art, options first.

## D349 — verified native release and follow-up (2026-10-25)

- [x] [PR #16](https://github.com/zampolit73/Misdeal/pull/16) merged `c227621` to `main` after [Godot 4.7.2 PR CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40227525071): GUT 48/48, D289/D315/D316 native smokes, 2 actual 1280×720 screenshots.
- [ ] User F6 gallery visual review «СЛОМАННАЯ КОРОНА»; separate A1P3 human F5 12+XIII playtest.

## D349 — Broken Crown approved artwork (2026-10-25)

- [x] User selected third composition and approved standalone clean shattered-crown painting.
- [x] Upload 448×274 WebP, wire `RUN_CARDS["broken_crown"]` and keep original atlas fallback and `.tres` unchanged.
- [x] Update D315 18-art exact SHA/decode/dimensions/catalog pixels smoke test; preserve earlier assets/DS3/game mechanics.
- [ ] Independently verify PR-head native Godot 4.7.x CI before merge; user F6 inspect «СЛОМАННАЯ КОРОНА».
- [ ] A1P3 full normal-game human F5 12+XIII playtest still required.
- [ ] D350 next illustration — only after new 2–3 actual art choices.

## D348 — CI result and merge (2026-10-25)

- [x] Official PR #15 native Godot 4.7.2 CI **PASS** — GUT 48/48, D289/D315/D316 smokes, 2 original Godot screenshots; merged `69e8f3e`.
- [ ] User F6 «КУЗНИЦА ПРОКЛЯТИЙ» visual check and A1P3 F5 full playable act remain pending.

## D348 — Curse Forge artwork (2026-10-25)

- [x] User-approved exact half-human/half-skeleton smith original preserved (not subsequent art).
- [x] Export native 448×274 WebP; attach as live curse_forge run-card painting with original event fallback.
- [x] Add seventeenth scene to D315 exact SHA/decode/dimensions/catalog-pixel checks.
- [ ] Independently verify new Godot 4.7.x PR native CI.
- [ ] User F6 gallery review of «КУЗНИЦА ПРОКЛЯТИЙ»; actual A1P3 F5 12+XIII first-act playtest pending.

## D347 — Last Camp approved artwork integration (2026-10-25)

- [x] User selected option #3 «Последний свидетель» and approved full clean veteran/fire composition.
- [x] Upload exact 448×274 WebP at `assets/pixel/card_unification_v1/run/last_camp_d347_approved_last_witness.webp` SHA256 `8a0be7170685a0db870c8f6bbaaf64675efed21413e4e3ec3950eed0a8f16243`.
- [x] Map `RUN_CARDS["last_camp"]` to approved runtime image while keeping older `EVENTS` fallback and card Resource.
- [x] Expand D315 to 16 approved illustrations, with exact hash, WebP decode, dimensions and visible catalog pixel equality.
- [x] Preserve approved D346 bridge, earlier images, DS3 and all gameplay rules.
- [x] Actual [Godot 4.7.2 native PR #14 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40194579988): 48/48 GUT, D289/D315/D316 smokes and 2 real Godot screenshots; merged to `main` as `85ffbda`.
- [ ] User F6 gallery review of «ПОСЛЕДНИЙ ПРИВАЛ» and separate A1P3 normal-game F5 12+XIII run.
- [ ] D348: select next unapproved event; show 2–3 actual different artworks before replacement.

## D346 — Rattling Bridge approved third image, seamless castle wall (2026-10-25)

- [x] Publish user-approved **last** art `a_dark_atmospheric_high_detail_gothic_fantasy_sc.png`, not previous versions showing distant second bridge or separate towers.
- [x] Crop minimally only x4..1603 and export original scene at DS3-native 448×274 WebP Q86, no repaint.
- [x] Add live `RUN_CARDS["rattling_bridge"]` override, retaining existing event fallback and all earlier visual approvals.
- [x] Guard D315 exact SHA/decode/size/selected texture; 15 approved individual images.
- [x] Sync registry, decisions, state, changelog and new-chat handoff without reverting A1P3.
- [ ] Confirm actual Godot D315 native job on post-D346 commit, not inferred from earlier green A1P3 CI.
- [ ] User local `git pull` and F6 card-gallery visual check.
- [ ] Real user A1P3 full F5 12+XIII playtest remains outstanding.
- [ ] D347: next as-yet-unapproved card: inspect resource, show 2–3 unique real rendered artworks, choose one before any replacement.

## A1P3 — Live first-act screen handoffs and player playtest (2026-10-23)

- [x] Inspect real Table → ActChoice → Battle → Reward → RunEnd scripts and A1P2 state routes, including defeat/Last Deal and companion recruitment.
- [x] Add **five real Godot GUT scene-handoff tests** (event resolution/next deal, selected-encounter battle victory and tier-major upgrade/loot, XII→XIII→RunEnd, defeat→Last Deal refusal→RunEnd, chained-prisoner recruitment/scar). Combat outcomes are injected at production Battle result handlers; this is NOT a win-rate/balance test.
- [x] Use first failing native PR run to diagnose 11 existing opposing-anchor/size warnings from Battle DS3 relief decorations; remove redundant explicit size writes rather than hiding Godot warnings. Preserve approved painted assets and live controls.
- [x] Verify [A1P3 PR #13](https://github.com/zampolit73/Misdeal/pull/13) on its final head: [48/48 native GUT PASS, 5,860 assertions and eight Godot smoke tests PASS](https://github.com/zampolit73/Misdeal/actions/runs/39964999071); merged to `main` as `f30e008`. (No new visual capture on this FAST CI run.)
- [ ] **Real human F5 12+XIII playthrough** as Knight, plus defeat/Last Deal and optional companion duo/trio when organically available; [local playtest checklist](../../A1P3_LOCAL_PLAYTEST.md). Get specific evidence on reward clarity, event choice consequences, encounter rhythm, boss phase/ending. Do not mark this as completed by automated tests.

## A1P2 — Act I 12+XIII progression audit and mandatory combat integrity (2026-10-23)

- [x] Audit 36 seeded 12+XIII **structural RunState routes** (12 solo, 12 duo, 12 trio) over 432 card decisions, with correct live resources and selected-encounter bindings.
- [x] Record real offered/selected type distribution: 177 combats, 255 events, 201 mixed-type pairs, 177 adjacent same-type pairs, 108 mandatory combat windows.
- [x] Prove old Fate Hold bypass with red native test, then fix the exception: defer held noncombat by one offer only when return collides with mandatory combat; clarify Hold tooltip.
- [x] Confirm normal Fate Hold two-deal timing unchanged, and observe [43/43 native GUT PASS + all selected native/visual CI](https://github.com/zampolit73/Misdeal/actions/runs/39960631781).
- [x] Merge [PR #12](https://github.com/zampolit73/Misdeal/pull/12) to `main` as `c4501ee`.
- [ ] Separately perform 1–3 **actual user-played runs**, evaluating encounter rhythm, event/reward decisions, real battle outcomes and boss difficulty. The 36 structural simulations are *not* a real-playthrough verdict.
- [ ] Review 44.7% adjacent same-type sequences *as a possible pacing lead*, not a confirmed balance defect. Do not redesign deck without data and approval.

## A1P1 — First-act pacing: Wizard acknowledges rejected cards (2026-10-23)

- [x] Review actual tabletop/card flow and existing deterministic 48-run F6 simulation; confirm original 12+boss, tier offers and locked original art preserved.
- [x] Make three different short Wizard reactions after 3/7/11 resolved cards using genuinely rejected Fate Spread history; no hidden consequence or extra action.
- [x] Add 8 GUT regression cases, including a real 3-card deal lifecycle, and verify [40/40 Godot GUT PASS](https://github.com/zampolit73/Misdeal/actions/runs/39957116934).
- [x] Merge [PR #11](https://github.com/zampolit73/Misdeal/pull/11) `63e6d7d`.
- [ ] Play through Act I as a player to assess encounter repetition, reward clarity and narrative cadence; automated GUT/native smoke is not subjective pacing validation.
- [ ] Investigate separately the nonfatal import message concerning `assets/concepts/approved_battle_direction.jpg`; do not change approved live artwork based only on a CI import warning.

## GUT3 — Deeper core combat regressions SHIPPED (2026-10-23)

- [x] Add 6 authentic target-priority cases: Assault, Hunt melee/ranged, wounded support, Formation, dead-target filtering.
- [x] Add 5 original Bone Warden enrage cases: boundary, single application, lethal hit, non-boss exclusion.
- [x] Add 5 Last Rite / Pallbearer revival cases including once-per-encounter and priest-death cancellation.
- [x] Verify [Godot 4.7.2 32/32 GUT tests, 110 asserts PASS](https://github.com/zampolit73/Misdeal/actions/runs/39955690331), existing core smoke PASS.
- [x] Merge [PR #10](https://github.com/zampolit73/Misdeal/pull/10) as `394b0d9`; no gameplay or art changes.
- [ ] Optional later only: improve encounter integration and actual first-act playthrough coverage; don't expand test framework instead of playable vertical slice.

## GUT2 — restore Windows editor Run All (2026-10-23)

- [x] Find discrepancy between `.gutconfig.json` CLI and GUT's private `user://gut_temp_directory/gut_editor_config.json` editor settings.
- [x] Seed only missing editor test directories from the project file; preserve personal GUT directory preferences.
- [x] Add 3 dedicated GUT bootstrap regression cases (16 total) and verify [real Godot 4.7.2 native CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/39954278962).
- [x] Merge [PR #9](https://github.com/zampolit73/Misdeal/pull/9) `6320585`; no gameplay changes.
- [x] Confirm **actual local Windows Godot 4.7.2 GUT Run All success** from user screenshot: 3 scripts, 16/16 passing, 60 assertions in 0.267s.

## GUT1 — MIT GUT 9.7.1 implementation COMPLETE (2026-10-23)

- [x] Install pinned official `addons/gut` GUT 9.7.1 for Godot 4.7.x, enable editor plugin and preserve license.
- [x] Add first 13 real unit tests and 51 assertions for Knight combat + party difficulty/recruitment invariants; isolate spawned combat VFX.
- [x] Extend **existing** smart PR CI, fail if GUT discovers no tests; keep separate smoke/visual coverage.
- [x] [PR #8](https://github.com/zampolit73/Misdeal/pull/8) merged as `7290f35` after [final Godot 4.7.2 run 39952061209 **PASS**](https://github.com/zampolit73/Misdeal/actions/runs/39952061209), 13/13 GUT.
- [ ] Later optional coverage: target prioritization, boss enrage, resurrection, encounter-local effects; prioritize vertical-slice gameplay over CI expansion.

## OPT1 + OPT4 — QA workflow simplification and in-editor QA Hub (2026-10-23)

- [x] Upgrade the **existing** required PR Action with docs-only, impact-aware FAST, affected-scene VISUAL, and manual RELEASE modes instead of adding another mandatory Action.
- [x] Add 8 pure-Python conservative impact selector tests; unknown changes fall back to full native suite.
- [x] Render current Godot scenes to actual 1280×720 PNG evidence; reuse existing CI3 screenshot helper, add QA Hub capture.
- [x] Add a categorized **F6 QA Hub** linking original game, card gallery, arena/battle launchers, animation previews and UI; preserve original main menu and player flow.
- [x] Preserve CI3–CI5 as manual on-demand deep checks, avoiding double work on PR changes.
- [x] Merge [PR #7](https://github.com/zampolit73/Misdeal/pull/7) `7c39854` after native [8/8 smokes + 5/5 screenshots PASS](https://github.com/zampolit73/Misdeal/actions/runs/39944961444).
- [ ] Optional: manually run combined RELEASE once from GitHub Actions; constituent CI4/CI5 scripts already passed their dedicated jobs, but combined mode has not been separately verified.
- [ ] Artistic continuation: D345 `chained_prisoner` requires user selection of truly approved living-prisoner art; D344R2 art stays unchanged. No extra OPT2/3/5 work authorized.

## D345 — Approved «Старый знакомый» / Chained Prisoner integrated (2026-10-23)

- [x] User chose image #2 (direct recognition gaze); later explicitly approved finalized rendition shown in chat.
- [x] Export exact `a_cinematic_dark_medieval_dungeon_interior_scene.png` to 448×274 WebP with only ~4–5px side crop and no added detail.
- [x] Route `RUN_CARDS["chained_prisoner"]` to approved runtime image; leave older assets and event Resources intact.
- [x] Add D315 SHA256 guard + decode/dimensions/live catalog regression (14 approved unique paintings).
- [x] Update state, roadmap, locked visual decision, changelog, registry and handoff.
- [ ] Confirm *actual* Godot D315 post-D345 native CI when possible (no inferred PASS).
- [ ] User local `git pull` + F6 Gallery inspection of «ЗАКОВАННЫЙ ПЛЕННИК».
- [ ] D346: inspect a different as-yet-unapproved card, present 2–3 truly distinct full-scale images before another art commit.

## CI5 — Expanded live Battle + 25-frame native QA COMPLETE (2026-10-23)

- [x] Build original Court of the Mute trio and Grave Bell duo 1280×720 scene capture (8 genuine screenshots total).
- [x] Assert real teams, encounter-specific Court verdict/Bell Wizard condition, active movement (Court 123.37px; Bell 124.61px), and actual renderer frame output.
- [x] Validate Court Magistrate/Scrivener/Bailiff `SpriteFrames`: **75 unique nonempty, padded poses**, authentic 6×5 atlases, unused cells transparent; export original PNGs + per-pose foot/edge data.
- [x] [CI5 native run **PASS**](https://github.com/zampolit73/Misdeal/actions/runs/39939170351), [seven core Godot smokes **PASS**](https://github.com/zampolit73/Misdeal/actions/runs/39939170283); artifact downloaded and visually inspected.
- [x] Merge [PR #6](https://github.com/zampolit73/Misdeal/pull/6) as `b3a5699`, scripts and CI only, no gameplay/art changes.
- [ ] Optional next automation: sample additional approved animation roles for 1× scale, direction, floor contact and walking frames, with strict explicit exceptions for legacy static/fallback roles. Never automatically swap approved sprites.
- [ ] Creative handoff still D345 `chained_prisoner` visible 2–3 artwork proposals first; approved D344R2 Candle Seller unchanged.

## CI4 — Native actual Battle motion QA RELEASED (2026-10-23)

- [x] Real production Graveyard Ambush Battle preparation, intro and five live 1280×720 motion samples from actual Godot 4.7.2 software OpenGL.
- [x] Verify original Knight + 3 enemy BattleUnits, actual SpriteFrames, native Fight signal, 7 distinct nonblank images and observable movement (first run **183.61px**).
- [x] Generate mandatory 3fps `battle-review-flipbook.mp4`, archive seven original PNGs, motion CSV and logs for 14 days.
- [x] Observe final [CI4 visual/video PASS](https://github.com/zampolit73/Misdeal/actions/runs/39938133079) and [7/7 native functional smoke PASS](https://github.com/zampolit73/Misdeal/actions/runs/39938133050).
- [x] Merge [PR #5](https://github.com/zampolit73/Misdeal/pull/5) into `main` as `516971e`; no gameplay or approved image modifications.
- [ ] CI5 candidate: more authored encounters/party layouts, 25-frame source animation integrity and individual original sprite motion verification — do not conflate 3fps flipbook with genuine full-speed playback.
- [ ] D345 `chained_prisoner`: show 2–3 genuinely different complete illustrations for approval; D344R2 Candle Seller remains visually frozen.

## CI3 — Real screenshots DONE (2026-10-23)

- [x] Create native 1280×720 Xvfb/Mesa Godot 4.7.2 screenshot job for ClassSelect, Table, D308 Wizard and D315 DS3 Card Gallery.
- [x] Validate real nonblank images and inspect downloaded screenshot artifact via connected GitHub in ChatGPT.
- [x] Observe final [CI3 PASS](https://github.com/zampolit73/Misdeal/actions/runs/39935347302) and [7/7 native smoke PASS](https://github.com/zampolit73/Misdeal/actions/runs/39935347266).
- [x] Merge [PR #4](https://github.com/zampolit73/Misdeal/pull/4) to `main` as `b1fd357` and enable opt-in workflow_dispatch from Actions.
- [x] Cancel redundant in-progress CI for outdated PR commits using GitHub Actions concurrency.
- [ ] CI4 candidate: capture **actual deterministic Battle** with real units in frame plus representative motion samples. Do not equate screenshots with fully validated animation.
- [ ] Resume D345 `chained_prisoner` only after 2–3 real, visible art proposals; keep D344R2 Candle Seller approved art intact.

## CI3 — Real scene capture as reviewable GitHub artifacts (2026-10-23)

- [x] Create read-only manual + CI-script-PR only workflow for true Godot 4.7.2 1280×720 Viewport screenshots under Xvfb/Mesa.
- [x] Capture four existing scenes unchanged: ClassSelect, Table, D308 Wizard preparation, D315 Card DS3 gallery.
- [x] Validate nonblank and unique native PNG output, upload with diagnostic logs for 14 days, and inspect actual downloaded screenshots.
- [x] Observe [CI3 native screenshot SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/39934851995) with artifact id `12493421005` and [7/7 PR smoke PASS](https://github.com/zampolit73/Misdeal/actions/runs/39934851988).
- [ ] Merge [PR #4](https://github.com/zampolit73/Misdeal/pull/4) after documentation synchronization; verify main state.
- [ ] Later extend capture coverage to deterministic actual Battle scene and sprite movement sequences only after dedicated QA design, avoiding fake static motion approval.
- [ ] D345 prisoner card still needs 2–3 visibly distinct approved visual proposals before game art change; D344R2 remains frozen.

## CI2 — Wizard QA coverage + live label geometry fix (2026-10-23)

- [x] Add existing D306 Wizard objective + D308 F6 preview to the general GitHub PR smoke (now **7 scenarios**).
- [x] Diagnose real runtime Label min-height via logs: two-line rule 35px, gold reward 23px.
- [x] Reposition live text boxes within approved D311 art only (body y38 / reward y73) and maintain true D313 no-overlap assertions in both tests.
- [x] Observe [PR #3 7/7 Godot native PASS](https://github.com/zampolit73/Misdeal/actions/runs/39933674652), merge to `main` `2fb6483`.
- [x] Verify original specialized [D291 main-branch workflow PASS](https://github.com/zampolit73/Misdeal/actions/runs/39933807515) including objective, live Fight and preview.
- [ ] Optional user Godot F6 `scenes/dev/d308_wizard_panel_preview.tscn` for **visual** typography verdict; native tests alone are technical QA.
- [ ] Next automation work: an opt-in labeled real-rendered scene PNG artifact pipeline.
- [ ] Continue D345 `chained_prisoner` only after 2–3 real user-viewed art alternatives; preserve D344R2.

## CI1 — Free browser-led automated Godot QA (2026-10-23)

- [x] Confirm connected GitHub and inventory 29 original Godot CI workflows; preserve them.
- [x] Add pinned Godot 4.7.2 **pull_request** native import/parse and 5 core smokes, summary and log artifacts, no paid local AI or runner.
- [x] Reconcile stale D291 smoke with approved D311 wizard plaque rather than changing approved Battle UI.
- [x] Observe real **5/5 PASS** on [PR #2 native workflow run 39932846031](https://github.com/zampolit73/Misdeal/actions/runs/39932846031).
- [x] Merge [PR #2](https://github.com/zampolit73/Misdeal/pull/2) to `main` as `d65e118`.
- [ ] Next step: opt-in **real rendered screenshot artifacts** from selected stable dev scenes; these must be reviewed at game scale and not represented as native smoke visual approval.
- [ ] D345 prisoner artwork still needs visible 2–3 options; D344R2 candle art remains locked.

## D344R2 — Replace Candle Seller with user's later occult ritual (2026-10-23)

- [x] Follow newest user art approval (later than D344): exact `оккультный_ритуал_при_свечах.png`, not older thin taper artwork.
- [x] Export 1536×1024 source to 448×274 WebP with minimal vertical crop, preserving palette and composition.
- [x] Commit new WebP and map `RUN_CARDS["candle_seller"]` to it; keep old D344 image tracked for rollback.
- [x] Update native D315 exact SHA, WebP decode/native-size/catalog render checks without changing event/DS3/gameplay.
- [x] Sync PROJECT_STATE, DECISIONS, ROADMAP, CHANGELOG, VISUAL_ASSET_REGISTRY and D344R2 handoff.
- [ ] Confirm native Godot test run separately; not assumed from static checks.
- [ ] User `git pull` + F6 gallery confirms actual D344R2 painting.
- [ ] D345 `chained_prisoner`: supply **real prisoner illustrations**, not repeated candle image; user approval required before adding.

## D344 — Candle Seller approved final Gothic cabinet (2026-10-23)

- [x] Select exact final user-approved `тайный_ритуал_в_свете_свечей.png` after replacing cabinet in third THIN candle variant; do not substitute earlier vibrant fat-candle arts.
- [x] Convert cropped 1536×939 master to 448×274 WebP without altering the palette, trade pose, candles or replacement arched cabinet.
- [x] Map `candle_seller` into live `RUN_CARDS`; leave other cards, DS3, resources and mechanics alone.
- [x] Add D315 strict SHA-256, decode, 448×274 dimensions and catalog rendering regression.
- [x] Update decision, registry, handoff, project state and changelog.
- [ ] Independently confirm native Godot D315/D316 CI on D344 commit; no static PASS claims.
- [ ] User F6 gallery verification after `git pull`.
- [ ] D345: select next card without an approved painting, review game resource, show 2–3 **visibly distinct** full images first, await selection.

## D343 — Lost Purse approved no-visible-head artwork (2026-10-22)

- [x] Identify exact user-reposted and approved `закатная_добыча_на_кладбище.png` with corpse's head outside the frame, oversized purse and skeletal hand.
- [x] Prepare native 448×274 WebP preserving full horizontal scene/colors; publish through GitHub.
- [x] Map `lost_purse` in live `RUN_CARDS`; preserve preexisting/other visuals, event Resource and Card DS3.
- [x] Add D315 exact asset SHA/decode/size/catalog regression, update decisions, state and next-chat handoff.
- [ ] Native Godot D315/D316 post-D343 CI still needs confirmation from actual runner; static test changes ≠ PASS.
- [ ] User local F6 gallery review of «КОШЕЛЬ МЕРТВЕЦА» after `git pull`.
- [ ] D344: inspect next not-yet-approved card's content, show real distinct images and wait for choice.

## D342 — Ash Rest clean-horizon image (2026-10-22)

- [x] Publish exact user-approved EDITED «Пепельный привал» image with distant valley ruins **removed**, not the red-marked reference.
- [x] Resize minimally cropped original into 448×274 WebP for Card DS3; keep original palette, camp, fire and bedrolls.
- [x] Bind `RUN_CARDS["ash_rest"]` without changing original event Resource, gameplay, frame or other approved art.
- [x] Add D315 exact SHA-256, decode, dimensions and catalog texture check.
- [x] Update visual registry, decision, state, changelog and next-chat handoff.
- [ ] Verify actual post-D342 native Godot D315/D316 CI; static existence does not count as test PASS.
- [ ] User check via `git pull` + F6 `scenes/dev/d315_card_ds3_gallery.tscn`.
- [ ] D343 next as-yet-unapproved card: show 2–3 actual distinct scene illustrations first, then selected image to GitHub.

## D341 — Gravedigger Shop selected cleansed art (2026-10-22)

- [x] User approved **last edited** old-man shop scene `мрачный_торговец_на_кладбищенской_заставе.png` with near-identical palette and slightly quieter landscape, NOT earlier skeleton-merchant alternatives.
- [x] Export almost uncropped 448×274 WebP from 1619×971 user-approved PNG; preserve live elderly vendor, medal, stall and dusk colors.
- [x] Bind `RUN_CARDS["gravedigger_shop"]`; retain original art and unchanged .tres/event/DS3/gameplay.
- [x] D315 exact SHA-256 + decode/native dimensions/catalogue regression; record D341 checkpoint, changelog and new-chat handoff.
- [ ] Confirm native Godot CI for D341 via actual runner; static review does not count.
- [ ] User F6 `scenes/dev/d315_card_ds3_gallery.tscn` visually check «ЛАВКА МОГИЛЬЩИКА».
- [ ] D342 identify next unapproved **event** card, show 2–3 real independent images; get selection before committing artwork.

## D340 — Whispering Well, approved first ghost-face image (2026-10-22)

- [x] Respect first of final three **finished** full-size well paintings, `призрачное_лицо_в_старом_колодце.png`, not the earlier sketch, second or third reflection.
- [x] Publish full-frame 448×274 WebP from original; route `whispering_well` in live catalog, leave previous art intact.
- [x] Add exact SHA256 and WebP decode/size/catalog regression to D315; preserve event logic, gameplay, DS3 D328.
- [x] Save D340 handoff and current project docs; user previously reviewed D339 successfully.
- [ ] Validate **actual** GitHub Actions Godot D315/D316 for D340 SHA; static checks alone are not runtime PASS.
- [ ] User `git pull` + gallery F6 review of «ШЕПЧУЩИЙ КОЛОДЕЦ».
- [ ] D341: create and **show** 2–3 artistic options for next unapproved card; do not implement them without selection.

## D339 — Grave Crossfire third scene (2026-10-22)

- [x] User picked THIRD, from the final three visible paintings: road-crossfire with an archer at each side and one center guard.
- [x] Export exact approved 1604×981 source to **uncropped 448×274** WebP and bind `grave_crossfire` in live `RUN_CARDS`.
- [x] Preserve legacy card art/other approvals, D328 DS3 and authored encounter.
- [x] Extend D315 smoke with SHA-256 + WebP decode/size + true card catalog texture check; update project context.
- [ ] Verify GitHub Actions Godot D315/D316 after D339 (no premature PASS claim).
- [ ] User F6 gallery: confirm «МОГИЛЬНЫЙ ПЕРЕКРЁСТОК» appearance in DS3 at real size.
- [ ] Choose next non-approved illustration; show 2–3 actual rendered images before implementation.

## D338 — Bone Swarm second swamp image (2026-10-22)

- [x] Respect final user choice: **second** of the last pair, source `скелетный_рейд_в_туманном_болоте.png`; do not confuse with older attempts or `натиск_скелетов_в_лунном_погосте.png`.
- [x] Prepare 448×274 WebP from exact full-res source, top-anchored crop preserves four raiders and raised weapons.
- [x] Replace only `RUN_CARDS["bone_swarm"]` visual override; keep older asset, encounter, Card DS3 and all other approved art.
- [x] Add D315 art SHA/decode/size/catalog assertions and full next-chat handoff.
- [ ] Check **actual native** D315/D316 CI after commit; never infer PASS from static file checks.
- [ ] User F6 gallery review of new «КОСТЯНОЙ РОЙ» art.
- [ ] Next unapproved card: show genuinely distinct in-chat artwork choices, then commit selected exact image.

## D337 — Publish previously selected Gallows Volley option 1 (2026-10-22)

- [x] GitHub access verified; preserve explicit user-selected **option 1** rather than repeating incorrect refusal about connector.
- [x] Source `gallows_volley_option_1.png` cropped at (320,0)-(1093,473) for 448×274 WebP, retaining one shield fighter, two skeletal bowmen and simple wooden gallows.
- [x] Publish the exact approved image, update `CardUnificationV1.RUN_CARDS["gallows_volley"]`, preserve old WebP and gameplay.
- [x] D315 smoke enforce SHA-256, WebP decode/size and live catalog pixel mapping; update handoff and history.
- [ ] Native Godot D315/D316 CI **post-D337** to confirm; do not claim success until observed.
- [ ] User F6 gallery check of «ЗАЛП С ВИСЕЛИЦЫ» crop at actual card size; minor focal crop is adjustable only on user request, no new concept approval needed.
- [ ] Next **unapproved** card: display three actual images before user selection.

## D336 — Graveyard Ambush approved first scene (2026-10-22)

- [x] Respect user's confirmed ORIGINAL first image (two melee skeletons, one elevated archer), not the three later irrelevant images.
- [x] Exact user-attached 1604×981 source prepared as native 448×274 WebP; live `graveyard_ambush` catalog mapping updated; old art retained.
- [x] Native D315 integrity regression covers file SHA, decode, dimensions and catalog pixels.
- [ ] Verify new GitHub Actions native Godot D315/D316 result; no premature PASS claim.
- [ ] User F6 view of “ЗАСАДА НА КЛАДБИЩЕ” in `scenes/dev/d315_card_ds3_gallery.tscn`.
- [ ] Next card not yet chosen; user chooses between **real visible** artist options before any new illustration is shipped.

## D335 — Bone Ritual approved pixel-art option 3 (2026-10-22)

- [x] User selected third variant of the latest more-pixelated triptych, not the earlier dense concepts.
- [x] Export full-resolution approved source to **448×274 WebP**, map `bone_ritual` in `RUN_CARDS`; preserve previous art/DS3/gameplay.
- [x] D315 assert exact asset SHA-256, WebP decode, size and real catalog pixel mapping.
- [ ] Confirm actual D315/D316 native GitHub CI after D335 commit; log any failure.
- [ ] User-local F6 review of `bone_ritual` at actual card size (not a promise of native artistic signoff).
- [ ] Next card: show 2–3 new D168 options while respecting unified, restrained pixel-art visual language.

## D334 — Next-chat task agreed (2026-10-21)

- [x] Preserve complete GitHub-context checkpoint `docs/D334_NEW_CHAT_HANDOFF.md` and link from INDEX, with native QA and all approved art selections.
- [x] D333 Bone Patrol, D331 Blood Ledger/Bone Crush, D319 Black Altar still mapped and DS3 D328 still frozen; last native D315/D316 SUCCESS.
- [ ] **Next new chat:** produce and visibly present 3 real D168 options for `bone_ritual` («КОСТЯНОЙ РИТУАЛ»), not only descriptions or links to missing preview.
- [ ] After user approves one: export chosen standalone art 448×274, commit WebP + RUN_CARDS override + regression and updated docs; Godot native QA.
- [ ] Optional later: fidelity-only swaps of 200px-upscaled D331/D333 assets using original exact approved source; do not change composition.

## D333 — Approved Bone Patrol artwork and next Bone Ritual vote (2026-10-21)

- [x] `bone_patrol` now points to separately published approved final moonlit watchtower painting `run/bone_patrol_d333_approved_tower.webp` (448×274).
- [x] [D333 binary import](https://github.com/zampolit73/Misdeal/actions/runs/39662185041) succeeded and real gallery/Reward/Fate [D315/D316 native QA](https://github.com/zampolit73/Misdeal/actions/runs/39662338488) PASS.
- [x] Save approved user reference/image ID and append catalog QA; preserve frozen D328 DS3 card skin and card gameplay.
- [ ] Fidelity pass if desired: replace upscaled Canva preview with exact 1604×981 approved source resized 448×274 via binary-safe transfer, no reapproval needed.
- [ ] New `bone_ritual` card: 3 concept variations shown; awaiting user selection 1/2/3 before committing any artwork.

## D332 — Native QA result (2026-10-21)

- [x] D315 native Godot **PASS** including gallery 55 cards, dynamic `BloodCoin` Reward card and D331 art mapping: [run 39658979922](https://github.com/zampolit73/Misdeal/actions/runs/39658979922).
- [x] D316 card-surface checks also completed inside the successful CI workflow.
- [x] No further repair of Reward cropping currently needed; proceed with new D168 card art options. Final full-resolution scene swaps optional quality improvement, not a functionality bug.

## D332 — Fix actual Reward photo crop, same DS3 approved visual (2026-10-21)

- [x] Find native failure `BloodCoin` in dynamic Reward update code (not in `CardDS3Skin.apply_reward`).
- [x] Keep 1:1 live DS3 illustration fitting with CENTERED after loot and upgrade refresh, retain legacy COVERED if DS3 is absent.
- [x] Commit direct to GitHub `08085a8`, no changes to DS3 layout, gameplay, card images or UI texts.
- [ ] Native CI [D315 run 39658979922](https://github.com/zampolit73/Misdeal/actions/runs/39658979922) completion / gallery reward QA; log exact next blocker if any.
- [ ] Art catalogue: user accepted both D331 cards as visible; continue options-first for next cards only on explicit next-art direction.

## D331 follow-up (2026-10-21)

- [x] Successful real WebP binary publish in GitHub and `RUN_CARDS` mapping for both approved user-selected artworks.
- [x] D315 native check reaches later Reward checks after validating the new D331 art pair.
- [ ] Pre-existing D322 Reward portrait crop smoke issue remains (BloodCoin), confirmed both before and after D331; fix separately if requested, preserving locked DS3 UI.
- [ ] User F6 image-quality review pending. Current 448×274 files originated from lower-resolution Canva thumbnails; full-res local crops remain the desired future quality upgrade.

## D331 — Selected Bone Crush / Blood Ledger illustrations published (2026-10-21)

- [x] Real WebPs in GitHub: `bone_crush_d331_approved_option2.webp`, `blood_ledger_d331_approved_scribe.webp`; validated engine geometry 448×274 by successful CI import workflow.
- [x] Bind `bone_crush` and `blood_ledger` RUN_CARDS IDs to unique illustrations; originals preserved as fallback/rollback.
- [x] Add D315 smoke to assert both files decode and actual catalog pixels match individually selected WebPs.
- [ ] Visually inspect in Godot F6 (native QA not claimed).
- [ ] When binary transport supports it, replace current upscaled ~200px Canva thumbnail exports with exact original approved 448px local crops; **do not regenerate or re-approve**.

## D330 — Card illustration approval and binary publication (2026-10-21)

- [x] User selected `bone_crush` option 2 “Прорыв ворот” (middle composition) from the rendered three-part concept image; previously also approved the final `blood_ledger` skeleton-scribe piece.
- [x] Confirm both actual image files in current conversation container, prepare cropped 448×274 WebP previews (no baked interface, images maintain exact selected scenes).
- [x] Record precise conversation file IDs, crop coords, selected image identities and required mapping in repo for recovery.
- [ ] **Binary upload of both approved images** into GitHub (not accomplished by current connector/container transfer). Do not mark complete or replace mapping until uploaded.
- [ ] Test approved source art through live Godot F6 gallery and Table; keep frozen Card DS3 layout and gameplay untouched.

## D328 — D327 визуально утверждён пользователем (2026-10-21)

- [x] User signoff: «утверждаю» после D327 по оптическому центрированию текста и типовым плашкам в DS3; текущая раскладка зафиксирована как эталон.
- [x] Заморозить Card DS3 frame / palette / типографику как базу последующих художественных партий; не начинать новый раунд переделки интерфейса самовольно.
- [ ] Новые самостоятельные арты оставшихся карт: каждый пакет согласовать 2–3 композициями до замены файлов по ID (D168). 55 индивидуальных перерисовок НЕ завершены.
- [ ] Native Godot smoke/CI отдельно не подтверждён: визуальное согласование не приравнивать к техническому PASS.

## D327 — True visual center in physical DS3 art, not Button rect (2026-10-21)

- [x] Verify from real F6 enlarged card screenshot that both name/description/CTA sit left of the artwork's printed parchment center, while Type is completely RIGHT of its actual empty top-center tab.
- [x] Align title/description/CTA to actual visual x147 of 272px frame, not geometrical x136; gallery & real Table use same constants.
- [x] Place Type inside existing top-middle black plaque (x123..177, center 150), make longer labels fit 8px if needed; retain true Fate numerals in their own left slot so they do not overlap.
- [x] Apply optical alignment to 292px Reward title/effect/body (center x158) and smaller Inspector/Fate physical printed title fields.
- [x] Extend 55-gallery/native Reward smoke assertions against printed optical positions, category tab, non-overlapping live Roman and actual global body center.
- [ ] Native Godot F6 visual validation and actual real Table confirmation **pending**, not PASS.

## D326 — Center descriptions below card titles (2026-10-21)

- [x] Anchor F6 gallery Description directly to full clipped `CardTextClip` rect (186px, centered x136), reparent without preserving original global transform and reapply CENTER/CENTER after reparent.
- [x] In shared live Table reset obsolete DS2 anchors before centering body text to its authored physical card rect.
- [x] D315 smoke verifies true after-layout global center and full-size anchors for all 55 images, not just enum values.
- [ ] Visual acceptance in user Godot F6 after `git pull` (native CI/visual result not available here).

## D325 — Card typography centered within actual physical frame (2026-10-21)

- [x] Use consistent card centerline (x136 for 272px Table/gallery) for Title, description and "ЧИТАТЬ КАРТУ" on all 55 art entries.
- [x] Explicitly set horizontal and vertical alignment, including gallery overrides and real Reward UI updates (Reward center x146).
- [x] Preserve top-right Type tab alignment independently, keep full lore readable in original modal, art/frame/colors unchanged.
- [x] Extend D315 smoke geometry to confirm actual centered positions and real Reward label paths (no silent skips).
- [ ] Post-D325 Godot F6 gallery and live Reward screenshot / native CI approval pending.

## D324 — Inner bronze art-well border removal (2026-10-21)

- [x] User's real D323 F6 screenshot: outer frames complete; internal rectangular gold line floats around image, especially around landscape Reward/Upgrade paintings.
- [x] Set shared `ArtWell` to borderless `FACE_STONE` (0px trim), preserving only the approved original DS3 Gothic external ornament.
- [x] Keep source scenes whole/aspect-preserved and D321 colors; remove visual mismatch of inner panel vs exposed image.
- [x] Update D315/D316 tests to assert no second border on gallery, live Reward, inspector and Fate slots.
- [ ] Confirm result in live F6, then real Table/reward; Godot CI and new screenshot pending.

## D323 — Restore complete DS3 border at native size (2026-10-21)

- [x] Compare latest user screenshot with original `front_frame.webp` 375×509 and physical Table 272×338: ornate frame is visibly clipped along right/bottom.
- [x] Fix `_new_art` to set `EXPAND_IGNORE_SIZE` **before** assigning a texture and size (after add_child), preventing Godot intrinsic minimum size from keeping the frame at 375×509.
- [x] Fix `_fit_art_in_well` likewise for original existing `Art` TextureRects whose source image is already loaded.
- [x] Extend gallery, real Reward, Fate Spread and held/discard native smokes to assert rendered frame rects precisely cover physical cards.
- [ ] Confirm post-D323 live Godot F6 screenshot: all four bronze edges visible (plus two-offer Table), no new truncation or visual regressions. Native CI not available in current environment.

## D322 — DS3 cards have inset scene windows, not painted-on image overlays (2026-10-21)

- [x] Shared `CardDS3Skin` creates a restrained dark art well with one thin INNER trim behind existing `Art`/`Portrait`, retains exactly one D320 outer frame.
- [x] Fit full scene using `TextureRect.STRETCH_KEEP_ASPECT_CENTERED` on gallery/real Table, Reward, RMB inspection, Fate Spread I–XIII, held/discard instead of cropping.
- [x] Preserve card source IDs, exact approved D319 altar art, D321 uncrushed colors, original card node paths and gameplay.
- [x] D315/D316 smokes check gallery 55 card mounts, Reward, true 12-card Spread, held/discard and inspector draw ordering and aspect.
- [ ] Confirm Godot 4.7 native CI and *actual* F6 appearance (not yet independently verified). Check gallery and the real Table before completing visual acceptance.

## D321 — Card DS3 illustration colors (2026-10-21)

- [x] Real post-D320 Godot screenshot confirms single-border correction but highly crushed colors/shadows.
- [x] Find root shader defect: multiplying manual texture sample by fragment `COLOR` applies source texture a second time in Godot CanvasItem.
- [x] Fix shader to preserve vertex tint separately; use one sample exactly once; reduce heavy bronze desaturation to 10%.
- [x] Add native smoke guard for shader double-multiplication; same corrected shader is shared by gallery, Table, Reward, Fate Spread and card inspection.
- [ ] Native F6 screenshot at 1280×720 of cards after D321 + short real Table sanity check (CI not yet verified).
- [ ] Continue individually approved source-art adjustments only after correct true-color preview, no more picture mockups for shader bugs.

## D320 — Physical DS3 faces have ONE border only (2026-10-21)

- [x] Open actual GitHub `front_frame.webp` and `ink_substrate.webp`: the latter duplicates the whole front frame border and adds unwanted compass decoration under all cards.
- [x] Replace all **front-side** framed `INK` substrate calls in shared `CardDS3Skin` with a borderless `ColorRect` stone, while retaining exactly the selected FRONT art, text/live controls and original card backs.
- [x] Add native source regression checks for 55 gallery cards, Reward, RMB reader, all I–XII spread slots and held/discard substrates.
- [ ] One actual 1280×720 Godot F6 screenshot after D320; check single gilt outline in gallery and real two-offer Table. No CI/runtime PASS claimed yet.
- [ ] Continue per-scene art revisions after confirming this real bug fix; no more repeated concept screenshots for the same defect.

## D319 — Black Altar #3 integrated; gallery visual regression retest (2026-10-21)

- [x] User D318 real Godot screenshots: 55 loaded entries, body snippets contained, long copy opens fully; observed **new floating tooltip and near-invisible titles**.
- [x] Remove gallery-only hover tooltip; increase shared DS3 Table-title contrast; D315 smoke guards tooltip regression (`4831b93`).
- [x] User chose Black Altar illustration **option 3 / bottom scene**; crop the selected original and integrate actual independent WebP 448×274 as `black_altar` Catalog texture (`a5cb905`), with bytes SHA256 check.
- [ ] Actual native Godot F6 screenshot **after D319 commits**, including new Black Altar on gallery and reader; verify real Table same chosen image, usable title, no tooltip, Reward/Spread/RMB unchanged. CI PASS not asserted.
- [ ] Continue genuinely individual artistic DS3 redraws for remaining 54 catalog entries through D168 2–3 rendered options and exact chosen image, without overriding already approved art silently.

## D318 — Repair applied, native/visual approval pending (2026-10-21)

- [x] Inspect the ACTUAL D317 archived native screenshot; trace cross-card text, category on painting and fake Roman ordinals to gallery/skin.
- [x] In main `d6b2eda`: add clipped 56-character gallery preview, correct Title/Type placement, hide non-semantic Fate numbers, add fully scrollable modal showing original full copy and individual art (ESC/close).
- [x] In main `61ca941`: restrict live Table DS3 preview to 56 characters / max 2 lines while retaining canonical RMB full text; shift Type to top-right physical tab.
- [x] D318 shader preserves the approved warmer scarlet grade without crushing most dark-scene midtones; applies on all shared card surfaces.
- [x] Expand D315 native source smoke for all 55 cards, bounds, no misleading numerals, original Black Altar full narrative and close.
- [ ] **Native CI / F6 user screenshot of D318**, focus the first row with Black Altar and modal, plus actual two-offer Table, real Reward, Spread I–XIII, existing RMB reader; no visual PASS yet.
- [ ] Audit contrast/scene quality of the full 40+15 illustration set after runtime screenshot. First bespoke scene batch in D168 options-first mode; selected per-ID art can be committed only after rendering options and user choosing.
- [ ] Final all-55 individual redraw and user signoff **OPEN** (common frame/grade is not 55 unique repaint approvals). Details `docs/D318_CARD_DS3_GALLERY_FIX_HANDOFF.md`.

## D317 — Card DS3 first real F6 gallery screenshot: required fixes BEFORE acceptance (2026-10-21)

- [x] User supplied first real full gallery screenshot: **40 run cards + 15 supplemental artwork keys + 0 lookup gaps**, image archived `docs/qa/D317_card_ds3_gallery_user_screenshot.webp`.
- [x] Trace gallery to `scripts/dev/d315_card_ds3_gallery.gd` and shared `scripts/ui/card_ds3_skin.gd`. Record screenshot observations, reproduction and code-sensitive next tasks in `docs/D317_CARD_DS3_GALLERY_SCREENSHOT_HANDOFF.md`.
- [ ] **BLOCKER**: physically constrain long card text/title/type into readable per-card text wells, avoiding spill across neighbor cards; keep authoritative full `card_text` untouched.
- [ ] Replace gallery's one-line global full-copy label with a readable scrolling detail/inspection interface; keep F6 scene quick.
- [ ] Remove or correct gallery-only fake I–XII numbering derived from alphabetical resource iteration; preserve actual Fate Spread I–XII and XIII.
- [ ] Review extreme blackening of illustrations and tone-map saturation versus user's approved **richer scarlet** DS3 reference; preserve scene-first art.
- [ ] Add visual/geometric native tests and confirm a real F6 screenshot. Also test REAL Table, Reward, Spread and RMB reader since shared `apply_table` is live game code.
- [ ] Complete actual individual illustration redraw where source images fail DS3, in art-specific batches across 40 + 15 keys. Shared red tint alone is not full repaint.
- [ ] Card DS3 **visual implementation acceptance remains OPEN**. The style direction itself is already approved; do not ask to choose it again.

## D316 — Approved DS3 across all true card surfaces: progress vs QA (2026-10-21)

- [x] Check `main` first: existing **D315** common front, back, ink, shader, active tabletop cards, Fate Spread I–XIII, held/discard, Reward and complete F6 gallery already wired. **40 RunCardData resources + 9 upgrade + 6 reward art keys** accounted for.
- [x] Lock the user's actual chosen red/black/bronze/parchment first reference as Card DS3 in `docs/DESIGN_SYSTEM.md` and Decisions.
- [x] Create rollback checkpoint at D315 audited state (`checkpoint/card-ds3-d315-audited-2026-10-21`).
- [x] Complete missing **actual physical full-text/RMB inspector**: shared DS3 face around unchanged source artwork, live heading and scrollable original text, original ESC/close.
- [x] Add second native smoke + CI trigger for right-click card detail, 12 Fate slots, XIII, held and discarded; D315 already covers gallery/Reward.
- [ ] Native Godot 4.7.x CI/final F6 screenshot and visual fit of all 40 + 9 + 6; check card title/effect legibility and input during Table→Battle→Reward→Table.
- [ ] Identify and individually redraw illustration outliers if the currently applied shared grade is insufficient to match approved reference; **do not equate procedural grading with hand-repainting every separate artwork**.
- [ ] Final in-game art acceptance after actual 1280×720 screenshots; card direction already approved—avoid demanding approval of each unchanged card.

## D314 — Battle DS3 approved; next optional UI screen (2026-10-21)

- [x] User **explicitly approved** Battle DS3 after D313 and requested to move on to other visual improvements; freeze visual review rather than demand more micro-screenshots.
- [x] Create dedicated Battle checkpoint `checkpoint/battle-ds3-approved-2026-10-21` at `25878ca` (old DS2 checkpoint `4cbd206` unchanged).
- [x] Review actual Reward scene/GDScript: DS2 tabletop, three functioning reward cards, procedural panel visuals, five distinct reward modes.
- [x] Select **Reward DS3** as recommended next *proposal*, based on immediate Battle->Reward transition.
- [ ] Present 2–3 different scene-first Reward DS3 artistic concepts and get user selection; do not implement unapproved new Reward layout yet.
- [ ] Isolate approved text-free module artworks, stage opt-in Reward DS3 and dedicated native F6 preview; preserve all 5 modes and original award handlers.
- [ ] Test native Godot 4.7.x Battle->Reward->Table and seek genuine new Reward screenshot approval.
- [ ] Battle's native CI and specific post-D313 screenshot were not independently confirmed, but the **user's artistic signoff is final**.

## D313 — Fix D312 gold reward overlapping the bottom carved frame (2026-10-21)

- [x] User's real D312 preparation screenshot shows `+15 золота` on the bottom bronze border, overlapping its own rule Label bounding box; combat failure screenshot is readable.
- [x] Move rule to local (56,44) 173×34 and reward to (65,80) 165×16, keeping both within the *existing* D311 text well and preserving the chosen art.
- [x] Slightly boost subdued reward contrast; zero balance, enemy, state, artwork or command changes.
- [x] Strengthen real-Battle and F6 native smokes with rectangle nonintersection and reward lower limit y96, while retaining dynamic rule/outcome tests.
- [ ] Confirm official native Godot result and a post-D313 user screenshot with reward visibly above border (both prep and combat if possible).
- [ ] Obtain explicit final Battle DS3 screen approval before migrating the Reward screen.

## D312 — Final micro-pass on approved third Wizard panel direction (2026-10-21)

- [x] User positively accepted two D312 visual preview images (`«отлично»`) after requesting last cosmetic Wizard-panel polish.
- [x] Keep D311 third illustrated artwork and D309 fixed drawing; change only live Godot typography and command-margin geometry.
- [x] Center title in its recess, separate real `+15 золота` into a subdued small lower reward label, reinforce text edge contrast, and raise preparation plaque 4px.
- [x] Update `sync_side_objective` to hide reward on success/failure and recompute it from the actual current objective string (not baked values).
- [x] Extend both native Battle + F6 scene smokes to verify all three objective types, reward vs failure, and correct inset/placement.
- [ ] Native Godot 4.7.x CI result and D312 user screenshot from the **actual live Battle**.
- [ ] Explicit final artistic signoff of integrated Battle DS3 required before starting Reward DS3 screen.

## D311 — Implement selected third Wizard plaque option (2026-10-21)

- [x] User approved visual direction **option 3**: small horizontal blackwood/bronze plaque with hooded portrait medallion and crimson cloth, calmer ornament density.
- [x] Create text-free transparent material art extracted from exactly the selected third concept; retain independent 286×153 WebP source and full source RGBA PNG in GitHub main.
- [x] Switch production Battle skin to option 3; use D309 canvas renderer at reference-proportional 258×138, dynamic header/body labels, canonical rule/reward data untouched.
- [x] Adjust fixed prep/combat coordinates, labels, and two native Battle/F6 smoke scripts; add D311 art to Actions workflow watch set.
- [ ] Run native Godot 4.7.x / CI test and compare real F6 and live Grave Bell 1280×720 screenshot against the selected third approved illustration.
- [ ] Ask for **final runtime screen approval**, not merely concept selection. Do not move to Reward screen before this gate.

## D310 — Actual post-D309 screenshot QA (2026-10-21)

- [x] User screenshots in **preparation** and **live combat** confirm that the fixed-size painted Wizard plaque remains compact, texts are inside artistic wells, and the combat placement no longer covers combatants.
- [x] Failed-state example `УСЛОВИЕ ПРОВАЛЕНО — первым пал не звонарь` visually renders in its red variant.
- [ ] Native automated Godot CI result not independently confirmed; retain headless regression guards.
- [ ] Await user artistic signoff of the **Wizard panel and complete Battle DS3** (source-art approval of D303 does not automatically cover final live screen); only then progress to next UI screen.

## D309 — Correct oversized Wizard frame (blocking actual Godot screenshots)

- [x] Review real user shots: D307 imported image fills huge area, HUD labels don't align, prep leaks below screen and combat blocks arena/actors.
- [x] Replace default TextureRect-based artwork with a fixed-size CanvasItem draw in `battle_wizard_plaque_canvas.gd` at 252×158; no source-resolution-based size expansion.
- [x] Keep same pre/combat panel locations, canonical text, two labels, success/fail callbacks, approved D303 battle command/fight skins and rules.
- [x] Add pixel-bound assertions in real Battle and F6 previews, native workflow trigger for renderer source.
- [ ] Verify Godot 4.7.x native pipeline + real 1280×720 F6 and actual `Могильный звон` screenshots; correct text inset alignment only if evidence warrants.
- [ ] User signoff of D307 candidate art in actual battle is **not obtained**. Don't declare Battle DS3 finished.

## D308 — Test D307 candidate in Godot without playing a run (2026-10-20)

- [x] Add standalone test scene `scenes/dev/d308_wizard_panel_preview.tscn` for user direct F6 launch (normal `project.godot` unchanged).
- [x] Reuse production D307 art import + two-well text synchronization and D306 prep/combat positions, against existing Graveyard backdrop.
- [x] Build clickable phase, rule and success/failure controls; add a launcher into the genuine Grave Bell Battle for integrated checks.
- [x] Create D308 native preview smoke and wire it into D291 CI, documenting the short user steps.
- [ ] Confirm CI-native Godot 4.7.x import and exact F6 GUI screenshot from user's environment.
- [ ] Fix screenshot-evidenced overflow/spacing in new Wizard art, ask for user approval; do not globally apply a new design before Battle signoff.

## D307 — Candidate painted Wizard condition module (2026-10-20)

- [x] Reuse the new text-free, alpha-painted Wizard panel rendered in the conversation; create game-quality and full-resolution WebP source assets.
- [x] Commit **both actual binaries directly into GitHub main**, byte-verify through raw blob SHA; no user upload.
- [x] Integrate under original live `SideObjectivePanel` with two real presentation Labels for separate painted header/body wells; original full text stays canonical for gameplay.
- [x] Update real Battle condition callbacks to synchronize initial, failed, timed and bellkeeper-success states. Preserve all mechanics, bonus +15 gold, 3–5 tactical buttons, artwork, positioning and original combat.
- [x] Extend `grave_bell` native smoke / CI triggers and keep D306 readable fallback if D307 binary missing.
- [ ] Confirm official Godot 4.7.x import/native test on D307 and user screenshots of both phases at 1280×720; ensure body text fits both panels.
- [ ] Receive explicit user acceptance of the full Battle DS3 (D303 main modules already approved), then move to next UI screen.

## D306 — Real Grave Bell Battle screen QA (2026-10-20)

- [x] User screenshots confirm D303 approved modular command and Fight art is actually imported/rendered in Godot with 4 unlocked tactics and true animated combat.
- [x] Locate actual low-contrast Wizard objective cause: opaque `DS3EngravedRelief` appended over existing child `ObjectiveLabel`; preserve same challenge and reward.
- [x] Put live objective text above engraving, apply readable bronze/dark styling, and move existing condition panel from prep lower-left to top-left safe area after actual Fight begins.
- [x] Add native `grave_bell` regression checking actual side rule, style/z-index, combat transition and preserved rule; include in D291 Actions job.
- [ ] Verify official Godot 4.7.x CI and new real screenshot of prep and combat for `Могильный звон`.
- [ ] Obtain explicit user approval for final integrated Battle DS3 layout (art modules themselves are already approved), then continue to Reward UI.

## D305 — Binary publication verified; next real Battle QA (2026-10-20)

- [x] Confirm GitHub `main` already contains all ten D303 original/adapted WebP artworks and `manifest.json` at `a933bc36`.
- [x] Verify **all five live WebP blob SHA1 hashes** match the approved art package byte-for-byte.
- [x] Confirm `battle_approved_modules.gd` consumes those exact `*_game.webp` files; no manual install/push is necessary.
- [ ] Confirm actual Godot 4.7.x native Battle import/regression on the artwork-installed `main`.
- [ ] User `git -c gc.auto=0 pull --ff-only`, open Battle, test hover/3–5 tactics/Fight and share screenshot for art approval.
- [ ] Keep Reward/Shop DS3 expansion blocked until genuine Battle art approval.

## D304 — Implement five user-approved Battle UI module illustrations (2026-10-20)

- [x] Verify D303 approved source ZIP: five independent genuine RGBA originals, no baked dynamic text.
- [x] Prepare 5 quality game-ready WebPs, source-preserving original optimized WebPs and hash-verified manifest in `Misdeal_D303_Godot_final_art_bundle.zip`; preview placement against real 1280×720 Battle.
- [x] Implement `battle_approved_modules.gd`: replace old bottom rectangular chrome with whole carved/painted command and Fight art, real button idle/selected art, actual Fight red material. If missing, old UI remains operable.
- [x] Wire styles into original production selector and preserve D301 hover, targeting and 3–5 tactic unlocks.
- [x] Add hash-checked Windows installer/publisher, scoped git commit/push only of approved asset files; expand real-Battle smoke checks and CI file-change triggers.
- [ ] **One-time binary publication** from downloaded art pack by running the GitHub-committed `tools/install_d303_battle_art.ps1 -Publish`. Never assert binaries are already on GitHub until this succeeds.
- [ ] Confirm official Godot 4.7.x import + smoke on binary-installed commit; request user real Battle screenshot and compare reference. Only then lock actual DS3 Battle.

## D303 — Approved modular Battle illustrations → next actual integration (2026-10-20)

- [x] Author and present isolated, transparent, text-free illustrated command base, right Fight base, tactic idle, tactic selected and crimson Fight button.
- [x] **User APPROVED all five art modules** («отлично утвердили»), unlike the earlier rejected real Battle screen.
- [x] Package original PNGs + exact manifest in conversation as `Misdeal_Battle_DS3_D303_approved_modules.zip`; record complete specifications in `docs/D303_BATTLE_MODULES_APPROVED.md`.
- [ ] Transfer original generated PNG or appropriately high-quality WebP into **GitHub** through a suitable binary asset upload; text-only GitHub file writes alone do not transfer local PNG bytes.
- [ ] Integrate genuine skins into `battle_ds3_pass.gd` without duplicate D298/D299 frames, preserving D301 dynamic tooltip, 3–5 tactics and underlying real controls.
- [ ] Native Godot 4.7.x test and new 1280×720 user screenshot of art + buttons in actual game; get explicit acceptance of **runtime Battle DS3**.
- [ ] Do not mark Battle polished or start other screen migration until this art gate closes.

## D302 — REOPEN Battle DS3 against actual accepted art reference (2026-10-20)

- [x] User explicitly rejected D301 fidelity: `«Все еще не похоже на референс»`; cancel proposed Battle 1.0 signoff and next-screen migration.
- [x] Diagnose: actual in-game bottom/upper panels are still procedural/SVG UI rectangles decorated with four small source-painted ornaments; original concept instead paints complete physically credible structures.
- [x] Reject naive full-panel crop/inpainting: it smears baked Russian words/button imagery; cannot ship it as independent genuine Godot controls.
- [ ] Author clean, high-resolution, text-free material art foundations directly from the accepted second concept, with real aged brass/blackened wood/oxblood/red cloth and reliable cutouts/skin states; maintain clear 1280×720 button/hitbox geometry.
- [ ] Wire background skins into live Battle `TextureRect`/resource layers, preserve all 3–5 tactical states, labels, target preview, Fight, HP/actors/AI, arena art and RunState.
- [ ] Run native Godot 4.7.x smoke; compare real 1280×720 screenshots side by side to the accepted 1672×941 reference; require explicit user approval before locking Battle DS3.

## D301 — Remove duplicate tactical hover popups (2026-10-20)

- [x] Inspect user's real D300 `КОСТЯНОЙ ДОЗОР` battle screenshot and identify overlapping native tooltip above the identical lower command description.
- [x] Trace to five `battle.gd` tactical button `tooltip_text` assignments; retain real `OrderDescription` as sole description surface.
- [x] Change hover on available tactics to in-panel `ПРОСМОТР:` text and restore true selected description on leave; keep original select handlers, buffs/AI, locked states, and Battle art.
- [x] Extend real-scene smoke for empty native tactic popups and hover/leave without order change.
- [ ] Confirm native Godot 4.7.x CI and one user-local hover screenshot (new HUD vs D300 duplicate tooltip). No art signoff claim yet.
- [ ] After fixing verified UX only, request actual aesthetic decision rather than more unsolicited borders.

## D300 — Actual D299 screenshots: higher fidelity without layout drift (2026-10-20)

- [x] Inspect user real `Костяной рой` and `Засада на кладбище` Godot screenshots: D299 painted ornaments render, but fine details are visibly soft; aesthetic signoff remains OPEN.
- [x] Locate the technical cause: cropped WebPs were downsampled to 44–74px and strongly compressed, then scaled back up in the Battle UI.
- [x] Re-extract all 4 approved-source ornaments at higher native dimensions, preserve transparent alpha and use higher quality encoding; commit D300 23,510-byte source pack through GitHub (base64 hash verified).
- [x] Update source decoder and native real-Battle smoke for exact dimensions and transparent corner checks; old D299 pack remains intact for rollback.
- [ ] Verify Godot 4.7.2 native CI / editor runtime and request one actual D300 1280×720 Battle screenshot to compare surface quality with reference before approving Battle DS3.
- [ ] Do not alter arena art/units/mechanics, and do not expand DS3 globally before visual acceptance.

## D299 — Replace vector-only HUD ornament with approved reference painting (2026-10-20)

- [x] User authorized implementation after receiving the new reference-quality second Gothic Battle concept.
- [x] Extract four independent real pixel-art painted fragments (banner, medallion, candlesticks, red ribbon), with transparent masks and **no baked label, stats, fake Button or actor**.
- [x] Save exact binary assets as a 10,084-byte text-backed WebP pack + GDScript decoder and cache in `main`; preserved D298 fallback SVGs.
- [x] Replace overlapping D298 vector ornaments with only D299 source-paint children, keep four other D298 empty panel/final pieces, preserve all click and unit/arena geometry.
- [x] Expand native Battle regression for source texture decode, no doubled heraldry, and mouse-ignoring overlays; record exact source metadata in [D299 doc](../../D299_REFERENCE_ART_IMPLEMENTATION.md).
- [ ] **Confirm native Godot 4.7.2 workflow PASS**; only structural/source integrity currently verified.
- [ ] User `git pull`, open `Могильный перекрёсток`, visually assess source art overlap/legibility and click Hunt, Formation, Fight. D299 NOT yet artistically approved.

## D298 — Rebuild Battle DS3 material fidelity toward selected second reference (2026-10-20)

- [x] User says second reference looks considerably richer than actual D297; user explicitly requests matching its artistic level, **not a new layout or combat rework**.
- [x] Add six separate original decorated editable SVG art resources under `assets/pixel/ui/battle_ds3_d298`: banner, progress medallion, bronze finial, crimson textile, command background, Fight background. **No baked UI text/buttons/units.**
- [x] Integrate through genuine mouse-ignoring TextureRects in Battle only, keep dynamic labels, actual 3–5 tactics, gameplay, arena, active marks, Fight/Continue and in-game RunState.
- [x] Remove double right heraldry; offset Title, Status and Party from hanging banner; move real deployment hint away from combatant feet and handle optional objective.
- [x] Extend native Battle smoke with actual seven ornament placements, art import, no input interception, header readability and hint constraint.
- [ ] **Verify official Godot 4.7.2 editor import and native real-Battle regression** before declaring D298 technical PASS.
- [ ] **Request fresh native 1280×720 user screenshot** to judge whether true game screen now approaches second approved reference. Fix evidenced differences only.
- [ ] Do not globally migrate Reward, Shop or other screens before this real visual gate. DS2 snapshot remains stable.

## D297 — Screenshot-driven Battle HUD final readability (2026-10-20)

- [x] Review real D296 native user screenshot of solo Knight vs three undead at Graveyard Ambush.
- [x] Keep accepted second *direction* / all approved arena art; don't add more black slabs or a different UI composition.
- [x] Improve cramped real solo modifiers using 299×78 progress plaque, 12px two-line compact copy, full unchanged status on hover and `+N` for further conditions; preserve all numeric source data.
- [x] Add small distinct vector-etched tactic stamps to authentic 3/4/5 order Buttons without changing signals, selection or sizing.
- [x] Extend actual Battle native smoke for the compact data, tooltip, symbols and real control callback geometry.
- [ ] Confirm official Godot 4.7.2 Actions smoke D297 and request local screenshot of long run conditions/hover plus tactic switching. Do not claim QA PASS until evidenced.
- [ ] User visual acceptance still OPEN; then proceed to other DS3 screens only by consent.

## D296 — Screenshot-driven second Battle DS3 finish (2026-10-20)

- [x] Review actual user native screenshot of D295 `Костяной рой`: **layout functional, visuals still too flat**. No visual signoff.
- [x] Implement source-authored embossed relief/cut corners/patina for real live Battle panels and tactics, restrained transparent upper ledgers, SystemFont serif heading/order/Fight text with Cyrillic fallbacks; preserve real state and input.
- [x] Extend original real-scene smoke for new ornament children, input noninterception, Cyrillic-ready font overrides and geometry.
- [ ] Confirm official Godot 4.7.2 native import/smoke in Actions; fix any parse or rendering errors.
- [ ] Request actual post-D296 1280×720 screenshot before aesthetic acceptance; inspect 3/4/5 tactics, title clipping, mouse clicks, right target preview and special objective.
- [ ] Only after approved Battle art consider other DS3 surfaces. DS2 backup stays immutable.

## D295 — User-selected second Battle DS3 concept (2026-10-20)

- [x] Reject D293 screenshot as still visually cheap (flat panels against excellent approved painted arena).
- [x] Present two actual visual proposals; user chose **second, lighter minimal Gothic** direction.
- [x] Implement scoped real Godot Battle header, centered tactical command frame, separate right Fight action, optional objective away from Fight, restrained bronze/ruby decoration, preserve 3–5 authentic tactics and mechanics.
- [x] Extend real-scene native smoke to assert new geometry and original action / unit contracts.
- [ ] **Review new D295 Godot 4.7.2 CI**, fix any parser/UI errors before art signoff.
- [ ] **User screenshot** at 1280×720 in real Godot: check long encounter title, 3/4/5 unlocked tactic widths, alternative objective, target-preview/Fight click and unit feet.
- [ ] Do NOT migrate Reward/Shop until Battle art review. DS2 restore branch remains immutable.

# Misdeal — Active Roadmap

## D294 — Handoff checkpoint for next chat (2026-10-20)

- [x] Preserve the complete DS3/D293 session context in [D294_NEW_CHAT_HANDOFF.md](../../D294_NEW_CHAT_HANDOFF.md); primary full-project DS2 rollback branch untouched.
- [x] D293 real Battle native Godot smoke PASS: [run 39399922113](https://github.com/zampolit73/Misdeal/actions/runs/39399922113).
- [ ] **Next:** user runs `git pull`, supplies real D293 Battle preparation screenshot. D292 screenshot was rejected; new D293 visual is still unapproved.
- [ ] Check legibility, inset-to-text stacking, ruby Fight and tactic states before further changes or reward/shop DS3 rollout.


## D293 — Correct rejected Battle DS3 visual direction (2026-10-20)

- [x] User explicitly rejected D292 Battle visual after native screenshot, as being dark flat boxes rather than DS3.
- [x] Replace superficial reskin with a material-based actual Godot Battle command tray: inset tactic tokens/scroll, bronze hardware and existing approved D287 genuine gilt fragments, red primary action with heraldic ruby crest, engraved upper run/encounter ledger inlays.
- [x] Keep approved arenas, unit feet and HP, all 3–5 real tactic Buttons, dynamic selected highlights, Fight/Continue/Preview, tooltip/action and RunState unchanged.
- [x] Official Godot 4.7.2 native D293 regression PASS ([run 39399922113](https://github.com/zampolit73/Misdeal/actions/runs/39399922113)) for painted ornament files, panel structure and live tactical switching.
- [ ] **Visual gate:** after `git pull`, user screenshot in real Godot of the new Battle preparation screen at 1280×720. User has NOT yet approved D293. Review for overwhelming ornament, click coverage, small font and arena visibility. If rejected, revert D293 scope rather than insisting on it.
- [ ] Only after actual user approval continue DS3 rollout beyond Battle.


## D292 — Screenshot-driven battle DS3 tuning (2026-10-20)

- [x] First live D291 Battle prep screenshot received: arena/sprites/feet/HP readable, tactical bar visually plain and chosen button weakly differentiated.
- [x] Refine just Battle DS3 skin: selected tactic with warm contrast and synced 2px inlay; subtle less-opaque bottom plates and single metal hairline; improve placement hint contrast.
- [x] Actual native Godot 4.7.2 Battle smoke PASS ([run 39398661063](https://github.com/zampolit73/Misdeal/actions/runs/39398661063)), preserving five tactic controls, Hunt→Formation highlighting, real units and existing arena coordinates.
- [ ] User refreshed screenshot after `git pull`: check selection readability on actual art and confirm bottom HUD does not obscure actors. This remains an aesthetic gate, not an automated one.
- [ ] After visual signoff only, continue DS3 on rewards/shop or other screens, without altering combat or approved arenas.


## D291 — Next DS3 pilot: combat HUD (2026-10-20)

- [x] User posted new D290 Table screenshot: baked deck count collision eliminated; top header/Wizard bar less cluttered; two painted offer cards preserved.
- [x] Add scope-limited DS3 panels and original 5 dynamic tactic-button skins to production Battle, without changing battle geometry/actors/AI/RunState, at `scripts/battle/battle_ds3_pass.gd`.
- [x] Native official Godot 4.7.2 real Battle boot and tactic toggle/arena geometry smoke **PASS** ([run 39397929958](https://github.com/zampolit73/Misdeal/actions/runs/39397929958)).
- [ ] User native 1280×720 screenshot of actual pre-fight Battle and, if useful, during combat. Review overlap/contrast/hero feet/tactic selection. Fix only screenshot-evidenced issues before wider DS3 rollout.
- [ ] Continue reward/shop DS3 only after visual acceptance of Battle; no wholesale scene replacement.


## D290 — DS3 screenshot-backed corrections (2026-10-20)

- [x] Real D289 Table screenshot found baked-static 22 beside live deck count 37, and two layers of metal corner decoration DS2 + DS3.
- [x] Patch only D290 Table DS3: extend number mask and hide old two-panel corner overlay while keeping single thin DS3 outlines, all original artwork and real 2-card actions.
- [x] Native Godot 4.7.2 extended real two-offer Table smoke PASS: https://github.com/zampolit73/Misdeal/actions/runs/39396611590
- [ ] Compare D290 in fresh native Godot Table screenshot after pull; ensure single deck counter, preserved caption and calmer top chrome before moving to Battle HUD.


## D289 — DS3 Table-only live visual pilot (2026-10-20)

- [x] Apply DS3 copper/obsidian low-density chrome to peripheral live table HUD, Wizard line, Squad/Fate Spread buttons, actual Deck/Discard labels and Wizard Wager action panel, **after** existing DS2 styles.
- [x] Preserve BOTH physical 272×338 live encounter cards, D278 painterly frames/parchment/art, separate Hold controls, Lore RMB, 12-card Fate Spread and all two-offer RunState data.
- [x] Native Godot 4.7.2 two-card Table startup + live controls regression PASS ([D289 Actions](https://github.com/zampolit73/Misdeal/actions/runs/39393893259)); D274 original card-art contract regression PASS.
- [ ] User Godot screenshot at 1280×720 of normal Table with two offers. Assess frame weight, contrast, Wizard copy, card spacing, only actual issues to fix. Not yet visually signed off.
- [ ] Next, after accepting Table visuals, trial compact DS3 Battle HUD separately; original arena/units/tactics and combat mechanics must be preserved.
- [x] DS2 rollback branch remains immutable; D289 changes reversible by reverting DS3-specific commits.


## D288 — DS2 safe checkpoint, staged DS3 rollout (2026-10-20)

- [x] Record entire pre-DS3 `main` as verified immutable `checkpoint/ds2-pre-ds3-2026-10-20`, commit `4cbd206`, plus safe restoration instructions.
- [x] Introduce `scripts/ui/misdeal_ds3.gd` opt-in tokens/surfaces/action styles. Retain DS2 UIKit and all locked artwork as they were.
- [x] Exercise DS3's visually neutral, exact D287 panel style implementation on the live Squad Dossier; extend Godot headless regression checks.
- [x] D288 official native Godot 4.7.2 regression **PASS** ([run 39392900520](https://github.com/zampolit73/Misdeal/actions/runs/39392900520)); request screenshots only for later **visible** DS3 screen changes.
- [ ] DS3 pilot on one selected real screen (prefer Table, not generated three-offer concept), preserve actual two-offer UX, card data, fate spread and callbacks; real screenshot before rollout.
- [ ] Battle DS3 chrome pilot later, preserving autobattler behavior, enemy art and arena space; separate screenshot + fight→reward→table QA.
- [ ] Rewards, shop and secondary UI migrate only when previous screens and UX are accepted.


## D287 — Approved Squad Dossier final art direction (2026-10-20)

- [x] User approved the final richer third-layout dossier artwork.
- [x] Integrate UI-free genuine painted ornament from that source as small independent transparent WebPs, leaving real hero portraits, labels, stats, party effects, upgrade and relic data live.
- [x] Add ornamental crests and corners, dark medieval relief, progress diamonds, medallion relic holders; improve panel hierarchy with unchanged Battle/RunState.
- [x] Official native Godot 4.7.2 D287 base art CI PASS ([run 39390179653](https://github.com/zampolit73/Misdeal/actions/runs/39390179653)).
- [x] Extended D287 native decorative UI/data smoke PASS ([run 39390304778](https://github.com/zampolit73/Misdeal/actions/runs/39390304778)).
- [ ] User-native D287 1280×720 screenshot, including empty relics and live role switch; correct only actual observed issues.


## D286 — Dossier screenshot correction (2026-10-20)

- [x] Real D285 screenshot diagnosed: tall hero card had severe vertical black bands; stats too tiny and footer crowded.
- [x] D286 screenshot-directed UI-only correction committed `f6e5039`: cover-mode portrait, stronger stat hierarchy, larger progress/relic markers, multi-row footer; real RunState unchanged.
- [x] Official native Godot 4.7.2 smoke PASS ([Actions 39387267091](https://github.com/zampolit73/Misdeal/actions/runs/39387267091)).
- [x] D286 screenshot received: top/bottom voids removed; Knight face, sword and shield readable; stats and footer improved. This is a visual checkpoint, **not explicit user final approval**.
- [ ] Optional restrained art/UX pass on the sparse right progression/relic panels and empty states to better match approved third concept; avoid fictional perks or arbitrary decorations. Keep role/RunState logic unchanged.


## D285 — Squad Dossier third visual option integrated (2026-10-20)

User selected **third** of three rendered dossier design concepts (hybrid: left portrait roster, tall central hero card, clear middle stats and role text, right progression/relic panels, segmented party footer). Implementation is in `scripts/ui/squad_dossier_v3.gd`, wired to actual `scenes/table/squad_status.tscn` and `scripts/table/squad_status.gd`; real RunState data/role switching, upgrade counts, relics, solo modifiers and close preserved. Native Godot 4.7.2 regression initially failed due inferred `selected` boolean type; fixed in commit `2b9e2c5`. Native D285 Actions **PASS**: https://github.com/zampolit73/Misdeal/actions/runs/39386342756. **User screenshot visual validation still OPEN**: ask for one 1280×720 screenshot of real dossier and address only observed differences. This is not a pixel-perfect reproduction claim. No combat/balance changes.


## D283 — User-approved arena replacement (2026-10-20)

- [x] Integrate exactly chosen Bone Ritual and Firing Square 1280×720 scene art into the existing two `AuthoredBattleBackdrop` production mappings, with unchanged gameplay and rollback.
- [x] Provide native Godot 4.7.2 image decode/texture sanity smoke and update art gallery, source-hash notes and handoff.
- [x] Native Godot 4.7.2 D283 workflow **PASS** ([Actions 39374993074](https://github.com/zampolit73/Misdeal/actions/runs/39374993074)); user subsequently answered **«Все ок)»** to the requested local test. Treat this as no-blocker acceptance of both replaced arena artworks; no screenshot independently attached or full-route metrics claimed.
- [x] `grave_crossfire` art review closed by user decision: **retain existing** `arena_redraw_v2/grave_crossfire.webp`; proposed new crossroads images are rejected for integration. No code or asset change. Revisit only if explicitly requested.


## D282 — Final ClassSelect chrome polish (2026-10-20)

User reviewed real native D281 screenshot and found the **full-HD clean-table background / character illustrations good**, requested a small final UI-only polish. Runtime commit `8c66148f075da4fed0043c38228d25c5abe51deb` leaves the **1280×720 D281 source image, 272×338 D278 bronze hero cards, original three portraits, source UnitData HP/damage, solo hero and RunState, Battle/Table/Fate Spread untouched**. Visual changes: reduced the black top title slab to translucent narrow aged-bronze edging; moved Wizard dialogue from Y243–283 to a restrained, readable line in a separate thin band at Y98–136 (actual text Y103–131); added a mild bottom caption strip and larger readable 13pt explanatory text at Y688–711; improved crimson/bronze confirmation bevel; the selected hero now gets a **visible persistent 3px gilt rim OVER the illustrated card frame** (2px soft outline on hover; other hero cards modestly dim). Source-backed native Godot 4.7.2 import/scene/hover/selection/reselection/confirm/solo smoke PASS: https://github.com/zampolit73/Misdeal/actions/runs/39322918562. **User native 1280×720 D282 screenshot and final artistic acceptance remain OPEN**. Next: `git pull`, new ClassSelect screenshot idle and chosen, check header/line/readability and selected rim. No more speculative repaint without screenshot evidence.


## D281 — Fix D280 screenshot blur and logo rectangle (2026-10-20)

User's real 1280×720 Godot screenshot **REJECTED D280's art**: the 640×360 / 11,320-byte backdrop had been stretched 2×, destroying detail, with a hard dark rectangle in the PNG logo. D281 implementation commit `5b40b285` replaces it with **native 1280×720** WebP (`assets/pixel/class_select/d281_clean_table_hd.webp`, 168,948 bytes, SHA256 `7464edde5990b53a6d1ec8d1646e96080c9944be0a4a79e04bdba6689d5f28e1`) derived directly from the EXISTING 1672×941 clean wizard/table original at high quality, not upscaled from the bad D280 copy. Scene uses reusable `scripts/ui/runtime_webp_texture.gd` (no runtime resize), removes the 4 D280 Base64 chunks and obsolete loader, and keys out the original logo's dark matte with `shaders/class_select_logo_key.gdshader` on ClassSelect ONLY. Existing painted portraits/272×338 cards, source stats on hover, selection and confirmation, Table, Fate Spread and RunState unchanged. Official Godot 4.7.2 asset hash/scene/interactions PASS: https://github.com/zampolit73/Misdeal/actions/runs/39320810866. **Native user aesthetic re-check of D281 still OPEN.** Next: git pull, screenshot ClassSelect at 1280×720; check wizard and candles are sharp and logo's dark square is gone. More detail: docs/D280_CLASS_SELECT_CLEAN_TABLE.md.


## D280 — Clean three-fates class selection (2026-10-20)

User approved a final pure ritual-table ClassSelect: no baked HUD, no old offers or masked background UI, restrained heading, three existing hero cards, authentic hover HP/damage and separate crimson confirmation. Code commits a9b3cbeb, 52571357, 33f53350 now replace D279R screenshot with a NEW clean wizard/table painting (no old cards, buttons or counters). A single 640×360 UI-free WebP (11,320 bytes, SHA256 8005eca284768611b923cdf8b87f9a8f4db0554dd4a7e4d6277925c27a6d93fe) is reconstructed from four exact Base64 fragments by scripts/class_select/class_select_clean_backdrop.gd. D279R OldOfferObscurer and all fake cover plaques/FateTitle are removed. Real Misdeal logo returns; softer title at Y42-85, dynamic Wizard commentary at Y243-283, existing three 272×338 D278 framed cards at Y292-630 and confirm at Y640-682. Original Knight/Ranger/Mage portraits and .tres stats and solo RunState routing unchanged. Production Table and Fate Spread untouched. Official native Godot 4.7.2 asset-integrity, import and interaction smoke PASS: https://github.com/zampolit73/Misdeal/actions/runs/39318175090. THIS IS NOT THE USER'S 1280×720 ARTISTIC APPROVAL. Background source integrated at 640×360 for reasonable runtime footprint; review whether higher-res is necessary based on actual Godot screenshot. See docs/D280_CLASS_SELECT_CLEAN_TABLE.md.


## D279R — Screenshot FAIL: baked Table UI beneath ClassSelect; first-pass scoped concealment (2026-10-19)

Actual user Godot screenshots of D279 (idle and selected Knight) showed SEVERE art layering defect: background `assets/pixel/table/approved_variant_c/table_exact.webp` is a **FULL painted mock with baked HUD, WizardLine, FateSpread action, two old encounter cards, Hold controls, Deck/Discard counters**, NOT a UI-free photographic background. D279 wrongly used that image under three new live hero Buttons, so ghost card names, hold buttons and table UI remained visible. D279 native CI PASS was ONLY functional and did not imply visual approval. Mark D279 original layout **visual FAIL**.

Repair commits `419e0af`, `87e058c` and diagnostic cleanup `f7faba0`: **ClassSelect-only** occlusion layers `TopHeaderPlate`, `TopRightCover`, `FateSpreadCover` and shader-backed `OldOfferObscurer` conceal the known baked old UI; relocate ClassSelect Title + Wizard reaction into a small top bronze banner, not across the wizard face. Original hero portraits, D278 card trim, true UnitData HP/damage on hover, selection/confirm logic and three classes untouched; **production Table background is not edited**. Native Godot 4.7.2 load/role/confirm test PASS at https://github.com/zampolit73/Misdeal/actions/runs/39315102093 and https://github.com/zampolit73/Misdeal/actions/runs/39315252479. These are structural checks, **USER VISUAL RE-REVIEW STILL OPEN**. Note: old deck/discard art outside the occluded central play area is still baked into the source; an actual independently approved clean tabletop background remains the long-term proper replacement for this stopgap. Never mistake legacy baked `table_exact.webp` or `table_wizard_layer.png` for clean background. See `docs/D279_CLASS_SELECT_TABLE_UI.md`.


## D279 — Class choice screen on actual approved cursed table (2026-10-19)

User chose the understated three-card concept matching existing D278 tabletop colors and requested implementation, with clean idle state, real HP/damage shown on hover, Wizard commentary, persistent click selection and separate `ПРИНЯТЬ ЭТУ СУДЬБУ` confirmation. Implementation code commit `3d6476b`: `scenes/class_select/class_select.tscn` replaces giant opaque 1140×622 menu with the **existing approved Variant C `table_exact.webp` backdrop** and three 272×338 independently painted v7 portraits on warm parchment with the existing D278 transparent bronze frame. On hover, show HP/damage sourced from actual `resources/units/{knight,ranger,mage}.tres`, while normal card state retains class title/role/description; Wizard line reacts without changing narrative canon. Clicking a card only sets the highlight, dims others and activates separate confirm; **only confirmation calls `RunState.choose_protagonist(role)` then original Table routing**. Keyboard arrows cycle roles; Enter confirms only a selected role. No stat rebalance, starter party additions, new game narrative choices or Fate Spread changes. Official Godot 4.7.2 import + **full real-scene regression PASS** (https://github.com/zampolit73/Misdeal/actions/runs/39312723690): all three art/card resources loaded, source `.tres` stats verified, idle/hover and reselect work, **RunState stays untouched until confirmation**, then confirmation yields exactly the selected solo Mage. Standalone test harness adjusted in `86c59f4`; final extra confirm smoke `dd72b1c`. User native 1280×720 artistic acceptance **OPEN**. See `docs/D279_CLASS_SELECT_TABLE_UI.md`.


## Act I «Обещанный рассвет» — narrative production track (2026-10-19)

- [x] Approve hero sacrificed castle to save country but sent truthful no-relief order.
- [x] Approve **Chancellor forged letter; Commandant later learned truth and continued lying; Commandant = Bone Warden XIII**.
- [x] Author 20-day siege chronology, 12 draft letters, 39/39 current-card clue hooks and conditional XIII scene draft in [story bible](../../ACT1_PROMISED_DAWN_STORY_BIBLE.md).
- [ ] Settle specifics left open: actual origin/price of undead oath, Wizard relationship to events, name/localization details and finale consequence balance.
- [ ] Implement minimal tactile DS2 table slice: inspect two dispatches, compare two seals, log evidence and show one consequential Wizard response; test native Godot before broad rollout.
- [ ] Extend short optional clues across multiple cards/tiers, preserving random 12+XIII and existing event decisions; add QA seeded runs with sufficient/insufficient clue cases.
- [ ] Implement Warden identity reveal and final strategic choice in a separately reviewed/game-tested pass; current run_end is still a stats-only screen.

**Story-only now:** Act1 39/45, code, art, balance and final UX unchanged. The older «Narrative workstream: Siege mystery» list below is historical/superseded where it asks the team to select culprit.

## Narrative workstream: Siege mystery (approved direction; implementation not started)

- [x] Approve core twist: commander sacrificed castle to save country but sent **truthful** no-relief order; third party forged promised-rescue letters. Protagonist's tragic command responsibility remains.
- [ ] Propose and choose culprit, motive, what garrison knew, and supernatural mechanism of undead; validate against the current intro and three selectable protagonist classes.
- [ ] Write compact branching clue map using all 39 current Act I cards, with overlapping discovery paths suitable for randomized I–XII.
- [ ] Design first tactile tabletop investigation vertical slice (inspect letter, compare two seals, reveal consequential option) without bloating UI or requiring extra clicking on every deal.
- [ ] Plan XIII Warden revelation and final castle-vs-country choice after user approves detailed narrative; only then modify actual story/card events and test normal Godot gameplay.

Detailed non-code brief: [ACT1_SIEGE_MYSTERY_DIRECTION.md](../../ACT1_SIEGE_MYSTERY_DIRECTION.md). Act I currently 39/45; code and gameplay unchanged.

## D278 — Native screenshot review (2026-10-19)

User supplied three actual Godot tabletop screenshots after pulling D278: regular two-offer composition (Moon Seal + Whispering Well), raised/hovered card, and explicit RMB full-lore modal. Review: newly painted gold-bronze border is visibly present on BOTH original live illustrated cards, no evident opaque art/text overlay, Russian titles/descriptions and crimson Choose actions remain legible; raised-state and held tabs are visible; inspection modal is clean, readable and separate. Subtle gold edging is visually heavy near the corners, but no screenshot-proven blocking issue. **Native screenshot visual QA: no evident blockers; formal artistic approval not explicitly stated by user**. No new functionality or mechanical changes requested in this screenshot-only turn. Recommend pausing frame micro-polish and prioritizing a separately discussed tactile/lore interaction on the cursed table; preserve current D278 graphics for rollback. Act1 remains 39/45.


## D278 — Actual transparent painted metal frame on tabletop offers (2026-10-19)

User authorized replacing the previously procedural D277 decorative fittings with a true stand-alone graphic frame. Runtime committed in `6fcdf100`: an artistically sourced, cropped and alpha-isolated 272×338 WebP frame (`SHA256 94c1991dd4ea421b566bf5e6782fba9c04387cb6b4da97b31f0091754128f6b9`, 5088 bytes). Binary-safe GitHub storage uses four precisely verified 1696-character UTF-8 Base64 fragments `assets/pixel/table/offer_frame_d278_{1..4}.webp.b64` rather than baking a full reference screenshot. `scripts/table/table_offer_frame_asset.gd` concatenates, verifies dimensions/transparent center and provides ONE cached `Texture2D` to both `scripts/table/table_offer_skin.gd` live cards. Only graphic ornamentation changes: original dynamic illustration, original parchment, titles, event text, crimson Choose, Hold and RMB examination all remain Godot controls. Old D277 corner engravings hidden for visual cleanliness; kept intact for rollback. Official Godot 4.7.2 D278 exact-source hash / transparent-image decode / two-live-card smoke **PASS** (https://github.com/zampolit73/Misdeal/actions/runs/39296402449); user's native 1280×720 artistic review remains OPEN. No changes to Fate Spread Variant C, Wizard, party/battle, card pool 39/45, Court/D264, KARAMBA73. See `docs/D278_PAINTED_FRAME_INTEGRATION.md`.


## D277 — Production antique parchment and engraved cards (2026-10-19)

User requested immediate implementation after visually verifying D276 two-card + RMB lore UI. D277 code commit 0d3a1b9 modifies ONLY presentation: more nuanced deterministic aged-paper shader, engraved corner fittings and wax/bronze rivets, warm bronze offer borders, hover-dependent crimson/gleam on the existing Choose plate, and restrained ornamental trim around the compact RMB lore dialog. Existing painted encounter art remains independent; RunState, LMB Choose, RMB lore, hold, mark, dealing, Fate Spread I–XIII, wizard and 39/45 Act1 remain unchanged. Official Godot 4.7.2 D277 import/component test PASS: https://github.com/zampolit73/Misdeal/actions/runs/39293886000; **DO NOT assert user visual sign-off before new native 1280×720 screenshots**. Details: docs/D277_TABLE_ART_PASS.md.


## D276 — Screenshot-accepted D275 usability, compact art-polish in main; native visual QA pending

2026-10-19: User provided TWO native 1280x720 Godot screenshots: (1) intentional RMB lore examination modal for `ПЕПЕЛЬНЫЙ ПРИВАЛ`; (2) ordinary two-card table with `ПЕПЕЛЬНЫЙ ПРИВАЛ`, `КОСТЯНОЙ ДОЗОР` and Wizard Mark. **D275 hover obstruction is resolved in these actual screenshots**: offers remain visible and readable, and full lore appears in a separate modal. New visual issue: oversized empty space in 760x440 lore window and flat card trim. D276 scoped polish reduced inspect frame to 720x364 centered at (280,178), removed redundant under-art instructions, balanced artwork/title/scroll area, added two restrained engraved detail lines and a quiet emblem; cards gained an inner bronze line, art rims and an action divider. Read-more hint contrast improved. Original approved art and Background, single/duo/trio gameplay, card choice/hold, Fate Spread I–XIII, Wizard Mark and 39/45 Act1 pool unchanged. Commits 141e2b0 / a783f66; source-integrated, native Godot visual review of the **D276 pass** is still required. See docs/D274_TABLE_PARCHMENT_UI.md.


## D275 — Native screenshot: hover popup still obscured choice; inspect on RMB instead

2026-10-19: User's follow-up 1280x720 Godot screenshot proves D274R wrapped 318px tooltip is technically legible but **still covers card names, descriptions and red choose buttons**. Reject hover tooltip behavior as UI/UX failure, despite technical D274 green smoke. D275 now has **no automatic offer-card tooltip**: pointer hover only lifts card and previews Wizard line; **RMB on card** opens a dedicated framed inspect window with original art, FULL original Russian description and scrollbar; close by ESC, close button or outside click. A visible bottom-table hint advertises RMB; LMB retains original card selection, hold controls and all RunState logic stay unchanged. Implemented in commit 23adc330, Godot 4.7.2 native import and D275 inspect-panel smoke PASS (https://github.com/zampolit73/Misdeal/actions/runs/39290459465). This is presentation-only, no card art/Fate Spread/combat rewrite. Accept artistic quality only after native screenshot review, not solely CI. Read docs/D274_TABLE_PARCHMENT_UI.md. Act1 39/45, Court/D264, KARAMBA73 unchanged.


## D274R — Native screenshot visual FAIL repaired; re-review pending

2026-10-19: Real user 1280x720 Table screenshot revealed an unwrapped native Godot stock tooltip displaying long Russian card lore across BOTH parchment cards; earlier D274 technical CI did not guarantee visual acceptance. The problem was tooltip popup width, NOT duplicated card node labels. Commit 16107bb switches both live offers to a bounded 318px wrapped bronze/dark tooltip, darkens parchment title/type ink, and keeps hold tabs above hover-raised cards. The Godot 4.7.2 D274 component/long-Cyrillic-tooltip regression workflow PASSED: https://github.com/zampolit73/Misdeal/actions/runs/39289351602. Artistic verdict after user git pull remains OPEN. Do not change approved Wizard/table/Fate Spread, artwork, Act1 39/45, D264/D271, or KARAMBA73. Full handoff: docs/D274_TABLE_PARCHMENT_UI.md.


## D274 — User-approved parchment Table offer-card UI in main; native review open

2026-10-19: Implemented the selected TWO-card hybrid at 1280×720: 272×338 parchment cards, original large CardArtCatalog illustrations, ink Cyrillic copy, crimson inline ВЫБРАТЬ face, bronze УДЕРЖАТЬ tabs, full description via tooltip. Only normal-deal Table card presentation changes; all original RunState choice/hold/mark/meddling/wager transitions, Wizard, approved Variant C Fate Spread, and art assets remain unchanged. Act1 stays 39/45 (#39 released), D271/D264/KARAMBA73 intact. Main code e1b32fd; official Godot 4.7.2 D274 import and actual Table component smoke CI PASS (https://github.com/zampolit73/Misdeal/actions/runs/39288370462). **User native visual acceptance is still pending**: test hover, held, marked, boss/single, long Cyrillic and real choice transitions. See docs/D274_TABLE_PARCHMENT_UI.md.


## D273 — COMPLETE: Court #39 released into Act1 39/45; prepare D274

- [x] D271 genuine painted 1280×720 character-free Court arena visually accepted by user; D270 flat SVG explicitly rejected and no longer active.
- [x] D272 all 75 approved D267 rich exported poses structurally independently validated: 3px+ safe alpha gutters, all unique, 15 unused cells clear. **27 source flags remain visual pointers, not proven output-cut frames**.
- [x] **#39 released**: target_path connected; `RunState.ACT1_CARD_IDS` now **39/45**, no Fate Spread / party / balance rewrite.
- [x] [Godot 4.7.2 actual ordinary dealt #39 → Court 4 originals + red verdict + D271 → Reward → Table PASS](https://github.com/zampolit73/Misdeal/actions/runs/39264156351); 6 real Party/Formation boot cases and 54/54 functional cases green. [Original SHA/native rich gallery CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/39264427458).
- [ ] Future QA if gameplay video demonstrates Bailiff death/grip or foot defects: one bundled targeted fix, preserve original D267 identity. Not a reason to call technical release unverified.
- [ ] **D274:** plan next #40 based on original enemy identities/mechanic and D168 2–3 genuinely rendered *card illustration* choices before final artwork selection. No unapproved underlying redesign. [Current handoff](../../D273_NEW_CHAT_HANDOFF.md).


## D271 — ACTUAL PAINTED COURT IN MAIN; Godot native PASS, artistic user verdict next

The previously rejected D270 SVG has been replaced in real **Court-only** QA Battle by the genuine full-resolution painted D271 WebP b64 (1280×720; SHA256 `1eb45164d9c7418fb9c459d18c0640935452266aeecbb04d1e9d7bd527af8784`). [Godot 4.7.2 full D271 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/39261648732): source bytes, 1280×720 texture, F6 **B** D265/D271 comparison, **L/G**, six real Battle setups, 54/54 Court BattleUnit simulations and QA-only Fight→Reward→Table. The old "not transferred" D271 notes below are HISTORICAL/SUPERSEDED. Need native visual acceptance from user, then rich D267 ×1 animation review/27 flags, then separate #39 ordinary-deal release. Card #39 still UNRELEASED, 38/45, D261/D264/#38/KARAMBA73 unchanged. [D271 verified report](../../D271_PAINTED_COURT_NATIVE_PASS.md).


## D271 — Court D270 SVG was rejected as placeholder; painterly arena restoration

- [x] Recorded user's native screenshot feedback as **artistic FAIL of D270**, despite its technically successful Godot CI.
- [x] New detailed **actor-free** Court painted 1280×720 visual candidate prepared from generated architectural art, recropped to remove lower ledges/steps so **screen y532–710 is entirely floor**.
- [ ] **BLOCKER:** transfer candidate WebP from chat artifact to GitHub asset without loss, stage exact actual image (not another programmatically drawn flat SVG). It is *not live yet*. Keep D265/D270 rollback.
- [ ] Native 1280×720 Godot real Battle image QA, user visual inspection, full 54-case QA plus Battle→Reward→Table, and D267 original full animation 27 source-edge review.
- [ ] Only after real artistic acceptance release card #39 separately; currently **38/45**.


## D270 — Editable actor-free Court battlefield staged, technical PASS; art review remains

- [x] Independently authored complete original *empty* Gothic tribunal D270 SVG; actual Court-only Battle uses it in QA at 1280×720. Existing D265 art remains for instant rollback; **B** in F6 compares both.
- [x] Separate native 1280×720 Godot SVG raster/opaque floor contract; **B/L/G** QA toggles no gameplay/geometry changes.
- [x] [Godot 4.7.2 native D270 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/39255650012): new art, six real boots, 54 Court `BattleUnit` cases and direct unreleased QA Fight→Reward→Table.
- [ ] User-native **art quality** verdict at ×1 (B toggles D265 vs D270): SVG currently candidate, **not accepted painterly final**, preserve DS2 / D261 original style and D264 lower floor.
- [ ] Full D267 original rich sprite motion ×1 review/27 source-edge flags, fix only real Bailiff death or grip issues as a batch.
- [ ] Export final user-accepted arena safely and rerun native smoke, then separate #39 **ordinary dealt** release to 39/45. **Currently 38/45**. [D270 handoff](../../D270_NEW_CHAT_HANDOFF.md).


## D269 — Court upper-scene local atmosphere verified; full illustrated arena next

- [x] Added Court-only upper-vault subtle moon shafts, four original-brazier warm flicker and sparse motes, strictly **above** D264 lower combat terrace. Existing D265 provisional bitmap unchanged.
- [x] F6 genuine Court Battle QA now supports **L** upper light on/off, **G** exact lower legal floor debug highlight, both non-invasive/QA-only; independent D269 real F6 contract.
- [x] [Official Godot 4.7.2 native CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/39252464563) incl. new D269 L/G checks, six Court Battle startups, 54 functional balance fights and true *direct-QA* Reward→Table.
- [ ] **Next art production:** actor-free **genuinely rich Court arena** (replace D265 temporary schematic) tied to D261 second selected card atmosphere; lower D264 floor unchanged, no painted characters/UI.
- [ ] Native ×1 visual review D267 all 75 poses and 27 source-edge flags; grouped repairs only for visibly broken frames.
- [ ] Final bitmap/native 1280×720 screenshot and route QA, then distinct gated #39 release and ordinary dealt-card test. **38/45 live now.** [Current handoff](../../D269_NEW_CHAT_HANDOFF.md).


## D268 — Court functional QA verified; ONLY art and release gates left for #39

- [x] Character-free QA Court arena integrated into actual Battle, correct D264 lower combat floor, removed unrelated Crypt effects; final painted backdrop NOT finished.
- [x] Real Court F6 1/2/3 hero × two-formation launcher, plus D267 rich animation F6 pause/frame-step/27-warning navigator.
- [x] 54 original Court BattleUnit matrix, six real Court Battle startup checks, and direct unreleased Battle→Reward→Table test: [official Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/39249979969).
- [x] Court-only measured balance pass: **54/54 wins, 0 timeouts**, mean remaining HP **83.84% / 75.54% / 80.16%** solo/duo/trio, 2 individual trio casualties. Marked hero held by Bailiffs for all 7,694 live active samples, 0 artificial redirect needed. [Full data](../../D268_NATIVE_COURT_BALANCE_AND_ROUTE_PASS.md).
- [ ] One genuine x1/x2 visual QA for all 75 original D267 sprite poses, inspect 27 source-edge warnings and repair actual defects, especially Bailiff death/halberd/shield.
- [ ] Finished richly illustrated **actor-free** tribunal replacing still-schematic D265 QA background, preserve bottom floor screen x40–1268/y532–710.
- [ ] Then final art-enabled native QA and separate intentional release card #39 to 39/45, including ordinary dealt-card smoke. **Currently 38/45 live, card #39 target_path empty**. [Current handoff](../../D268_NEW_CHAT_HANDOFF.md).

## D267 — Approved PNG import and rich 75-frame recovery DONE; user F6/release gates open

- [x] All three exact approved PNG sources and three clean-alpha D267 rich 25-frame atlas files committed; 75/75 structural PASS.
- [x] Strict Court role library QA-stage integration and native Godot 4.7.2 combined x1/x2 preview CI PASS.
- [ ] Visual F6 review of **27 original source seam warnings** (Judge 5, Scribe 0, Bailiff 22), including Bailiff death poses.
- [ ] Rich empty tribunal (D265 still QA), real 54-case new battle balance, Fight→Reward→Table, separate card #39 release to 39/45. Remains 38/45 LIVE now.

## D267 — Rich Court trio artistic direction approved; source import and native atlas conversion NEXT

- [x] User approved THREE detailed 1374×1145 transparent pose-sheet illustrations (Magistrate/Scrivener/Bailiff) after D266 stylized QA prototype review.
- [ ] Transfer unchanged three source PNGs from conversation to GitHub source archive; seam-aware compose 25 full original clean poses per role into 6×5×96, with 5 clear spare cells and planted feet.
- [ ] One F6 native x1/x2 motion review all five states/directions and real weapon/book grip; only then register real sprite assets. No art reconceptualization or micro-approvals.
- [ ] Refine character-free Court arena and test actual Battle/Reward and 54-case matrix; release #39 only when gates pass. Live **38/45**, KARAMBA73 frozen.

## D266 — Court three transparent 25-pose sprites structurally QA-ready, not yet approved rich game art

- [x] Three different 576x480 / 6x5x96 authored pose sheets: Judge, Scribe, Bailiff with 25 used and 5 empty cells each.
- [x] Independent 75/75 alpha-padding-and-uniqueness validation and Godot 4.7.2 x1/x2 three-role animation scene PASS.
- [ ] **NEXT D267:** enrich silhouette, bone/cloth shading, correct gripping hands, gait/death poses in one batch; single native F6 visual review, no per-frame signoff.
- [ ] Improve separate EMPTY Court arena beyond schematic QA; then stage original sprites in Battle, 54-case local balance and actual Reward→Table, release #39 only after passing.
- [x] Preserve selected D261 art, D264 lower combat floor, D260 #38, Act1 38/45, KARAMBA73.

## D265 — Richer Court background QA PASS; 3×25 original character-art source gate OPEN

- [x] New reproducible richer *character-free* tribunal QA WebP, separate from D263/approved D261 card, preserving D264 floor; Godot 4.7.2 F6 native decode PASS.
- [x] New unified **75-frame** structural, alpha, 2px-margin, spare-cell and pose-uniqueness audit, machine-readable: **0/75 originals accepted, all three Court atlases missing**; green audit process does not imply artwork completion.
- [ ] **NEXT:** batch draw/render all 75 original 96px cell poses, single Godot F6 1× / 2× movement/grip/feet review; no fake duplicate/mirror padding of missing art.
- [ ] Upgrade empty Court background beyond current schematic D265 QA, then native full Court Battle→Reward→Table and 54-case balance, deliberate #39 release to 39/45. Stay 38/45 live, KARAMBA73 untouched.

## D264 — Court combat bounds moved to lower floor (done); art still pending

- [x] Apply user RED-rectangle floor selection in actual Court Battle + F6 preview, not just a misleading visual overlay: screen `Rect2((40,532),(1228,178))`, `UnitsLayer` local `Rect2((20,436),(1228,178))`.
- [x] Court actors spawn on lower floor **above tactics HUD** before Fight, while AI remains bounded to entire lower terrace during battle; three party sizes and both formations retained. Existing other arenas / #38 unchanged.
- [x] Official Godot 4.7.2 floor preview PASS and real Battle 6-case bounds/verdict plus 54-case released #38 regression PASS; original D261 second card artwork unchanged.
- [ ] NEXT: three original full 25-cel transparent role atlases `mute_magistrate`, `ash_scrivener`, `bone_bailiff`; one batch with true x1 foot/grip/facing checks.
- [ ] Refine D263 geometric arena into suitably rich **character-free** Court scenery; D263 current file remains QA layout only. Then native full Battle→Reward→Table and Court 54-case balance, and deliberate #39 (39/45) release only after all gates.
- [x] Maintain live 38/45, DS2/Fate Spread and frozen KARAMBA73.

## D263 — Original character-free Court architecture candidate and honest art gate

- [x] Reproducibly generate a standalone **1280×720 empty** underground tribunal with stairs, throne, scales, candles, contiguous tactical floor; NO burned-in Court units.
- [x] Validate image size, lossless round-trip and Godot 4.7.2 scene decoding with approved D261 selected-card-art reference intact; F6 `court_of_the_mute_d263_empty_arena_preview.tscn`, G toggles legal floor.
- [x] Inspect exploratory sprite montage and reject as final: Magistrate ~24 miniatures, Bailiff ~18–20; Scrivener ~30 but opaque/composite, no clean grounded 6×5 sheet. Do NOT invent missing original poses or register false art.
- [ ] **NEXT D264:** make THREE full original clean-alpha sprite sheets (each 25 distinct = idle4/walk6/attack6/hit3/death6, 5 empty in 6×5 96px), coherent grip/facing and boots; single combined native F6.
- [ ] Refine current flat-color geometric floor into artistically acceptable **rich authored, character-free** scene matching selected second D261 portrait; current D263 asset remains QA only.
- [ ] Stage game-ready arena + rich original sprites, test full native 54-case Court balance and Battle→Reward→Table, then **release card #39 separately**. Keep ACT1 38/45 and KARAMBA73 unchanged.

## D262 — Court original combat roster and encounter-only red verdict targeting (QA technical PASS)

- [x] Stage **new** `mute_magistrate`, `ash_scrivener`, `bone_bailiff` `UnitData` with four original enemy instances and two formations; no borrowed enemy roles.
- [x] Implement original `verdict_target`: 1.4s conspicuous red warning on one hero, 2.5s focus from both Bailiffs, 3.6s rest; scribe death removes focus. Local controller only; no global AI, stun or guaranteed damage.
- [x] Hook exact Court encounter lifecycle into genuine Battle without exposing #39 in regular card pool; Godot 4.7.2 **6 true Battle startup cases and verdict contract PASS**, D260 38-card 54-case matrix regression PASS.
- [ ] **NEXT: batch-author 3 rich original 25-pose animated pixel-art atlases** `6×5×96px`, 5 alpha blank cells each; unique prop grips and planted feet, proper 1x facing/contact, one combined native F6.
- [ ] Original separate tribunal arena in the exact chosen card world's language: giant scales, ruined bench, walkable stone under units, NO baked unit illustrations; pass actual native art review.
- [ ] Native full 54-case solo/duo/trio×formations balance + Battle→Reward→Table; then explicit #39 activation **39/45**. Until then 38/45 live, original D261 card art and KARAMBA73 frozen.

## D261 — User-approved SECOND Court card art integrated in GitHub, native QA PASS

- [x] User chose **A `Суд безмолвных`**, a new tactical undead tribunal encounter; three original combat enemy types required, no reused costume swaps.
- [x] User explicitly chose **second** of three rendered illustration alternatives; source SHA-256 recorded and exact portrait-derived `448×274` WebP uploaded to GitHub, no repaint or regenerate.
- [x] New QA-only `court_of_the_mute.tres`, `CARD_PATHS` addressable entry, strict chosen-art loader, F6 preview. Godot 4.7.2 WebP integrity/native preview **PASS**.
- [ ] **NEXT D262:** new pixel art/complete animation packs (25 genuinely distinct frames per role) for Magistrate, Scrivener, Bailiff; one combined visual/motion QA, no micro-approvals.
- [ ] Original tribunal combat arena with walkable stone floor and recognizable huge scales. Scoped visibly telegraphed red `verdict_target` mechanics; no stuns, no global target AI changes.
- [ ] Native Godot real 3-party-size/two-formation battle+54-case regression and actual Battle→Reward→Table; only then release #39 to **39/45**, separate commit.
- [x] Keep #38 and Act1 **38/45 LIVE**, DS2/Fate Spread and KARAMBA73 unchanged.

## D261 — HISTORICAL: 3-way concept and pre-art review stage

- [x] Review latest `main`: Act1 **38/45** after released #38; DS2, Fate Spread, original new-enemy D143 and scene-first art D167/D168 rules remain.
- [x] Draft **three distinct next-card directions** in [D261 options](../../D261_CARD39_CONCEPT_OPTIONS.md): A mute skeletal court with encounter-local marked target; B haunted memorial garden with finite defensive ward; C stranger's epitaph choice event.
- [ ] **NEXT user selects A/B/C** (recommend A); no assumption that `«все ок»` picked a design.
- [ ] Show 3 actually rendered, non-repetitive art options under D168 for selected direction; wait for explicit choice before committing selected source image.
- [ ] Combat A/B requires 3 completely new original enemy roles, full 25-cel animation packets, novel localized mechanic and original arena, native solo/duo/trio balance and real Battle→Reward→Table; event C requires approved actual event choices and normal route validation.
- [ ] Only after all relevant gates release #39 to **39/45**. Until then keep Act1 38/45, no change to KARAMBA73.

## D260 — Card #38 released: Act1 38/45

- [x] Actual Godot 4.7.2 54-case local balance assessment: average remaining HP solo/duo/trio 79.7/69.2/74.6%, 54 wins/zero timeouts, 0/2/4 individual hero deaths, ~13–15s fights.
- [x] Compared previous D153 74/67/74% remaining HP; **accept existing five-enemy UnitData and x1.16 travelling light for initial release**, no generic buff inflation.
- [x] Explicitly add `black_lantern_road` in `ACT1_CARD_IDS`, now **38/45 live**; card art D200/arena D209/original full-five animations intact.
- [x] Official Godot 4.7.2 released Tier1 offer/choose→Battle win→Reward claim→Table PASS; post-release 54-case matrix PASS.
- [x] Provide `res://scenes/dev/black_lantern_d260_released_battle_preview.tscn` for direct user F6 (party/formation).
- [ ] **NEXT D261:** develop card #39 direction with user; D143 new enemies for any combat, 2–3 distinct rendered options before card art change (D168).
- [ ] Fix unrelated `approved_battle_direction.jpg` concept import only after tracing actual references; respond to reproducible visual crop issues from real gameplay. KARAMBA73 immutable.

## D259 — Original five-role production-format staging before card #38 release

- [x] Export source-preserving canonical D257 Guide/Acolyte/Archer 25-cel WebP to runtime `deck_expansion_v1`; cell-wise normalize source facing, validate 25 unique/5 clear per role.
- [x] Register all FIVE in strict shared library, preserving exact Sentinel/Bearer, `BattleUnit` behavior, enemy UnitData and original 37-card pool.
- [x] Fix QA-release card's missing `target_path` to point to original Black Lantern encounter; **not** added to deal pool yet.
- [x] Official Godot 4.7.2 full five-library-real-Battle preflight and 54-case functional regression PASS.
- [x] Correct invalid >4096 `z_index` values in real Battle HUD without changing layout ordering.
- [x] **Real headless Fight→Reward→Table PASS** in Godot 4.7.2: 3v5 win, Continue→Reward→Table/card completion using QA-only frame signal for native transition. User D258 reported no issues; visual critique remains feedback-driven.
- [ ] Make evidence-based local difficulty decision; 54/54 wins alone do not approve balance. Then release card #38 in **separate commit** to 38/45 only when gates pass. KARAMBA73 frozen.

## D258 — All five skeletons in real Battle QA and Godot CI matrix

- [x] Stage all five original rich enemy identities with full 25-pose atlases in isolated D258 real-AI 3v5 and genuine Battle launcher; correct left-origin Guide/Archer QA facing in memory only.
- [x] Godot 4.7.2 native headless source/scene smoke and **actual Battle preflight PASS** (eight BattleUnits, D253 light, two authored formations available, three D257 packs injected).
- [x] Rerun existing **54/54 real BattleUnit matrix functional PASS**: zero party defeats/timeouts, 18 wins per party size and class. Balance acceptance **OPEN**.
- [ ] **NEXT** real local F6 Fight→Reward→Table (trio/Перекрёсток, then solo/duo/Марш) plus original ×1 movement, prop/floor/HUD and lanternlight visual QA.
- [ ] Correct artistic, HUD or encounter difficulty issues from real game, run release smoke, register remaining three roles globally **only when complete**, then consider #38 38/45.
- [x] Preserve 37/45 live, original D244/D224 sprites and frozen KARAMBA73.

## D257 — Three complete character atlas repair candidates and one native art gate

- [x] Restore cross-cell pixels with a source-aware author for all three approved D255 silhouettes; stage three lossless 25-frame **QA-only** atlases via successful GitHub Actions.
- [x] Verify 75 distinct frames, 15 truly blank slots, 2px alpha margins and report 9/10/8 reconstructed source components. Apply local lower-edge contour trial; **11 original lower-cut source flags remain reviewable**.
- [x] Provide ONE combined D257 Godot gallery for all three roles, all states, both facings, and native ×1 scale.
- [ ] **NEXT** F6 visual art/motion review and repair defects, particularly sole contact and prop continuity; technical QC is not artistic sign-off. Only stage all three in real 3v5 upon acceptance.
- [ ] Actual D254 Battle→Reward→Table with solo/duo/trio and both formations; normalized 54-case balance matrix, crowding fix as needed; release #38 only after all gates. **Live pool remains 37/45**.

Updated: 2026-10-19 (D260 #38 released 38/45, release route and balance CI PASS; next D261).

## D256 — Current new-chat restart checkpoint

- [x] Archive complete D255 source files, 75 unique candidate sprites, per-frame QA report and F6 triple-character preview in GitHub.
- [x] Consolidate exact continuation and risks in `docs/D256_NEW_CHAT_HANDOFF.md`; align NEXT_CHAT_HANDOFF/INDEX/HANDOFF/PROJECT_STATE.
- [ ] **NEXT** correct D255 source-edge **12 Guide / 13 Acolyte / 9 Archer** frame warnings at original pose/prop level, verify 75 natural motions and true original rich silhouette. Only then one combined Godot F6.
- [ ] Register all three after actual artistic acceptance; native #38 real Battle→Reward→Table, normalized 54-case balance and release smoke. Until then ACT1 **37/45**, checkpoint frozen.

## D255 — Three complete character-art candidates in one batch; source cropping art gate

- [x] User positively received new visual direction for original Guide/Oil Acolyte/Archer; archive their three transparent full 25-pose illustrated sheets, distinct original silhouettes.
- [x] Reproducibly pack **three complete 25-frame** sets at fixed source scale into 576×480 RGBA lossless WebP, 75 unique/15 genuinely empty, inset margins correct, verify visible-pixel round-trip. One combined x1/x2.1 five-state left/right Godot QA preview created.
- [ ] Repair known **12/13/9 source-cell edge-overflows** (Guide/Oil/Archer) that sever airborne lamps/chain fire/cloth; inspect true motion quality internally. No provisional style regression or code-only fake uniqueness.
- [ ] After a clean full-batch art pass, one user-native combined F6 and real 3v5. Stage remaining three roles globally only if art approved; D254 real Battle→Reward→Table, 54-case balance and 38/45 card release still gated.
- [ ] Keep 37/45 released cards and KARAMBA73 unchanged.

## D254 — Original #38 real Battle QA route and party variation

- [x] Add `black_lantern_road` **ONLY** to RunState CARD_PATHS so a test session may resolve it; leave 37 ACT1_CARD_IDS exactly unchanged.
- [x] Add standalone F6 launcher for real Battle with solo/duo/trio and both authored formations. Temporary Guide/Acolyte/Archer 25-frame original QA art is injected per instance, Sentinel and Bearer use staged rich art.
- [ ] Native user F6 `scenes/dev/black_lantern_d254_real_battle_route_qa.tscn`: verify real Battle intro/tactics/lantern boost, win→Reward→Table, no engine errors. This is a technical route check, not final art approval.
- [ ] Full original clean rich Guide 25 cels, Oil Acolyte and Archer, then normalized 54-case balance/native final visual pass and #38 public 38/45 smoke. KARAMBA73 frozen.

## D253 — Dormant real Battle lanternlight hook for #38

- [x] Reuse D206 scoped light in normal Battle ONLY for exact original five-enemy `black_lantern_road` roster. Configure after normal units, start after Fight/intro, stop + restore on either battle result.
- [x] Preserve all other encounters, original battle data, D244/D224 staged art, live pool 37/45, KARAMBA73.
- [x] Local D251 matte cleanup test internally rejected as insufficient to fix compressed chain-attack motion and scale. No invalid art shipped.
- [ ] Rich original 25 whole posed frames for rigid triple-chain-lantern yoke Guide, then Acolyte and Archer, all with internal art QA.
- [ ] Godot-native actual #38 Battle→Reward→Table and 54-case party/formation matrix under released balance AFTER art is complete; release #38 only then.

## D252 — Native two-formation 3v5 visual-smoke gate closed

- [x] D251 user video: **ПЕРЕКРЁСТОК** native 3v5 ends win at 9.7 sec, all 3 heroes, 0 enemies; **МАРШ** native 3v5 also wins at 9.7 sec, 3/3 heroes. Actual button switches, not just restart.
- [x] New enemy-name OFF default improves crowded combat; changing to ON itself not tested. Scoped lantern light active and rest states with live enemy buff counter are visibly working.
- [ ] Original rich 25-pose **rigid triple-lamp shoulder-yoke Guide**: D251 extraction is an internally rejected art/motion reference, D218 tech actor still large and flat. Do not register as finished until genuinely clean consistent frame-by-frame art.
- [ ] Oil Acolyte and Lantern Archer rich character packs, crowded hero label/HP readability adjustments, then NORMAL #38 Battle→Reward→Table + solo/duo/trio 54-case matrix. Both current isolated 3v5 wins at 9.7s/3 heroes surviving should prompt difficulty review only in normalized final QA.
- [ ] #38 release to 38/45 only after full five-role art and live encounter QA; KARAMBA73 unchanged.

## D251 — Guide paint and encounter readability (not yet production-ready)

- [x] New detailed original Guide silhouette shows correct rigid shoulder yoke with three amber chain lamps, preserves Style B materials rather than copying a shield soldier.
- [x] Reproducibly pack 25 distinct transparent 96×96 native cels from 1536×1024 concept illustration; alpha margin, unique hashes, WebP round-trip structural PASS; **reject** as final due hairline cutout and distorting extreme chain attacks/falls.
- [x] D249 isolated 3v5: name labels hidden by default for enemy crowd readability, optional toggle; formation switch now explicitly shows destination → ПЕРЕКРЁСТОК / ← МАРШ.
- [ ] Rich original clean transparent per-pose Guide repaint correcting attack body/lamps and corpse consistency; one full 25-frame native F6 ONLY when internally ready. Do not weaken checks or force D251 through.
- [ ] F6 D249 improved QA and actual second ПЕРЕКРЁСТОК formation; then remaining rich Acolyte/Archer, true Battle→Reward→Table, 54 cases and pool 38/45. Live 37/45 KARAMBA73 frozen.

## D250 — User's first authentic D249 3v5 recording: one formation passes

- [x] D249 first real Godot video shows MARШ 3 heroes vs 5 original enemies on D209, real AI movement, 5→0 enemies, 3 heroes survive first ~9.6s, visible damage/attack counters.
- [x] Scoped light warning/active phases and live `усилено скелетов 1` counter, manual light off; restart observed.
- [ ] Confirm `ПЕРЕКРЁСТОК` second deployment on a future test. Recorded second run **also says МАРШ**, so do not mark the two-formation gate closed.
- [ ] Replace the large flat/geometric obstructive Guide D218 with full rich B-style **25 unique poses** depicting a rigid yoke and exactly three separately chained amber lanterns. Tight battle HUD labels and overlaps also need composition QA.
- [ ] Original rich Oil Acolyte/Archer; final 3v5 native both formation passes, true balance/matrix and production Battle→Reward→Table release gates before 38/45.

## D249 — Complete five-role REAL combat composition without premature card release

- [x] User D248 Guide native 1v1 technical no-blocker. D218 NOT rich final art.
- [x] Reject three exploratory Guide image sheets that lost rigid iron shoulder yoke/three lanterns or proper 25-cel sprite source. No accidental import.
- [x] Isolated D249 real 3v5 BattleUnit encounter with three real heroes, five original enemies, two formation options, scoped D206 light speed buff and strict temporary original art (D218/D217/D219) only for incomplete three roles.
- [ ] One F6 scene res://scenes/dev/black_lantern_d249_five_enemy_combat_qa.tscn: inspect all 8 sprites, two formations, floor contact and light cycles; report concrete errors for fix.
- [ ] Rich original Style B 25 poses with rigid yoke and three chain-hung lanterns Guide; then Oil Acolyte and Archer. Only after true art acceptance integrate full #38 Battle/Reward/Table, rerun 54-case matrix and release 38/45. KARAMBA73 frozen.

## D248 — Bearer accepted-to-proceed; original rich Guide 25-frame art required

- [x] User replied `«все ок»` after real D247 Bearer-vs-Knight Godot duel.
- [x] Canonical D224 Bearer atlas staged byte-exact beside D244 Sentinel; shared strict library registers only these two original B-style #38 roles, no card release.
- [x] QA-only D248 `black_lantern_guide_d248_combat_preview.tscn` real BattleUnit Guide-vs-Knight motion probe with temporary **simplified** original 25-pose D218 source; both directions/death, HP×3 only, no library role activation.
- [ ] Author new truly rich B-style **25 wholly posed** tall Guide, distinctive *three separate chain-hung lamps from iron yoke*; internally QA all actions before ONE user-native full-pack F6; never replace with new Bearer/shield clone.
- [ ] Rich Oil Acolyte & Lantern Archer full-25 art; genuine #38 3v5 with moving pools/light, deterministic matrix, reward/table and 38-card smoke/release only after full approval. 37/45 LIVE, KARAMBA73 frozen.

## D247 — Sentinel staged, next Bearer real combat check

- [x] User reports D246 real one-Sentinel movement **«вроде все ок»**, provisionally acceptable; no asserted video/exhaustive art PASS.
- [x] Copy *exact D244 git blob* into staged `road_sentinel_frames.webp.b64` (D229 archive preserved), update regression gallery and animation-library notes; #38 still not in pool.
- [x] Create one Knight vs D224 Lantern Bearer real AI preview (25 different original frames, HP-only ×3, reverse side and death buttons) on approved D209; no generic fallback or global Bearer registration.
- [ ] ONE **native F6** for `scenes/dev/black_lantern_bearer_d247_combat_preview.tscn`; accept or repair known potential D224 shield/cape cut, floor contact, hand-held lantern, flip and collapse.
- [ ] After Bearer, new original 25-frame complete packs for Guide, Oil Acolyte and Lantern Archer; then 5-role 3v5, light, balance, real battle/reward/table and full #38 release QA. Live **37/45**, KARAMBA73 frozen.

## D246 — Single Sentinel D244 real BattleUnit movement QA

- [x] Add isolated real AI **one Sentinel vs one Knight** D209 forest fight, unaltered movement, aiming, real hit/death feedback. D244 frames apply to only a QA BattleUnit instance (no global role cache).
- [x] Include restart, swapped-side attack direction and explicit death controls. Only HP ×3 locally to lengthen observation; check #38 stays outside 37-card live pool.
- [ ] **User-native F6:** run `res://scenes/dev/black_lantern_sentinel_d246_combat_preview.tscn`, observe actual walk floor contact, left/right automatic facing and attacks; send one short recording or defect list. Do not claim PASS until native test.
- [ ] Final D244 art verdict, four other unique characters, full 3v5/light/balance/reward and release gates; existing 37/45 and KARAMBA73 untouched.

## D245 — One complete D244 native video review (real Godot)

- [x] Reviewed user's actual 21.38s Godot D244 recording; 5 animations and both facings shown, ×3 and ×1 on D209 forest; gallery loads and plays, native review gate **completed**.
- [x] Confirmed spear extends nearly horizontally at ATTACK contact in both facings; DEATH buckles/falls to visible armored floor corpse rather than rotated/smeared poster; held lantern stays with actor.
- [ ] **One overall subjective D244 art acceptance** (user supplied video without verdict); avoid inventing user approval. Short-lived contact pose and subtle foot weight shift are visual review considerations; do not merely change FPS.
- [ ] After art sign-off, complete remaining four original roles in 25-frame batches, then real #38 3v5, lighting, route/matrix, reward and card-pool release QA. **37/45 LIVE.**

## D244 — Illustrated Sentinel all-25 pack QA

- [x] Generated 25 whole illustrated B-style armored skeleton poses in one complete image (not D243 geometry), preserving held amber lantern and long spear.
- [x] Isolated all 25 source characters via alpha-connected segmentation (prevents source-grid clipping on long thrust), perspectively shortened spear only where necessary to fit fixed 96×96, packed 6×5 lossless WebP/Base64.
- [x] Offline QC: 25 distinct, 5 transparent unused, full character in 2px inset, source-reproducible Python authoring and QC report.
- [x] Created new separate ×1/×3, five-state, left/right Godot F6 gallery using exact D209 forest; **native F6 not yet run**.
- [ ] ONE real full-pack native F6 visual review: leg weight during walk, forward pointed-spear contact, wrist lantern grip, progressive fall/corpse, both facings. Fix any identified flaws before registering.
- [ ] Other four authored role packs, #38 3v5 + localized light mechanic + balance + actual Battle→Reward→Table + 38-card pool smoke. Live still 37/45, checkpoint KARAMBA73 frozen.

## D243 — Technical movement study, NOT yet finished art

- [x] Construct 25 separate per-pose joint silhouettes, including horizontal spear impact and staged physical fall, and verify 25 unique/5 clear/2px/576×480 lossless texture.
- [x] Internally reject D243's visually simplified geometric finish against approved D235 high-detail character. No need for user to test rejected draft.
- [ ] Replace entire study with actual rich B-style painted frames in a ONE-BATCH original 25-cel pack; internal motion/art QA first, only ONE real finished-pack F6 by user.
- [ ] Finish four other original roles and #38 3v5 light/route/reward/balance/release. LIVE 37/45, KARAMBA73 frozen.

## D242 — Native recorded D241 QA fails acting/motion

- [x] Reviewed user's actual 17s MP4 / 16.6s Loom of full D241 QA scene; walk stiff, spear attack not a convincing thrust, death becomes a rotated flattened illustration. Loading PASS is **NOT animation ART PASS**. `docs/D242_SENTINEL_NATIVE_VIDEO_ART_FAIL.md`.
- [ ] **Reauthor complete Sentinel 25 full-body illustrated poses** for walking weight transfer, stab/hand mechanics, hit and collapsing death, preserving approved D235 B style and D234 held lantern. Avoid programmatically assembled body rotations, failed D236 polygon boots and reuse of rejected D239/D241.
- [ ] Internally evaluate new full pack against real shipped D153/D183 motion at x1/x3, stage ONE full Godot F6 scene; no old D241 retest, no per-state user approvals.
- [ ] Only after full art QA tackle other four roles and #38 3v5 light/route/balance/full-pool release gate. Live pool remains 37/45.

## D240/D241 PREVIOUS (ART REJECTED) full-character acceptance gate

- [x] Compared previous released Puppeteer/Marionette/Ferryman full-body animations and traced D239 mismatch to independently drawn polygon boots/greaves and upper/lower compositing; user explicitly **rejected** D239 visuals.
- [x] Re-extracted genuine D235 full-body illustrations with matching armored legs and assembled **one new 25-state D241 QA candidate** with 5 empty cels, static QC and one native F6 scene.
- [ ] One native Godot full-package review of `res://scenes/dev/black_lantern_sentinel_d241_wholebody25_preview.tscn` for feet, weight shift, spear grip/thrust, grounded death. Whole-body source compositing has NOT been approved as final original hand-painted action poses.
- [ ] If still unnatural, **repaint full-body attack/death/movement poses**, not geometric boot grafts or FPS tweaks. Do not register in real Battle until genuine art acceptance. Then other four 25-frame enemies and #38 balance/release QA.

## D239 previous/rejected acceptance gate

- [x] Author/assemble **one complete** 25-cell richly illustrated-source Road Sentinel QA atlas (4/6/6/3/6, 5 clear), and generate source-traced pixel QC in GitHub.
- [x] Stage **one native full-pack F6 gallery** with both facing directions, x1 and x3, approved D209 forest. No per-state user approvals.
- [ ] **Native Godot 4.7 full-pack test and artistic acceptance:** spear thrust/contact, natural knees/corpse pose and real ×1 quality still need user feedback. D239 source-composited is not 25 independently repainted full drawings.
- [ ] Refine whole pack from that single review; complete other four original role packs, then 3v5/light/route/54-case/full-pool QA before #38 release. Preserve existing 37-card pool.

## Completed / locked

- [x] Playable cursed table, exactly 12 Fate Spread resolutions + sealed boss XIII, and tactical battle → reward → table core loop. Solo/duo/trio preserved; DS2 / Variant C visual system accepted.
- [x] #34 D151 Funeral Procession, #35 D152 Defiled Laboratory, #36 D153 Threadbare Theatre all released with distinct enemies, encounter mechanics and scene-led original art. D153 D178 54/54 native balance and D181 native release smoke PASS.
- [x] D182–D187 Black Crossing: accepted card variant 3, Ferryman B/Drowned C atlases and stormy «Последний причал» arena.
- [x] D188–D191 Black Crossing authored 1+2 fight, wave push/slow and D189 safe plank boundaries. **D191 native 54/54 wins**, 0 entire-party defeats.
- [x] D196 storm VFX held as the current visual baseline after user's request; no more wave tuning in this phase.
- [x] D197 user-native preflight and real battle → reward → table confirmed («Все ок»).
- [x] **D198 Black Crossing #37 fully released.** Live 37-card pool, migrated D151–D153/shepherd smoke guards and full-pool random-deal release scene committed. The user replied **«все ок»** to the requested Godot F6 release smoke (user-reported native PASS, no independent log).

## D225 next QA gate — D224 art turning left/right

- [x] **D224 native gallery screenshot received:** correct D209 backdrop, selected Bearer full art visible in x3 and x1, shield-attack pose on screen. This is **NOT** the full five-motion or two-way motion PASS.
- [x] **D225 gallery both-facing controls added** to `scripts/dev/black_lantern_bearer_d224_art_preview.gd`: two buttons `← ВЛЕВО` / `ВПРАВО →` flip both views together and update the current state label. Both views retain nearest filtering; no actual 25-cel image bytes changed.
- [x] **D225 native Godot direction controls user OK:** user replied «все ок. давай дальше» after F6 request; this confirms gallery directional QA at user-report level, not production combat/art.
- [x] **D225 native Godot F6 previously requested (now user-confirmed):** same `res://scenes/dev/black_lantern_bearer_d224_art_preview.tscn`. Check walk / shield attack / fall in BOTH directions. The image's slightly soft details originate from prior 1374→96 pixel repack, not a missing NEAREST setting. Original art refinement later, do NOT silently sharpen user-approved source.
- [ ] Original five-role final polished atlases + combined five-vs-three art review, Battle→Reward→Table and #38 release gates remain.

## D238 CURRENT — produce FULL 25-cel Sentinel animation before next user QA

- [x] **Workflow approved by user**: no more piecemeal idle/walk/attack/death proposals and screenshots; one full game-ready 25-frame delivery per character, one F6 QA when complete. New rule permanently added to `AGENTS.md` / `docs/DECISIONS.md`.
- [x] **New-chat handoff archived:** [`docs/D238_BATCH_ANIMATION_NEXT_CHAT.md`](../../D238_BATCH_ANIMATION_NEXT_CHAT.md) captures accepted D234/D235/D236R, exact QA asset paths, five-role #38 scope, production status, and immediate one-pack task.
- [ ] **ONE complete rich Road Sentinel atlas:** idle4 + **approved D236R walk6** + original spear-thrust attack6 + hit3 + death6, with 5 unused alpha-clear slots, correct wrist-held D234 lantern, rich D235 outfit, full-scale x1 readability and grounded movement. Rework source frame-by-frame internally until look/motion passes; don't swap in procedural D229 art or fake cropped imagegen animation sheets.
- [ ] **ONE integrated native F6 QA** displaying all five animation states and both directions at x1/x3 on D209; after that, directly fix reported issues and update production art. Do not demand five separate user checkpoints.
- [ ] Repeat complete-25 approach for remaining Lantern Bearer, Oil Acolyte, Extinguished Guide and Lantern Archer; only after the cast, actual #38 combat/lighting/reward/matrix/release. Regular card pool 37/45.

## D237 SUPERSEDED PER-STATE USER GATE — accepted WALK baseline, genuine spear attack six-cel QA

- [x] User replied **«пойдет»** to D236R comparison: corrected gait sufficiently good to move forward. This is a **limited walk visual OK**, not complete final art or integrated battle.
- [x] Supersede D236 unnatural walk; retain D236R original six support/swing WALK frames with accepted D234 lantern grip and approved D235 richer visual direction.
- [ ] **D237 build six genuinely different spear-thrust attack poses** (anticipation/contact/recovery; clear pointed spear, free-hand lantern grip, feet planted), in QA-only resource and ×1/×3 Godot preview, without touching production role until all 25 states finished.
- [ ] Later hit3/death6 and cohesive 25-cel art approval, other four foes, actual #38 battle/light/reward/full pool. Ordinary pool **37/45**.

## D236R prior gait repair — gait fix after user's D236 visual FAIL

- [x] **D236 native visual FAIL:** user «не естествено». Do NOT accept motion based on six unique art hashes. Extreme stride, sudden swapped boots and nearly static torso investigated.
- [x] **D236R gait loop correction staged in main:** alternate 3 contact/weight/push vs 3 opposite-foot stance phases, each frame one planted foot (y91), ≤10px x/y next-step incl wrap, smaller stride, slight body bob while keeping D234 lantern attached; 6 distinct WALK +24 alpha-clear, zero clipped margins. `docs/D236R_SENTINEL_GAIT_REPAIR_QA.md`.
- [x] **D236 vs D236R side-by-side F6:** `res://scenes/dev/black_lantern_sentinel_d236r_gait_compare.tscn` x3/x1 both moving on D209 forest, half-speed control, facing, floor guides.
- [ ] **User-native D236R F6:** verify right-hand gait at actual x1 incl seamless repeat, spear/lantern and soles. **Unconfirmed**. If still unnatural, switch to genuine per-pose illustrated limb animation instead of repeated synthetic limb coordinate polishing.
- [ ] Final richly painted 25 original cels and full #38 release QA. Technical live cards remain **37/45**.

## D236 PREVIOUS / FAILED — real leg-movement proof, need x1 art acceptance

- [x] **Discarded defective D235 poster auto-segmentation:** background brown gradients and spear cropping make naive extract unsuitable, never promote those.
- [x] **D236 true six-phase leg pose motion pilot:** reconstruct from clean D234 handled-lantern upper artwork; hand-defined 6 planted/passing/swing boot/knee poses, 6 distinct cells in walk row1, **24 EMPTY**, no alpha-edge errors. Reproducible GitHub `tools/art/author_road_sentinel_d236_walk6_pilot.py`, art `road_sentinel_d236_walk6_pilot.webp.b64`. `docs/D236_SENTINEL_WALK6_MOTION_PILOT.md`.
- [x] **D236 isolated F6 scene:** `res://scenes/dev/black_lantern_sentinel_d236_walk6_pilot.tscn`; static accepted D209, D234 4-IDLE left vs D236 6-WALK right, x3/x1/facing/pause, structural validators.
- [ ] **USER Godot F6:** confirm feet walk (not slide/floating), correct wrist-lantern, leg art at x1; **NOT native-PASS** until user response. Six poses use reused upper D234 illustrations and drawn legs, NOT fully artist-painted six rich whole bodies, so final D235 fidelity is not automatically accepted.
- [ ] Polish motion/character frame quality before attempting next actual attack6, hit3, death6 and final 25 + five other skeletons/release #38; live pool 37/45.

## D235 PREVIOUS — six-walk Sentinel Style-B visual approved, production cells next

- [x] **D234 grip art direction accepted** by user: wrist-mounted amber lantern visibly HELD, no floating prop. Previous D233 rejected.
- [x] **D235 visual approval** («принято»): rich six-character 3×2 walking illustration, real long SPEAR, layered armor, burgundy hood, hand-held lamp. Original image source SHA `9fa8e48baed60364411e13e2a58d1549e052bbdc250c26b37933d2081442b181`, high-quality full-resolution WebP reference now **committed** under `assets/pixel/units/black_lantern_road_qa/road_sentinel_d235_approved_walk_concept_q95.webp.b64`. `docs/D235_SENTINEL_WALK_ART_APPROVAL.md`.
- [ ] **D235 original six walk cels at true 96px alpha:** draw six physically distinct legs/sole/planted passing poses, consistent lantern wrist grip + spear, protect rich look at x1. Original generated 3×2 poster has gradient backdrop; not a packable animation sheet.
- [ ] Isolated F6 native walk motion/feet/hand x1 on **D209** then remaining attack6, hit3, death6 genuinely authored. Do NOT switch released battle sprite library or card #38 before full art, battle and release QA.
- [x] D229 remains only staged technical alpha atlas; normal pool **37/45**.

## D234 PREVIOUS — fix art continuity BEFORE adding more animations

- [x] **D233 visual issue confirmed by user**: lantern near knee appears detached from free hand; D233 is **REJECTED** as an animation method acceptance.
- [x] **D234 source fix committed**: relocate same rich illustrated lantern to gauntlet, visible short forged hanger + wrist overlap and strictly pivot-linked tiny sway across 4 idle; vacated image region patched with source burgundy-cloak texture. `docs/D234_SENTINEL_HAND_LANTERN_ATTACHMENT_QA.md`.
- [x] **D234 side-by-side Godot F6 scene** `res://scenes/dev/black_lantern_sentinel_d234_hand_lantern_compare.tscn`: left BAD D233/right fixed D234, both x3/x1 and facing controls on exact D209. Static QC 4 unique, 26 blank, no border hits; **not 25 real frames**.
- [ ] **User-native D234 visual check**: at ×1 confirm free hand/handle truly reads as joined and patch isn't an obvious flat panel in all four phases. Only then continue actual separate poses walk6/attack6/hit3/death6. Godot native PASS not yet received.
- [ ] Final illustrated 25-pose quality, four other unique enemies and real battle→reward/light/balance release are still pending. Actual 37-card pool unchanged.

## D233 PREVIOUS — validate real rich-art idle motion before 25-frame commitment

- [x] **D233 idle-only motion proof** from D232 rich transparent figure, reproducible repo-relative painter `tools/art/author_road_sentinel_d233_idle_proof.py`: original body preserved, independent lantern and cloak tip movement, warm flicker. 4 actual distinct alpha cels + 26 clear, zero border faults. **Cutout animation from ONE illustrated pose; not hand-drawn four distinct full character stances or 25 finished cells.** `docs/D233_SENTINEL_IDLE_CUTOUT_PROOF.md`.
- [x] **Dedicated D233 Godot F6 preview** `res://scenes/dev/black_lantern_sentinel_d233_idle_cutout_proof.tscn`, left D232 single still/right 4-frame idle moving, both x3/x1 on approved D209 forest, pause and both orientations, strict 4+26 cell QA.
- [ ] **Native F6 and user method/art feedback:** judge if frame motion preserves lantern and cloak quality at x1; D232 look quality not yet explicitly user-approved.
- [ ] **Then 21 additional different original character poses** (walk6, attack6, hit3, death6) as true art, not 21 copies/tweens of idle. Real full 25-cel QA and battle only after quality success.
- [x] Current staged technical D229 production loader and normal 37-card pool remain untouched.

## D232 PREVIOUS — ONE art-quality check before authentic 25-cel animation

- [x] **D232 one alpha-cleared high-detail original-looking spear guard sample**: correctly shaped long spear, ornate iron armor, separate hand lantern and oxblood cape. Extracted from **one** generated pixel illustration pose and scaled to exactly 96×96 with NEAREST; **NOT native pixel-painted and NOT a valid 25-cel animation sheet**. Original cutout saved as lossless WebP/B64; alpha safe (9,5)–(86,93).
- [x] **D232 actual x1/x3 comparison scene:** `res://scenes/dev/black_lantern_sentinel_d232_art_direction_preview.tscn`, D229 old LEFT vs new static candidate RIGHT, five-state playback INTENTIONALLY ABSENT, correct D209 forest.
- [ ] **D232 real user visual/art direction acceptance:** examine x1 on Godot; only after acceptance work on original 25 true poses. Native Godot not run here.
- [ ] **D232 25-frame production (future):** recreate high-fidelity style in true state cels/alpha/bounds, protect spear and lantern, then real 3v5/battle/reward/light/54-case checks. Do not re-register single still as BattleUnit animation.
- [x] D229 production-stage 25-cel atlas and #38 pool intentionally unchanged; **37/45** live.

## D231 PREVIOUS — restore promised rich Sentinel visual bar; D230 final-art flag REOPENED

- [x] **Diagnosed visual regression / expectation mismatch:** original 1254×1254 illustrated `пиксельный_атлас_скелета_стража.png` has elaborate armor, cloak and lantern but an incorrect **AXE**, 5×5 generated poses; accepted D221 spear concept is rich but includes baked background. Both differ substantially from plain procedural D229 6×5×96px code-generated atlas. D230's claim of final quality was misleading. `docs/D231_SENTINEL_ART_FIDELITY_CORRECTION.md`.
- [x] **D229 SECOND vs FIRST D228 choice retained AS TECHNICAL SHORTLIST** (not final aesthetic quality waiver); D230 role registration currently exists only for unreleased encounter #38.
- [ ] **Proper high-fidelity original game sprites:** produce a single REAL game-scale crisp spear Sentinel matching accepted D221 richness for renewed art approval before painting all 25 poses; no more slight noisy Python shape bumps. If current 96px fidelity is insufficient, obtain user input before changing asset budget/format.
- [ ] **Full 25-pose release-ready Sentinel atlas**, 5 other state roles each complete, combined battle QA. No releasing original AXE art or procedural D229 as visually final. Live Act1 37/45.

## D230 PREVIOUS / SUPERSEDED FINAL-ART CLAIM — Road Sentinel final art DONE; proceed to remaining four enemies

- [x] **User formally chose option TWO / RIGHT D229 as final Road Sentinel** («давай примем 2 вариант и уже закончим с этим»). Never restart pixel-polish passes or ask again between D228/D229. Final art bytes exactly equal approved D229 source. `docs/D230_ROAD_SENTINEL_FINAL_APPROVAL.md`.
- [x] **D230 role-specific production atlas and library registration:** `assets/pixel/units/deck_expansion_v1/road_sentinel_frames.webp.b64`, `MisdealUnitAnimationLibrary.get_frames("road_sentinel")` strict 25 genuine frames/5 empty, `BattleUnit` authored-left orientation correct. Card #38 still QA-only.
- [x] **D230 isolated production-loader F6 smoke staged:** `res://scenes/dev/black_lantern_sentinel_d230_approved_smoke.tscn` compares selected art with actual animation library output at x1/x3 and both directions; does not re-open art approval.
- [ ] **D230 engine-native smoke (may bundle with combined QA):** Godot F6 not yet user-confirmed. Errors should prompt code fixes only, not aesthetic reconsideration.
- [ ] **Next art role:** Lantern Bearer source-approved D224 shield + free-hand lantern; complete its accepted final frame quality as needed; after that original Oil Acolyte, 1.8× Extinguished Guide, Lantern Archer. Then collective 3-vs-5 forest, real #38 battle/light/reward/matrix and release, 37→38 cards only after PASS.

## D229 PREVIOUS / SUPERSEDED artistic comparison — compare actual x1 before another repaint

- [x] **D229 original native 96px art experiment**: real large chest/pauldron facets, richer hood, improved real-spear blade edge, preserves all 25 moving states + 5 fully empty with 0 border violations. Old D228 art unchanged. `docs/D229_SENTINEL_NATIVE_SCALE_AB_REVIEW.md`.
- [x] **D229 A/B Godot F6 comparison scene**: `res://scenes/dev/black_lantern_sentinel_d229_compare.tscn`, D228 left and D229 right, both x3/x1, common animation state + direction controls, exact chosen D209 forest.
- [ ] **USER native F6 and aesthetic result**: compare A/B especially ×1; D228 native F6 was NOT separately accepted just because user asked to continue. Check walk/attack/death and left/right. No assumed PASS.
- [ ] **Final Sprite art fidelity:** x1 differences remain subtle; consider higher-quality silhouette composition at same 96px, *not* endless micro-polish, before agreeing to production sprite. Then remaining original four enemy final passes, combined battle and #38 real release.

## D228 previous QA gate — style-B Sentinel art fidelity

- [x] **D228 native sprite repaint shipped to QA branch of main:** detailed 96px original armor shapes, frayed burgundy cloak, upgraded genuine spear head and bindings, lantern metal cage. 25 different physical animation cels/5 empty/zero alpha border violations, correct 6×5 row-per-state. D227 preserved for visual comparison. `docs/D228_SENTINEL_ORNAMENTAL_PIXEL_ART_QA.md`.
- [x] **Isolated D228 F6 Godot gallery added:** `res://scenes/dev/black_lantern_sentinel_d228_art_preview.tscn` x3/x1, left/right, all five state buttons, approved D209 backdrop.
- [ ] **D228 native user art/animation QA:** verify appearance at x1, full spear thrust, lantern/cape staying attached through walking and collapse, both directions. No actual F6 PASS as of this commit. Polished accepted D221 visual target remains a hard gate.
- [ ] **Before live release:** final-art quality for all five enemies, integrated real #38 Battle→Reward→Table/light and full-pool/matrix smoke; ordinary pool stays 37/45.

## D227 previous native art QA gate — original painted Sentinel 96px

- [x] **D227 25-frame pixel art pass committed**: true native-resolution geometry (armor, skull, cloth, spear, lamp and greaves), alpha-safe original frames `idle4/walk6/attack6/hit3/death6`, five transparent cells, 25 unique, zero border touches. Original D226 QA untouched; **full D221 visual fidelity still not claimed**. `docs/D227_SENTINEL_PIXEL_FIDELITY_QA.md`.
- [x] **D227 F6 scene committed** `res://scenes/dev/black_lantern_sentinel_d227_art_preview.tscn` with x3 / x1 and LEFT/RIGHT, on accepted D209 forest.
- [ ] **D227 user Godot QA and art decision:** check walking soles, exact spear thrust, arm/lantern placement, final grounded collapse in both orientations; compare D226 vs D227. **Native PASS not yet received**.
- [ ] Full polished five-role artwork, real integrated #38 battle, reward route/matrix and 38/45 release checks all pending. Old released pool stays 37/45.

## D226 previous gate — painted Road Sentinel

- [x] **D226 richer original 25-cel spear Sentinel candidate:** deterministic native 96px drawn art in approved armored A silhouette/B palette with torn russet hood and copper-iron wear; 25 unique + 5 transparent, zero edge warnings, original pointed spear/amber lamp. **Not the final D221 fine-detail quality yet.**
- [x] **D226 isolated Godot F6 gallery:** original D209 moonlit forest, 3× and 1× frames, left/right direction switches, five states, strict validators. Source/asset/QA documented in `docs/D226_SENTINEL_STYLE_B_ART_QA.md`.
- [x] **D226 screenshot: native loading and leftward walk visible** — user showed x3 + x1 gallery on D209 background with no red QA error. This is **partial evidence only**, not all five motion states and left/right toggles tested.
- [ ] **D226 art fidelity / D227 native 96px repaint:** skull, plate volume, rusty metal clusters, spear head, lantern shape and burgundy mantle still visibly simpler than user-approved D221 illustration. Preserve 25 authored poses; not permitted to call D226 a final art PASS based solely on rendered gallery.
- [ ] **D226 full five-state/direction user-native visual review:** `res://scenes/dev/black_lantern_sentinel_d226_art_preview.tscn`, confirm direction, leg contact, real spear thrust, visible lantern at 1×, death; assess against D221 accepted detailed illustration. No live sprite swap until approved.
- [ ] **Full five-hero original art completion + real #38 battle/reward/table/release smoke** remains outstanding; live 37/45.

## D209/D210 status

- [x] **D209 native arena art visual PASS** — user F6 screenshot and «все ок» on selected third black-forest art, 3 hero + 5 enemy proxies and moving pools; this confirms layout only, not final character art.
- [x] **D210 art preflight** — five source 5×5 sheets and remapped 6×5 candidates visually audited; 13/20/24/21/13 boundary-contact warnings, Sentinel axe vs approved spear. Five atlas approval gates still **BLOCKED**. See `docs/D210_BLACK_LANTERN_ANIMATION_ART_QA.md`.
- [x] **D211 Sentinel option A approved** by user («а»): armored long-spear silhouette with small lantern. No authentic production atlas yet. `docs/D211_ROAD_SENTINEL_SPEAR_CONCEPT_OPTIONS.md`.
- [x] **D213 canonical animation master brief committed:** fixes prior chat D212/D213 row-major mismatch. All five Godot atlases MUST be row-per-state: idle(4), walk(6), attack(6), hit(3), death(6); 5 transparent surplus cells. `docs/D213_BLACK_LANTERN_MASTER_ANIMATION_BRIEF.md`.
- [x] **D214 Bearer production specification committed:** 25 explicit pose directions, heavy lantern + wooden defensive plank, real pixel/foot/alpha gates; purely ART specifications, no real atlas. `docs/D214_LANTERN_BEARER_PRODUCTION_SPEC.md`.
- [x] **D215 first original Road Sentinel QA atlas produced and committed:** handmade pose-specific 25 frames, 6×5 correct rows, transparent WebP/B64, no border spills, isolated native gallery F6; 3× and 1× on D209. **User art approval and native F6 PENDING; QA-only, not enabled in gameplay.** `docs/D215_SENTINEL_NATIVE_ANIMATION_QA.md`.
- [ ] Produce/review FIVE **genuinely authored** idle/walk/attack/hit/death 96px transparent atlases. Begin with Sentinel's correct spear; retain prior selected arena and card illustration.
- [x] **D215 Road Sentinel native F6 OK** — user replied «все ок продолжай дальше» after five-state standalone gallery check. QA candidate is acceptable for next art step; still not registered as live sprite or in battle.
- [x] **D216 Lantern Bearer original 25-frame QA asset staged:** shield-first melee, separately held amber lamp, walk/hit/death (576x480 WebP/B64, 25 distinct poses, 5 blank, zero border flags). Authored Python source + QA-only Godot gallery committed. `docs/D216_LANTERN_BEARER_ANIMATION_QA.md`.
- [x] **D217 Oil Acolyte QA source/gallery staged:** genuine third role with original flask+curved sickle+small belt-lamp identities. Local independent 25-pose PNG/WebP raster passed offline alpha QC; GitHub hosts a **separate 25-state original SVG QA** plus native `load_svg_from_buffer` F6 scene. Neither is production library art. `docs/D217_OIL_ACOLYTE_ANIMATION_QA.md`.
- [x] **D217 error diagnosis + source fix:** user Godot F6 screenshot flagged death row4 cells4/5; deleted only two offending low rib strokes from editable SVG, commit `a8a80f1`. QA checks remain strict, no gameplay/source substitution; native retest required.
- [x] **D217 native Oil Acolyte F6 retest user-reported PASS:** user replied «все ок» after the exact post-hotfix F6 request; removed border errors from death row4 col4/5, without loosening QA. No video or full-flow battle acceptance.
- [x] **D218 Guide QA atlas and F6 gallery source committed:** 25 original 96px cels, 5 unused transparent, no offline border contact; large leader silhouette with 3 chained lamps, 1.8x beside 1x Bearer on accepted D209 art. Full: `docs/D218_EXTINGUISHED_GUIDE_ANIMATION_QA.md`. **Godot F6 still pending**.
- [ ] **D218 native Guide F6:** `res://scenes/dev/black_lantern_guide_animation_preview.tscn`, inspect size ratio, feet, light chains, five motions, final corpse.
- [x] **D219 isolated Lantern Archer F6 positive user report** — user replied «все ок» after the D219 gallery test; technical preview only, NOT polished production-art approval.
- [x] **D220 explicit user-facing final-art requirement documented** — all FIVE QA-simplified sprites must be fully repainted into approved Misdeal dark-fantasy pixel art and reviewed together on D209 at real scale before production registration and #38 release. See `docs/D220_BLACK_LANTERN_FINAL_SPRITE_REPLACEMENT_GATE.md`.
- [x] **D221 Sentinel final appearance chosen** — user accepted detailed heavy-armored long-spear Sentinel illustration in selected collective style B («отлично»). Design approval only; composite is not transparent 25-cel game art. `docs/D221_SENTINEL_FINAL_STYLE_APPROVAL.md`.
- [x] **D222 Bearer concept quality review:** three B-style illustration panels generated but all had **unapproved long staff + lantern on shield** rather than a separate hand lantern, so REJECTED in art QA; do not use as assets. `docs/D222_LANTERN_BEARER_FINAL_ART_REVIEW.md`.
- [x] **D223 corrected Bearer visual concept illustrated:** 388×386 character-only crop with broad wood barricade and **separate hand-held lantern**, no pole, style B; conversation asset (not in-game art). User artistic approval **PENDING**. `docs/D223_LANTERN_BEARER_CORRECTED_CONCEPT.md`.
- [x] **D223 Lantern Bearer appearance approved** («да все ок»), shield one hand and separate lantern other; no spear.
- [x] **D224 Bearer 25-pose art sheet approved** («подходит»): exact RGBA source converted to visibly-lossless WebP/B64 in GitHub, 25-cel 576×480 repack + reproducible author and machine-readable QC, strict isolated F6 scene; no live sprite switch. `docs/D224_LANTERN_BEARER_APPROVED_ART_QA.md`.
- [ ] **D224 user-native F6:** `res://scenes/dev/black_lantern_bearer_d224_art_preview.tscn`; check 5 animations at 3× and 1× for any missing pixels at seam, feet/lantern/shield movement, final corpse; only then production art readiness.
- [x] **D223 Lantern Bearer specific visual acceptance** — user confirms D223 or requests edits, then real full-quality 25-cel animated original sprite in correctly packed rows.
- [ ] **D222 Lantern Bearer corrected standalone character appearance** — shield plus separate HANDHELD lantern, absolutely no staff/spear or composite fake 25-frame sheet; show to user before true final atlas.
- [ ] **D221 Lantern Bearer appearance** — present in same B art direction with broad wooden defensive barrier and heavy hand lantern, obtain user look approval before 25-cel art.
- [ ] **D220 actual FIVE final atlases:** original repaint, not upscale/recolor. Art options → explicit approval → native gallery/combined scene → integrate battle→reward→table → release smoke.
- [x] **D219 final Lantern Archer QA-only atlas produced:** new original 25-frame archer bow, quiver and lantern, with proper bow draw and user-native gallery before battle.
- [ ] **D216 five-state art approval** — gallery **renders** (user screenshot shows 3×/1× and shield attack, no QA FAIL); idle/walk/hit/death motion not yet separately confirmed. Scene: `res://scenes/dev/black_lantern_bearer_animation_preview.tscn`, check stance/foot contact, shield attack and final collapse on approved D209 arena.
- [ ] After sprite approval: Godot animation F6, actual #38 five-enemy battle with encounter-only light, then real reward→table and release smoke before Act1 **38/45**.

## D219 — fifth original role, art integration/release still gated

- [x] D218 triple-lantern Guide standalone preview: user replied **«отлично»** after native F6 request. Positive user feedback; no independently supplied new screenshot/log, nor real battle validation.
- [x] D219 original Lantern Archer 25-pose alpha WebP/B64 and editable Pillow art source created and committed: curled bow, quiver, amber lamp, intentional draw→loose→recover; **25 distinct / 5 empty / 0 border flags** offline, GitHub content verified; native F6 pending.
- [ ] **D219 native F6:** `res://scenes/dev/black_lantern_archer_animation_preview.tscn`. Judge 3×/1× bowstring, arrow leftward, alternating feet, grounded death and health/HUD room on accepted forest.
- [ ] Joint animation-scale/orientation QA for all five roles on D209; D216 Bearer complete five-motion user check if needed.
- [ ] Only after art/native QA: register five distinct original enemy roles in animation library for **QA-only** real `black_lantern_road` encounter, wire moving light, verify real Battle→Reward→Table; 54-case regression and full-pool release smoke before live card #38/45.
- [ ] Preserve `backups/KARAMBA73-2026-10-16`, live 37-card deck and accepted older encounters.

## Next (strict order)

1. [x] **D199:** #38 `black_lantern_road` approved design — five original skeletal roles, 2×-height Guide, travelling light; no live enemy assets or gameplay.
2. [x] **D200:** exact third card illustration installed QA-only, user-native art review previously reported OK. Keep it unchanged.
3. [x] **D204 → D205 arena selection:** user chose geography **A dead forest bend** and then **third of three finished forest backdrops**, exact source `лунная_дорога_через_туманный_лес.png` (1672×941); image is conversation-only, not yet Godot scene or GitHub assets.
4. [x] **D205 tech staging:** convert five previously generated 5×5 source concept atlases into 6×5 96px **review-only** candidates (25 nonempty unique frames per role). Edge-cropped source poses and Sentinel spear/axe mismatch **BLOCK art sign-off**; never enable them as live animations. Stager and QC spec documented.
5. [x] **D206 QA-only encounter and scoped effect source:** five unique UnitData, 2 five-enemy formations and isolated +16% enemy-only travelling-lantern buff/reset logic; *not wired into a playable battle, no native QA yet*. See `docs/D206_BLACK_LANTERN_ENCOUNTER_STAGING.md`.
6. [x] **D206 Godot native contract PASS:** user screenshot confirms 5 original UnitData, two formations, enemy-only lantern buffs/reset after the typed-array fix. This is NOT actual combat QA.
7. [x] **D207 54-case real-combat matrix written QA-only:** `res://scenes/dev/black_lantern_road_battle_matrix.tscn`; uses original UnitData, BattleUnit AI, deterministic scoped light, 2 formations × 3 classes × 3 party sizes × 3 orders. No art switching/live card inclusion.
8. [x] **D207 native F6 matrix 54/54 functional PASS** (user screenshot): 0 defeats/timeouts, avg HP solo/duo/trio 80/70/74%, worst 52/30/44%, light buff observed; **balance not yet approved**. Baseline: `docs/D208_BLACK_LANTERN_BALANCE_PASS.md`.
9. [x] **D208 narrow candidate staged:** increase the #38 *lit-enemy-only* speed modifier 1.16 → 1.22; no generic enemy stat changes. Add actual light-buffed enemy attack counting to deterministic matrix.
10. [x] **D208 native F6 rerun PASS:** 54 wins, no defeat/timeout, HP and duration unchanged to display precision; 59 of 635 enemy attacks accelerated (9.3%). +22% bonus reverted to already-tested +16% in `cc624e3`. Keep actual-attack instrumentation; **do not call balance approved**. Full comparison: `docs/D208_BLACK_LANTERN_BALANCE_PASS.md`.
11. [ ] **D205 native light-cue F6:** run `res://scenes/dev/black_lantern_road_light_preview.tscn`, verify clear moving circles / warning / five enemy proxies and pause. It is explicitly not battle code.
12. [x] **D209 exact forest arena committed:** selected third source re-exported as 1280×720 WebP/Base64; GitHub stored SHA exactly matches local export. Existing authored-backdrop now supports `black_lantern_road`, other arenas unchanged.
13. [x] **D209 native visual F6 PASS** — user screenshot confirms approved original forest background, 3 hero and 5 enemy proxies, large Guide outline and moving lantern circles. Visual layout accepted; actual sprite foot contact not yet tested. See `docs/D209_BLACK_LANTERN_ARENA_NATIVE_QA.md`.
14. [ ] Finish/correct five genuinely distinct skeletal 25-frame atlases to the approved silhouettes; native animation gallery and sprite F6.
15. [ ] **Activate the staged encounter locally** only after art QA: wire #38 light into battle, then 54-case solo/duo/trio combat matrix, real battle→reward→table, and full-pool smoke. Only after approval release #38 to **38/45**.
16. [ ] Finish remaining seven cards without rewriting existing D151–D153 or D196 effects.

## Constraints

Godot 4.7.x + GDScript, data-driven focused additions, rapid playable vertical slice, no speculative global architecture. D143 new enemies for new combats; D167 credible world scene art; D168 user chooses from rendered variants before art integration.
