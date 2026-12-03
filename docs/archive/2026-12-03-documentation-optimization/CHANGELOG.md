## 2026-12-03 — Ranged feedback live in both acts

- Activate the approved local ranged effects in ordinary battles. Bows leave a short physical arrow, crossbows a shorter bolt, and casters resolve into local contact cinders instead of connecting beams.
- Keep authored fire pot, tether, support and other mechanic cues; F6 still compares the original. Knight/Gart melee variants remain QA-only. No damage, cooldown, hit-stop, save, or combat-rule changes.

## 2026-12-03 — Local ranged effects (combat readability QA pilot)

- F6 Last Bell A/B gives Mage separate crystal and impact cinders, and Ranger a locally drawn wood-and-feather shaft synchronized with damage. No through-arena beam, delayed flight, new assets, or gameplay changes.

## 2026-12-03 — Gart heavy swing (combat readability QA pilot)

- Replace Gart's floor rings with a planted anticipation, sharp downstroke and recovery using the existing hand-painted poses. Keep local markers on actual damage recipients.
- F6 and V only. Damage, targets, reach, hit-stop, campaign and other units are unchanged.

## 2026-12-03 — Combat readability QA pilot

- Isolated F6 Last Bell and Gart XIII A/B: use existing anticipation/contact poses, add local sword/arrow marks and show Gart's actual circular splash plus confirmed victim feedback.
- No delayed projectile, new timing, new atlas, or campaign rollout. V switches presentation without changing combat.

## 2026-12-03 — Arena scale pass

- Refine formations near the painted stage/cover in Theatre, Firing Square and Court. Separate the shared Ossuary foreground only in Ossuary Gate and Death Wager.
- Redraw only the road surface at Convoy in the Ditch; original cart, skyline, combat bounds and unit scale remain. No changes to turn/timing rules, resources or saves.

## 2026-12-03 — Closing Market motion pilot (Act II QA)

- Use the existing market painting for a one-shot staggered shutter close and two anchored cloth loops. Dampen wind during combat; keep the floor and the original wave screen static relative to their existing behavior.
- F6 → Act II → Battle → Closing Market placement. V toggles animation for A/B. The live campaign and gameplay are unchanged.

## 2026-12-03 — Blood Ledger Visual Pilot: clear tabletop

- Remove the Table receipt and relic sprite. A real blood-branch relic temporarily tints only the existing Relics metric; an accepted next card clears it immediately.
- Name the actual reward in the existing cinematic caption at the page-stain beat. Skip uses the original button and Esc. Other branches, card previews, reward values and saves are unchanged.

## 2026-12-03 — Blood Ledger Visual Pilot

- Blood Ledger only: price-before-reward card hierarchy, readable per-hero max HP, quieter stage and chrome. Keep approved card art/material and lift.
- Cinematic V5 gives the existing stained page a short camera beat and synchronized caption; no generic gold flash for the blood choice. Table shows a one-shot receipt with the actual relic and final max HP. No new art, gameplay or save fields.

## 2026-12-03 — Relic Build Audit 1.1 · follow-up

- Fix usurer key normal acquisition expiry at card VIII resolution, retaining explicit shop stock generation and legacy owned/locked relics.
- Add boundary regression and reproducible isolated relic build audit: 45 completed actual battles, 18 merchant and six rest scenarios; [evidence](../../qa/relic_build_audit_2026-12-03/README.md).
- 450/450 full GUT (102283 assertions), 30/30 focused (1276); no numerical tuning, UI/art, price, save format or Act II rule changes. Human playtest/visual review remains open.

## 2026-12-03 — Relic Build Audit 1.0

- Add reproducible matched real-checkpoint combat benchmark and 48 resolved fight records; 42 candidates, six baselines, 18 improved terminal HP, 22 faster fights, unchanged win/loss for every matched candidate.
- Preserve production gameplay, item art, effect values, acquisition and save contracts; balance and native/human review remain pending.

## 2026-12-03 — Relic Reward UX

- Read-only actual-build preview, role/conditional effects and relevant held relic pair or tradeoff in elite trophy/death wager; original card shape, complete reader and relic illustration retained.
- Shared post-claim bronze receipt: 310px original item, restrained 0.43s reveal, real stat changes, count, save status and explicit single-shot Continue. Existing grant/resolve/table checkpoint happens before receipt; routing happens after it. Normal gold feedback now shows actual before/after.
- Add two isolated F6 fixtures and update automated control run. No new assets, effects, prices, drop probabilities, rarity, save fields or Act II rewards. Native visual review pending (display unavailable).

Godot 4.7.2: 44/44 targeted GUT, 2878 assertions (25-item receipt layout, read-only stat projection, actual elite/wager acquisition and checkpoint, single-shot CTA, isolated F6).

## 2026-12-03 — Relic System 2.0 / 25 relics

- Add 12 unique relic resources and approved C-style transparent illustrations: class-specific combat modifiers, solo/party builds, opening wave buffs, stacking-aware splash, merchant discount and rest bonus. Preserve original 13 and existing drop counts.
- Two-page reliquary 13+12, old milestone checks original IDs, native opt-in QA fixtures and F6 full catalog sandbox. Existing save format and Act II inheritance retained; merchant locks purchase price before applying relic and shows purchased status without historical repricing.
- Godot 4.7.2 full GUT 443/443 before final UI/F6 follow-up, 62/62 final targeted (2999 assertions); Act II handoff 715/715. Native display unavailable, player visual/balance review pending.

## 2026-12-03 — Relic Art V2 / style C

- Redraw all 13 existing relic icons as individual 384×384 lossless RGBA WebPs, based on the selected C direction. Use the same catalog across rewards, merchant, archive, dossier, events and run summary. Preserve old atlases as fallbacks and all gameplay/data IDs.
- 434/434 full GUT (101017 assertions); 33/33 targeted (857). QA alpha contact sheet; native visual capture blocked by display initialization, player review and CI pending. New relic designs are the next gameplay task.

## 2026-12-03 — Hero Development Art V2 / action A

- Replace all nine hero development card illustrations with canonical Misdeal heroes demonstrating unique real skills, in neutral dark backgrounds suitable for both acts. Exact selected A compositions for three; six new matching illustrations. Keep original artwork as fallback.
- Shared catalog loader uses 608×388 lossless WebP, new unique-art test; unchanged artwork window, physical cards 1.7, gameplay values and UI.
- 34/34 targeted GUT (3314), D315/D379/D380 PASS, provenance and license inventory; earlier C 1.6/1.7 QA-only captures registered. Native visual QA 4/4 passed; player review and CI pending.

## 2026-12-03 — Physical Cards C 1.7 / all-card lift rollout

- Spread accepted 1.6 projective lift/contact, independent shadow and cursor lean to open cards in both acts, character selection, choices, rewards, camp, Fate, reader and gallery. Preserve all original artwork, copy, input rectangles and game rules; hidden/disabled remain at rest.
- Add bounded motion profiles for dense layouts and keep the native training selector independent; reuse quiet original touch cues with shared throttling. No new runtime media.
- Godot 4.7.2: 42/42 targeted GUT (3354), D274/D289/D315/D316 PASS, II 1859/1859 and Fate 57/57. First full GUT 429/430 only stale pre-1.6 audio assertion, which is corrected and retested. Native GL real frames documented; player motion/audio review pending.

## 2026-12-03 — Physical Cards C 1.6 / Table lift pilot

- Preserve accepted 1.5 bronze-face material. Main Table offers use a shared projective X/Y pose of live printed nodes, 24 px lift, independent soft stationary cast shadow, matte edge light and contact press.
- Preserve native input rectangles, dealing, Hold, inspect, selection/discard and modal return with original materials restored. Add quiet procedural lift/lay on existing UI bus with shared cooldown.
- Godot 4.7.2: 47/47 GUT (3414), D274/D289/D315/D316 PASS, II 1859/1859. Native matrix opt-in captures both raised angles and pressed state (20 targeted frames); local framebuffer 4/4 after fixing actual screen-space Label clipping and Hold overlap; audio/player approval pending before shared rollout.

## 2026-12-03 — Physical Cards C 1.5 / material depth

- Keep the exact player-supplied bronze face. Add a visible three-ply paper cut following its actual alpha silhouette, with upper/left focus light instead of a second frame.
- Synchronize exposed material thickness with contact/raised/pressed shadow; increase restrained lift and independent lean. Preserve original visual dimensions, art, semantics, hidden faces and gameplay.
- Godot 4.7.2: 47/47 GUT (3414), D274/D289/D315/D316 PASS, II 1859/1859. Previous native regression green; new framebuffer and player acceptance pending.

## 2026-12-03 — Physical Cards C 1.4 / user bronze face

- Switch common open-card face in both acts to the player's exact supplied matte-black and worn-bronze surface; lossless technical derivative with unchanged 520×908 contract. Retain earlier C2 and closed/unknown backs; no individual art, text, behavior, rules or geometry changes.
- Record source RGBA identity, provenance, hashes and resource import metadata; verify the current face and existing hidden paths in regression gates.
- Godot 4.7.2 headless: 46/46 GUT (3377), D274/D289/D315/D316 PASS, II 1859/1859; DEV license inventory 652/652, 0 errors. New CI/native visual review and full commercial rights review pending.

## 2026-12-02 — Physical Cards C 1.3 / contact polish

- Keep current C2 face and card shape per player feedback. Independently animate lean and elevation, interpolate the existing stock shadow between resting, raised and pressed contact; reset on resolution. Preserve original Table deal transforms and shared-card hitboxes.
- Fix focus/hover ink refresh interfering with pressed shadow; retain approved art, literal payoff/cost, gameplay and signals.
- Refresh legacy D285 production dossier smoke for the approved Codex rather than the replaced tall panel; verify real portraits, live stats and role/close behavior.
- Godot 4.7.2 headless: 46/46 GUT (3374), D274/D285/D289/D315/D316 PASS, II choices 1859/1859. Previous full CI GUT 427/427; new CI and native/player acceptance pending.

## 2026-12-02 — Physical Cards C 1.2.1 / stabilization

- Separate protagonist selected/rest z-order from shared tactile lift so the screen cannot overwrite hover depth; do not interrupt press with pointer motion on standalone cards or Table. Preserve input signals, dealing and approved art.
- Correct D289 typing and autoload-safe save load; verify current C2 material, resting bounds versus visual transform, selected order/pose, Warden-specific advice and approved Result V2 positioning.
- Align three old GUT failures with actual Codex book/ink and Act I/II Living Arenas profile scope; preserve real battle comparisons for all 25 encounter resources. No changes to combat or authored art.
- Full checkout Godot 4.7.2: 45/45 targeted card GUT (3345), D274/D289/D315/D316 and 22-encounter planner PASS; II 1859/1859. Full GUT initially 424/427; remaining three fixed and dossier 4/4, Living 9/9 targeted PASS. Final full CI, framebuffer/audio/player acceptance pending; archived reference import errors and teardown warnings unchanged.

## 2026-12-02 — Physical Cards 1.1 / provisional C2 rollout

## 2026-12-02 — Physical Cards C 1.2 / tactile interaction

- Continue the physical-card direction with a visible lower/right paper-stock edge, shared soft shadow, cursor-directed lean, lift and press compression.
- Consolidate event-card motion into the shared helper; keep Table's authored deal choreography and two-offer layout while adding pointer lean and press feedback.
- Keep decorative-layer motion separate from shared choice-card hitboxes; no card art, source text, economy, choice signals or hidden-card state changed.
- C2 Tarot remains provisional pending native F5/F6 player review.


- Use the existing C2 paper face, stock shadow and ink focus across shared live cards (both acts, inspection, known Fate, hero selection, development, reward, elite relic, Death Wager, camp and gallery). Preserve sealed/unknown backs, exact artwork, choice and confirmation semantics.
- Event cards separate live price and consequences; typed Act II gold, heal and debt rows use meaningful colors. Dense text expands without moving the row or input. Standalone card lift/press moves decorative layers only; keep existing table/reward choreography and nested selector behavior.
- User authorized temporary rollout despite dissatisfaction with pilot style. No new art or dependencies; merchant cabinet, Archive book/seals and non-card contract stay as authored. Headless GUT 33/33 (3126 assertions), II choices 1859/1859, D315/D316 PASS. Native appearance/audio and full main suite remain open.

## 2026-12-02 — Physical Cards 1.0 / C2 Tarot pilot

- Implement selected C2 worn matte paper card face, printed corners, depth/shadow, hover lift/tilt and press compression in Lost Purse only. Visual layers move independently of the stable button hitbox; old exact art, rules and action signals remain.
- Display semantically separate live reward and price with old-gold/red/neutral symbols and before/after HP rows. Refusal is neutral; floor does not show a false HP loss. Share existing actual price/reward constants, preserve exact outcomes.
- GUT 11/11 (2391 assertions), Act II event choices 24/63, 1581/1581 checks. Native F6 and audio acceptance pending; legacy rights audit open. [Reference/provenance](../../../assets/source_archive/physical_cards_c2/README.md).

## 2026-12-02 — Bone Warden Counterplay 1.0

- Warden rage damage multiplier 1.45 → 1.25, faster cadence, HP, splash, threshold, summons and risk prices unchanged. Warden-only knight duo role-based stagger on existing floor; other layouts unchanged.
- Existing Command Ribbon hint/tooltip explains phase II and editable staged orders; no automatic plans or visual redesign.
- Added reckoning-complete checkpoint logging, Warden audit and optional dev-driver XIII plan. 64 valid isolated fights; actual Knight default and Mage staged first-attempt victories (default Mage still loses), both Ranger routes retain wins. Targeted GUT 34/34, 503 assertions; native acceptance pending. [Evidence](../../qa/warden_balance_2026-12-02/README.md).

## 2026-12-02 — Act II Tactical Pressure 1.0

- Local compositions: White Dust two crossbows behind shield, Sealed Granary shield/medic/crossbow, Guard Change shield/crossbow/banner with both formations. Two late garrison encounters retain authored shield/crossbow resource stats; lighter patrols, Gart, global scaling, recovery, rewards, save schema and arts unchanged.
- Data-driven encounter preparation hints in approved Command Ribbon; explain protecting the approach before targeting support.
- Matched real-checkpoint matrix (60 completed/won), 12 equipped synthetic Knight wins, 4 actual production continuations 126/126 each. Deck 3180/3180, enemy diversity 258/258, targeted GUT 25/25. Native playtest pending; no full suite rerun. [Evidence](../../qa/act2_pressure_2026-12-02/README.md).

## 2026-12-02 — Recruitment Incentive 1.0

- Rebalanced hero-side group compensation: duo +50% HP/+45% damage, trio +20% HP/damage; solo and enemy coefficients unchanged. Existing absolute HP and rescue costs preserved; no AI, layout, art or save schema changes.
- Show live group bonuses and authored enemy pressure in party and battle copy.
- Added actual checkpoint build logging and matched recruitment audit: 165 completed cases, selected A (ordinary wins 43→46/48, fallen 39→16, XIII wins 1→4/7); documented remaining wounded group boss losses and Act II ordinary pressure concern.
- Targeted GUT 64/64, Act II 12/12 completed fights and real Ranger I→II 126/126; native acceptance pending, existing teardown warnings remain. [Evidence](../../qa/recruitment_incentive_2026-12-02/README.md).

## 2026-12-02 — Combat Counterplay 1.1 (Last Bell)

- Added encounter-local optional preparation advice to the existing Command Ribbon and tooltip; explained Hunt target commitment; preserved all approved visual geometry and combat rules.
- 186 real isolated Last Bell battles: Assault and staged front-then-Hunt 36/36 each, immediate Hunt 0/36. Measured attack exposure, healing and deaths; default and alternate deployment, all leaders and party sizes. No balance or AI changes warranted from this sample.
- Production planner 22-encounter smoke, GUT planner 12/12 and 12 Act II battles resolved; full sparse GUT 411/420 (see QA caveats), native visual/audio review pending; teardown warnings remain.

## 2026-12-02 — Combat Gameplay Audit 1.0 (QA/docs only)

- Added a repeatable isolated real-Battle benchmark and evidence for 75 resolved controlled fights on `a435e37`; no injected combat outcomes.
- Re-ran the scripted production Act I→II Ranger route: 126/126 transition/save checkpoints; documented Hunt counterplay, party-size inversion and Act II ordinary pressure hypotheses. No player-facing balance, asset, UI or save changes.

## Battle · Objective & Action B

- User-selected translucent engraving replaces the old Wizard plaque with a native beveled shade, isolated Wizard crest, live gold/ivory/amber copy and failure feedback. Slim burgundy strike plate with fine gold edge and end diamonds is shared by campaign/QA planning and classic Fight.
- Preserved upper Cinematic B, lower Ribbon A layout, original rule, payout, handlers, stages, arenas and saves.
- D291/D306/D308 and campaign planning smoke PASS on Godot 4.7.2 with current changed scripts over earlier fixture; native full-main I/II visual review pending. Archived the exact B reference outside runtime.

## Battle Planning · Command Ribbon A

- Replaced the heavy V4 parchment and bronze board with the exact selected A direction: soft translucent dock, dark chamfered stages, gilded typography, fine separators, dashed add slot and retained burgundy start plate. Styled editor fields, target picker and compact field consistently.
- Overview/edit/target cancellation, remove/add, classic/special actions, live order data and wave replanning remain intact in the shared planner for both acts. Cinematic B upper HUD is unchanged.
- Extended campaign smoke PASS on Godot 4.7.2 using the current planner in an earlier project fixture; 22 Act I encounters + solo/duo/trio + style/geometry/interaction assertions. Current-main Act II runtime and native visual acceptance pending.

## Battle HUD · Cinematic B (approved direction)

- Replaced the previous technical-looking rectangular upper panels in both acts with a native atmospheric gradient, centered encounter and progress, engraved hairline ornaments, flank captions and Wizard epigraph.
- Orders and transitions remain data-backed, with a diffuse borderless shade; preparation modifiers, full copy/tooltips and encounter role notices retain their original meaning and safe areas. No battlefield, sprite, rules, save or lower-UI changes.
- User selected B; archived the concept separately from runtime. Targeted GUT 10/10 (472 assertions), D291 smoke PASS. Native visual review pending.

## Battle HUD · compact shared header

- Reflowed the common Act I/II battle header with full-length progress and enemy/wave labels, smaller panels and no overhanging heraldry.
- Preserved full preparation modifiers, shrank the context panel when they are hidden, improved Wizard copy fitting and contrast, and compacted live orders without losing their values or transition reasons.
- Targeted headless GUT 9/9, including the two reported Act II encounters and actual wave-intermission presentation; D291 Battle smoke PASS. Native visual review pending.

## QA Hub 2.0 · campaign manual review

- Rebuilt the F6 navigator around Act I / Act II / Shared filters, categorized search, exact Travel outcome selection, persistent selection, previous/next/replay and isolated profile.
- Direct Act II offers, events, preparations, battle layouts, films, finales and campaign gateway/landing/Last Deal use existing game controllers and QA fixtures. All Act I entries retained; historical candidates remain separate. No F5 gameplay or save schema changes.

## Acts I–II · unified campaign interface

- Reused the approved Act I table presentation, HUD, card geometry, navigation and Fate Spread in the Southern Road, with actual Act II route and history data.
- Unified event stats and backdrop grading, travel chrome, gateway and preparation/result action styling. Preserved content, mechanics, balance and v4 saves.
- Headless checks: road 3163/3163, events 1581/1581, production save/navigation 362/362, handoff 709/709, travel 434/434. Full GUT 413/418 (five existing failures); native F5 visual/audio review pending.


## Campaign I → II · natural continuity QA

- Verified a complete production campaign from a real Act I victory through the City ending in Act II. Added a replayable headless runner using the original saved run and live battles. [Evidence and replay](../../qa/act2_gateway_handoff/CAMPAIGN_SAVE_V4.md).

## Act II Event Choice Cards 1.0 · Human continuity fix

- Визуальная правка: из 22 иллюстраций выбора в 14 событиях удалены полускелет из «Неверной гири» и его узнаваемые детали. [Реестр и проверки](../../ACT2_EVENT_CHOICE_CARDS_PROGRESS.md).

## Act II Event Choice Cards 1.0 · Batch 6

- Пакет 6: 24/24 событий, 63/63 карточек в кампании и F6. [Реестр, иллюстрации и проверки](../../ACT2_EVENT_CHOICE_CARDS_PROGRESS.md).

## Act II Event Choice Cards 1.0 · Batch 5

- Пакет 5: 20/24 событий, 53/63 карточек в кампании и F6. Следующие события № 40, 41, 42, 45. [Реестр, иллюстрации и проверки](../../ACT2_EVENT_CHOICE_CARDS_PROGRESS.md).

## Act II Event Choice Cards 1.0 · Batch 4

- Пакет 4: 16/24 событий, 41/63 карточек в кампании и F6. Следующие события № 32, 34, 36, 37. [Реестр, иллюстрации и проверки](../../ACT2_EVENT_CHOICE_CARDS_PROGRESS.md).

## Act II Event Choice Cards 1.0 · Batch 3

- Пакет 3: 12/24 событий, 29/63 карточек в кампании и F6. Следующие события № 25, 26, 27, 28. [Реестр, иллюстрации и проверки](../../ACT2_EVENT_CHOICE_CARDS_PROGRESS.md).

## Act II Event Choice Cards 1.0 · Batch 2

- Пакет 2: 7/24 событий, 16/63 карточек в кампании и F6. Следующие события № 11, 16, 20, 21. [Реестр, иллюстрации и проверки](../../ACT2_EVENT_CHOICE_CARDS_PROGRESS.md).

## Act II Event Choice Cards 1.0 · Batch 1

- Пакет 1: 4/24 событий, 9/63 карточек в кампании и F6. Следующие события № 9, 10, 11, 14. [Реестр, иллюстрации и проверки](../../ACT2_EVENT_CHOICE_CARDS_PROGRESS.md).
## 2026-12-01 — Main campaign continuation and Act II save v4

- Wire the genuine Act I victory and main Continue to the existing gateway comic and Southern Road. Preserve the exact inherited party, HP, gold, relics, development, decisions, one-use flags and run UID. Retain complete Act I v3 source; use v4 only after landing.
- Persist the exact next offers, RNG, current card, confirmed formation, road history/facts/debt, battle result, Last Deal payment and terminal ending in the one atomic slot. Roll back failed writes, prevent stale/duplicate commits, restore via the actual Main/Pause Load paths. Keep completed I archive history and record Act II under the same UID; legacy I saves and F6 remain compatible.
- Godot 4.7.2: 351/351 production checkpoint checks (controlled combat results, real scene routes), 12/12 GUT save (232 assertions), full GUT 413/418 (all five failures reproduced on base 0e79c1d), 709/709 handoff, 193/193 gateway, 466/466 Batch 8, 3157/3157 natural standalone II. Native F5 review/full inherited natural route pending; headless exit cleanup warnings remain in production smoke. No art or authored encounter/event balance changes.

## 2026-12-01 — Isolated Act I → II campaign continuation

- Added F6 entry from a genuine completed Act I save, existing comic and the real Southern Road deck. Preserve exact protagonist/party/HP, items/build, gold, past decisions, paid penalties, used one-shot state and run UID; separate Act I checkpoint from the fresh Act II dealer. Reject missing/invalid health and incomplete saves; no heal, reset or save writes.
- Keep the legacy wizard debt separate from the road debt and settle at first positive battle reward using existing multiplier. Existing F5, schema 3, approved visuals and ordinary F6 unchanged.
- Godot 4.7.2: 709/709 (7 rosters, 3 controlled native battle fixtures), gateway 193/193 with corrected test load order, Batch 8 466/466, natural ordinary deck 3157/3157. Native visual review and versioned campaign saves/resume pending.

## 2026-12-01 — Act II Travel II technical integration complete

- Route five committed early-road outcomes through the existing shared presentation-only player; all eight packs, 24 event locations / 63 exact outcomes now wired in the isolated full F6 deck. No art, campaign, Act I, combat, balance, rules or save changes.
- Godot 4.7.2: 466/466 deck checks (15 cases plus real cross-batch links, controlled battle reward repayment, exact gold gate and one-shot exits), 8317/8317 isolated, Batch 5 771/771, Batch 7 843/843; full natural route 3157/3157, XIII Ranger still 20.125 HP.
- Added unified native Travel I/II review checklist; native visual acceptance still open.

## 2026-12-01 — Act II Travel batch 8 early road F6

- Added two calibrated original clean concept plates, nine independent alpha cels, and five actual #5/#6 outcomes. Reuse the exact earlier empty-hand Gart pose and purse; physical crate anchors, working wheelwright, bread offer and paid family handover. No floating bread on the hero shield or flying purse; no claim of complete physical repair/hero eating animation.
- Godot 4.7.2: 8317/8317 isolated (35 cases), Batch 7 deck 843/843; 35 static CPU compositions (15 selected), license 576/576 with no errors. Standalone F6 only, native review and integration open. No card art, Act I, campaign, combat, balance, rule or save changes.

## 2026-12-01 — Act II Travel batch 7 deck integration

- Route ten exact gate-approach outcomes (#40/#41/#42/#45) through the existing presentation-only player after the single successful event resolve. Full F6: 22 cinematic locations / 58 outcomes. Keep all original plates, cels, calibrated scale and standalone F6 unchanged.
- Godot 4.7.2: 843/843 deck checks (30 branch/party-size combinations and alternate crew prerequisite through real #9 iron / #25 supplies), 17485/17485 standalone, Batch 6 deck 804/804, full route 3157/3157 (XIII Ranger 20.125 HP). Native visual review open; no Act I, campaign, card art, combat, rule, balance or save changes.

## 2026-12-01 — Act II Travel batch 7 gate approach F6

- Added four original calibrated cinematic plates, 24 alpha cels (22 staged/available; two unused lodging variants), ten actual outcomes #40/41/42/45. Separate passenger choices, paid rest and family shelter, real #25 tool prerequisite, bridge work and stationary evacuation cart; stay holds the party with the carters.
- Godot 4.7.2: 17485/17485 isolated (70 cases), Batch 6 deck 804/804; 50 static CPU composites, 20 selected for review. License inventory 558/558, no errors. Standalone F6 only; native review and deck integration remain open. No Act I, card, campaign, combat, rule, balance or save changes.

## 2026-12-01 — Act II Travel batch 6 deck integration

- Restore the exact prepared city-road candidate and route all nine committed outcomes through the shared presentation-only player, preserving original assets, depth, scale, actual party, previous #1/#23/#29 prerequisites and single resolve.
- Godot 4.7.2: 804/804 deck checks (27 cases), 18466/18466 isolated, Batch 5 765/765; full route 3157/3157 (XIII Ranger still 20.125 HP). Native visual review open. No Act I, card art, campaign, balance, rules or save changes.

## 2026-12-01 — Act II Travel batch 6 city road F6

- Added three original calibrated plates and 16 alpha cels for nine actual caravan, detainee-yard and toll outcomes; exact prior guide/list/book outcome gates, reusable cart and parchment, moving civilian depth and precise foreground layers.
- Godot 4.7.2: 18466/18466 (63 cases), Batch 5 deck 765/765; 36 static runtime composites. Isolated F6 only; native review and deck integration pending. No cards, campaign, combat, balance, rules or save change.

## 2026-12-01 — Act II Travel batch 5 deck integration

- Route nine resolved river-road outcomes through the shared post-resolve player, retaining the legacy river fallback. Preserve exact scale-calibrated art, previous #6 witness discount and #1 wheel, real party and independent F6.
- Godot 4.7.2: 765/765 (30 cases and gates), Batch 4 504/504; full route **3157/3157**, unchanged XIII Ranger 20.125 HP. Native visual acceptance pending; no Act I, card art, campaign, balance, rules or save changes.

## 2026-12-01 — Act II Travel batch 5 riverside F6

- Three original environment-calibrated plates, 17 alpha cels, nine resolved outcomes for ledger, healer and stranded carters. Exact prior wheel and previous family witness gates. Independent F6 only.
- Godot 4.7.2: 18617/18617, 63 combinations plus seven witness cases; 36 static runtime composites. Native review and full deck integration pending. No card art, campaign, rule, balance or save changes.

## 2026-12-01 — Act II Travel batch 4 deck integration

- Route the eight corrected debt, contractor and market outcomes through the shared post-resolve presentation-only player. Preserve exact environment-calibrated scales, foreground layers and independent F6.
- Godot 4.7.2: 504/504 (24 real choice/party cases and gates), previous batches 434/434 and 349/349, full route 3157/3157; unchanged XIII result. Native visual review remains open. No campaign, card art, balance, rule or save change.

## 2026-12-01 — Fix Act II Travel batch 4 human scale

- Recalibrate all three roadside films against measured table, cart wheel and market counter dimensions, with depth-aware adult heights and separated roster formation; re-anchor seated/standing NPCs, transfer props and road contact.
- Exact plate UV foreground for cart and counter; merchant stands behind counter and goods rest above it. No asset redraw or gameplay/integration change.
- Godot 4.7.2: 16597/16597, 56 cases; Batch 2 7588/7588 and Batch 3 8206/8206. Static scale evidence updated; repeated native review pending.

## 2026-12-01 — Act II Travel batch 4 trade F6

- Original debt, road contractor and river market assets, 3 plates / 16 alpha cels, eight real outcomes, actual smith iron prerequisite and shieldbond artifact; separate F6 presentation candidate only.
- Godot 4.7.2: 12350/12350 (56 cases); Batch 2 7588/7588, Batch 3 8206/8206. Static runtime compositions reviewed; native motion outstanding. No campaign, deck routing, card, balance or save change.

## 2026-12-01 — Act II Travel batch 3 deck integration

- Full F6 plays the seven resolved forest outcomes after the authoritative resolver, via the shared presentation-only player. Nine cinematic locations and 22 outcomes total. Original art, isolated F6, game rules and campaign/save unchanged.
- Godot 4.7.2 headless: forest deck 349/349 (21 cases), previous batch 434/434, full route 3157/3157. Native visual review remains open.

## 2026-12-01 — Act II Travel batch 3 forest F6

- Three original forest plates, 18 discrete NPC/prop cels, seven real outcomes, exact Act I living kneel/rise pose reuse and grounded hero staging. Isolated F6 only.
- Godot 4.7.2: 8206/8206 (49 cases), Batch 2 regression 7588/7588; 42 offline composites. License inventory 433/433, 0 errors; native visual review pending. No deck route, rules, campaign or save changes.

## 2026-12-01 — Act II Travel batch 2 deck integration

- Routed all nine real outcomes of #10/#11/#14 into the full isolated F6 deck with a presentation-only player, live result caption, automatic completion and skip; independent preview retained.
- Godot 4.7.2: 434/434 targeted checks (27 cases), 3157/3157 full route, unchanged XIII outcome. Native visual acceptance pending; no campaign, save, combat, or art changes.

## 2026-12-01 — Act II Travel batch 2 layered F6

- Added three original cinematic plates, authored NPC/prop cels, shared ferry/hull/rowing animation, local mill motion and flour. Nine real outcomes, seven party rosters, direction and protected action staging.
- Godot 4.7.2 headless: 7588/7588 checks; 72 offline compositions created, native visual review pending. No live route or save changes.

## 2026-12-01 — Act II Travel batch 2 motion candidate

- Added isolated layered animation timeline, asset manifest, F6 candidate and smoke script for nine real outcomes. Art import and Godot execution pending; no changes to live routing.

## 2026-12-01 — Act II Travel batch 2 storyboard

- Added isolated F6 camera/storyboard for three approved cards and all nine real outcome branches; smoke script included, execution pending. No live routing or asset changes.

## Акт II · Cinematic Travel II — направление и постановка · 1 декабря 2026

- Исправлено зеркальное направление всех трёх героев: ходьба соответствует движению, остановка лицом к NPC, разворот перед уходом.
- №1/7/9: герои держатся по одну сторону от действия; раздвинуты места ожидания, поправлены передача предметов и слои. Не менялись арты, экономика и Act I.
- 5960/5960 целевых проверок, 42 сочетания, 13 временных срезов. Повторная нативная приёмка открыта.

## Акт II · Cinematic Travel II — batch 1 · 30 ноября 2026

- Три оригинальные чистые локации №1/7/9, шесть веток кинематографических событий, исходные NPC/props и существующие HD-герои.
- Изолированный просмотр F6 и воспроизведение в полной F6-колоде только после реального разрешения выбора. Пауза/повтор, пропуск без дублирования награды.
- 1544/1544 headless (42 комбинации). Визуальная приёмка игроком открыта; правила, карты, арены, боевые роли, Гарт, Act I и сейвы не изменены. [QA](../../qa/act2_travel_batch1/README.md).

## Акт II · расширение боевого разнообразия · 30 ноября 2026

- Копейщик (длинный нативный ближний бой) и головорез (приоритет дальних героев с перехватом рыцарем), 50 новых кадров. 11 основных типов врагов вместе с Гартом.
- Семь составов №4/8/15/31/33/38/43; 14/21 обычных боёв используют особые роли. Нативная отдельная сцена `scenes/dev/act2_enemy_diversity.tscn` и штатная F6-колода используют один адаптер.
- 258/258 (11 побед), 196/196 + 320/320 предыдущих пакетов, 3157/3157 полной колоды, inventory 338/338/0 ошибок. Нативное окно и баланс открыты. [QA](../../qa/act2_enemy_diversity/README.md).

## Акт II · четыре живые роли в полной F6-колоде · 30 ноября 2026

- В каталоге ровно четыре изменённых токена: №3 рубака, №18 ловчий, №35 поджигатель II, №44 знаменосец I. Точные предыдущие UnitData и атласы.
- Единый адаптер боевых эффектов/подсказок у полной колоды и всех F6-обзоров. Гарт, другие составы, волны, награды, геометрия, принятый арт, Act I и сейвы сохранены.
- Headless Godot 4.7.2: 320/320, 196/196, 3156/3156. Нативная визуальная приёмка/баланс открыты. Следующее — Travel II. [QA](../../qa/act2_enemy_roles_batch2/README.md).

## Акт II · четыре живые роли — F6 пилот · 30 ноября 2026

- Ловчий №18, рубака №3, поджигатель №35 (II), знаменосец №44: 4 оригинальных 25-кадровых атласа, UnitData, восстановимые временные эффекты, нативный splash.
- Отдельный `scenes/dev/act2_enemy_roles_batch2.tscn`: 4 боя и анимационные просмотры; обычная колода и все принятые лица/арены сохранены.
- Godot 4.7.2: 320/320 целевых проверок, 4 победы; прежний пакет 196/196, полная колода 3140/3140, inventory 324/324/0 ошибок. Нативная визуальная и балансная приёмка впереди. [QA](../../qa/act2_enemy_roles_batch2/README.md).

## Акт II · дозорный и лекарь в полной колоде · 30 ноября 2026

- Подключены точные дозорный №17/39 и лекарь во второй волне №24 через каталог; F6 review использует тот же состав и прежние ресурсы.
- Сохранены 8-секундный перехват, резерв 1/2, лечение 18 HP, «Охота», все остальные карты, арены, волны, награды, Гарт и сейвы.
- Godot 4.7.2 headless: 196/196 и 3140/3140, полный маршрут до эпилога; оценка нативного визуала/баланса открыта. [QA](../../qa/act2_enemy_roles_pilot/README.md).

## Акт II · дозорный и полевой лекарь — пилот · 30 ноября 2026

- Два оригинальных полных 25-кадровых атласа с проверкой источника и масштаба, отдельные UnitData, общий F6-предпросмотр.
- №17/39: короткий лук, существующий 8-секундный перехват; №24: полевой лекарь во второй волне, поддержка раненых, «Охота» и читаемый эффект лечения.
- Изолированный `scenes/dev/act2_enemy_roles_pilot.tscn`, обычные карты, арены, состав штатной колоды и Гарт сохранены. 192/192 целевых проверок, 4 реальных боя, лечение 18 HP; Гарт 459/459. [QA](../../qa/act2_enemy_roles_pilot/README.md).

## Акт II · Гарт — усиление босса XIII · 30 ноября 2026

- По отзыву игрока «Гарт очень лёгкий»: в трио 175→340 HP, 15→22 урона; атака 1.15→1.0 с, скорость 65→78, дальность 54→60. Широкий удар топора по соседям цели (72 px, 45%); однократная ярость при 50% HP.
- В полной колоде и F6 один уникальный Гарт, прежний атлас и размер. Состав волн, выбор дезертиров, обычные множители групп, арены и базовый автобой сохранены. Предупреждение о механиках и статус фазы.
- Семь боёв XIII при 1×: 459/459, полный маршрут 3137/3137, GUT 13/13 (63 asserts). В проверочном маршруте с перестроением победа с одним следопытом ~20 HP. [QA](../../qa/act2_gart_animation_pilot/README.md).

## Акт II · 22/22 арены, уникальные анимации Гарта · 30 ноября 2026

- Точный фон XIII, принятый командой продолжать, и его геометрия подключены к штатной F6 колоде (3 нативные + 19 индивидуальных).
- Новый Гарт: 25 отдельных кадров с топором (4/6/6/3/6), живой человеческий образ по XIIIB и мельничному арту, 99–104 px в бою, оригинальные исходники и воспроизводимая упаковка.
- Изолированный F6 XIII: обе ветки резерва, просмотр полного набора анимаций в двух масштабах; штатный g пока сохраняет щитоносца до приёмки. Боевые правила, статы, путь и сохранения неизменны.
- Godot 4.7.2: 2329/2329 пилоты, 3137/3137 штатная колода, inventory 282/282, 0 ошибок. [QA и источники](../../qa/act2_gart_animation_pilot/README.md).

## Акт II · городские арены подключены, финальная XIII · 30 ноября 2026

- №39/43/44 подключены точными ресурсами в штатном F6 deck, все 21 обычное поле готовы (21/22 вместе с боссом).
- Кандидат XIII по XIIIB: вечерние ворота и два обоза, F6 `scenes/dev/act2_arena_gart_pilot.tscn`. Две кнопки для исходных веток резерва; Гарт пока использует временный атлас щитоносца, новый образ отдельно.
- Проверены настоящие две волны обоих вариантов, прежние 175 HP/15 урона Гарта в трио, масштаб и безопасный пол; никаких изменений правил.
- Godot 4.7.2: пилоты 2220/2220, колода 3127/3127, inventory 0 ошибок. [QA и источники](../../qa/act2_arena_gart_pilot/README.md).

## Акт II · Вольная ярмарка подключена, городские ворота · 30 ноября 2026

- №33/35/38 подключены точными ресурсами в штатном F6 deck; 18/22 индивидуальных арен.
- Новые кандидаты №39/43/44 по исходникам 39A/43A/44B: дозорный пост, пропускной двор и рыночная площадь; F6 `scenes/dev/act2_arena_city_pilot.tscn`.
- Сохранены цель №39 (8 с, сокращение резерва 2→1) и вторая волна №44. Проверены оба исхода сигнала, просрочка — контрольная фикстура часов. Правила, атласы, лица карт и кампания неизменны.
- Godot 4.7.2: пилоты 1987/1987, полная колода 3099/3099, inventory 0 ошибок. [QA и источники](../../qa/act2_arena_city_pilot/README.md).

## Акт II · каменная дорога подключена, Вольная ярмарка · 30 ноября 2026

- Принятые №22/24/31 используют точные индивидуальные фоны в штатном F6 deck; 15/22.
- Новые кандидаты №33/35/38 по карточным источникам 33B/35A/38B, с прежними пропорциями и непрерывным полом; F6 `scenes/dev/act2_arena_free_fair_pilot.tscn`.
- Вторая волна №35 и две исходные расстановки №38 сохраняются; в F6 есть выбор обеих расстановок. Никаких изменений баланса, карточных лиц или кампании.
- Godot 4.7.2: пилоты 1626/1626, полная колода 3073/3073, inventory 0 ошибок. [QA и источники](../../qa/act2_arena_free_fair_pilot/README.md).

## Акт II · лесные арены подключены, каменная дорога и обоз · 30 ноября 2026

- №17/18/19 подключены точными ресурсами, без изменений правил (12/22 арен).
- Подготовлены кандидаты №22/24/31 с различными материалами пола и человеческими пропорциями; F6 `scenes/dev/act2_arena_stone_road_pilot.tscn`.
- Godot 4.7.2: пилоты 1176/1176, полная колода 3046/3046. [QA и источники](../../qa/act2_arena_stone_road_pilot/README.md).

## Акт II · приняты мельницы, лесные арены 17/18/19 · 30 ноября 2026

- Точные scale-v2 №12/13/15 подключены в полном F6 deck; 9/22 индивидуальных арен.
- Три новые лесные площадки со стандартной полосой стоп, отдельный F6 `scenes/dev/act2_arena_red_sails_pilot.tscn`; правило перехвата 8 с сохранено.
- Headless Godot 4.7.2: пилоты 888/888, полная колода 3018/3018. [QA и источники](../../qa/act2_arena_red_sails_pilot/README.md).

## Акт II · масштаб мельничных арен 12/13/15 · 30 ноября 2026

- Перерисованы три задника под нормальные человеческие пропорции, восстановлена принятая экранная линия стоп и ходовая область. Спрайты, механики и утверждённые арены не изменены.
- Godot 4.7.2 headless: 587/587; добавлены проверки экранного положения стоп и фактической высоты спрайтов. Новые фоны только в F6, приёмка открыта. [QA и источники](../../qa/act2_arena_mills_pilot/scale_v2.md).

## Акт II · мельничные арены 12/13/15 · 30 ноября 2026

- Новый отдельный F6 `scenes/dev/act2_arena_mills_pilot.tscn`, три подложки и индивидуальные ходовые области.
- Godot 4.7.2 headless 344/344 по обоим пакетам, 6 естественных побед, настоящая вторая волна №15. Новые арены пока не включены в полную колоду. [QA и источники](../../qa/act2_arena_mills_pilot/README.md).

## Акт II · принятые арены 3/4/8 подключены · 30 ноября 2026

- Точные ранее принятые места в полном F6 deck Battle с пилотной ходовой зоной, без новых bitmap, правил, наград и F5.
- Godot 4.7.2 headless 2992/2992, три прямых входа по обычному start_battle. [QA](../../qa/act2_arena_pilot/README.md).

## Акт II · пилот трёх арен · 30 ноября 2026

- Новый F6 `scenes/dev/act2_arena_pilot.tscn`: 3/4/8, три оригинальных поля, настоящий бой и 1–3 героя.
- Godot 4.7.2 headless 163/163; нативная визуальная приёмка впереди. Старые карты, колода, F5, сохранения и правила не менялись. [Пилот, SHA и источники](../../qa/act2_arena_pilot/README.md).

## Акт II · все 45 обычных карточек и XIII утверждены · 30 ноября 2026

- Подключены 43A / 44B / 45B / XIIIB из точных исходных листов, отдельная XIII имеет собственный art_path. [Выбор и происхождение](../../qa/act2_southern_road_deck/free_fair_batch_4/README.md).
- Godot 4.7.2 headless: 2963/2963; inventory 0 ошибок (8 прежних предупреждений о релизе); нативное окно не проверялось. Проверены все 45 обычных лиц в трёх представлениях и XIII в реальном полном пробном маршруте. Механика, арены, Travel и сохранения неизменны.

## Акт II · «Вольная ярмарка», карты 39–42 и варианты 43–45 / XIII · 30 ноября 2026

- Подключены утверждённые 39A / 40B / 41B / 42B из точных исходных листов. [Выбор и происхождение](../../qa/act2_southern_road_deck/free_fair_batch_3/README.md).
- Подготовлены восемь заключительных D168 вариантов. Для Гарта использован исходный референс у мельницы. [Лист приёмки](../../qa/act2_southern_road_deck/free_fair_batch_4/README.md).
- Godot 4.7.2 headless: 2885/2885; inventory 0 ошибок (8 прежних предупреждений о релизе); нативное окно не проверялось.

## Акт II · «Вольная ярмарка», карты 35–38 и варианты 39–42 · 30 ноября 2026

- Подключены утверждённые 35A / 36B / 37A / 38B из точных исходных листов. [Выбор и происхождение](../../qa/act2_southern_road_deck/free_fair_batch_2/README.md).
- Подготовлены восемь новых D168 вариантов 39–42, без замены runtime до утверждения. [Лист приёмки](../../qa/act2_southern_road_deck/free_fair_batch_3/README.md).
- Godot 4.7.2 headless: 2865/2865; inventory 0 ошибок (8 прежних предупреждений о релизе); нативное окно не проверялось.

## Акт II · «Вольная ярмарка», второй набор вариантов · 30 ноября 2026

- Подготовлены восемь оригинальных D168 иллюстраций для карт 35–38, [лист приёмки](../../qa/act2_southern_road_deck/free_fair_batch_2/README.md). Runtime не менялся.

## Акт II · «Вольная ярмарка», карты 31–34 · 30 ноября 2026

- Подключены утверждённые 31A / 32A / 33B / 34B из точных исходных листов. [Выбор и происхождение](../../qa/act2_southern_road_deck/free_fair_batch_1/README.md).

## Акт II · «Вольная ярмарка», первый набор вариантов · 30 ноября 2026

- Подготовлены восемь оригинальных D168 иллюстраций для карт 31–34, [лист приёмки](../../qa/act2_southern_road_deck/free_fair_batch_1/README.md). Runtime не менялся.

## Акт II · завершены лица «Красных парусов» · 30 ноября 2026

- Подключены 24B / 25B / 26A из точных утверждённых листов. Все 15 лиц V–VIII готовы; механика и остальные арты сохранены. [Листы и происхождение](../../qa/act2_southern_road_deck/red_sails_batch_4/README.md).

## Акт II · «Красные паруса», финальный набор вариантов · 30 ноября 2026

- Подготовлены шесть оригинальных D168 иллюстраций для карт 24–26; [листы приёмки](../../qa/act2_southern_road_deck/red_sails_batch_4/README.md). Runtime не менялся.

## Акт II · «Красные паруса», карты 20–23 · 30 ноября 2026

- Подключены 20A / 21B / 22A / 23B из утверждённых оригинальных листов. Раздача, чтение и экран действия используют общий точный арт. [Варианты и происхождение](../../qa/act2_southern_road_deck/red_sails_batch_3/README.md).

## Акт II · «Красные паруса», третий набор вариантов · 30 ноября 2026

- Подготовлены восемь оригинальных D168 иллюстраций для карт 20–23; [листы приёмки](../../qa/act2_southern_road_deck/red_sails_batch_3/README.md). Runtime не менялся.

## Акт II · «Красные паруса», карты 16–19 · 30 ноября 2026

- Подключены 16A / 17B / 18A / 19B из утверждённых оригинальных листов. Раздача, чтение и экран действия используют общий точный арт. [Варианты и происхождение](../../qa/act2_southern_road_deck/red_sails_batch_2/README.md).

## Акт II · «Красные паруса», второй набор вариантов · 30 ноября 2026

- Подготовлены восемь оригинальных D168 иллюстраций карт 16–19; [листы приёмки](../../qa/act2_southern_road_deck/red_sails_batch_2/README.md). Runtime не менялся.

## Акт II · «Красные паруса», карты 27–30 · 30 ноября 2026

- Подключены утверждённые 27A / 28B / 29B / 30A; раздача, чтение, экран действия и связанный Red Sails используют общие точные иллюстрации. [Выбор и происхождение](../../qa/act2_red_sails/README.md).

## Акт II · завершены лица «Золотой жатвы» · 30 ноября 2026

- Подключены 12B / 13A / 14B / 15B для последних четырёх карт отрезка. [Выбранные варианты](../../qa/act2_southern_road_deck/golden_harvest_batch_4/README.md).

## Акт II · финальный набор вариантов «Золотой жатвы» · 30 ноября 2026

- Добавлены варианты A/B для карт 12–15. [Листы приёмки](../../qa/act2_southern_road_deck/golden_harvest_batch_4/README.md).

## Акт II · третий набор «Золотой жатвы» утверждён · 30 ноября 2026

- Подключены B/B/B для «Подковы на двери», «Чужой койки» и «Жернова в тишине». [Выбранные варианты](../../qa/act2_southern_road_deck/golden_harvest_batch_3/README.md).

## Акт II · третий набор «Золотой жатвы» · 30 ноября 2026

- Добавлены варианты A/B для карт 9–11. [Листы приёмки](../../qa/act2_southern_road_deck/golden_harvest_batch_3/README.md).

## Акт II · второй набор «Золотой жатвы» · 30 ноября 2026

- Подключены утверждённые B/B/B для «Ставки на колесо», «Посевного мешка» и «Сборщиков по ночам». [Выбор и происхождение](../../qa/act2_southern_road_deck/golden_harvest_batch_2/README.md).

## Акт II · оформление выбранной карты · 30 ноября 2026

- Добавлена исходная иллюстрация в экран события и подготовки к бою. [Второй набор вариантов «Золотой жатвы»](../../qa/act2_southern_road_deck/golden_harvest_batch_2/README.md).

## Акт II · первые утверждённые иллюстрации · 30 ноября 2026

- Подключены выбранные A/B/A для «Колей на юг», «Мешка под брезентом» и «Сломанного указателя». [Листы и подтверждение](../../qa/act2_southern_road_deck/first_cards/README.md).

## Акт II · оформление первого стола · 30 ноября 2026

- Шкала I–XIII, штатный просмотр карт и оригинальные подложки в пробной раздаче. По два новых варианта для первых трёх карт на выбор. [Пакет](../../qa/act2_southern_road_deck/first_cards/README.md).

## Акт II · полный F6-забег «Южная дорога»

- Играбельный пул из 45 карт с раздачей двух предложений, настоящими результатами событий и боёв, отдельной XIII и эпилогом. [Проверка](../../qa/act2_southern_road_deck/README.md).

## Акт II · Red Sails 1.0 · 30 ноября 2026

- Связаны два события и два автобоя Red Sails с Golden Harvest в тестовом F6. Добавлены речной настил, рынок со второй линией огня, четыре перехода Travel и две серии D168 вариантов. [Что проверить](../../qa/act2_red_sails/README.md).

## Акт II · Golden Harvest 1.3 — первый связанный отрезок · 29 ноября 2026

- F6 `act2_golden_harvest_slice.tscn`: принятый стол и карта → настоящий Battle → Гарт с той же партией → решение и итог, повтор; поражение завершает отрезок.
- Победа применяет прежнюю формулу HP, Гарт не сбрасывает состояние; реальный результат выбора, без наград, активного перехода II/изменения save и колоды I. Существующее оформление и арт не заменены.
- Godot 4.7.2: 82/82 linked (одна естественная победа, controlled победа и поражение), 184/184 standalone Battle и 69/69 Gart. Native visual QA pending. [QA](../../qa/act2_golden_harvest/README.md#linked-f6-route-13).

## Акт II · Golden Harvest 1.2 — «Два мундира», выбранная карта · 29 ноября 2026

- D168: поставлен точный выбранный третий арт (448×274, WebP Base64). Прежний каталог и DS3 карта в F6 селекторе с реальным RunCardData и стартом боя. В I акт не добавлено, существующие арты неизменны.
- Godot 4.7.2: 184/184, включая проверку точного SHA, рамки и фактической текстуры; прежние шесть тестовых конфигураций работают. [Проверка и provenance](../../qa/act2_golden_harvest/CARD_OPTIONS.md).

## Акт II · Golden Harvest 1.1 — «Хлеб с короной» · 29 ноября 2026

- Игрок принял арену и два живых атласа 1.0. Три отрисованных D168 варианта «Два мундира» показаны игроку, выбор pending; runtime art ещё не поставлен.
- F6 «Хлеб с короной» на точном исходном кадре Гарта: штатные карты выбора, фактические HP/золото, эксклюзивный outcome, ветка свидетеля для будущего речного события. Godot 4.7.2, 69/69 headless. Новых bitmap, live I/II маршрута и сохранений нет. [QA](../../qa/act2_gart_bread/README.md).

## Акт II · Golden Harvest 1.0 — первый боевой срез · 29 ноября 2026

- F6 «Два мундира»: новая приглушённая арена, два оригинальных человека (по 25 cels), два формирования, 1–3 неизменённых героев и реальный Battle/боевой план. Новые UnitData/EncounterData/RunCardData оставлены вне act I pool. Победа/поражение → обзор; без сохранения, наград и Last Deal. [QA, tuning и происхождение](../../qa/act2_golden_harvest/README.md). Native оценка, карта D168, Гарт и live переход остаются открытыми.

## Акт II · Gateway 1.6 — настоящий read-only checkpoint · 29 ноября 2026

- F6 completed-run entry: победный слот I, проверка 12+XIII, весь checkpoint в handoff; настоящий состав, подтверждённое спасение/потеря, Джек, итоговое золото/раны/реликвии. Ошибочный/незавершённый файл не перезаписывается и не замещается фикстурой.
- Godot 4.7.2: 193/193 actual RunState/save isolated, 206/206 comic regression. F5/RunEnd/schema 3 и исходные арты не изменены; playable Act II и visual acceptance pending. [QA](../../qa/act2_gateway_handoff/README.md).

## Акт II · Gateway 1.5 — комикс «За южные ворота» · 29 ноября 2026

- F6 полноэкранная сцена, 5 кадров/22 с, 4 synthetic результата. Новые дорога и Гарт; неизменённые арена XIII, карты, портреты D413, колодец, замок, HD rear-ne героев и дорожный стол. Нативные подписи и переворот карты; прежняя принятая палитра финала.
- Godot 4.7.2 206/206 isolated, проверены точные оригинальные blob SHA; native F6 визуальная приёмка и live переход впереди. [QA](../../qa/act2_gateway_comic/README.md).

## Акт II · Gateway 1.4 — Расклад Южной дороги · 29 ноября 2026

- Игрок принял muted палитру стола; F6 обёртка действующего Расклада с локальным окном Южной дороги, без нового арта/переопределения production UI. C — исходный вид. Геометрия I–XIII и игровые данные не изменены.
- 171/171 изолированных проверок на synthetic RunState 0/4/8 с настоящим overlay; native F6 приёмка впереди. [QA](../../qa/act2_roadside_fate/README.md).

## Акт II · Gateway 1.3 — приглушённая палитра · 29 ноября 2026

- По скриншоту игрока: снижены насыщенность и яркость только нового окружения посредством обратимого shader grade. C в F6 сравнивает приглушённый и исходный варианты; исходные текстуры, первый акт, анимация и композиция неизменны. 72/72 изолированных проверок. Native приёмка остаётся открытой.

## Акт II · Gateway 1.3 — дорожный стол F6 · 29 ноября 2026

- Последний подтверждённый гибрид 1+3: отдельный новый фон и неизменённый оригинальный D281 передний план через маску покрытия, локальные ветровые движения; обратимое сравнение слоёв в F6.
- QA 61/61 Godot 4.7.2, статический диагностический композит; native GPU приёмка впереди. Не изменены первый акт, текущий Расклад, бой, сохранения и live transition. [QA](../../qa/act2_roadside/README.md).

## Акт II · Gateway 1.2 — объединённый эскиз · 29 ноября 2026

- Зафиксирован выбор игрока: пейзаж варианта 1 + тканевый верх варианта 3. [Новый кандидат](../../act2_southern_road/TABLE_VARIANTS.md). Только документация, без изменений игровой сцены.

## Акт II · Gateway 1.1 — визуальные варианты · 29 ноября 2026

- Три документальных эскиза окружения стола, без внедрения в игру; выбор пользователя открыт. [Лист](../../act2_southern_road/TABLE_VARIANTS.md).
- Дорегистрированы три существующие композиции досье по исходным материалам и опубликованному README; статус коммерческой готовности не изменён.

## Акт II · Gateway 1.0 — раскадровка · 29 ноября 2026

- Добавлена отдельная F6-сцена: 5 кадров / 22 с, три QA-исхода, подтверждённые выборы и оригинальные изображения первого акта, утверждённый концепт новых мест как временный референс, оригинальный стол/Расклад.
- Godot 4.7.2, изолированная проверка: 91/91; 10 оригинальных ресурсов сверены по Git blob SHA. Нет новых растров, изменений live-run, боя, сохранений или наград. Native F6 и полноценные новые арты ещё не готовы. [Gateway](../../ACT2_SOUTHERN_ROAD.md).

## Акт II «Южная дорога» · дизайн · 29 ноября 2026

- Зафиксированы маршрут от замка к городу, история Гарта, пул обычных карт, карта восстановления и переход на новый стол Волшебника. [Дизайн и концепт-лист](../../ACT2_SOUTHERN_ROAD.md).

## Living Arenas V5 — preview pilot — 29 Nov 2026

- QA-only V5 movement for Firing Square (banners/fire), Black Crossing (crests/rain) and Threadbare Theatre (curtains). Existing F6 real battle preview supports immediate V4.1/V5 comparison; campaign unchanged.
- 49/49 isolated Godot backdrop checks; 72 exact-plate software OpenGL A/B pairs, protected floor unchanged, V5 off equals original. Native F6 and full license inventory pending. [Evidence](../../qa/living_arenas_v5/README.md).

## Squad dossier — open-book Codex — 29 Nov 2026

- Implement the player-selected dark, gold-edged open-book composition with real tab controls, original portraits, actual effective/base statistics, three live progression/relic positions and all existing descriptions/party modifiers. Preserve all gameplay and save behavior.
- Isolated Godot 4.7.2 scene fixture: 580 checks, zero failures; missing-book fallback PASS. Native F5 review and full license inventory pending. [Reference and evidence](../../qa/squad_dossier_codex/README.md).

## Act I — recruitment-focused control and XIII comparison — 29 Nov 2026

- Added opt-in recruitment-first policy to actual New Game route driver and isolated matched XIII battle fixture for bare/equipped/default/staged inputs. Three natural non-solo routes reach XII then lose XIII; 27/27 matched fixtures complete, one equipped solo Ranger win. Evidence supports investigation of recruitment difficulty inversion; not a balance certification.
- No production gameplay, presentation, save or art changes. [Evidence](../../qa/act1_recruitment_boss_2026_11_29/README.md).

## Act I — accurate HP consequences on event cards — 29 Nov 2026

- Fixed misleading Well gift price: Mage 176 → 66 max HP (−110), with the Glass Heart reward's damage multiplier shown before commitment. Show per-hero effective HP for deterministic blood prices, Broken Crown and siege-story HP effects; explicitly distinguish the price before a random relic. Preserve gold prices, rules and accepted artwork.
- Godot 4.7.2 targeted GUT suites: 21/21 tests, 3,269 assertions; solo/duo/trio, floor, scars, actual commits and event-card layout covered. Native F5 and controlled balance comparisons still pending.

## Act I — initial integrated control-run evidence — 29 Nov 2026

- Add isolated production-scene control runner and three actual outcome logs, all 3 RunEnd states reached: Ranger victory XIII, Knight defeat XIII, Mage defeat IX; 13 fights, 24 V5 event visits across 16 locations.
- Prioritize actual effective HP price clarity based on Mage Well gift (176→66); no production mechanics or art changed. Native player F5 and matched balance testing pending. [Evidence](../../qa/act1_control_2026_11_29/README.md).

## Cinematic Travel V5 — final Well approval; 24/24 live — 29 Nov 2026

- Enable the accepted canonical Well Mage for rescue_blood, rescue_gold and leave_lost in the production Road renderer. Retain all other outcomes, original art, cue/timing/party behavior and V4 fallback.
- Godot 4.7.2: 112 contexts / 2,207 checks, 9 missing-atlas checks, zero failures; exact 24/24 catalog coverage. All Travel V5 locations approved and live. Native integrated Act I control run next.

## Cinematic Travel V5 — canonical Well Mage in all trapped branches — 29 Nov 2026

- Player accepted the Black Altar identity fix. Extend the separate Well preview to leave_lost: same Mage as both rescue choices, registered stone-rim occlusion and continuous descent, no party addition. No new bitmap or change to approved live scene.
- Godot 4.7.2: 109 contexts / 9,846 checks PASS; staged pending native F6 review.

## Cinematic Travel V5 — canonical Mage in every Black Altar branch — 29 Nov 2026

- Reuse the accepted reclining Mage in abandonment, including after handoff; preserve the exact source loot pouch without the dark-haired stand-in. Both rescue paths and ordinary rites retain their actual party, with no duplicate hero.
- 128 preview contexts / 21,490 checks; 86 live / 1,360 checks; 9 missing-atlas fallback checks PASS. No game rules or other scenes changed; Well revision still staged.

## Cinematic Travel V5 — all 24 live; Well Mage preview — 29 Nov 2026

- Activate approved Black Altar, Chained Prisoner and Jack, completing 24/24 production V5. Actual committed party/actions, accepted audio and V4 fallback retained.
- Stage the same canonical Mage in Whispering Well with six rim-grip/climb/recovery poses, clear waiting party and original environment; revised climb F6 only until approved.
- Godot 4.7.2: 86 live contexts / 1,331 checks + 15 fallback checks; road preview 109 / 9,721 checks; zero failures. Native F5/F6 visual/audio check pending. [Rescue](../../qa/travel_rescue_v5/live.md) · [Well](../../qa/travel_road_v5/well_mage.md).

## Cinematic Travel V5 — Black Altar Mage recovery — 29 Nov 2026

- Replace generic upright tableau recovery only on rescue_blood/rescue_gold with six local poses of canonical Mage: recline, wake, sit, slide, crouch on upper step, stand, then use existing walking route. Same character from the opening frame; no standing on altar.
- 128 contexts / 21,419 checks PASS. Other rescue scenes and production routing unchanged. [QA](../../qa/travel_rescue_v5/altar_recovery.md).

## Cinematic Travel V5 — last three rescue previews — 29 Nov 2026

- Black Altar: released Mage descends and catches up with the party on the left exit lane.
- Chained Prisoner: source-art iron grille swings on fixed right hinge for recruit/mentor/both chains outcomes; exact existing open/closed states retained. Jack's dedicated living poses and adult scale retained.
- Godot 4.7.2: 128 contexts / 21,189 checks, zero failures; offline frame samples reviewed. Native F6 acceptance pending. Production stays 21/24 V5. [QA](../../qa/travel_rescue_v5/polish.md).

## Cinematic Travel V5 — approved final five live — 28 Nov 2026

- Activate Unsent Letters, Banner Seamstress, False Weights, Last Signal and Faceless Card in production using the player-approved art, committed outcomes/party, matching F6 audio cues, pause/skip and V4 fallback. Preserve the corrected grain spill and hinged storage.
- 21/24 V5 movies live; three earlier rescue candidates remain staged for separate acceptance.
- Godot 4.7.2: 84 contexts / 2,196 checks, 15 missing-profile and 9 missing-gate fallback checks; ritual regression 54 / 1,410 checks; zero failures. Native integrated F5 visual/audio check pending. [QA](../../qa/travel_final_v5/live.md).

## Cinematic Travel V5 — granary hinged storage — 28 Nov 2026

- False Weights: source-wood grille swings open on fixed hinge, revealing the in-place torn sack within the original aperture. Preserve source frame, lamp, scale and grain timing; re-register emission to the new sack.
- Godot 4.7.2: 79 contexts / 6,938 checks, zero failures. No other scene or live routing changes.

## Cinematic Travel V5 — granary grain motion — 28 Nov 2026

- False Weights/fair: animate the source sack spill through the shelf gap, ground-side bounce and rolling, gradual source trail reveal and settled scatter; no changes to other outcomes or scenes.
- Godot 4.7.2: 79 contexts / 6,650 checks, zero failures, deterministic rewind. F6 review pending; no live opt-in.

## Cinematic Travel V5 — final five continuous visual polish — 28 Nov 2026

- Reframe five locations against accepted continuous V5 art direction; registered original granary scarecrow head/torso and quartermaster pixels, station state regions, original close watchman and moved basket, bone pigeon, and original 15 Faceless Card states. Clean walkable routes and coherent scale.
- Godot 4.7.2: 79 preview contexts / 6,530 checks; live ritual 54 / 1,410 and relic 39 / 1,020; zero failures. Native F6 review pending. No live routing, rules, saves, or card illustration changes. [QA](../../qa/travel_final_v5/polish_revision.md).

## Cinematic Travel V5 — final five source-art revision — 28 Nov 2026

- Revert the five regenerated continuous plates to exact project source art and original outcomes; restore original granary scarecrows/quartermaster and close watchman. Original three salvage cels, station layers, pigeon and 15 Faceless Card result paintings retain their identity.
- Recalibrate party depth, routes and dog spacing; 6.6s continuous camera, original audio, actual action identifiers. 79 contexts / 6,539 checks; ritual live 54 / 1,410 and relic live 39 / 1,020; zero failures. Preview-only, pending native acceptance.

## Cinematic Travel V5 — final five staged — 28 Nov 2026

- Add Posthouse, Seamstress, Granary, Signal and Faceless Card continuous previews, 27 committed outcomes, original bone pigeon and scene-registered local action cels. All 15 faceless face/reward states cross-checked against original outcome art.
- Godot 4.7.2: 79 contexts / 6,825 checks, zero failures. Eight staged, 16/24 live; native F6 approval pending. Keep production allowlist, rules, saves and card art unchanged. [QA](../../qa/travel_final_v5/README.md).

## Cinematic Travel V5 — approved ritual/crypt opt-in — 28 Nov 2026

- Player approved Bone Tax, Moon Seal and Echo Crypt. Activate only these three IDs, all 17 committed outcomes, matching cinematic cue beats, real party/Jack, pause/skip and one-shot Table navigation; V4 fallback retained.
- Godot 4.7.2: 54 live contexts / 1,410 checks, 9 missing-profile fallback checks, 39 prior relic contexts / 1,020 checks; zero failures. 16/24 live, three rescue candidates staged, five unstaged. No rules, saves, media or card art changes.

## Cinematic Travel V5 — approved relics live and ritual/crypt preview — 28 Nov 2026

- Enable three corrected and approved relic scenes in live Travel; preserve committed actions, party/Jack, cues, caption, pause/skip, V4 fallback and single navigation.
- Stage Bone Tax, Moon Seal, Echo Crypt: integrated human-scale locations, registered guard and door motion, palm-sized seal/prop animation and all 17 original action IDs. Same scene throughout.
- Godot 4.7.2 isolated: 39 live contexts / 1,020 checks + 9 fallback, 51 preview contexts / 3,967 checks; zero failures. 13/24 live, six staged, five unstaged. Native new preview visual/audio review pending. No gameplay/save/card art edits.

## Cinematic Travel V5 - continuous relic cinematic polish - 28 Nov 2026

## Cinematic Travel V5 — wall-side debtor and smaller crown — 28 Nov 2026

- Repaint the debtor table and seated figure directly against the right wall; register dice, dish, chest, gesture, candle and party approach/departure to the new location. Free central passage.
- Reduce crown from 67 to 43px (36%) with matching broken/melted states, cloth trace and pickup reach. Wizard Tithe unchanged.
- Isolated Godot 4.7.2: 132 contexts / 26,589 checks / zero failures. Native F6 acceptance pending; no campaign selection or rules changed.

- Replaced rejected insert-based staging for Debtor Bones, Wizard Tithe and Broken Crown with unified human-scale art, standing hero gestures, local NPC/prop actions and coherent light, shadows, reflections and existing sound palette.
- Actual 12 committed outcomes; no card art, rules, saves or production allowlist changes. Godot 4.7.2 isolated 132 contexts / 26,215 checks / zero failures. Native F6 acceptance pending.
- [Polish QA](../../qa/travel_relic_v5/polish.md).

## Cinematic Travel V5 - relic transaction candidate batch - 28 Nov 2026

- Stage Debtor Bones, Wizard Tithe and Broken Crown: three wide human-scale environments, thirteen registered base/outcome worksites, 12 resolved outcomes and distinct original local-detail inserts.
- Existing HD party/Jack and rules, cards, V4 renderer, production selection unchanged; 10/24 live, six staged and eight unstaged.
- Isolated Godot 4.7.2: 132 contexts / 26,531 checks / zero failures. Offline sampled staging review; native F6 acceptance pending. [QA](../../qa/travel_relic_v5/README.md).

## Cinematic Travel V5 — approved Borrowed Boots live — 28 Nov 2026

- Player approved corrected wide animated cobbler. Production now selects the approved 6.6 s movie for repair, hobnails and passed, using committed outcome and actual party/Jack. Existing travel UI, local cues and V4 fallback retained.
- Isolated Godot 4.7.2 production check: 91 contexts / 2,107 checks; 9 missing-plate and 9 missing-profile checks; zero failures. 10/24 V5 live, three staged, eleven unstaged. Native F5 integrated visual review pending. No gameplay/save/art changes. [QA](../../qa/travel_camp_v5/README.md).

## Cinematic Travel V5 — human-scale Borrowed Boots establishing shot — 28 Nov 2026

- New wide ruined-gate plate; extracted and registered the original animated cobbler, workbench, footwear, shield, helmet and fire together at 0.21 source scale. Seated cobbler ~131px versus standing customer ~150–155px, both same ground plane. Preserve four authored local work poses and prior three equipment states.
- Recalibrated approach, waiting and gate departure routes; relocated local lamp, cloth and ember effects. Existing character library, dog scale, action clock and sound unchanged.
- Isolated Godot 4.7.2: 122 / 20,151 checks, 58 live / 1,284 and 12 missing-cel fallback checks, zero failures. Offline visual review; native F6 approval pending, still 9/24 V5 live. [QA](../../qa/travel_camp_v5/README.md).

## Cinematic Travel V5 — living Borrowed Boots cobbler — 28 Nov 2026

- Added four original high-detail work cels (pull, thread, glance, press) to the seated Squire, source-registered to his existing painting. Preserve original bone shaft, feet, bench, background and equipment states; no full-frame replacement or duplicate actor.
- Deterministic 6.6 s repair/hobnails/pass choreography. Existing heroes, Jack, routes, audio and interaction timing unchanged. All-or-nothing missing-cel static fallback.
- Godot 4.7.2 isolated: 122 preview contexts / 19,975 checks, 58 live / 1,284 and 12 missing-cel fallback checks, zero failures. Boots remains preview-only pending native acceptance; 9/24 V5 live. [QA](../../qa/travel_camp_v5/README.md).

## Cinematic Travel V5 — camp partial approval and Boots perspective correction — 27 Nov 2026

- Activate Last Camp and Ash Rest V5 in F5; retain exact committed action, party, companion, native travel caption/skip and one-shot return. V4 fallback on failure.
- Borrowed Boots preview: correct oversized hero projection, midground waiting/approach/departure and weaker camera zoom; existing HD actors and adult Jack scale, no asset replacement. Native recheck pending, remains V4 in production.
- Godot 4.7.2 isolated: 122 preview contexts / 19,138 checks, 58 live contexts / 1,284 checks and six fallback checks, earlier seven V5 regression 200 contexts / 3,902 checks, zero failures. 9/24 live; 4 staged. [QA](../../qa/travel_camp_v5/README.md).

## Cinematic Travel V5 — camp and equipment review — 27 Nov 2026

- Stage Last Camp, Ash Rest and Borrowed Boots as three 6.6 s F6 films. Existing HD living heroes/Jack, single real Warrior/Ranger recruitment, actual trainee gestures, original equipment and abandonment outcomes, scene-relative routes and scale.
- Godot 4.7.2 isolated: 122 contexts / 18,418 checks / zero failures; offline staging review, native visual acceptance pending. No asset, rule, save or live-router changes (7/24 live, six staged). [QA](../../qa/travel_camp_v5/README.md).

## Travel actor source-detail rollout — 27 Nov 2026

- Recovered real painted detail from the existing original hero, Jack, rear walk and living-pose sources. 98 high-detail cels at 288×288, rendered at the existing 96×96 logical geometry with linear filtering.
- Applied the shared presentation library to all 24 Travel locations; both rear directions, current idle/walk/cast and dedicated rescue gestures. Uniform adult Jack scale and independent route spacing. Existing combat art/poses, route/scene outcomes and live V5 allowlist preserved, safe asset fallback.
- Isolated Godot 4.7.2: 24 locations / 1,887 checks, missing-resource 17 checks, 322 candidate V5 contexts / 46,727 checks and 200 live V5 routing contexts / 3,902 checks, zero failures. Native visual acceptance pending. License preflight 35/35 registered, 0 errors. [QA](../../qa/travel_actor_hd/README.md).

## Cinematic Travel V5 — living poses and normal-size Jack — 27 Nov 2026

- Repainted 16 dedicated living animation cels (4×4 atlas): natural Knight/Ranger kneels, supported Mage recovery, alert Jack rest/sit/rise. Removed combat death pose usage from three rescue preview movies; preserved the Mage staff-cast and existing battle atlas.
- Jack now uses standing height at 0.95 m and the original 56 px reference, calibrated against painted shelter width; gait, rise and walk share the same physical scale. Kept paths and approved live scenes unchanged.
- Godot 4.7.2 isolated: 128 contexts / 20,861 checks / zero failures; offline frame review and license inventory 28/28, zero errors. Player F6 visual acceptance pending; production remains 7/24 V5. [QA](../../qa/travel_rescue_v5/README.md).

## Cinematic Travel V5 — ritual/prisoner/companion review batch — 27 Nov 2026

- Stage Black Altar, Chained Prisoner and Jack as three independent 6.6 s films for separate F6 playback. Preserve exact legacy paintings and committed outcome layers, D412/Jack art, local motion and actual party composition.
- Authored ground-plane staging, ritual gesture, recovery poses, table descent, open gate before exit, Ranger-led treatment, one real dog, winding road and real left passages; no new media or state writes.
- Godot 4.7.2 isolated: 128 contexts / 15,723 checks / zero failures; actual F6 control cycle and headless launch complete. Native player visual review pending. Production remains 7/24 V5. [QA](../../qa/travel_rescue_v5/README.md).

## Cinematic Travel V5 — approved road and danger batch live — 27 Nov 2026

- Player accepted Rattling Bridge, Whispering Well and Lost Purse. Activate their exact approved 6.6 s cinematics in normal Event→Travel→Table, bringing production V5 coverage to 7/24.
- Retain actual committed outcomes/party/Jack, captions, pause/skip, approved F6 cues and one-shot navigation. No footsteps during purse close-up; missing profile/configuration falls back to V4 without re-resolving the card. No gameplay/save or asset changes.
- Isolated Godot 4.7.2: 112 road contexts / 2,077 checks and 9 missing-profile fallback checks, Forge 19 / 229 and Merchant 69 / 1,596, zero assertion failures. Native F5 review pending. [QA](../../qa/travel_road_v5/README.md).

## Cinematic Travel V5 — road and danger review batch — 27 Nov 2026

- Added separate F6 previews for Rattling Bridge, Whispering Well and Lost Purse. Scene-relative scale, grounded routes, distinct crossing/recruitment and sink states, actual Mage rim exit; new pulled-back purse plate plus original close-up grasp/aftermath and departure shot.
- Isolated Godot 4.7.2: 109 contexts / 9,525 checks / zero failures. Native visual approval pending; four live V5 scenes, other twenty V4, rules/saves untouched. [QA](../../qa/travel_road_v5/README.md).

## Cinematic Travel V5 — approved merchant batch live — 27 Nov 2026

- Player approved final merchant prop polish. Activate Candle Seller, Blood Ledger and Gravedigger Shop in ordinary Event→Travel→Table, alongside the approved Curse Forge; remaining 20 locations retain V4.
- Preserve the committed outcome, actual buyer/party/Jack, existing travel UI, audio cues, pause/skip, one-shot return, F6 preview and V4 fallback. No gameplay/save or art changes.
- Isolated Godot 4.7.2 production routing: 69 merchant contexts / 1,596 checks, 19 Forge contexts / 229 checks, missing-resource fallback 9 + 2 checks: zero assertion failures. Native F5 playback review pending. [QA](../../qa/travel_merchant_v5/README.md).

## Cinematic Travel V5 — merchant prop polish — 27 Nov 2026

- Player accepted proportions/routes; replaced all 17 prop states from old cropped artwork with coherent clean-alpha candles, ledgers and shop trays. Removed residual hands/old fabric, aligned tabletop y contacts, added restrained contact shadows and candle-local light.
- Existing actor scale/routes, camera, choice meaning, timing and live routing unchanged. Isolated Godot 4.7.2: 66 contexts / 11,870 checks / zero failures; native visual recheck pending.

## Cinematic Travel V5 — merchant batch candidate — 27 Nov 2026

- Added F6-only Candle Seller, Blood Ledger and Gravedigger Shop: three new scene plates and 12 detailed painted NPC poses, ground-plane scale, counter-edge occlusion, existing exact prop states, real hero/Jack choreography. No live routing changes.
- Isolated Godot 4.7.2: 66 legal contexts / 10,544 checks / zero failures. Native acceptance pending; development asset provenance recorded. [Review instructions](../../qa/travel_merchant_v5/README.md).

## License Compliance 1.0 — 27 Nov 2026

- Added mandatory commercial licensing policy, machine-readable registry, consolidated notices, local release preflight and isolated tests. Initialized 50 documented third-party audio paths and existing GUT/fonts/Godot records; legacy clearance remains open.
- Seven isolated Python/Git fixture tests PASS. Strict release remains blocked by unresolved legacy audit and package/engine notice evidence. No runtime/visual/audio changes or Godot runs.

## Cinematic Travel V5 — approved forge live - 27 Nov 2026

- Player approved the detailed smith scene. Route only Curse Forge to the approved 6.6-second cinematic after the actual event resolution; preserve the existing travel UI, audio bus, skip, pause, one-shot navigation and V4 on failure.
- Remaining 23 event locations keep V4; original F6 preview and V4 QA baseline remain available. No gameplay, reward, combat or save changes.
- Isolated Godot 4.7.2: 19 production contexts, 229 checks plus 2 missing-atlas fallback checks, zero failures. Native integrated F5 playback pending.

## Cinematic Travel V5 — painted smith detail - 27 Nov 2026

- Restore all six original detailed smith poses from archived source, packed losslessly at 576×576 per cel; local linear filtering replaces pixel enlargement. Preserve world stature, sole anchor, strike timing, anvil, camera, heroes and live V4.
- Godot 4.7.2 isolated headless: 19 contexts, 4,471 checks, zero failures. [Before/after offline comparison](../../qa/travel_forge_v5/smith_detail_comparison.jpg); F6 native review pending.

## Cinematic Travel V5 — Curse Forge QA candidate - 27 Nov 2026

- Isolated 6.6-second forge mini-cinematic: new wide candidate plate, six distinct hammer poses, common metre-to-pixel projection for smith/heroes/anvil/rack/props, approved hero walk and idle, real buyer and Jack state.
- Stage party entry, acknowledgment, outcome and departure around the solid anvil; coherent camera, small synchronized cues and local sparks/rain. Four outcomes, all seven party combinations. No F5 or other Travel changes.
- Godot 4.7.2 isolated headless: 19 contexts, 3,008 checks, zero failures. Native quality gate pending; see [pilot QA](../../qa/travel_forge_v5/README.md).

## Travel Staging V4 — scene-relative units - 27 Nov 2026

- Calibrate travel route, projection and formation for all 24 locations; 22 ground-plane profiles plus two existing layered road curves. Size now depends on the local perspective, not the choice or reward.
- Reuse directional walk frames and keep heroes on actual paths near scenery, with narrower lanes on the bridge and corridors. Correct the rescued actors' descent/exit and elevated stature/ground contact; preserve Jack continuity.
- Keep approved source art, V3 motion/effects, 126 outcomes, four-second controller and save/gameplay contract. Godot 4.7.2 headless: 39/39 tests, 20,660 assertions; native visual review pending.

## Cinematic Travel V3 — Act I full rollout - 27 Nov 2026

- Player approved the pilot; expanded the motion and cue system to the remaining 21 of 24 existing locations (126 total outcomes).
- Apply distance-driven gait to all authored routes, preserving original facing, silhouettes, perspective, parallax and action-specific patches. Local masked light/cloth and coherent camera movement for flat plates; retain older authored moving layers, bird and props.
- Preserve exact recruit and Jack handoffs, show real Jack with Ranger throughout the existing travel catalog, keep him out of the hero count. No new source art, gameplay, ambient loops, save schema, or change to the 4-second travel contract.
- Godot 4.7.2 headless: 40/40 targeted tests, 15,603 assertions. Player later accepted the full rollout and requested the V4 staging follow-up.

## Cinematic Travel V3 — three-location pilot - 27 Nov 2026

- Pilot Blood Ledger, Whispering Well and Rattling Bridge; preserve 19 outcomes, their source art and 4-second Travel controller.
- Correct clamped rear movement and recruit endpoint, use distance-aware six-frame gait, grounded soles, shared footfall/dust phase and short synchronized outcome cues.
- Animate localized candle/lamp light, bridge cloth and embers, well ripple and existing handoff/patches; bounded coherent camera push. Jack follows Ranger in the pilot when already present.
- Preserve remaining 21 event locations, all gameplay, saves, routing, skip and pause. Native visual/audio approval pending.

## Archive — Achievements UI V3 - 27 Nov 2026

- Preserve the original Challenges overview and add a dedicated two-page 4×3 achievement collection reached by a live count button.
- Reuse Bestiary cabinet geometry and Archive V3 materials; 16 px two-line labels, 24 px full titles and 19 px conditions, separate overview and achievement totals.
- Page arrows, PageUp/PageDown, local Escape/back, focus return and tab transitions preserve archive and current run. No achievement logic, save schema, or art changes.
- Godot 4.7.2: 13/13 targeted tests, 542 assertions; native visual acceptance pending.

## Achievement System V2 - 27 Nov 2026

- Expand four permanent endgame achievements to 24; add milestones for normal play and collections without granting power or changing existing rules.
- Archive schema 2 records first earned run/time, migrates proven schema 1 history silently, confirms awards only after a successful write, and prevents duplicate feedback.
- Six achievement pages with live states, names and counts; queued non-interactive unlock notices and a current-run achievement list on RunEnd. Preserve existing three styles and five oaths.
- Godot 4.7.2: 24/24 targeted tests, 518 assertions; native visual acceptance pending.

## Wizard Archive Visual V3 - 27 Nov 2026

- Implement player-approved dark stone, muted aged bronze and wine velvet styling across Reliquary, Bestiary, Chronicle and Challenges. Shared native Menu V2 title, tab, navigation, detail plaque and count materials; live gold/ivory copy and subdued selection.
- Preserve earlier source art, live collection images, all four page geometries, discovery and profile behavior. Godot 4.7.2: 8/8 targeted tests, 153 assertions; native visual acceptance pending.

## HUD Visual V2 implementation - 27 Nov 2026

- Implement both player-approved Table and Battle top HUDs with the existing Menu V2 bronze/stone family, separate live statistics, Wizard attribution/dialogue, encounter/guidance and progress/modifier hierarchy.
- Cover baked legacy Table contours, retain full long-copy and conditional-modifier tooltips, preserve original artwork, cards, battle planner, mechanics and saves.
- Godot 4.7.2: 13/13 targeted tests, 344 assertions; D289 and D291 headless smoke PASS. Native visual acceptance pending.

## HUD Visual V2 concept - 27 Nov 2026

- Archive two actual-frame-based 1280×720 header concepts for the Table and Battle. Reuse approved menu/result materials; preserve existing backgrounds, card and combat-planning presentation. Candidate only, pending player approval; no runtime changes.

## Combat Intro Visual V1 - 27 Nov 2026

- Battle Result V2 accepted in production by the player; record acceptance separately from automated native capture.
- Extend the existing bronze/stone menu material and serif hierarchy to the real battle-start and second-wave title, keeping the original 0.78 s sequence, live encounter, arena and combat behavior. No new art.
- Godot 4.7.2: 9/9 targeted HUD/result tests, 244 assertions; capture added to existing planning CI. Native visual acceptance pending.

## Battle Result Visual V2 - 27 Nov 2026

- Implement all three player-approved result states with native bronze/stone menu plates, actual encounter, payout/price and report action inside the result. Keep original actions, saves, gameplay and approved RunEnd unchanged.
- Preserve explicit multiline copy, safe report focus and visible Last Deal save-error feedback. Classic retains only its original available actions.
- Godot 4.7.2: 25/25 targeted tests, 469 assertions. Three native captures added to the existing gameplay-core runner; native visual acceptance pending.

## System Dialog V1 corner and focus polish - 26 Nov 2026

- Player's native screenshot confirms title, descriptions and warning fit after the layout fix. Derive transparent bevel contours from the original primary/secondary menu plates locally to SystemDialog; highlight the same bevel for keyboard focus instead of drawing an extra rectangular frame.
- Preserve original Main Menu textures and all confirmation behavior. Isolated Godot 4.7.2 component check: 49 checks across both dialogs, PASS; integrated native visual recheck pending.

## System Dialog V1 text layout fix - 26 Nov 2026

- Repair zero-width automatic wrapping that pushed title, subtitles and warning/backup text outside the approved dialog. Preserve exact panel and button geometry, copy and save logic.
- Reproduced with 14 failing layout assertions; both dialogs now pass after deferred layout, 17/17 targeted tests and 349 assertions. Native player recheck pending.

## System Dialog V1 - 26 Nov 2026

- Replace both default Godot confirmation windows with shared native Main Menu V2 materials and live bone serif buttons.
- Preserve both New Game modes, the Archive, backups and return-to-menu checkpoint warning; initial Cancel focus, Escape and focus return, guarded single dispatch.
- Godot 4.7.2: 16/16 targeted tests, 321 assertions. Native release capture updated; player visual acceptance pending.

## Camp Rest Black & Gold - 26 Nov 2026

- Migrate IV and XII rest choices to the unified V3 matte dark card with gold title/action, ivory copy and readable restrictions.
- Reuse original illustrations via atlas regions and preserve the approved camp surroundings, real training selector, and all gameplay/save rules. Only overflowing descriptions use a tooltip.
- 29/29 targeted tests (572 assertions); add both stops to native card capture CI.

## Cursed Deck V3 - Black & Gold - 26 Nov 2026

- Player-approved dark matte front, antique gold titles/actions, ivory copy and contrast-safe event/reward semantic colors.
- Increase and fit Table preview type; keep revealed Fate miniatures gold, unknown cards private, V2 backs and original art unchanged.
- Godot 4.7.2: 26/26 targeted tests, 2605 assertions; D315/D316/D274 headless PASS; native visual acceptance pending.

## Cursed Deck V2 · 26 Nov 2026

- Replace V1 bronze frames with user-approved matte worn gray-beige paper, ink borders, matching moon-seal back and charcoal unknown face across existing shared card surfaces.
- Printed action text and hairline rules; subdued focus/selection outlines, readable two-line Fate miniature titles, neutral empty discard back, and hidden art-well fix. Preserve original content and all gameplay/input routes; intimate cabinet and wager keep their approved composition.
- Godot 4.7.2: 25/25 targeted tests, 2061 assertions; D315/D316/D274 PASS headless. Native visual acceptance pending.

## Unified Card System V1 · 26 Nov 2026

- Shared visual frame, art aperture, parchment typography and action states across live Table, inspection, Fate cards and 24 event definitions.
- Normal/bonus development, elite trophies and death wagers now use the same native card skin. Merchant prices and state plates harmonized; cinematic wager and sealed boss back unchanged.
- Existing illustrations and all gameplay/choice rules retained. Updated gallery and smoke geometry to verify the approved new layout instead of obsolete DS3 dimensions.
- Headless Godot 4.7.2: 24/24 tests, 2030 assertions; D315/D316/D274 smoke PASS. CI native captures and player visual acceptance pending.

## Interface Polish 2.0 · Combat Report Visual V1

Replace the generic production AcceptDialog with the approved leather/bronze journal, live per-hero headings, wave/time columns, localized transition reasons, scroll and close/focus return. Finalize executor history once at result, so reopening cannot mutate it. Existing victory, defeat, Last Deal and Classic routes remain intact. Godot 4.7.2: 19/19 targeted tests, 208 assertions; native production framebuffer capture added to the existing combat planning CI runner, pending verification.

## Interface Polish 2.0 · production acceptance (2026-11-26)

The player confirmed Pause Menu V1, Card Inspection V1 and Combat HUD V1 were integrated and accepted in local Godot. Combined regression and release CI passed. Next gate: concept for the production read-only combat report; no runtime changes in this acceptance checkpoint.

## Interface Polish 2.0 · integrated checkpoint

Merge #159, #160 and #161. Combined Godot 4.7.2 regression 32/32 tests, 483 assertions and D274/D316 smoke PASS; reader width/height test compares rounded design pixels rather than float ULPs. Record the consolidated native acceptance path and next combat report concept. No runtime changes in the follow-up.

## Interface Polish 2.0 · Pause Menu Visual V1

Replace the legacy generic pause panel with the approved isolated charcoal/bronze contract plate, live buttons, status and keyboard focus. Preserve original save/load, safe checkpoint and main-menu confirmation behavior. Godot 4.7.2: 14/14 targeted and regression tests; native visual acceptance pending.

## Wizard Wager Visual V1

Replace the old optional wizard wager modal presentation with an isolated approved contract plate, live risk/reward/bonus copy and two accessible action buttons. Preserve real accept/refuse and the debt, normal-loot multiplier and sacrifice contract. Merged PR #158, player-approved 2026-11-26. D315 smoke now verifies the exact approved D343 source and its intentional localized runtime grade without altering the art.

## Interface Polish 2.0 · Card Inspection Visual V1

Implement the approved antique two-column card reader with the original DS3 physical card, readable parchment, real descriptions/annotations and unchanged Table and Reward routes. Keep live close/scroll/focus and all gameplay semantics. Godot 4.7.2: 3/3 targeted tests, 44 assertions; D274/D316 smoke passed. Native visual acceptance pending.

## Final Visual Audit 1.0 · P1 implementation candidate

Unify six banner emblems, mute the Lost Purse sky and reflection in travel and card art, reuse approved travel crops for three decision illustrations, and separate overlapping combat names above actors. Improve disabled-choice and empty-merchant copy and clip the Run End summary to one full line with scrolling. 26/26 targeted and regression GUT tests; native visual acceptance and full Act I run pending. [Evidence and remaining checks](../../FINAL_VISUAL_AUDIT_1_0_FIXES.md).

## Interface Polish 2.0 · Combat HUD Visual V1

Replace the generic active-orders block in live planned combat with the approved compact material panel: live class emblems, stages, tactics, timers and transition notice, no empty/dead rows. Keep existing mechanics, combat art, preparation and Classic. Godot 4.7.2: 15/15 targeted and planning regression tests, 166 assertions. Native player visual acceptance pending.

## Final Visual Audit 1.0 · handoff

Record the Act I audit baseline, evidence, prioritized visual fixes and the Godot acceptance route. Includes a native Ossuary Gate frame excerpt.

## Reward Cinematics 1.0 · Death Wager V1.2

Apply the approved V1.2 art to Death Wager with live offers, relic artwork and debt copy. Preserve the existing fallback payouts, reward claim and transition to bonus development.

## Camp Rest Visual V2

Apply the approved presentation to the IV and XII stops. The three actions show live party HP, healing, training, rite cost and restrictions, and retain the existing save and return-to-table flow.

## Intro Visual V2

Replace the production intro with the six approved plates, native dialogue and a visible Skip button. Frame 06 leads into the existing hero selection.

## Hero Selection Visual V2

Use the approved hero selection composition with the original D413 portraits, live stats, a selected seal and visible style and oath effects.

## Main Menu Visual V2

Use the approved main menu composition with two cards, four live menu actions and restrained candle motion.

## Merchant Visual V2

Apply the approved merchant art after card VIII with live stock, prices, purchase restrictions and a Return to Table action.

## Reward Cinematics 1.0 · Hero Development approved

Production result accepted by the player (PR #150). Apply the approved Hero Development presentation to major and bonus rewards, with live offers, signed effects and the original direct claim.

## Reward Cinematics 1.0 · Elite Artifact approved

Production result accepted by the player (PR #149). Release the approved Guardian Trophy screen for Crypt Guard victories. Select and confirm an available relic or claim the existing 50 gold from an empty cache.

## Reward Cinematics 1.0 · Normal Loot approved

Production result accepted by the player (PR #148). Add the approved Normal Loot presentation with live reward totals, the repaid-debt state and the existing coin feedback and route.

## Run End Visual V2 · approved

Production result accepted by the player on 2026-11-25 (PR #147). Release the approved victory and defeat layouts with live run data, hero portraits and up to 13 relics. Keep the existing archive, save and New Run flow.

## Event Choice Visual V3.2 · approved

Production rollout accepted by the player on 2026-11-25 (PR #146). Roll out the approved V3.1 finish to all 24 Act I events through the shared Event Choice skin. Layout, illustration, text, prices and effects retain their existing behavior.

## Table Interface V5.1

Unify the table plates and actions in aged bronze and matte wood, wrap long status and Wizard text, and soften the finish and contact edges of the books. [Native frames](../../qa/table_interface_v51/README.md)

## Table Interface V5 · review candidate

Add the interactive Squad journal, Memory window and Archive grimoire. Archive browsing returns to the same live table. [Native captures and recording](../../qa/table_interface_v5/README.md)

## Challenges Visual V2 · review candidate

Present the 12 existing archive unlocks as interactive seals with live conditions, gameplay effects and separate oath availability and victory states. [Native captures](../../qa/challenges_visual_v2/README.md)

## Run Chronicle Visual V2 · review candidate

Present archived runs on the supplied Chronicle plate, five per page, with the actual reached card, result, portraits, relics, style, oath and Last Deal. [Reference and native captures](../../qa/run_chronicle_visual_v2/README.md)

## Bestiary Visual V2 · review candidate

Add a three-page bestiary cabinet with 26 live entries, D420 portraits and scrollable descriptions from UnitData. [Reference and native captures](../../qa/bestiary_visual_v2/README.md)

## Wizard Archive Visual V2.1 · review candidate

Mount the 13 live relics on the supplied arched cabinet with its matching tabs, selection overlays and parchment layout. [Reference and native captures](../../qa/wizard_archive_visual_v21/README.md)

## Wizard Archive Visual V2 · visual pilot

Add a 13-niche physical reliquary with real relic images and effects, keyboard selection and a parchment detail panel. [Native captures](../../qa/wizard_archive_visual_v2/README.md)

## Ossuary Gate V4.1 — fog appearance correction

Replace the diagonal spotlight-like V4.1 portal bands with softly drifting, low cold-fog banks; reduce and lower the combat-start haze cue. All other approved arenas and gameplay are unchanged. Native visual acceptance remains pending. [Review route](../../LIVING_ARENAS_V4_1.md)

## Living Arenas V4.1

Add moving flame tips, sparse embers, rising smoke and drifting stained-glass light to the six V4 Lite arenas. [Native sequences](../../LIVING_ARENAS_V4_1.md)

## Living Arenas V4 Lite

Add six local arena reactions to combat start, the Iron Wall second wave and the Court victory. [Coverage and native QA](../../LIVING_ARENAS_V4_LITE.md)

## Event Choice Visual V2

All 24 Act I event screens use the approved bronze and burgundy decision frame with separate parchment title and effect panels. Long effects gain more reading space, and hover, focus and confirmation retain their existing controls. [Native gallery](../../qa/event_choice_visual_v2/README.md)

## XIII · Bone Warden throne intro

Before combat planning opens, the Bone Warden rises from the throne in a 1.95-second cinematic. Click, Enter, Space or Esc skips to preparation. [Godot verification](../../WARDEN_INTRO.md)

## Gameplay 2.0 · Victory recovery

After a victory, each hero recovers 25% of maximum HP, capped at full health. Recovery is included in the reward checkpoint.

## Gameplay 2.0 · Package C

Add the Wizard Archive, persistent collections, run history and challenges. XIII victories unlock three alternative starting styles and five sequential Wizard oaths. Continue supports both previous save schemas. [Rules and QA](../../GAMEPLAY_2_0.md#package-c--wizard-archive-and-new-runs)

## Gameplay 2.0 · Package B

Add nine relics and tactical builds based on wounds, Defense, magical splash and Wizard objectives. Show live stat deltas after decisions, rewards and purchases, and expose wounds and equipped effects in the dossier. [Catalog and QA](../../GAMEPLAY_2_0.md#package-b--builds--rewards)

## Gameplay 2.0 · Package A

Carry battle wounds between cards and show current/max HP in the squad dossier. Choose rest, training or a dark rite after IV and XII. Buy eligible supplies after VIII. Keep wounds and costs across Continue and the Last Deal. [Rules and QA](../../GAMEPLAY_2_0.md)

## Combat Audio hotfix — archery and skeletal run

Alternate four stone steps by actual skeletal movement. Use two real longbow releases and a separate recorded arrow impact. [CC0 sources](../../audio/THIRD_PARTY_AUDIO_LICENSES.md#archery-and-skeletal-run-hotfix)

## Combat Audio V2

Use layered weapon, bow, bone and stone recordings for Act I fights, with new casts, impacts, falls, special cues and Warden audio. Add quiet courtyard, crypt and hall beds on the existing Ambience bus. Footsteps retain their previous audio and timing. [CC0 sources](../../audio/THIRD_PARTY_AUDIO_LICENSES.md#combat-audio-v2)

## Act I sound cues

Add card, event, reward, travel and combat foley with quiet arena openings and dedicated Warden cues. [CC0 sources](../../audio/THIRD_PARTY_AUDIO_LICENSES.md)

## Event Choice UI VNext

Unify all 24 Act I event choices. Display current gold, party and development alongside the available decisions, their costs, effects and restriction reasons. Support keyboard navigation, hover feedback and a compact result strip. Use existing artwork and preserve the event, save and Cinematic Travel routes. [Native comparisons](../../qa/event_choice_vnext/README.md)

## D420 Enemy Visual Polish V2

Release 24 approved enemy animation packs as the default for all 22 Act I encounters. Correct 14 poses across five roles and verify equal damage timing and battle outcomes. Keep the side-by-side F6 gallery for comparison. [Review packet](../../ENEMY_VISUAL_POLISH_V2_REVIEW.md)

## Living Arenas V3

Extend local background animation to all 16 Act I battle paintings and 22 authored encounters. Add a separate Death Wager profile on the shared Ossuary painting, a brief Iron Wall wave-II reaction and all 17 profiles to the Living Arenas QA tab. [Coverage and native evidence](../../LIVING_ARENAS_V3.md)

## Living Arenas V2

Add background motion to Last Bell, Ossuary Gate and Bone Warden XIII using the original arena paintings and shared mask shader. Tie the Warden's restrained phase reaction to the existing enrage event. Add direct F6 scenes and a dedicated QA Hub tab. Allow Release CI time to upload all native evidence. [Details](../../LIVING_ARENAS_V2.md)

## 2026-11-19 — Act 1 gameplay audit plan (documentation only)

Review live main progression, combat planning, enemy/wave resources, prior diagnostic data and boss XIII variants. Add [`docs/ACT1_GAMEPLAY_AUDIT_2026-11-19.md`](../../ACT1_GAMEPLAY_AUDIT_2026-11-19.md) with a concrete real F5 playtest matrix, matched F6 regression comparisons, event/pacing checkpoints and P0/P1/P2 triage. Update project status, roadmap and handoff. **No Godot gameplay, balance, visual assets or save data changed; experiential verification remains pending.**

## 2026-11-19 — final Act 1 Travel visual acceptance and handoff

The player confirmed that the entire 24-event Cinematic Travel presentation is satisfactory. Mark the already-shipped seven earlier scenes, seven Batch 02 scenes and ten Batch 03 scenes as visually accepted; no further Travel art iteration is requested. Preserve approved assets and animation. Next recommended task is a full Act 1 playability/balance audit, **not performed in this documentation-only checkpoint**. [Next-chat handoff](../../NEXT_CHAT_HANDOFF_2026-11-19.md)


## 2026-11-19 — Cinematic Travel Batch 03 production release

Release ten travel locations and 72 live event outcomes in `main` through [PR #119](https://github.com/zampolit73/Misdeal/pull/119). Add a QA Hub launcher, native event-route and artwork-integrity checks. Calibrate actors against the environment in all ten locations and resize Jack, stationary NPCs and oversized props. [Review contract](../../TRAVEL_BATCH03_REVIEW.md)

## 2026-11-18 — Combat Planning 1.0 production release

The approved Visual V4 board is the default preparation UI across all 22 combat encounters, including Bone Warden XIII and Iron Wall with orders for surviving heroes between waves. «Классика» keeps the original tactics and rare orders available. Encounter-independent drafts live in the current session and existing save slots remain compatible. Court of the Mute starts in a compact deployment view so the V4 board does not obscure the formation. [Merged PR #117 and release checks](../../COMBAT_PLANNING_ROLLOUT.md)

## Combat Planning Visual V4 — approved command board

Apply DS3 bronze, parchment plates, red cloth, hero medallions and tactical glyphs to the live lower dock. Carry the same materials into the existing order editor and compact target picker. Retain the V3.1 interaction and battle rules.

## Combat Planning UX V3.1 — playtest polish

Distinguish timed duration from event fallback. Link an overview hover to its hero or assigned enemy with a temporary arena marker. Add a trash icon with a stage-specific tooltip and improve order text contrast. Add an eight-battle gameplay playtest guide.

## Combat Planning UX V3 — one preparation panel

Move order editing into the same bottom panel as the squad overview. Keep the arena open while editing or choosing a target. Return to the overview with changes applied and start the battle from the updated plan. Use the same interaction during wave breaks.

## Combat Planning UX V2 — isolated Grave Bell pilot

Show the entire squad plan on the arena, open an individual order with one click and clearly display the event cutoff or final-order duration. Add numbered target picking, scoped assignment restoration on retry, transition notices with reasons and a concise report with expandable chronology. Existing tactics and battle timings are retained.

## Combat Planning 1.0 — isolated playable QA pilot

The original Grave Bell pilot introduced the old/new comparison, independent orders, real enemy assignment, stable priorities, bounded defense, local hunt detours, actual damage and kill conditions, timers and factual reports. It added seed-controlled solo/duo/trio comparisons, pause and wave replanning QA.

## 2026-11-17 — production: Cinematic Travel Batch02 and QA Hub

Release approved by the user and merged through [PR #114](https://github.com/zampolit73/Misdeal/pull/114) / [PR #115](https://github.com/zampolit73/Misdeal/pull/115), runtime `c1bba400`. Seven locations /31 actual outcomes, final approved smaller crown props and garden path, unified isolated F6 QA hub. Full [RELEASE CI](https://github.com/zampolit73/Misdeal/actions/runs/44058109794) passed; local301/301 GUT and31 real routes. Existing mechanics, saves and approved old scenes preserved. Consolidate current state/handoff/roadmap; retain prior session notes in the dated archive. This release supersedes earlier pending-approval notes below.

## Broken Crown — walk into the garden

Follow the user-marked up-right road from the lower paving into the gap between raised beds. Resource-local curved route and depth-scaled lanes apply to all four crown outcomes; all party members keep moving throughout the presentation. Preserve approved artwork, near scale, rear walk, outcomes, timing and other scenes.

## Broken Crown: approved smaller props across every outcome

Integrate the exact approved small-prop master and three localized imagegen outcome edits. Taking leaves empty cloth; breaking leaves flat shards; remelting leaves a matte gold trace; passing retains the small broken crown. Preserve actor scale, route, contact FX, timing, gameplay and original V2 assets.

## Travel: crown party scale calibration

Increase and unify broken_crown party near-height to 330 px across all four outcomes through a resource-local presentation override. Preserve route, grounded soles, contact FX, source art and every other scene. User approved the other six Batch02 locations / 27 outcomes; crown scale remains for review.

## QA Hub — исправление прямого запуска F6

Defer hub initialization until the initial SceneTree root finishes attaching children. Fix inactive launch buttons on every entry during F6; keep QA save isolation. Add direct scene startup CI regression in addition to scripted navigation tests.

## QA Hub — полный каталог проверки

Expand developer F6 hub to all 46 live cards, 17 Travel launchers, combat/animation/UI tools and a separate historical archive. Add search, party/gold/recruitment/upgrade setup, F9 replay, F10 return (including pause/Travel), F11 clean captures, and isolated QA run/memory services. Preserve player saves, game menus, artwork and mechanics. Add catalog/isolation tests and native launch/return CI coverage. See [QA Hub](../../QA_HUB.md).

## Cinematic Travel Batch 02 V2

Integrate seven new locations and31 decision-specific aftermaths from exact V2 art through existing Travel V2. Preserve corrected actor scale and foot projection; selected forge item only, no detached-hand animation; one bridge Ranger. Capture actual random/purchase/recruit outcomes transiently, retaining all effects, balance and save fields. Unified31-case F6, real31-route native regression/save-load coverage, full GUT298/298; old scenes intact. [Details](../../TRAVEL_BATCH02_V2.md). Candidate PR only; no automatic merge.

## Cinematic Travel Pilot Batch01 V3

Add3candidate scenes/11aftermaths for last_signal, gravedigger_shop and lost_purse using exact V3art/poses. Purchase role transient, saved bought and existing effects intact. Unified F6 and real11-route native QA; full GUT294/294. Approved old scenes/combat/balance/saves unchanged. No auto-merge; all_in hand/text discrepancy retained.

## 2026-11-12 — Scene05 artistic acceptance

User approved the final `false_weights` travel outcomes; PR #112 merged to `main` with passing required CI. All three readable states and approved source are locked. Next art-first travel location is `last_signal`.

## Scene05 — readable outcome states

Make fair visibly reveal grain stocks with torn sack, spill trail and ledger leaf; show hush-money pile only in silence; retain closed routine without a bribe in passed. Fix desk-prop occlusion by the foreground. Base art/NPC/straw/party movement/texts/gameplay unchanged. Three native state renders and existing Scene05 GUT2/2 pass.

## Cinematic Travel Scene05 — Склад мёртвых пайков

Add exact approved indoor granary for false_weights, three prop-only aftermaths, coherent restrained parallax, rear-perspective party and F6 preview. Existing event effects, narration, saves, D412 and older scenes unchanged. Native real route/all outcomes/solo/trio pass; full GUT292/292. Keep PR open for user artistic review.

## Scene04 — adult scale beside the near road

Increase near baseline2.3→3.4 after user review; preserve sole-height perspective projection and the road route. Widen side lanes70→105px to separate the larger silhouettes. Native full trio/solo and existing GUT2/2,111 assertions pass; update three real Godot frames. Source, timing, outcomes and other scenes unchanged.

## Scene04 — ground-plane scale and group staging

Calibrate adult height to road depth and architecture; replace the vertical file with a wider staggered group and slower, shorter travel along the retained curve. Sole contacts, shadows, dust and haze follow the same depth. Art, atlases, V2 duration, outcomes and other scenes unchanged. Native trio/solo and existing GUT2/2,111 assertions pass; three native review frames retained.

## Scene04 — final party size calibration

Increase only resource party_scale1.32→1.452 (+10%, below the old1.5). Preserve road curve, formation perspective, haze and all other scene settings. Native full trio/solo and existing Scene04 GUT2/2,111 assertions pass.

## Scene04 — party scale and atmospheric integration

Scene04 party integration: base scale1.5→1.32 (−12%), additional0.96 size multiplier per farther formation rank, and depth haze0.04→0.34 without blur. Curved route/contacts, timing, source art, atlases and outcomes unchanged. Native full trio/solo preview and existing Scene04 GUT2/2,111 assertions pass.

## Scene04 — follow the curved camp road

Replace the straight party ray with a smooth scene-only road curve from the near right lane into the gate. Perspective spacing, soles, contact shadows and trailing dust follow the curve; existing art, rear walk, outcomes and other scenes unchanged. Native full trio/solo preview and existing Scene04 GUT2/2 (105 assertions) pass.

## Cinematic Travel Scene04 — Костёр без хозяина

Add exact approved campfire source for `borrowed_boots`, three spare-footwear aftermaths and18 NE rear walk poses, grounded perspective through the gate, connected source plates and F6 preview. Preserve original figure/worn boots, narration, effects, existing scenes, D412 and saves. Local full GUT290/290 and native real route pass; required CI/user artistic approval before merge.

## Scene03 — connected-layer seam

Merge the dressing station, central arches, hanging linen and their inner openings into one plate per outcome. The old opening mask contained cloth/stone pixels moving at sky speed and caused tearing. Native F6 motion checked; approved art, perspective walk and outcomes unchanged.

## Scene03 — perspective walk away from camera

Replace the superseded horizontal staging with a Scene03-only up-left perspective route and18 authored three-quarter rear walk poses. Depth shrinks actors, spacing, contact shadows and dust, with restrained colour haze and no blur. Approved panorama, D412 battle atlases, other scenes and outcomes unchanged. Native F6 trio/solo pass; existing travel GUT20/20,801 assertions. Updated within PR #108.

## Scene03 — deeper party staging

Move only the dressing-station party onto the right mid-distance road: origin(1050,510), spacing75, depth step−6, scale1.0 and a restrained opaque tint. Original artwork, D412 sprites, reactions and other travel scenes stay unchanged. Native F6 trio/solo checked at1×; existing Scene03 GUT3/3 pass.

## Cinematic Travel Scene03 — Последний перевязочный пункт

Add the exact approved `banner_seamstress` aftermath with seven depth planes, three cloth states, one falling scrap, calibrated D412 party and F6 preview. Reuse Travel V2 timing/router/pause/skip; existing event effects, art choices, saves and other locations unchanged. Native real route and full GUT288/288 pass; final CI and artistic review are tracked in the PR.

## Posthouse — character scale

Increase only the Posthouse party scale from0.9 to1.55, widen spacing112→185px and move the origin805→890px. Road contact/depth, D412 poses and all other scenes remain unchanged. Native F6 trio/solo preview verified at1×.

## Cinematic Travel V1 — Тропа вдоль мёртвых стен

## Cinematic Travel Scene02 - The Last Dawn Posthouse

Own authored location for unsent_letters, selected by a small card-to-resource catalog map. Exact approved PNG retained; only ordinary-bird removal and two distant heraldry corrections in derived layers. One skeletal pigeon with20 distinct poses; release carries one envelope and flies, read animates opened paper, passed keeps the bird with subtle shutter/lantern motion. Seven depth planes reuse V2 UI, party gait, pause, skip and router. No event effects, save fields, D412 or original road artwork changed. Native43-frame matrix,20 clean replay/free cycles and actual three-choice/save/old-route checks pass locally; final CI and user artistic review remain authoritative. [Contract and F6](../../TRAVEL_LAST_DAWN_POSTHOUSE.md).


## Cinematic Travel V2 - parallax and visual polish

Six independent depth planes retain PR #104 source pixels for the castle, close wall, valley and road over reconstructed occlusion plates. Local-clock gait/contact shadows/step dust, valley fog and cloth, compact serif narration, 360ms entrance and removal under the existing SceneTransition veil. No changes to story outcomes, rewards, saves, party balance or D412 atlases. Local full GUT279/279,71,900 assertions; native26-frame solo/duo/trio/pause/resize matrix and20 replay/free cycles. Final required CI and local artistic review remain authoritative. [V2 contract, evidence and F6](../../CINEMATIC_TRAVEL_V2.md).


## Travel panorama — mountain valley correction

User-requested art correction removes repetitive bridge-like ruins from the left/central middle distance and replaces them with distinct natural ridges and mist. Main castle, close right wall/banner, walking road and separate foreground retain the same composition. Cloth animation now masks only the remaining close banner; mountains stay rigid. Travel routing, duration, party sprites and game logic are unchanged. Original background remains recoverable in PR #103 / d4fead3f. Native verification uses the existing travel capture and F6 preview.


Presentation-only, skippable4s travel overlay through the existing SceneRouter after the five Siege Echo outcomes and completed victory rewards. Explicit pre-completion context; no RunState mutation/save stage/deal management. Real D412 walk sprites retain actual party roles, two original parallax layers, soft mist and restrained cloth motion. Space/Enter/ESC/button skip, pause, disabled-feature fallback, single-navigation guard. [Contract, QA and F6](../../CINEMATIC_TRAVEL_V1.md). Full RELEASE required before merge; update user's main project after green checks.

## Echo of the Siege — fifteen decision-specific illustrations

Player correction: each of the three choices in each of the five events now has a distinct illustration depicting its action. The prior shared image across three slots is superseded. `choices/<choice_key>.webp` maps through the existing stable choice key; 15 PNG originals/prompts and source/runtime hashes are retained. Approved cards and the five event backdrops stay intact. [Action matrix, QA and local F6](../../ECHO_SIEGE_CHOICE_ACTION_ART.md). Delivery [PR #102](https://github.com/zampolit73/Misdeal/pull/102), [required checks](https://github.com/zampolit73/Misdeal/pull/102/checks). Update the main user project after green RELEASE without resetting local files.

## Echo of the Siege — event choice illustration pass

Five dedicated event paintings extend the exact approved card references: bandaging seamstress, chest-closing postmaster with one skeletal pigeon, young half-undead squire fastening oversized boots, cheating quartermaster before straw soldiers, skeleton raising a cold signal basket. Source PNGs/prompts under `assets/pixel/events/final_five/sources/event_choice_v1/`; `event.webp` (448×274) appears in choices and `backdrop.webp` (1280×720) behind the existing UI. Approved `card.webp` and card source PNGs remain unchanged. Packer/manifest track separate event sources and prevent reverting backgrounds to the card scene. [Production/QA contract](../../ECHO_SIEGE_EVENT_ART.md). Delivery: [PR #101](https://github.com/zampolit73/Misdeal/pull/101); [required RELEASE checks](https://github.com/zampolit73/Misdeal/pull/101/checks).

## Echo of the Siege — Narrative V2

User-approved narrative implemented for all five events: undead seamstress tending a skeleton, postal clerk and one skeletal pigeon, young squire in oversized boots, quartermaster cheating straw soldiers, skeletal signal watchman. Short card hooks, compact event scenes with resident dialogue, exact Wizard lines and fifteen literary resolutions now match the approved paintings. All choice keys, numbers, gating, clues, debt and save contracts retained. Art hashes guarded; actual QA uses `scenes/dev/final_five_playtest.tscn` (F6), plus full GUT and native 45-frame capture. Delivery: [PR #100](https://github.com/zampolit73/Misdeal/pull/100); [native QA and F6](../../qa/echo_narrative_v2/README.md). Final-head CI is authoritative.

# Living Arenas — three pilots

Added restrained region-masked background motion to the castle courtyard (`firing_square`), storm pier (`black_crossing`) and old theatre (`threadbare_theatre`). Immutable approved art; original combat, tide hazards, UI and audio retained. Added F6 A/B scenes, pause/end/toggle handling, deterministic combat regression, native capture/pixel audits and RELEASE evidence. See [pilot QA and controls](../../LIVING_ARENAS_PILOT.md).

# Final five Act I cards

## Echo of Siege — five user-approved illustrations shipped, Boots v2 revised (2026-11-10)

User push [56c7a70d](https://github.com/zampolit73/Misdeal/commit/56c7a70d) shipped all five approved event sources and card/backdrop WebPs; subsequent [3ce01ac1](https://github.com/zampolit73/Misdeal/commit/3ce01ac1) replaced only the `borrowed_boots` illustration with the supplied young half-undead squire scene and updated manifest SHA256. All four other approved event paintings preserved. Gameplay, stat effects, DS3 and saves unchanged. Earlier "pending import" notes below are obsolete; **Godot native F6 and final-head CI remain to be confirmed**. See [boots-v2 audit](../../ECHO_SIEGE_BOOTS_V2.md).


## Echo of Siege — final Borrowed Boots squire art (approval/package, 2026-11-10)

User replaced earlier quartermaster artwork for `borrowed_boots` with exact user-supplied image of a half-undead young squire pulling on oversized boots in a ruined camp. Verified 1280×853 PNG and prepared lossless contain-fit WebP card 448×274 and backdrop 1280×720; safe ZIP importer pushes only the three boots assets plus source/output hashes in the manifest. Preserves the other four approved events and all gameplay. **Art v2 awaits GitHub binary push and native F6 QA**. [Full rollout](../../ECHO_SIEGE_BOOTS_V2.md).


## Echo of Siege — safe installer branch and staging guards (2026-11-10)

Diagnosed missing local `install_echo_siege_art.ps1` as a likely checkout branch mismatch: GitHub `main` contains the file; other work branches do not. Hardened the guarded install script to refuse `-Push` on a non-main local checkout, avoid clobbering an edited asset manifest, and commit only the exact five images and manifest paths instead of unrelated staged Godot files. Verified all 5 PNG and 10 WebP checksums in prepared ZIP. Binary runtime integration and Godot F6 QA have **not** yet happened.


## Echo of the Siege — safe importer and asset pipeline prepared (2026-11-10)

`scripts/dev/install_echo_siege_art.ps1` now validates user-approved source PNG SHA256 and WebP SHA256 against the packaged manifest, copies exactly five approved sources and ten derived runtime assets, and records `manifest.approved_sources` during import. `scripts/dev/pack_final_five_assets.gd` recognizes those approved originals and never reverts them to previous option numbers once installed. **Files have not yet been imported to GitHub and Godot native QA remains pending.** The conversation ZIP is downloadable, and importing requires a local invocation because the connected GitHub text/object actions do not accept these binary files directly. See [ECHO_SIEGE_ART_ROLLOUT.md](../../ECHO_SIEGE_ART_ROLLOUT.md).


## Echo of the Siege — approved visual package (2026-11-10)

All five Act I event redraws were individually approved. A full-res five-PNG / ten-WebP integration pack has been prepared in the project conversation, retaining the existing DS3 card proportions and containing the exact selected scenes. This is a documentation/art-preparation milestone, **not yet a runtime asset deployment or native QA pass**. Integration safety and all SHA256 hashes: [docs/ECHO_SIEGE_ART_ROLLOUT.md](../../ECHO_SIEGE_ART_ROLLOUT.md).


Added Знамя на бинты, Запертая почта, Чужие сапоги, Неверные гири and Погасший сигнал:45 ordinary cards, fifteen real event outcomes, original artwork, save-safe one-time consequences and native QA. See docs/ACT1_FINAL_FIVE_CARDS.md.

## A1V1 — Memory Stained Glass narrative handoff (2026-11-10)

## Memory Glass — enlarged inspection

Enlarge button opens fit/native zoom with wheel, LMB drag and bounded pan. Same original art/unlocked masks; ESC returns to the unchanged memory selection before closing Table overlay. [Controls and native QA](../../MEMORY_VIEWER_CHRONICLE.md). RELEASE required before merge.


## Memory viewer — approved Variant3

«Хроника осколков» integrated in production: original glass left, framed scrolling reader right, group tabs above, four fragment buttons/page below. Reuses dossier frame; all24 unlock/mask/save/reset rules retained. [Layout, native QA and F5/F6](../../MEMORY_VIEWER_CHRONICLE.md). RELEASE required before merge.


## New Game — clean memory (user correction)

Confirmed main «Новая игра» starts at0/24 with archived prior data. The separate dialog action «Новый забег — сохранить витраж» and RunEnd preserve collection. Cancel/load/startup never clear it. Local245 GUT tests and native confirmation→Intro→Table0/24 pass; RELEASE required before merge. [Reset contract and QA](../../RUN_SAVE_SYSTEM.md).

## Run save system

New Game/Continue/Exit and ESC Save/Load/Save & Exit/Main Menu; validated versioned slot plus backup,67-field audit, safe Table/Reward checkpoints and permanent-memory rewind protection. [Architecture, field inventory and QA](../../RUN_SAVE_SYSTEM.md). RELEASE checks required before merge; native screenshots under docs/qa/run_save. Local user settings preserved.


## A1V2 — «Витраж Памяти»

24 persistent narrative fragments, approved immutable art, real completion hooks, cap8/run, protagonist gates, modal viewer and restrained Table apertures implemented. No combat/economy/clue carryover. Local234 GUT tests and native0/7/24/ESC/pixel-preservation/restart checks pass. RELEASE CI required before merge. [Contract, trigger matrix, evidence and F6](../../A1V2_MEMORY_STAINED_GLASS_QA.md).


**Documentation/design only**, no runtime change. Preserved approved direction for a 24-shard, multi-run, class-perspective memory stained glass, an ID-stable table of all 24 working narratives, canon and spoiler constraints, replay/anti-duplicate goals, and the tentative placement behind the Wizard as a visual hypothesis. Future visual comparison required before changes to approved table. See [concept and next steps](../../ACT1_MEMORY_STAINED_GLASS_CONCEPT.md).

## D418 — Jack event and Ranger animal companion (2026-11-09)

New Ranger-gated Tier1 event: rescue Jack for25 gold, pass unchanged, or take hunting token for+10% Ranger damage this run. Exact user-selected first gateway painting; three truthful choice pictures, complete25-pose dog, ordinary Battle integration, pet-only deployment spacing, dossier/summary. Hero count/solo-duo scaling and all approved art/timings preserved.40/45 pool; local231 GUT and native16-frame route. [QA/F6](../../D418_JACK_EVENT.md); full RELEASE CI required before merge.

## Autonomous visual polish — VP1–VP7 (2026-11-09)

D414–D417 safely merged with green CI. Native audit found and repaired clipped Reward effects, obsolete painted offers/readouts on Reward/Shop, mismatched merchant upgrade pictures and stale availability, clipped event penalties, long RunEnd overlap, and the enabled victory action drawing under its scrim. Complete Reward reader supports keyboard scrolling/focus restoration. Approved art, hero animations, timings and mechanics preserved.

Local Godot4.7.2: **224/224 GUT**, **52 native states**, real Battle→Reward→Table, solo/duo/trio movement and 75 Court poses; selector13/13. Full RELEASE required for integration. [Delivery, native comparison and limits](../../VISUAL_POLISH_RELEASE_QA.md). Older pending integration notes below are historical.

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

## Editor fix — Bone Shepherd smoke parses again (2026-11-09)

Screenshot error at `scripts/dev/bone_shepherd_smoke.gd:114` fixed: resource is a typed runtime member rather than a constant, avoiding Godot4.7 exported-empty-array constant evaluation as null. Restore current deck guard39 (was37). No EncounterData/resource/combat/art changes. Native original scene54/54 completed,14 whistle activations,errors=[]; new dynamic scene-load/validator GUT regression passes. Full local Godot4.7.2 GUT209/209,46 scripts,47,064 assertions. Existing transparent Shepherd idle-cel repair warning remains unrelated.

## D412 — approved full pack integrated in production Battle (2026-11-09)

Player approved quality, scale and all three animations («отлично», then «продолжай»). Production now loads the exact `hero_c3_d412_polish` 75 poses, with a single rollback flag and validated archived C3 fallback. Old D407–D409 single-frame patches do not overwrite new artwork. D404 travelled-distance gait and D405 attack timing remain. Correct source sole Y90, exact accepted preview scaling (Ranger1.40, Knight/Mage1.47), immediate first-target facing. Local Godot4.7.2 **208/208 GUT**, 45 scripts, 47,059 assertions. Actual Court trio win→Reward→Table route PASS; native GPU real Battle captured. No human F5 navigation PASS claimed. See [D412 QA](../../D412_THREE_HERO_PACK_QA.md). PR81 pending CI/review; no merge to main.

## D412 follow-up — motion accepted, detail and size polish (2026-11-09)

Player explicitly accepts all three animations. Preserve poses, order and timing; no new animation approval gate. Increase displayed size ~9–10% (live common hero scale1.40; role ratios unchanged; new-pack preview Ranger1.40/Knight1.47/Mage1.47). Recover source material detail with premultiplied Lanczos colour sampling while retaining exact accepted nearest-sampled alpha for every pose. New version in `assets/pixel/units/hero_c3_d412_polish/`; baseline source/packed files retained. This is resampling/detail polish, not newly painted models. Full new pack remains QA-only, production uses prior atlases.

## 2026-11-09 — D412 hero animation candidates and relative size

- Live Mage/Ranger art factors1.00, Knight1.05; no gameplay/timing changes.
- New full generated 75-pose QA pack and native F6 review; original runtime art retained until candidate visual QA. GUT205/205. See docs/D412_THREE_HERO_PACK_QA.md.

## 2026-11-09 — D411 RELEASED: correct oversized Knight in real F5 combat

- Respond to player's native «МОГИЛЬНЫЙ ПЕРЕКРЁСТОК» screenshot: D410 Knight was too large; tune player Knight-only art multiplier `1.38 → 1.25` (effective `1.7664 → 1.60`, ~9.4% smaller), keeping Mage 1.60 and Ranger 1.28.
- Reposition only Knight HP bar `-126..-119 → -112..-105`; existing boot-ground y36 normalization, approved C3 frames/gait, effects and gameplay remain intact.
- Adapt actual three-hero native GUT to demand proportional opaque artwork silhouette instead of a larger-than-Mage Knight. [D411 QA](../../D411_KNIGHT_BALANCED_STATURE_QA.md). [PR #80](https://github.com/zampolit73/Misdeal/pull/80) merged as `9be4dcb692` after [Godot 4.7.2 CI SUCCESS, 204/204 GUT](https://github.com/zampolit73/Misdeal/actions/runs/42518826899); **human F5 acceptance pending.**

## 2026-11-08 — D410 RELEASED: make Knight visually dominant in live C3 combat

- Correct the accidental player Knight sprite size downgrade: role art multiplier `0.90 → 1.38` (shared `1.28` hero base), leaving Ranger `1.00` and Mage `1.25` unchanged.
- Raise only Knight health bar from -90..-83 to -126..-119 so the larger armored sprite remains unobscured. No modifications to Godot unit/hitbox scale, feet/ground ring, enemy actors, combat stats, gameplay or 25-pose C3 source artwork and accepted animations.
- Add actual three-hero BattleUnit source-image geometry, soles, health-bar and mechanics GUT: `test_d410_knight_visual_stature.gd`. [D410 QA](../../D410_KNIGHT_COMBAT_STATURE_QA.md). [PR #79](https://github.com/zampolit73/Misdeal/pull/79) merged as `a0f6f865e2` after [Godot 4.7.2 CI SUCCESS, 204/204 GUT](https://github.com/zampolit73/Misdeal/actions/runs/42516842764); **user F5 visual acceptance pending.**

## 2026-11-08 — D409 RELEASED: correct Knight C3 walk body lean while keeping feet planted

[PR #76 merged](https://github.com/zampolit73/Misdeal/pull/76), `caf2e4e6`, [native Godot CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/42464688752): **202/202 GUT** plus import and scenes.

- Six individually lossless 96px WALK cels shift Knight's shoulder/head silhouette back 4–5px, fading to zero before the boot/ground region. Native original D406 atlas and all six boot contact rows y67–95 unchanged.
- Only live C3 Knight WALK samples use new artwork; per-pose D406 fallback. Preserves accepted D404 distance-based gait and combat positioning, D405 attacks, all remaining C3 poses, Ranger and Mage.
- New native-source image centroid/boot pixel regression and real BattleUnit walk check; F6 comparison text updated. Real F5 human visual check remains open.

## 2026-11-06 — D408 RELEASED: three-hero HIT/DEATH continuity

[PR #75](https://github.com/zampolit73/Misdeal/pull/75) merged as `f572cb06`; [Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/42231056235), **200/200 real GUT**. Restored approved Ranger bow to HIT0–2 and Mage staff to HIT1–2 using five 96px source-image overrides; C3 HIT no longer deforms/recolours actors, lethal transition no longer inherits punch zoom/tint. Original full C3 atlases, D404/D405 accepted motion, D407 final crystal, all enemies and mechanics unchanged. Awaiting human F6/F5 visual review.

## 2026-11-06 D408: Restored approved bow on three Ranger HIT source poses and approved staff on two Mage HIT poses using five 96px alpha assets. Knight's sword/shield and all original atlas body art untouched. C3 HIT no longer zooms/recolours body and lethal HIT-to-DEATH reset avoids transform pop. Enemy/v2 and gameplay untouched. Added actual BattleUnit GUT and updated original frame-type regressions.

## 2026-11-06 — D407: inert Mage staff crystal in final death cel

[PR #74 merged](https://github.com/zampolit73/Misdeal/pull/74), `fbe9a59e`, [native Godot CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/42227335330): **197/197 GUT**, import and scene smoke green.

- Reviewed real 22.53s F6 video `17-13-13.mp4`: dead Mage still had bright active violet orb; Knight and Ranger weapon continuity otherwise visually present.
- Added isolated C3 Mage final DEATH 96px lossless WebP source with subdued crystal emissive highlight; staff, corpse and alpha silhouette retained.
- C3 Mage `SpriteFrames` overrides only DEATH index5; original 29 Mage D401 AtlasTextures unchanged (no whole-atlas lossy re-encode). Knight D406, Ranger D401, approved D404 WALK and D405 ATTACK untouched. Malformed/missing isolated art auto-falls back.
- New targeted Mage source GUT and updated original C3 frame-region assumption. No combat/AI/DS3/Fate Spread modifications.

## 2026-11-06 — D406: Knight C3 sword grip pixel-art correction

[PR #73](https://github.com/zampolit73/Misdeal/pull/73) merged `0c825fe9` following [native Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/42223188259): **195/195 GUT**, Godot import and scenes.

- The player accepted D405 attack timing after D404 walking; preserve both.
- New versioned `hero_c3_d406/knight.webp.b64` updates only Knight ATTACK 3 wrist/hilt join: 125 changed RGBA pixels in a small 16×12 localized region, rest of 29 sprite cells identical to D402 (including all six WALK).
- Live Knight uses D406 first, D402 immediately available for rollback, D401/v2 remain. Ranger and Mage C3 source atlases unchanged; existing six attack key poses and total timing untouched.
- Add native source-pixel, alpha, 25-frame, active SpriteFrames regression; update historical D402 live texture expectation and original C3 F6 preview title. No damage, party, movement, sound, DS3 or Fate Spread changes.

## 2026-11-06 — D405: differentiated C3 attack pose holds, native comparison

[PR #72 merged](https://github.com/zampolit73/Misdeal/pull/72) `dae09d71`, [native Godot CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/42218204484), **193/193 GUT** and relevant scene smokes.

- Only active C3 Knight/Ranger/Mage use source-image key-pose-specific ATTACK frame holds (guarded windup, bow draw, staff channel), with each 6-weight array normalized to the prior total clip duration.
- Original D402 Knight and D401 Ranger/Mage source graphics and Mage spell color remain **byte unchanged**; no new artwork or deceptive synthetic between-frames. D404 user-accepted walking remains identical.
- Added native F6 real six-BattleUnit paired old/eased key-pose preview at normal and half speed with frame step. GUT checks precise source frames, 6/fps duration, preserved WALK and enemy timing.
- Instant damage/attack cooldown, hit/idle/death timing, AI/movement, DS3, waves and XIII untouched. Actual F5 and final artistic hand/weapon approval still pending.

## 2026-11-06 — D404: C3 distance-paced WALK motion and live stride preview

[PR #71 merged](https://github.com/zampolit73/Misdeal/pull/71), `36583e06`, [Godot native CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/42202540394): **186/186 GUT** and scene smokes. Extended PR CI validation to fail on GUT parse errors instead of silently dropping broken test files.

- Measured current approved C3 hero alpha at 75 source cells: 18 WALK soles remain near Y87–90. Raw saturated bitmap RGB under zero alpha is not painted opaque matte; no destructive image cleanup was performed.
- Only true live C3 Knight/Ranger/Mage now advance six WALK cels according to real displacement (~12px/frame, capped at 18px per tick), freezing feet when stationary during the existing 0.18s transition. Preserves gameplay physics, attack/damage, idle/hit/death clocks and v2/enemy animation timing.
- Added F6 real BattleUnit Firing Square motion QA at three speeds with pause/restart and responsive window; new native GUT for walk distance/stop/teleport, fallback enemy/attack, six-pose sole contact and F6 behavior.
- No new WebP animation poses or artistic acceptance claim. Genuine 75-frame repaint and prop/hand consistency still outstanding.

## 2026-11-06 — D403: C3 feet meet combat floor and attack art no longer rubber-stretches

[PR #70 merged](https://github.com/zampolit73/Misdeal/pull/70), `76b122c9`, [native Godot CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/42199566582), **180/180 GUT**; actual F5 hero-motion aesthetic check still open.

- Real source inspection found a live-F5 vs F6 mismatch: legacy -8/-6/-4 hero floor adjustments were still applied to C3 character sprites, leaving boots above their arena contact ring. Apply zero legacy offset only when actual decoded live C3 SpriteFrames is in use; preserve old-v2 and enemy placements.
- C3 Knight/Ranger/Mage now use their existing six illustrated attack frames without additional whole-body stretch/tilt or Mage robe flash-tint. Keep very small horizontal recoil, actual Mage spell trace, hit event timing, FX, sound and old hero/enemy behavior.
- Added GUT on real unit instances for 3-role foot baseline, v2 fallback offsets and source-identity-preserving attack poses; amended F6 caption to distinguish raw atlas vs actual F5 animation. No new sprites, combat stats, DS3, waves or XIII changes. Human F5 motion quality remains open.

## 2026-11-06 — D402: Knight shield returns in 4 middle C3 attack poses

- Inspected actual user `01-07-47.mp4` 18.63s native F6: D401 swords and Ranger bow show correctly, but Knight's red/gold shield vanishes in attack cels2–5.
- Added **one** versioned C3 Knight atlas with shield from the Knight's own established WALK appearance composited into those four poses; sword, body and torn cape unchanged. Ranger/Mage keep D401 art.
- Knight-only loader override with D401 fallback on corrupt/missing D402 and old-v2 fallback after that. GUT adds actual atlas-selection, zero-cross-cell regression and real alpha-shield recovery coverage.
- Not final independently hand-painted animation; actual F5, articulation and motion polish still pending. No combat/gameplay/DS3/waves/XIII changes.

## 2026-11-06 — D401: repair C3 Knight sword + Ranger bow continuity in attack

- Real player `00-33-27.mp4` 14.37s Godot F6 reveals that D400's otherwise clear frames accidentally transform Knight's sword into an axe/halberd in two attacks and omit the Ranger bow in the last released shot. Mage currently has no comparable verified sprite loss.
- Added versioned lossless RGBA C3 D401 atlases with original Knight body/cape and Ranger body retained, a tapered Knight sword in offending attack poses, Ranger bow restored from his own C3 previous pose, and Mage art unchanged from D400.
- Routed only hero C3 images to D401 with existing validation/legacy fallback and kept D400/D398/v2 for rollback. Added semantic-region GUT guards and an honest F6 label. No gameplay/stat/weapon mechanics, DS3, waves, sound or XIII changes.
- This is a localized pixel-art edit to already illustrated frames, **not** 75 new hand-painted pose images; real F5 and overall motion quality remain open.

## 2026-11-06 — D400: C3 sprite-frame artifact repair from real player F6 video

- Reviewed 11.5-second D399 real recording: all three class pairs visible; responsive preview fix confirmed.
- Inspected D398 RGB/alpha tile anatomy and found detached extra cape, cloth, magic prop and Ranger head fragments in several attack/death frames, unseen by earlier frame-count tests.
- Added corrected versioned C3 Knight/Ranger/Mage 96px alpha art in `hero_c3_d400/`; preserve all approved silhouettes and archival D398 + v2 for rollback. Targeted image cleanup only; no new fake duplicate/recolored poses.
- Add stricter 8-connected sprite-mask GUT and point live C3 pilot to corrected D400 source. No combat balance, mechanics, DS3, waves or XIII changes. Native user motion QA remains open.

## 2026-11-05 — D399: actual player video prompted C3 F6 viewport letterboxing

- Inspected 952×596 F6 recording of live D398 C3 preview; the fixed 1280px scene cut off Mage, AUTO and lower labels. This was scene framing, not a proven sprite-loading failure.
- Nest QA scene in a uniformly scaled/centered 1280×720 `Stage`, preserving original 1× appearance and feet/weapon motion. Add GUT checks of exactly 952×596 as recorded and 1280×720 native.
- No changes to actual C3 hero atlas images, live battle presentation, mechanics, AI, stats, DS3, waves or XIII. Native Mage motion and F5 art review remain open.

## 2026-11-05 — D398: player-directed new C3 hero visual source LIVE pilot

- Added genuinely new source illustrations for Knight/Ranger/male Mage animation, isolated from a 3-hero multi-pose concept layout into three 576×480 alpha-clear atlases with 25 distinct pictured poses per hero. Source composition kept in repo. This is image-derived extraction (NOT independently hand-painted native pixel animation).
- Enabled new C3 art in the existing battle `SpriteFrames` loader for the three playable hero roles only, with strict atlas checks, original v2 fallback, and six full-bodied C3 Mage attack drawings. All existing mechanics unaffected.
- Added F6 old-v2 versus actually-live C3 full-clip comparison and comprehensive GUT for alpha, frames, real BattleUnit and rollback validation. Rollout remains visual-pilot quality until actual F6/F5 human review.

## 2026-11-05 — D397: fix live Mage attack sprite disappearance, stage C3 cel retouch

- Real combat: skip projectile-only Pack1 Mage attack column 4; use original five full-body cels in columns 0,1,2,3,5, keeping independent impact FX and unchanged balance/cooldowns.
- QA: retouch existing individually illustrated Knight/Ranger/Mage animation cels for approved C3 material palette and transparency; preview old/new side-by-side with AUTO complete five-state playback; add GUT tests for role frame counts, alpha spares, changed color samples and actual BattleUnit Mage.
- The generated in-chat infographic is not a game atlas and was not imported. No new hand-authored 75-frame C3 set is claimed. Current hero live sprites, waves, UI and XIII unchanged, aside from Mage clip correction.

## 2026-11-05 — D396: genuine legacy animation poses as C3 art-motion benchmark (QA only)

- Surfaced existing old 576×480 Knight/Ranger/Mage authored animation frames as a better motion baseline than D395 one-pose warps; added separate three-pair comparison with five playable states on Firing Square.
- Added isolated optional blue→burgundy Knight palette trial; kept the old image bytes unchanged. Mage projectile-only attack cell excluded from actor playback (24 valid source poses, not misrepresented as 25).
- Added new GUT for source/frame counts, Knight regrade and preview playback. Not a new original C3 animation pack, not approved production costume/silhouette art. Live gameplay and old art pipeline untouched.

## 2026-11-05 — D395: C3 3-hero motion blocking on Firing Square, QA-only

- Created independent five-state AnimatedSprite2D preview for Knight, Ranger and male Mage (idle4/walk6/attack6/hit3/death6).
- Runtime pose-study generator creates 96px 6×5 alpha atlases with 25 differently warped frames per role, originating from D392 static references; strict technical GUT for counts, uniqueness and transparent unused cells.
- **Not new hand-authored animation art.** Source is single-pose painted references; final frame drawing and motion polish remain required before production. No runtime battle units, original hero animation assets, gameplay, waves, DS3 or XIII changed.

## 2026-11-04 — D394: C3 richer character concept exploration (no game asset changes)

- Produced four new comparative art concept boards in the project conversation, retaining richer metal/leather/cloth and C3 class design while seeking improved Ranger bow and Mage silhouette.
- Their labels and illustrations are NOT measured 128/96px sprites, F6 screenshots, alpha exports, player approval or completed animation. The transparent original-sprite quality gate remains open.
- Documented next production step and locked wardrobe constraints; no runtime graphics, QA sprites, code, scenes, combat, UI, waves or XIII changed.

## 2026-11-04 — D393: real C3 art-scale review and truthful preview labels

- Inspected player's two real D392 F6 screenshots: shared ground/alignment works; 128px source Knight is more plausible, but thin Ranger and undersized Mage have insufficient class readability, and downscaled ~96px stills lose essential detail. These are screenshot-led observations, not player sign-off of runtime art.
- Fixed QA-only D392 preview lower labels so simulated ~96px no longer falsely displays "C3 / 128px"; state explicitly says ~96px is derived from 128px source. Added GUT regression for two transitions.
- No changes to source C3 image, approved hero designs, live unit sprites/96px atlas contract, battle, DS3, waves, XIII or audio. Real 25-frame original motion remains pending a better art source.

## 2026-11-04 — D392 approved-style three-hero alpha F6 study

- [PR #59](https://github.com/zampolit73/Misdeal/pull/59) merged `01c2123d` after [native CI 152/152 GUT, 8408 assertions](https://github.com/zampolit73/Misdeal/actions/runs/41826827622). User-approved C3 wardrobe: ONLY Knight cape torn, Ranger olive cloak/Mage violet robes intact. Three rich concept-derived isolated alpha 128px stills staged in opt-in F6 with real-arena baseline and 96px approximation toggle.
- No animated sprite assets, production hero replacement or gameplay changes. Next gate is user F6 visual comparison; existing 96px animation contract remains.

## D392 (2026-11-04) — Approved rich C3 look staged as isolated art/scale study only

- User accepted rich first D391 C3 trio after wardrobe correction: **torn cape only Knight**, intact Ranger/Mage garments.
- Extracted 3 transparent 128px reference stills from the most recent richly rendered trio; added WebP/base64 art file, opt-in real-arena 128px/0.75× scale comparison and technical GUT alpha/dimension/floor tests. Source is concept-art cutout, **not** three true native 96px production sprites or 75 animation frames. Existing real combat sprite loading and balance untouched.
- [D392 art QA](../../D392_HERO_C3_ISOLATED_ART_QA.md).

## 2026-11-04 — D391 art lookdev, visual proposals only

- After D390 player rejection, generated two richer C3 trio comparison concept boards for discussion, explicitly **not** real 96px source sprites, even where the artwork includes pixel-count and version labels. No code, production sprite textures or animation atlas changed. Await visual selection before asset production.

## 2026-11-04 — D391: rejected flat D390 hero-art trial removed

- After viewing the genuine D390 F6 screenshot, player explicitly rejected its flat, icon-like Knight/Ranger/Mage artwork as much worse than earlier painted art. Technical GUT PASS is NOT an art-quality pass.
- Removed the D390 experimental static WebP, QA preview scene/script and dependent GUT; history remains available in [PR #57](https://github.com/zampolit73/Misdeal/pull/57). D389 earlier art remains viewable as an unapproved reference. Existing production sprites, animation, cards, waves and UI untouched.
- Keep selected C3 «Тёмный орден» direction; next art iteration must recover rich detailed pixel treatment at battle scale, not code-drawn polygons, before any animation production.

## D390 (2026-11-04) — Native 96px C3 hero miniatures in F6 art preview, not live Battle

- [PR #57](https://github.com/zampolit73/Misdeal/pull/57) merged `82630737`; [Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/41813137412) **152 GUT / 152 passed, 8026 assertions**. Three newly authored at-source 96px static Knight/Ranger/male Mage art candidates (lossless RGBA 288×96) replace the *art-authoring approach*, not production images or animations. New F6 compare scene defaults to real ×1 source pixels on Firing Square; alpha/padding/grounding tested.
- A genuine 75-frame animation pack was **not** produced, current hero sprites and combat mechanics unchanged. Player must review how these more graphic pixel silhouettes actually fit the existing painted arena before animation production. [D390 guide](../../D390_HERO_C3_NATIVE_PIXEL_QA.md).

## 2026-11-04 — D390 directly authored C3 96×96 hero stills (QA stage)

- Replaced the *approach*, not the live game sprites: three original native-pixel standalone Knight/Ranger/male Mage static key poses with readable old steel/burgundy shield, ranger bow/olive cape and ash-violet Mage staff; no resized concept source. Published as a separate **lossless 288×96 alpha WebP** QA asset and original-vs-D390 F6 comparison scene with default ×1.
- Added GUT checks for transparent padding, original three-image distinctness, feet at the same actual floor and optional height toggle. This is **not** a 75-frame animation batch or approval of its visual style; game animations and combat remain untouched. [QA](../../D390_HERO_C3_NATIVE_PIXEL_QA.md).

## 2026-11-04 — D389 actual F6 art inspection (no runtime change)

- Player provided real D389 1280×720 ×1.3 screenshot: D389 independent art-loading, alpha and floor alignment render correctly. Visual review shows **concept-downsample stills are not suitable as final art** despite the technical pass: Knight loses shield/body mass, Ranger bow/hands are dim and blend into floor, Mage staff/robes lose form. No explicit user visual approval of these candidates.
- Next D390 is *fresh native pixel-authored 96px single poses*, retaining chosen C3 art direction but improving role/weapon and material-value readability. Do not create 25-frame animation packs from the current downsample or touch existing production sprites.

## 2026-11-04 — D389 C3 hero still comparison released to main

- [PR #56](https://github.com/zampolit73/Misdeal/pull/56) merged `3bc1dfcd` after [native Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/41810323619). Added three alpha-isolated concept-derived 96×96 hero stills packed in a 288×96 WebP and an independent F6 comparison with existing BattleUnit actors and optional 1×/1.3× viewing. Current combat art/animations remain untouched.
- Real user F6 art review pending; stills are not hand-drawn production animation atlases or 75 authored poses.

## D389 — Candidate native-cell C3 still artwork, QA only (2026-11-04)

- New alpha-isolated 288×96 WebP keypose strip (Knight, Ranger, male Mage) from latest 1672×941 C3 concept, with each role cropped/downsampled directly onto a 96×96 cell; previous rejected 48px cutouts left intact for reference.
- Added opt-in `res://scenes/dev/d389_hero_c3_96_preview.tscn` with same-floor existing-versus-C3 comparison, ×1 native and ×1.3 size toggle; GUT asset/grounding checks.
- This is a **static art quality trial**, not 75 original animation poses, not pixel-perfect hand-painted production art, and not replacement of current hero sprites; actual F6 acceptance pending.

## 2026-11-04 — D388 player F6 visual review and C3 art-quality gate

- Actual F6 screenshot confirms D388 comparison is physically grounded and correctly paired on the current Firing Square stage. C3 48px alpha cutouts remain far below existing hero image quality; rejected as source for gameplay sprite replacement or animation frames, **not** a reversal of selected C3 artistic direction.
- Future C3 art must be independently authored in true 96×96 RGBA pose cells, with correct anatomy, boots and weapons. A newly generated presentation/reference image is not a valid animation atlas. No gameplay or repository sprite assets changed in this QA review.

## D388 (2026-11-04) — Grounded C3 concept QA preview, production art unchanged

- [PR #54](https://github.com/zampolit73/Misdeal/pull/54) squash-merged `3260d09f` after [Godot CI SUCCESS 148/148 GUT, 6792 assertions](https://github.com/zampolit73/Misdeal/actions/runs/41719054033). Player's F6 screenshot showed current heroes floating on wall while tiny C3 samples stood on floor; QA-only preview now aligns all 6 figures by actual foot contact on the real Firing Square floor, pairs per role and provides labeled ×3/×2 nearest scale toggle. No production gameplay sprite or mechanics altered.
- CI did not capture D388 specifically and user F6 signoff still pending. 48px C3 concept cutouts are not release-quality animation sprites.

## D388 (2026-11-04) — C3 QA scene now grounds both art versions on one floor

- Native player F6 screenshot found a misleading comparison: actual current hero sprites hovered at sky/wall level due to `y=296`, while 48px C3 storyboard cutouts stood near floor at `y=454`.
- Fixed **only** independent C3 F6 preview: horizontal current-vs-concept pairs per class on identical visible stone floor, anchored to original BattleUnit floor-contact offset and each concept's bottom opaque pixel; optional labeled ×3 comparable-height / ×2 exact pixel-size control. Added regression tests. Low-resolution extracted key poses are STILL not release-quality or 25-frame animation atlases. Production art and combat unaffected; native CI/F6 check separate.

## 2026-11-04 — D387 isolated C3 key-pose preview (QA only)

- Added 3 alpha-masked **concept-derived static key poses** for C3 Knight/Ranger/male Mage as a text-backed 144×48 WebP (three 48px cells), displayed at 96px study scale over the actual painted Firing Square backdrop in new F6 scene res://scenes/dev/d387_hero_c3_keypose_preview.tscn.
- Preview compares current actual BattleUnit hero sprites with C3 stills; GUT checks image size/transparency and separate QA routing. **No live hero art, genuine 25-pose animation sheets, gameplay stats, waves or approved UI were changed.** Native Godot/F6 acceptance still pending. [D387 QA](../../D387_HERO_C3_KEYPOSE_QA.md).

## 2026-11-04 — C3 chosen for hero-art lookdev (no runtime change)

- Player selected **C3 «Тёмный орден»** from the C1/C3 combat miniature concepts. Extended [hero miniature design system](../../HERO_MINIATURES_DESIGN_SYSTEM.md) with distressed C3 Knight, Ranger and male Mage art contracts and strict distinction between mockup and true 25-frame animation assets.
- Produced a local 1280×720 96px visual reduction reference; current C3 concept sheets contain decorative boards/backgrounds and are **not** valid transparent animation atlases. Existing production sprites untouched, no new Godot CI claimed.

## 2026-11-03 — Hero Miniatures art system proposal

- Added [three-hero miniature design-system draft](../../HERO_MINIATURES_DESIGN_SYSTEM.md) after user selected Option B: shared restrained Misdeal palette, distinct Knight/Ranger/male Mage silhouettes, materials, 1× readability, original full 25-pose animation constraints, and explicit art review gates. No runtime asset/code replacements; requires user visual selection before production.

## 2026-11-03 — D385 player feedback and D386 planning

- Player replied «все ок, давай продолжим» after D385 visual corrections; recorded positive feedback without claiming an exhaustive 1/2/3-hero F6 balance pass.
- Next scoped D386 evaluation targets fairness, tactical intermission usefulness and pacing of the existing Iron Wall/Firing Square wave pilots only. No gameplay code or third arena changed in this documentation update.

## D385 (2026-11-03) — Wave-break screenshot UI correction

- [PR #53](https://github.com/zampolit73/Misdeal/pull/53) merged, commit `37bfb48c`. User F6 screenshot showed clipped left-wave instructions, overflowing two-line forecast under DS3 border, and cramped survivor sprites. During intermission only: move threat hint to upper-left visible sky, keep command prediction one line (hover shows tactic details instead), separate overlapping living survivors by ≥112 units inside legal floor. No new content, waves, buffs or artwork changes.
- [Native Godot CI successful: 145/145 GUT, 6749 assertions, 1280×720 real Battle screenshots](https://github.com/zampolit73/Misdeal/actions/runs/41693963970). Final screenshot reviewed, user F6 acceptance remains open.

## 2026-11-03 — D384 Two-wave tactical positioning readout

- [PR #51](https://github.com/zampolit73/Misdeal/pull/51) merged `76fb0a73`: in the existing Battle order-description plaque during **between-wave preparation only**, show a short dynamically recalculated first-target prediction for each incoming wave-II opponent based on real spawned-floor distance and the live survivor positions. The predicted names switch when the player moves a hero; Iron Wall refers to archer/infantry, Firing Square refers to left/right. Normal and pre-wave fights remain unchanged; order hovers and switches still use real AI.
- Fixed **intermission overlap** when multiple survivors return from battle to the same narrow legal placement pocket. Only colliding live hero positions are separated; no healing, buff, additional waves, new HUD or effects.
- Extended real Battle GUT tests for prediction updates, order hover and actual selection, no leaks and three-survivor unsticking; updated real native 1280×720 Firing Square break capture. [Godot 4.7.2 native CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/41684975966): **144/144 GUT, 6732 assertions**, import, smokes and visuals. Inspected rendered image: clean trio, subdued two-line DS3 command strip. [Player F6 QA](../../D384_WAVE_TACTICAL_BRIEFING_QA.md) remains open.

## 2026-11-03 — D383 Firing Square left-right crossfire waves

- [PR #50](https://github.com/zampolit73/Misdeal/pull/50) squash-merged `721ff1f9`: player-approved **«Расстрельная площадь»** now uses two attacks (1 Crypt Sentinel + 2 Bone Archers, then 2 Bone Archers on opposite **left-rear/right** flanks), while keeping the original five foes and one result/reward. An explicit warning appears before Wave II; surviving heroes may reposition and change basic tactics, retaining HP/losses and with no renewed one-use orders.
- Added optional `EncounterData` wave-specific status/Wizard dialogue and preserved D382 **«Железная стена»** wording via its own Resource. Other encounters and XIII remain unchanged; no new art/audio/projectile effects.
- Added real F6 solo/duo/trio scene `scenes/dev/d383_firing_square_crossfire_playtest.tscn`, six actual Battle GUT tests (3+2 enemy roles, telegraph, regroup, HP, real left/right walkable floor and facing, one final win), and authentic 1280×720 native intermission/crossfire screenshots via Smart QA. [Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/41680950521): **139/139 tests, 6667 assertions**. Human F6 balance/visual/pacing review remains open. [Acceptance guide](../../D383_FIRING_SQUARE_WAVE_DESIGN.md).

## 2026-11-03 — D382 optional wave-combat Iron Wall pilot

- [PR #49](https://github.com/zampolit73/Misdeal/pull/49) squash-merged `6cf25e09`: added **two waves to existing Iron Wall only**, no new Act I card/arena, no overwriting accepted art. Wave I two original Crypt Sentinels; when cleared with a living hero, **intermission** with surviving-unit drag-reposition and basic tactical order changes. Wave II upper Bone Archer + lower Skeleton, launched manually. HP and lost companions persist, special one-use orders are not reissued. One win/reward or existing Last Deal if the whole fight is lost.
- Optional `EncounterData.second_wave_*` fields preserve old single-wave semantics everywhere else. Added corrected two-wave encounter/card text, adapted existing original tactical smoke to split wave roster, and added `tests/unit/test_d382_iron_wall_waves.gd` real Battle/RunState unit tests.
- F6 solo/duo/trio testing through `res://scenes/dev/d382_iron_wall_wave_playtest.tscn`; design and full QA at [D382](../../D382_IRON_WALL_WAVES_PILOT.md).
- [Godot 4.7.2 native PR CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/41602412061): **133/133 GUT, 6584 assertions**, source/import, smokes and standard scene captures. **Player F6 wave balance/fun/visual signoff still pending.** No XIII, music, storyline, visual design system or unrelated combat changes.

## 2026-11-03 — D381 Fate Spread F5 visual repair

- [PR #48](https://github.com/zampolit73/Misdeal/pull/48) merged `08ccde4d`: repaired double-drawn example counters/card edges on the actual 12-position **Расклад судьбы** screen by sharing live, mask and ritual-thread layout and making the header example mask opaque.
- Corrected a prepainted **V** misprint on future position **VI** without modifying the approved table artwork. Moved current Roman **V** away from IV's text, kept small DS3 titles on one parchment line, full names on hover, and preserved XIII two-line title.
- Expanded native Smart QA with actual Fate Spread screenshot captures after 4 and 8 resolutions; added three new GUT visual/layout regression tests plus a fourth test for title strip and V marker. [Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/41593955768): **128/128 GUT, 6529 assertions**, scene import/smokes and screenshots. Human F5 visual signoff pending. No combat, game-state, audio or A1M2 narrative changes.

## 2026-11-03 — Local Git hygiene after A1M2 (non-gameplay)

- [PR #47](https://github.com/zampolit73/Misdeal/pull/47) merged `2844ec5309faf9207f00b312bfa707806eabe20b`: added safe, read-only `scripts/dev/local_git_hygiene.ps1` for Windows Godot local state classification and exact diff of project.godot / GUT theme. Optional `-RestoreGutImports` backs up modified tracked GUT import metadata externally before restoring only those files.
- Documented correct Godot 4.7.x version-control rule: track `*.import` and `*.uid` where needed; neither blanket-ignore nor bulk-delete them. See [local guidance](../../LOCAL_GIT_HYGIENE.md) and updated AGENTS.md.
- [Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/41523136441): 124/124 GUT, 6475 assertions and scene smokes/screenshots. Script has **not been executed on player's Windows machine**; all actual local worktree changes and F5 acceptance remain pending. No gameplay or art changes.

## Released — A1M2 Castle Memory expansion (2026-11-03)

- Added three deduplicated run-local evidence threads across existing Act I actions and victorious combats: hidden ration records, southern march, silenced testimony; existing promise clues gain alternate battle sources.
- Consequences: Bone Tax gold is 20 with ration proof (25 usual); Last Camp Knight healer is 30 with route proof (35 usual). Both real charges and physical choice labels are consistent. Existing cards, combat, party rescue/scars, DS3, sound and Fate Spread unchanged.
- Contextual short hints and restrained Wizard callbacks, no early story spoilers or cross-run metaprogression. [PR #46](https://github.com/zampolit73/Misdeal/pull/46) merged `2c12e5cb` after [Godot 4.7.2 CI SUCCESS, 124/124 GUT and 6475 assertions](https://github.com/zampolit73/Misdeal/actions/runs/41518216229), relevant scene smokes and screenshot capture. User F5 text/UX check remains pending. [QA](../../A1M2_CASTLE_MEMORY_EXPANSION.md).

## Released — A1M1 «Память замка» / Castle Memory (2026-11-02)

- Run-local first-source evidence from Moon Seal, Echo Crypt and real victorious Court of the Mute; duplicate clues never grant repeated benefits or speech.
- Conditional Blood Ledger gold option: 35 with disputed-order evidence, standard 40 without. Unified displayed price, affordability and real charge; original rewards, events, combat and other cross-card pricing unchanged.
- Short Knight/Ranger/Mage-specific observations and contextual Wizard callbacks that respect existing major events, with no premature reveal of Chancellor or Commandant.
- [PR #45](https://github.com/zampolit73/Misdeal/pull/45) merged as `503f21f6609fd57878f8a87d50feead1ea1e3ae2` after [Godot 4.7.2 native CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/41512223357): **103/103 GUT, 6314 assertions**, import, live scene smokes and 1280×720 screenshot capture. User F5 story/UX acceptance remains open. [QA instructions](../../A1M1_CASTLE_MEMORY_IMPLEMENTATION_QA.md).

## Released — D380: mixed-party Reward card copy fitting (2026-10-31)

- Constrained upgrade modifier summaries to at most two lines within the approved DS3 parchment strip; preserved all numeric effects and complete original tooltips.
- Rebalanced description text within the lower dark recess without painting over gilt ornaments; added narrow table-lettering mask behind the choice-button row.
- Expanded native Reward QA to Knight/Ranger/Mage combinations and updated the CI3 1280×720 screenshot to reproduce the user's Knight + two Rangers state. [PR #43](https://github.com/zampolit73/Misdeal/pull/43) merged as `9b7ee44` after [native Godot CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/41194678163); local F5 visual acceptance remains open.

## Released — D379: reward/upgrade DS3 clarity (2026-10-31)

- Fixed the three-choice Reward screen at 1280×720: compact header/footer, no overlay on actions, visible bronze-accented «ВЫБРАТЬ» within each clickable card, readable ivory titles and on-parchment modifiers.
- Expanded reward descriptions and preserved complete original tooltip text; all approved artwork and physical card-frame assets unchanged.
- Added native triple-Knight layout regression and the real `reward-upgrade` Godot screenshot to visual PR QA. [PR #42](https://github.com/zampolit73/Misdeal/pull/42) merged `304d866` after [Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/41194050519); user F5 visual acceptance pending.

## 2026-10-31 — D377 source-isolation panel after unchanged player experience

[PR #40](https://github.com/zampolit73/Misdeal/pull/40) squash `c9d60fc825d39b37d8302aeed14bb3c9a945dbc4`, [Godot 4.7.2 native CI SUCCESS 86/86 GUT](https://github.com/zampolit73/Misdeal/actions/runs/41191238662), import/parse/smokes/screenshots. Added a hidden debug-only `Ctrl+Shift+M` audio diagnostic in real F5 gameplay. Shows build version D377, default-off Ambience state, active UI/Combat/Ambience playing voice counts; controlled reversible bus isolation Original / UI only / Combat only / Ambience only / Silence. Closing restores prior mute states. Investigation only: no new sound, no audio retuning, Oak B and D368 unchanged, 3 rejected loop beds remain disabled. User PC sound feedback needed.

## 2026-10-29 — D374 live-play ambience removal shipped

[PR #39](https://github.com/zampolit73/Misdeal/pull/39) squash `7305e85958c571119c961f75dd929c369b88d361`; [native Godot 4.7.2 CI SUCCESS 84/84 GUT](https://github.com/zampolit73/Misdeal/actions/runs/40854842019), project parse, native scene smoke/screenshots. User reported D373 environment loops break atmosphere in actual gameplay. Location ambience is now disabled by default through persistent SoundDirector, so scene requests do not play unwanted castle/courtyard/ossuary recordings; F6 diagnostic remains an explicitly enabled archived test that starts silent and restores prior channel/mode. B Oak card UI, D368 combat cues, all visuals and mechanics unchanged. User F5 acoustic check required; no new replacement approved.

## 2026-10-29 — D374 silent-first sound redesign baseline (candidate)

User's full in-game D373 feedback rejects all environmental loops as loud, distracting and atmosphere-breaking. Added central SoundDirector default **ambient playback disabled** to stop automatic castle/courtyard/ossuary loops in table, battle and transitions without disrupting Oak B (UI bus) and D368 (Combat bus). Existing WAV assets remain for attribution and manual F6 archival comparison, which begins silent and restores runtime mode on exit. Added default-off and reversible-preview GUT regressions and obvious D374 test-scene label. **This is removal of the failed sound design, not approval of new music or cues.** Native CI/release pending.

## 2026-10-29 — D373 recorded location audio in main

[PR #38](https://github.com/zampolit73/Misdeal/pull/38) squash `192c20049665aad98d38d0943f0959c58b8748e3` merged after [Godot 4.7.2 CI 81/81 PASS](https://github.com/zampolit73/Misdeal/actions/runs/40823152431) import/GDScript/native scene smoke/screenshots. User rejected D372 Castle/Ossuary; Courtyard was the only partly accepted sound and its SHA/source is exactly preserved. Two new 16s mono PCM ambience sources from attributed recordings: castle wooden door (fractilegames CC BY 3.0), ossuary bone-like rattle (AntumDeluge CC0) and genuine dripping water (Blender Foundation CC BY 3.0). Source-download/edit script includes exact SHA pins, full license and source detail in [D373_RECORDED_FOLEY_CREDITS.md](../../D373_RECORDED_FOLEY_CREDITS.md); no runtime downloads. F6 header D373 and truthful descriptions. Acoustic user approval and F5 real-mix gate still open, no changes to Oak B, D368, DS3/Fate, VFX or gameplay.

## 2026-10-29 — D373 recorded Foley pilot for Castle and Ossuary (candidate)

Player reviewed D372 and preferred only Courtyard ("более или менее"). New 16s recorded-material Castle (real wooden cabinet door, CC BY 3.0) and Ossuary (bone-like CC0 sound plus Blender Foundation water drips CC BY 3.0) were mastered as PCM WAVs with sparse quiet gaps. Courtyard remains SHA-identical; no music/UI/gameplay edits. Licenses, authors, original SHA and modification descriptions in [D373_RECORDED_FOLEY_CREDITS.md](../../D373_RECORDED_FOLEY_CREDITS.md). Await Godot native QA and human acoustic quality confirmation.

## 2026-10-29 — D372 sparse environmental Foley-style scenes shipped

[D372 PR #37](https://github.com/zampolit73/Misdeal/pull/37) squash `68223fa00dfcbde7e9f6196298ed12062017affe`; [Godot 4.7.2 CI SUCCESS 79/79](https://github.com/zampolit73/Misdeal/actions/runs/40769450969), import/GDScript parse, native smoke and scene capture PASS. User complained the previous playable D371 backgrounds were simply continuous white noise. Replaced three 8-second source WAVs with three original 16-second mono PCM16 **synthetic** audio scene compositions, using widely separated resonant creaks, door/stone, intermittent gust and gate, dry bones/drips and near-silence instead of a continuous loud noise bed. F6 D372 room gives location cue times and playback-position status, retains Master/Ambience diagnostic buttons; updated GUT verifies source durations and dynamic contrast. Not field recordings; subjective listener quality remains OPEN. No music, game UI/visuals, encounter mechanics, D368 Combat or Oak B changes.

## 2026-10-29 — D372 replacing white-noise atmosphere (candidate)

After player confirmed audio playback works but feels like white noise, built three new sparse 16-second 16kHz mono synthetic environment scenes (castle timber/stone/iron, courtyard shaped wind/gate, ossuary bones/drips), replacing existing D369 WAV paths without changing audio bus routing. F6 D372 screen describes each scene's cue times and shows playback position; QA adds loud-event vs quiet-gap assertions and tests longer WAV imports. **Awaiting native CI and subjective user review.** Oak B, D368 combat and gameplay/visual art unchanged.

## 2026-10-29 — D371 audio presence and version diagnostics

[PR #36](https://github.com/zampolit73/Misdeal/pull/36) squash `ba1ff4fa6b770f3ff24cf52a747a642695751060`; [native Godot 4.7.2 CI SUCCESS 78/78 GUT](https://github.com/zampolit73/Misdeal/actions/runs/40767000965), import/parse, smoke and screenshots. Re-authored three existing castle, courtyard and ossuary original synthesized PCM WAVs at measurable audible-level RMS; F6 diagnostic scene now shows D371 build ID and Master/Ambience output-probe buttons, current location, bus dB/mute/stream/voice playing state and peak meters. F6 audition bus level is restored after exit. SoundDirector same-location restarts if the voice was stopped. **Live speaker verification pending**, approved Oak and D368 and normal game visuals/logic untouched.

## 2026-10-28 — D370: fix inaudible environment audio

[PR #35](https://github.com/zampolit73/Misdeal/pull/35) squash `0a1b003` merged after [Godot 4.7.2 CI 75/75 PASS](https://github.com/zampolit73/Misdeal/actions/runs/40732846429), import/parse, native smokes and visual capture. Fixed D369 mixer gain floor: already quiet WAVs were reduced by -16dB voice AND -10dB bus; now -2dB voice and -3dB bus (+21dB). F6 listening scene starts castle automatically, offers a short generated audible same-bus diagnostic tone, displays Ambience bus dB and lifts nearly muted slider on diagnostic. Three new regression tests cover levels, WAV non-silence and audible-test-stream PCM amplitude. Audio quality and real device playback still need human confirmation. B Oak, D368 and gameplay/visuals unchanged.

## 2026-10-28 — D369 subdued roomtone released

[PR #34](https://github.com/zampolit73/Misdeal/pull/34) squash `44f2e0b75df9861d820e36589c8cdc66d5a79596`; [Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/40711701797) **72/72 GUT**, imports, native smokes and screenshots. Added three original correctly encoded (256044-byte each) 8-second synthetic `castle/courtyard/ossuary` WAVs, dedicated persistent Ambience crossfade at 1.6s, arena/table/reward/event/menu routing, adjustable separate bus and F6 audition scene. A failed first candidate's malformed Base64 WAV files were replaced and checked by Git tree before successful CI. No music, gameplay/visual changes, Oak B or D368 modifications. **F6/F5 actual acoustic review open; standalone RELEASE matrix skipped.**

## 2026-10-28 — D369 subdued Act I ambience candidate

Staged 3 separate 8-second original digitally synthesized `castle/courtyard/ossuary` roomtones (16kHz mono WAV), persistent 1.6s low-volume crossfade, battle arena-based selector, table/event/reward/intro/end routing, live Ambience mixer slider in F6 audition and 7 GUT regressions. No new music, no visual/gameplay changes, D368 combat and approved B Oak untouched. **CI/merge and human acoustic quality pending**, subject to listening. [Pilot notes](../../D369_AMBIENCE_PILOT.md).

## 2026-10-28 — D368 battle sound release verified

[PR #33](https://github.com/zampolit73/Misdeal/pull/33) merged to `main` as `20368dd822a06e234c9a5c23235c36744f01bba2`, [native Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/40705404555): **65/65 GUT**, import, smoke and screenshots passed. Eight short original synthetic Foley-style WAVs are live, with procedural fallbacks, 6 priority-capped Combat voices, separate bow variants and shared 155ms volley throttle; dedicated F6 scene available. D365 visuals, damage, balance, DS3/Fate and Oak B unchanged. **Real local acoustic review still open; not recorded field Foley.** Standalone RELEASE battle/animation matrix skipped.

## 2026-10-28 — D368 restrained combat sound pilot (candidate)

Staged 8 short 24 kHz mono PCM **synthetic** steel/bow(×2)/magic/bone impact/death/heal bell/boss samples, direct live CombatAudio integration with procedural fallback, a maximum of six priority-aware voices and family-level anti-machinegun throttles. Added F6 `scenes/dev/d368_combat_audio_audition.tscn`, 5 GUT checks and [auditory QA handoff](../../D368_COMBAT_FOLEY.md). **Native CI and F5 ear acceptance pending**; B Oak and all mechanics/visuals unchanged.

## LATEST 2026-10-28 — Definitive Audio 1 handoff

[Current concise handoff](../../D368_NEW_CHAT_HANDOFF.md). **B — Oak already selected and live in main** via [PR #32](https://github.com/zampolit73/Misdeal/pull/32) `6d39c4e`, [CI success 60/60](https://github.com/zampolit73/Misdeal/actions/runs/40532236638). F5 live audio mix check pending. Next **D368** dry combat sound pilot then **D369** restrained ambient audio. Fate Spread untouched; D365 quiet-combat visual rule locked. Older notes below are historical.

## 2026-10-27 — D367B Oak table audio shipped

[PR #32](https://github.com/zampolit73/Misdeal/pull/32), squash `6d39c4e`, was merged after [Godot 4.7.2 Actions SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/40532236638), **60/60 GUT** and native scene/import checks. User-approved B WAV now plays on actual table deals; select/discard/meddle/milestone have four quieter synthesized oak/paper cues with procedural fallback and per-event anti-spam. F6 pilot marks B approved. No changes to combat sounds, ambience/music, UI or rules. **Local F5 listening still required**.

## 2026-10-27 — D367B approved Oak table audio pack (release candidate)

User chose **B — Oak** from the actual F6 audition. D367B feature branch now plays the original approved B WAV on real card deals, authors four short dry-oak/paper cues for select/discard/meddle/milestone, retains the original procedural soundbank as import fallback, and adds event-specific anti-spam and native GUT regressions. Audition scene now identifies the locked B sample. **CI/PR merge and F5 ear check still pending**; no actual recorded foley, combat sound changes, ambience/music or gameplay changes in this candidate. See [D367B release notes](../../D367B_OAK_TABLE_RELEASE.md).

## 2026-10-27 — D367 consolidated new-chat handoff

Added [D367_NEW_CHAT_HANDOFF.md](../../D367_NEW_CHAT_HANDOFF.md) and current pointers in the documentation index/state/roadmap/handoff. No additional gameplay or audio features. Recorded shipped PR #31/CI 56/56, unresolved audio A/B/C audition, approved DS3/Fate Spread/D365 boundaries and independent A1P3 release gates for the next chat.

## 2026-10-27 — D366–D367 Audio 1 pilot released

[PR #31](https://github.com/zampolit73/Misdeal/pull/31) merged `cd487890` with [Godot 4.7.2 CI](https://github.com/zampolit73/Misdeal/actions/runs/40527079810) **SUCCESS**, 56/56 GUT and native smokes PASS. Introduces UI/Combat/Ambience sound buses, SoundDirector, three 24kHz mono WAV card-deal prototypes and F6 sound audition with channel sliders. Existing live procedural cues stay in place; prototypes need human listening approval before replacing sound events. Game mechanics, DS3 and Fate Spread unchanged.

## 2026-10-27 — D366–D367 audio audition pilot

- Introduced native UI/Combat/Ambience bus layout and a small persistent SoundDirector API for independent volume and future crossfades; existing table/combat synthesizer events unchanged in timing and type.
- Created three 24 kHz WAV prototypes for the card-deal sound, plus F6 sound audition with three buttons and three gain sliders. **These samples are demo-only** until heard and approved; no new live sound bank, ambient loops or music claimed.
- Added GUT tests of bus routing, WAV import, volume/mute and audition scene. Main release gated by Godot CI; subjective timbre by player ear.

## 2026-10-27 — D365 combat feedback cleanup released

User local review led to [PR #30](https://github.com/zampolit73/Misdeal/pull/30) squash `67d5c852`. [Godot 4.7.2 CI](https://github.com/zampolit73/Misdeal/actions/runs/40523091071) SUCCESS: 51/51 GUT, native Battle scene smoke PASS. Remove automatic mouse-hover target rays and long Ranger/Bone Archer shot tracers/arrowheads; preserve chosen `ЦЕЛИ` pre-combat preview, short contact effects, damage/healing numbers and genuine heal links. Balance/AI/DS3 untouched. Human F5 recheck still pending.

## 2026-10-27 — D365 quiet-combat visual rollback

- After user’s local test, removed **unwanted** cursor-hover target line/rings and long archer/Ranger straight-arrow overlays. Restored explicit-only precombat `ЦЕЛИ` toggle and the earlier lightweight magic trace.
- Retained successful ally/enemy damage color distinction, combat numbers, true support-heal links, original hit reaction, targeting AI, timing and DS3. Replaced obsolete GUT hover-target tests with two opt-in-only checks.
- CI and user acceptance must be checked before declaring final release.

## 2026-10-27 — D362–D364 released to main

[PR #29](https://github.com/zampolit73/Misdeal/pull/29), `00294879`; [native Godot CI](https://github.com/zampolit73/Misdeal/actions/runs/40516027761) SUCCESS: **51/51 GUT**, D291 Battle native smoke and other core checks. Hero vs enemy damage colors, short straight arrowheads, hover actual target during real fights, and successful bellkeeper healing connection. Existing combat timing/gameplay and DS3 unchanged. Human three-fight F5 quality review pending.

## 2026-10-27 — D362–D364 battle legibility

- Added hover-only real combat target focus alongside existing precombat full intent preview. Does not alter AI.
- Clarified which side lost HP, with red hero damage numbers vs bronze enemy damage and straight-headed ranged traces.
- Linked source and healed ally on successful bellkeeper support heals using brief nonintrusive visual lines and rings.
- Added GUT regressions for hover focus / live target. No balance, encounters, approved artwork or DS3 changes; native Godot user acceptance pending.

## 2026-10-27 — D361 Act I readiness test released

- [PR #28](https://github.com/zampolit73/Misdeal/pull/28) merged `6c61fa2` after [Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40508157201): 49/49 GUT, new 40/40 current Act I card/boss visual-resource/target integrity checks PASS and native core smokes PASS.
- No changes to authored art, DS3, enemy compositions, rewards or game rules. Full human 12+XIII F5 playtest and separate RELEASE animation/Battle matrix remain outstanding; `docs/D361_ACT1_FINAL_QA.md` records procedure.

## 2026-10-27 — D361 complete-deck readiness regression

- Added GUT verification for **39 dealt Act I cards + Bone Warden XIII**, using shipped `RunCardData`, real EncounterData/event targets, the runtime `CardArtCatalog` first and the original `.tres` fallback when applicable. CI initial PR check **49/49 GUT**, all 40 card records; no gameplay/UI/asset alterations.
- Added scoped A1P3 final local QA checklist and evidence guidelines. This is **not** a human-playtested 12+XIII win or the standalone RELEASE animation matrix.


## 2026-10-27 — D360 final artwork released

D360 FINAL release verified: [PR #27](https://github.com/zampolit73/Misdeal/pull/27), squash main `6ee01f606d283e2f36823360ebc0178f134b4b34`, native [Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/40501281488) (import, GUT, D289/D315/D316, screenshots and evidence PASS; standalone RELEASE animation/battle matrix skipped). Exact approved final `firing_square_d360_approved_straight_arrows.webp` WebP 448×274 SHA256 `2d156da95541f8c31131581bb0a986384744c5b8fb1b49482aca745bd4cb6c72` / blob `0865337d3b76e8db5e744e4b4582b083d5eeeea3` present in main. User-approved third scene, revised to show bone archers shooting fallen skeletal bodies and straight shafts. D315 now guards 29 exact user-approved illustrations. No combat, DS3 or earlier art changed. Local gallery F6 + full A1P3 human F5 12 resolutions + XIII still pending. Planned art passes D356–D360 now complete.

## D360 — final corrected-arrow Firing Square art (2026-10-27, CI pending)

D360 «Расстрельная площадь»: user-approved FINAL third option, then corrected to show four skeletal archers firing at fallen skeletons and straight arrow shafts. Exact source `скелетный_рыцарь_в_огненном_дворе.png` (1536x1024, SHA256 `b32de7df8d9f9827221301ac977f5b900365e4551ba43490849f18c29d5908fc`). Runtime `assets/pixel/card_unification_v1/run/firing_square_d360_approved_straight_arrows.webp` (448x274, SHA256 `2d156da95541f8c31131581bb0a986384744c5b8fb1b49482aca745bd4cb6c72`, blob `0865337d3b76e8db5e744e4b4582b083d5eeeea3`). Only art override changed; the 4 archers plus sentinel stay mechanically identical. D315 now protects 29 selected illustrations. Native CI pending, not yet a release; next complete A1P3 F5 12+XIII human run and visual audit. See `docs/D360_NEW_CHAT_HANDOFF.md`.

## D359 — VERIFIED: «Последний звон» released to main (2026-10-27)

User-approved FINAL third D359 Last Bell illustration (two skeletal bellkeepers, central bronze bell, two skeletal sword raiders) was released in [PR #26](https://github.com/zampolit73/Misdeal/pull/26), squash merged `ee0982a98d022779f233f8572ba7f2f875feeb1b` after [real Godot 4.7.2 Actions run 40455007006](https://github.com/zampolit73/Misdeal/actions/runs/40455007006) **SUCCESS** (project import/GDScript, GUT, D289/D315/D316, real scene screenshots and artifact upload). Runtime 448×274 WebP `assets/pixel/card_unification_v1/run/last_bell_d359_approved_option3.webp` verified present on `main`, Git blob `801c513160358a23e9ecce101eee41c8a387f281`, SHA256 `d8ceeaf98209dc097ee8f291b44c81702091f5fb0b2bd54d16291766ed254bc1`. Exact original SHA256 `584ada89fe9f9c280ed6dd1ba0bb921ecda4d04f1f2f002271bc8bef3ef0c9ea`. D315 protects 28 individually selected paintings. No gameplay / DS3 / preceding art changed. Full RELEASE battle-animation matrix NOT run; A1P3 F5 human 12+XIII playtest remains outstanding. User: `git pull`, F6 `scenes/dev/d315_card_ds3_gallery.tscn`, check «ПОСЛЕДНИЙ ЗВОН». Next D360 `firing_square` options-first.

## 2026-10-27 — D359 approved «Последний звон» art integration

- User-approved third standalone art: two bellkeepers, large bell, two raiders in ruined tower; SHA256 `d8ceeaf98209dc097ee8f291b44c81702091f5fb0b2bd54d16291766ed254bc1` (448×274 WebP), original SHA256 `584ada89fe9f9c280ed6dd1ba0bb921ecda4d04f1f2f002271bc8bef3ef0c9ea`.
- Only `last_bell` run-card art override; D315 adds 28th guarded artwork. Combat and DS3 unchanged; CI pending.

## 2026-10-27 — D358 released with native Godot CI PASS

PR [#25](https://github.com/zampolit73/Misdeal/pull/25) squash-merged to main at `ac0a52180ed98a068334b5f4940d126f6eaff1b2` after [real Godot 4.7.2 Actions PASS](https://github.com/zampolit73/Misdeal/actions/runs/40451151255) (project import/GDScript, GUT, native smoke D289/D315/D316, GPU screenshot capture and evidence upload successful). Full authored RELEASE battle/animation matrix skipped; human A1P3 F5 12+XIII run still pending. Exact selected third `iron_wall` scene `assets/pixel/card_unification_v1/run/iron_wall_d358_approved_option3.webp` verified present in main: binary Git blob `b621374d1523ab8cef9040b94ca0cebfb90c023e`, 448×274 WebP, SHA256 `2d5ece6be4f3c4e4e695ea91899ce92aa6fd83f9d5b5ecd2a749ead91f2e3d99`. TWO armored skeleton guards with iron shields, ONE rear archer. D315 safeguards **27 approved images** (26 native WebP files and D350 encoded). No game mechanics, prior arts, or DS3 changed. Player: `git pull`, F6 `scenes/dev/d315_card_ds3_gallery.tscn`, inspect «ЖЕЛЕЗНАЯ СТЕНА». Next D359 `last_bell` and D360 `firing_square` (two remaining card art passes).

## 2026-10-27 — D358 Iron Wall selected art implementation (CI pending)

User approved the standalone final third "ЖЕЛЕЗНАЯ СТЕНА" artwork `скелетные_рыцари_в_крипте.png` (1536×1024, SHA256 `c29623adbe26853c81bd59191cbda467e33e6ca809bb52e3b9eda39a3bf39a71`): TWO imposing armored skeletal shield guards and ONE hooded skeletal archer behind in a vaulted ossuary. Exact game WebP `assets/pixel/card_unification_v1/run/iron_wall_d358_approved_option3.webp` 448×274 Q86 center-cropped from (0,42)–(1536,981), SHA256 `2d5ece6be4f3c4e4e695ea91899ce92aa6fd83f9d5b5ecd2a749ead91f2e3d99`, Git blob `b621374d1523ab8cef9040b94ca0cebfb90c023e`. Only CardUnificationV1.RUN_CARDS["iron_wall"] changed; original card Resource art fallback stays. D315 exact-image checks: 26 native WebPs + separate D350 encoded WebP = 27 approved illustrations (hash, size, WebP decode, live pixel equality). Combat composition, rewards, Godot DS3 and other art untouched. Native Godot 4.7.x CI pending; PR merge only after green GUT/D289/D315/D316 and screenshots. Next D359 `last_bell`, D360 `firing_square`; full A1P3 F5 12+XIII manual run still pending.

## 2026-10-27 — D357 native Godot release verified

- D357 «Врата оссуария» exact user-approved THIRD image is live on main from [PR #24](https://github.com/zampolit73/Misdeal/pull/24), merge commit `578502b2a6a7d713de01837ca25c8ccae67b57a8`, native [Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/40398849776) (GUT, D289/D315/D316 and actual screenshots PASS). Live WebP `assets/pixel/card_unification_v1/run/ossuary_gate_d357_approved_option3.webp`, 448×274 SHA256 `24e7fec8df8ac4f4b4610eb4032b6066d1d50b1dcff89a17d10cb4959d339645` (Git blob `eda1cda2b6a3309f2afe38071054ee736360c3ce`), from selected original `неживой_дозор_у_лунных_врат.png` SHA256 `f4442f0261219f832521fc1657305c4ac91884eed6d0febec8ecd36aae3c48e1`. Four undead defenders: guard, bell keeper, archer, thrall. Total D315 protected paintings 26. No gameplay, DS3, prior art changes. User local: `git pull`, F6 `scenes/dev/d315_card_ds3_gallery.tscn` and inspect «ВРАТА ОССУАРИЯ». Next D358 «Железная стена», then «Последний звон», «Расстрельная площадь» (3 artistic passes remain); full manual A1P3 F5 12 cards + XIII still outstanding.

## 2026-10-27 — D357 «Врата оссуария» art integration candidate

- Added exact user-approved third final Ossuary Gate painting as binary 448×274 WebP SHA256 `24e7fec8df8ac4f4b4610eb4032b6066d1d50b1dcff89a17d10cb4959d339645`, 4 authentic enemy roles and defended gate. Switched only `CardUnificationV1.RUN_CARDS["ossuary_gate"]` art override, kept legacy resource fallback. Expanded D315 strict hash/image/pixel coverage to 26 selected illustration locks. Updated project context and rollback identity; no combat, balance, DS3, other art changes. Native Godot PR CI pending.

## 2026-10-26 — D356 release verified

- D356 artwork user-selected FIFTH round-table composition shipped with [PR #23](https://github.com/zampolit73/Misdeal/pull/23), squash d9727dcc6ecf5b360f25cd926f2e6ee921842c16 and [Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40338354135). The file assets/pixel/card_unification_v1/run/faceless_card_d356_approved_option5.webp is present in main, binary Git blob 9bf6b31e3cd315ad1d27e1001adbb4770ab9bf36, 448x274, SHA256 7f811babefa69692614db472be8233ec70112551324e7774600b74bdc47f925c. Godot import, GUT, D289/D315/D316 and real screenshot capture/evidence passed. D315 protects 25 selected card illustrations. Choices, prices, DS3, balance and previous art unchanged. User git pull, F6 scenes/dev/d315_card_ds3_gallery.tscn, inspect 'КАРТА БЕЗ ЛИЦА'. D357 next: guard + bell ringer + archer + thrall at actual Ossuary Gate (reject old empty-gate triptych). Full Act1 12+XIII F5 human playtest is not yet done.

## 2026-10-26 — D356 Faceless Card approved fifth image

Exact fifth round Misdeal table composition installed as faceless_card_d356_approved_option5.webp (448x274, SHA256 7f811babefa69692614db472be8233ec70112551324e7774600b74bdc47f925c). CardUnificationV1 mapping + D315 strict 25-approved-image checks. Old .tres fallback, event, balance, DS3 and prior artwork unchanged. Native Godot 4.7.2 CI pending; full F5 Act1 manual playtest still needed.

## 2026-10-26 — D355 verified Godot release

- [PR #22](https://github.com/zampolit73/Misdeal/pull/22) merged `0304f634` after [Godot CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40325370134): GUT, D289, D315 (24 approved images), D316 and authentic screenshot artifact upload. Installed exact approved third Death Wager scene (448×274 WebP `4ee5865a55d8dc0ebc35eb49b6572901dbeec24cf1878efbcf199a4add85ba7b`) without gameplay, reward, layout or earlier art changes. Local F6 and full A1P3 F5 playtest still pending.

## D355 — Death Wager new approved art (2026-10-26)

Final user-selected D355 standalone option #3 `стражи_проклятой_крипты.png`: five undead before sealed ossuary doors — an armored skeletal captain with heavy axe, two hooded skeletal archers on raised flanks, and two weaker skeletal fighters at front. Original 1604×981 PNG SHA256 `0e0283c8c94c6f9e708110b3968c7c8d341de3463d14b8122977488bc69a8472`. Exact resized 448×274 WebP quality 86 at `assets/pixel/card_unification_v1/run/death_wager_d355_approved_option3.webp`, SHA256 `4ee5865a55d8dc0ebc35eb49b6572901dbeec24cf1878efbcf199a4add85ba7b`. No crowns, bells, wizards or UI inside painting.

`CardUnificationV1.RUN_CARDS["death_wager"]` selects this approved art; prior Bone Patrol path in `.tres` stays as fallback. D315 native-file approved gallery list is extended to **24** entries and checks strict SHA256, WebP decoding, dimensions 448×274 and catalog pixel equality. No changes to the five-enemy encounter, elite rewards (gold/relic/extra upgrade), balance, DS3, or already approved art.

Native Godot 4.7.2 PR CI **PENDING**: require 48/48 GUT, D289 Table, D315 Gallery, D316 Card Surfaces and screenshot capture before merge. Local review after merge: `git pull`, F6 `scenes/dev/d315_card_ds3_gallery.tscn`, inspect «СТАВКА НА СМЕРТЬ». Full A1P3 F5 12+XIII manual run still pending. Next D356: new art options-first.

## 2026-10-26 — D354 native Godot verified and merged

- [PR #21](https://github.com/zampolit73/Misdeal/pull/21) squash-merged `631e16a142b863e19e4be82a37aa284119c8470d` after [native Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40315124428) on head `0ba96e9da94995d6efa27a48aab5827a0c713314`: **48/48 GUT**, D289 Table, **D315 Gallery including exact user-approved 23rd `grave_bell` image**, D316 Card Surfaces and authentic 1280×720 Table/Gallery screenshot captures, evidence uploaded. Live WebP `assets/pixel/card_unification_v1/run/grave_bell_d354_approved_tower.webp` SHA256 `9eb40f8db8cb734a1283a90fc746d1b4d358f28ab27824394d803cb3a1c9cbef`. User-chosen standalone #2 (skeletal ringer pulling rope of giant cracked hanging bell); no change to Grave Bell fight/healing, DS3 or other locked paintings. User after `git pull`: F6 `scenes/dev/d315_card_ds3_gallery.tscn`, inspect «МОГИЛЬНЫЙ ЗВОН». Full A1P3 F5 I–XII+XIII manual player run still outstanding. Next D355 art options-first.

## D354 — Grave Bell artwork (2026-10-26)

Added approved standalone second Grave Bell depiction (graveyard's cracked bronze bell, robed skeletal ringer, two risen skeletons) as `grave_bell_d354_approved_tower.webp` 448×274 WebP. Connected `RUN_CARDS["grave_bell"]` with existing Resource fallback, extended D315 strict artwork check to 23 approved card arts. No gameplay, unit, boss, healing, DS3 or other art modifications. Native CI and player F6 check remain separate.

## 2026-10-26 — D353 verified Godot release

- [PR #20](https://github.com/zampolit73/Misdeal/pull/20) merged `3144899a`; [native Godot 4.7.2 CI](https://github.com/zampolit73/Misdeal/actions/runs/40239294144) PASS: 48/48 GUT, D289/D315 (22nd exact visual guard)/D316, screenshot/evidence steps successful. Approved crypt elite plus two thralls live; player F6 and A1P3 human F5 still pending.

## 2026-10-26 — D353: approved Crypt Guard second painting

- Connected user-approved standalone armored crypt sentinel plus two bone thralls as 448×274 WebP `crypt_guard_d353_approved_option2.webp`. Card catalog overrides old Bone Patrol placeholder while keeping legacy fallback. D315 now protects 22 distinct approved paintings by exact D353 SHA256/WebP decode/dimensions/live pixels. No encounter/balance/DS3/previous artwork edits. Native CI and user F6 acceptance are separate steps.

## 2026-10-26 — D352 released and Godot 4.7.2 verified

- [PR #19](https://github.com/zampolit73/Misdeal/pull/19) merged `a5290fa`; [CI](https://github.com/zampolit73/Misdeal/actions/runs/40237209321) passed 48/48 GUT, D289/D315/D316 and native Table/Gallery screenshot captures. Final Wizard Tithe **without crown** live, 21st strict gallery art lock. Player F6 and A1P3 full first-act F5 playthrough still open.

## 2026-10-26 — D352: Wizard Tithe final crownless ritual image

- Installed the explicitly approved #2 altar scene revised to remove the wizard crown (`wizard_tithe_d352_approved_hooded_ritual.webp`, 448×274), reusing full original art colors and composition. Retained legacy fallback; extended D315 to 21 exact-art checks (SHA/WebP decode/size/live gallery pixels). No event mechanic, DS3 or older asset changes. Native Godot PR CI and user F6 check remain separate gates.

## 2026-10-26 — D351 verified native Godot release

- [PR #18](https://github.com/zampolit73/Misdeal/pull/18) merged to main at `968fd0f`; [CI](https://github.com/zampolit73/Misdeal/actions/runs/40234667983) native Godot 4.7.2 PASS: 48/48 GUT, D289/D315/D316 and screenshot steps. D351 Bone Tax standalone art shipped with 20th image exact hash/decode/pixel validation. Player F6 and A1P3 full F5 still outstanding.

## 2026-10-26 — D351: Bone Tax skeletal gatekeeper illustration

- Added exact user-chosen first `bone_tax` portcullis/toll-guard scene at 448×274 as native binary WebP, connected to `CardUnificationV1` with fallback retained. D315 now checks 20 approved unique scene paintings (binary hash/decode/size/catalog pixel equality). Updated current decision, visual registry and handoff without gameplay or DS3 modification. Native CI and local F6 review still need separate verification.

## 2026-10-26 — D350 Godot release verified

- [PR #17](https://github.com/zampolit73/Misdeal/pull/17) squash-merged `fa03cbf` to `main`; [Godot 4.7.2 CI](https://github.com/zampolit73/Misdeal/actions/runs/40232179481) passed 48/48 GUT plus D289/D315/D316 native smokes and captured 2 actual 1280×720 screenshots. D350 image and native card pixel/decoded SHA guard shipped; local F6 player review remains separate. Gameplay and DS3 unaffected.

## 2026-10-26 — D350 approved Debtor Bones illustration

- User-approved standalone skeletal hand rolling three bone dice is integrated as the 19th user-locked card illustration. Exact WebP bytes are tracked in a Base64 source file (448×274 SHA256 `8b08781cb21c56bbef50b01b3fda0d0de02248f0ecd22256d5761a31c3be8113`) and decoded by existing card-art class. D315 validates original decoded checksum and live pixels. No gameplay, event effects, DS3 or previous approved art changes. Native CI and local Godot F6 visual check pending.

## 2026-10-25 — D349 verified release

- [PR #16](https://github.com/zampolit73/Misdeal/pull/16) merged `c227621`; [native Godot CI](https://github.com/zampolit73/Misdeal/actions/runs/40227525071) passed 48/48 GUT, D289/D315/D316 smokes and produced 2 genuine Godot screenshots. Local F6 art approval and full A1P3 F5 player run remain pending.

## 2026-10-25 — D349: Broken Crown chosen third artwork

- Integrate user-approved shattered crown/helmet/sword image as live `broken_crown` card at 448×274; exact D315 SHA/decode/size/catalog regression now covers 18 scenes. Retain original fallback, DS3, gameplay and prior art. Native PR CI + user F6 approval are separate follow-ups.

## 2026-10-25 — D348 CI verified and merged

- [PR #15](https://github.com/zampolit73/Misdeal/pull/15) merged at `69e8f3e`; [Godot 4.7.2 run 40223519538](https://github.com/zampolit73/Misdeal/actions/runs/40223519538) passed 48 GUT tests, three relevant native smokes, two real rendered screenshots. D348 user F6 review remains pending.

## 2026-10-25 — D348: Curse Forge user-approved image

- Add exact user-reposted 50% human / 50% skeletal blacksmith to live Curse Forge card as 448×274 WebP with 17-image D315 SHA/decode/texture guard. Existing card mechanics and all earlier visual decisions unchanged; native CI/hand-playtest verdict pending.

## 2026-10-25 — D347: Official Godot CI green and merged

- [PR #14](https://github.com/zampolit73/Misdeal/pull/14) merged to main as `85ffbda`, carrying exact D347 approved WebP and native 16-art integrity guard.
- [Godot 4.7.2 Actions https://github.com/zampolit73/Misdeal/actions/runs/40194579988](https://github.com/zampolit73/Misdeal/actions/runs/40194579988) verified **48/48 GUT PASS**, D289 Table, D315 Card DS3 and D316 card surfaces PASS; rendered authentic Table and gallery screenshot evidence.
- F6 human visual inspection and A1P3 normal F5 12+XIII full run are still open acceptance gates.

## 2026-10-25 — D347: Approved Last Camp art integrated

- Shipped original user-approved third «Последний свидетель» standalone veteran beside the castle outpost campfire as 448×274 WebP (`assets/pixel/card_unification_v1/run/last_camp_d347_approved_last_witness.webp`).
- `last_camp` now resolves via live card catalog override; original card resource, event gameplay and old fallback remain unchanged.
- Extended D315 authenticity/decode/448×274/pixel-check coverage to 16 locked artworks with exact D347 SHA256; native CI and F6 user signoff must be observed separately.
- Updated design decision, state, roadmap, registry and next-chat context, preserving A1P3 outstanding F5 human playthrough.

## 2026-10-25 — D346: Rattling Bridge final continuous-castle art

- Implemented exact user-approved **third** «Гремучий мост» scene after marked sky replacement and extending one uninterrupted castle wall instead of another distant bridge.
- Added native 448×274 WebP, live `RUN_CARDS["rattling_bridge"]` mapping and D315 exact-art SHA-256, decode, dimension and real catalog pixel regression; existing event / gameplay / DS3 and approved earlier art intact.
- Updated visual decisions, state, roadmap, registry and handoff without altering prior verified A1P3 CI integration work. Native test for this later commit pending.

## 2026-10-23 — A1P3 native Act I stage-handoff QA and DS3 warning repair\n\n- Added five native GUT integration cases instantiating original ActChoice, Table, Battle, Reward and RunEnd scenes for event progression, victory rewards, XIII victory, defeat/Last Deal and prisoner recruitment. Tests inject battle outcomes / fast-forward route state and **do not claim real 13-fight balance QA**.\n- Native [initial PR #13 red run](https://github.com/zampolit73/Misdeal/actions/runs/39964235068) identified 11 existing full-rect anchor/size warnings emitted during the real Battle DS3 UI setup. Removed the redundant explicit size writes on panel/tactic reliefs in `battle_ds3_pass.gd`; no design, gameplay or source art changes.\n- Prepared [12+XIII player F5 playtest](../../A1P3_LOCAL_PLAYTEST.md) covering event choices, rewards, boss, defeat/Last Deal, party fates and pacing. Final [Godot CI 39964999071](https://github.com/zampolit73/Misdeal/actions/runs/39964999071) **48/48 GUT, 5,860 assertions, 8 smokes PASS**; [PR #13 merged](https://github.com/zampolit73/Misdeal/pull/13) `f30e008`. Human experiential feedback remains a separate acceptance gate.\n\n## 2026-10-23 — A1P2 first-act route audit and Fate Hold combat invariant

- Audited 36 deterministic solo/duo/trio 12+XIII Fate Spread **state routes** on original Godot resources (432 choices); documented encounter rhythm and limitations in `docs/A1P2_ACT1_ROUTE_AUDIT.md`.
- Fixed a confirmed bug where a held noncombat event returning at the mandatory combat slot could let a player skip the fight. It now returns immediately after the forced combat; ordinary two-deal Hold remains unchanged, and the tooltip explains the exception.
- Added two original GUT suites for end-to-end state progression and held-card gate; [43/43 GUT tests, 5,752 assertions and original native/visual smoke PASS](https://github.com/zampolit73/Misdeal/actions/runs/39960631781). [PR #12 merged](https://github.com/zampolit73/Misdeal/pull/12) `c4501ee`.
- No new mechanics, combat/enemy tuning, card weighting, rewards or approved imagery modified.

## 2026-10-23 — A1P1 Wizard discard-memory beats

- The Wizard now reacts with three distinct short context lines to the last actually rejected Fate Spread card after resolutions 3, 7 and 11, enhancing continuity in Act I without a new mechanic.
- Eight GUT tests verify source of discarded name, timeline, priority, missing rejection and authentic three-choice flow; [Godot CI 40/40 PASS](https://github.com/zampolit73/Misdeal/actions/runs/39957116934), 141 assertions.
- [PR #11 merged](https://github.com/zampolit73/Misdeal/pull/11) `63e6d7d`; no card probabilities, graphics, balance or progress changes.

## 2026-10-23 — GUT3 additional combat rules regression coverage

- Added 16 real-unit Godot GUT tests for target-selection tactics, Bone Warden 50% enrage, and Pallbearer Last Rite resurrection/cancellation in 3 new GDScript test files.
- Official Godot 4.7.2 native [PR CI](https://github.com/zampolit73/Misdeal/actions/runs/39955690331): **32/32 tests PASS, 110 asserts**, previous native smokes PASS; [PR #10](https://github.com/zampolit73/Misdeal/pull/10) merged `394b0d9`.
- No changes to gameplay rules, resources, sprite atlases, approved card art or runtime scenes.

## 2026-10-23 — GUT editor Run All first-install fix

- Seed new GUT editor panel's test folders from tracked `.gutconfig.json`; keep custom user GUT settings intact, no manual settings edits required on fresh install.
- Add three regression tests for empty/configured/disabled editor directories; [real Godot 4.7.2 GUT 16/16 PASS](https://github.com/zampolit73/Misdeal/actions/runs/39954278962), ordinary smoke and visual QA green.
- [PR #9 merged](https://github.com/zampolit73/Misdeal/pull/9) as `6320585`. Gameplay/graphics unaffected.

## 2026-10-23 — GUT1 released with real native unit coverage

- [PR #8 merged](https://github.com/zampolit73/Misdeal/pull/8), main commit `7290f35`: pinned GUT 9.7.1 (MIT) under `addons/gut`, enabled plugin in Godot 4.7.2.
- 13 executable BattleUnit/RunState tests, 51 assertions; CI requires nonzero GUT discovery. Cleaned test-only VFX. [Final native CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/39952061209) including existing gameplay/visual smoke.
- Kept source game behavior, approved art, QA Hub and main F5 launch unchanged.

## 2026-10-23 — OPT1 + OPT4 smart Godot QA and F6 launcher

- Upgraded existing required GitHub PR smoke to safely select docs-only, FAST or VISUAL scopes by changed paths, with manual full RELEASE. Added eight selector unit tests and original Godot screenshot evidence collection; no new paid plugins.
- Added DS3-styled categorized F6-only `qa_hub.tscn` linking existing scene QA and actual game screens, plus native QA Hub smoke. Ordinary F5 main game unaffected.
- Kept specialist CI3/4/5 available via manual dispatch to avoid redundant PR execution; [PR #7](https://github.com/zampolit73/Misdeal/pull/7) merged after [8/8 native checks and five authentic screenshots PASS](https://github.com/zampolit73/Misdeal/actions/runs/39944961444).
- Preserved all approved card illustrations, sprites, game mechanics and current D345 art approval gate.

## 2026-10-23 — D345: Ship approved Chained Prisoner «Old Acquaintance» image #2

- Real GitHub publication of the final user-approved prisoner illustration (shackled living former soldier with recognizing gaze behind prison bars). Resized original 1608×978 directly to 448×274 WebP.
- Added `chained_prisoner` live catalog override and native D315 strict SHA-256/image decode/size/live texture regression; original event card file, mechanics and DS3 unaffected.
- Updated current state/roadmap/visual decisions/registry/handoff after previously incorrect no-GitHub-access replies; preserved CI5 and all earlier approved painting assets. Native post-D345 test outcome separate.

## 2026-10-23 — CI5 real Battle matrix and original animation-frame audit

- Added opt-in Godot 4.7.2 Xvfb QA for genuine Court of the Mute trio and Grave Bell duo production fights: 8 full native 1280×720 images, correct rosters/encounter rules, observed movement 123.37/124.61px, motion CSVs.
- Validated and exported original authored Court Magistrate/Scrivener/Bailiff runtime SpriteFrames: 3 atlases of 25 distinct 96px poses, correct 5 unused alpha-clear cells, no missing/cropped poses; 75-row pixel-foot/edge CSV. No game artwork changes.
- [PR #6 merged](https://github.com/zampolit73/Misdeal/pull/6) `b3a5699`; native [CI5 PASS](https://github.com/zampolit73/Misdeal/actions/runs/39939170351) and [7/7 smoke PASS](https://github.com/zampolit73/Misdeal/actions/runs/39939170283).

## 2026-10-23 — CI4 real Battle movement capture

- Added opt-in GitHub Actions capture of production Graveyard Ambush: genuine Knight and 3 authored skeleton enemies, native prep/intro plus five timed live frames (Godot 4.7.2 Xvfb/Mesa).
- Enforced 1280×720 PNG integrity and frame uniqueness, runtime Fight start and unit movement; saved PNGs, motion CSV and logs for ChatGPT QA. Included 3fps MP4 review flipbook (not continuous native 60fps gameplay).
- [CI4 seven-frame actual PASS](https://github.com/zampolit73/Misdeal/actions/runs/39937515858), [7/7 native smoke PASS](https://github.com/zampolit73/Misdeal/actions/runs/39937515794); no approved image, combat, animation sheet or gameplay changes.

## 2026-10-23 — CI3 actual Godot screenshot automation

- Added GitHub Actions optional actual rendered frame capture (Godot 4.7.2 Xvfb/Mesa) for real ClassSelect, Table, D308 Wizard panel and D315 gallery scenes.
- Saved nonblank original native 1280×720 PNGs + import/capture logs as GitHub artifact; first verified [run 39934851995](https://github.com/zampolit73/Misdeal/actions/runs/39934851995) SUCCESS, parallel full 7/7 native smoke PASS.
- No gameplay, approved painting, design-system, balance or animation edits; screenshots are Linux software-rendered references, not final visual approvals.

## 2026-10-23 — CI2 Wizard objective native smoke and D313 live bounds

- Extended general read-only PR gate to seven native Godot 4.7.2 functional scripts by adding D306 Wizard side objective and D308 F6 preview.
- Fixed actual Godot Label min-height overlap between D311 Wizard objective rule and reward: y38/y73 keeps readable font/approved plaque and stays above carved border. No game balance, art assets, reward mechanics or controls changed.
- [PR #3](https://github.com/zampolit73/Misdeal/pull/3) merged, [7/7 native PASS](https://github.com/zampolit73/Misdeal/actions/runs/39933674652), separate [D291 push-to-main PASS](https://github.com/zampolit73/Misdeal/actions/runs/39933807515).

## 2026-10-23 — CI1 GitHub Actions pull request smoke

- Added read-only cross-project Godot **4.7.2** PR smoke: verified official runtime, native import/parse and D279/D289/D291/D315/D316 regression suites with PASS sentinel validation.
- Added GitHub Job Summary and attached logs for failure diagnosis, and `docs/CI_AUTOMATION.md` describing web ChatGPT + GitHub workflow.
- No game code, art, animation, balance or locked visual approvals modified. Visual preview automation is a separate planned follow-up.

## 2026-10-23 — D344R2: Candle Seller replacement per newest user-approved image

- Replaced earlier D344 thin-taper candle scene with user-selected revised `оккультный_ритуал_при_свечах.png` (hooded merchant, ivory/red/indigo candles, Gothic cabinet). Converted to 448×274 WebP and wired to live catalog.
- Kept old D344 painting for rollback; corrected D315 exact SHA-256/regression asset selection and updated documentation/handoff. No event mechanics or Card DS3 changes. Native Godot CI requires independent check.

## 2026-10-23 — D344: Candle Seller approved thin tapers and arched candle cabinet

- Committed user-approved final `candle_seller` painting: dark hooded trader, THREE slender muted candles and the final replacement candle-filled Gothic cabinet on right, no distant outdoor sunset.
- Published 448×274 WebP, wired live Card DS3 catalog override; old event Resource, mechanics, layout and earlier approved art unchanged.
- Extended D315 native art integrity smoke with exact SHA/decode/dimensions/live catalog check; wrote D344 project/decision/roadmap/registry/handoff history. Native CI still requires real runner verification.

## 2026-10-22 — D343: Lost Purse approved cropped-head corpse artwork shipped

- Replaced path-only response with real GitHub publication of user-reposted `закатная_добыча_на_кладбище.png` (gold purse, dead hand, reclining body with skull out of frame), converted to native 448×274 WebP.
- Bound `RUN_CARDS["lost_purse"]`; unchanged event gameplay/Resource, D328 Card DS3 frame/text and other approved assets.
- Extended D315 exact SHA/decode/native dimensions/live catalog verification; updated decisions, registry, state, roadmap and current new-chat handoff. Native CI separately pending.

## 2026-10-22 — D342: Publish edited Ash Rest sunset camp, no distant ruins

- Corrected previous path-only response by committing user-approved revised campfire scene: right-side distant ruined arches removed, left ruined shelter wall and empty bedrolls retained.
- Exported selected full-resolution PNG into native 448×274 WebP; mapped `ash_rest` in live `RUN_CARDS` catalog. Event Resource, mechanics, DS3 frame and earlier art unchanged.
- Added exact binary SHA-256 + WebP decode/dimensions/live catalog regression to D315; refreshed project state, decision, roadmap, visual asset registry and new-chat handoff. Native CI result to be confirmed.

## 2026-10-22 — D341: Gravedigger Shop approved old-man illustration shipped

- Honored approval of final color-preserving, slightly decluttered living elderly gravedigger artwork; previous assistant only sent a local source path.
- Exported selected 1619×971 PNG to 448×274 WebP with minimal side crop; mapped `gravedigger_shop` in live Card DS3 catalog, retained previous art.
- D315 regression now checks exact D341 SHA/decode/size/catalog pixels. Shop encounter/resources, game mechanics and D328 UI unchanged; refreshed project state, design decision, roadmap, registry, handoff and changelog.
- Native Godot CI outcome is separate, not presumed green.

## 2026-10-22 — D340: Whispering Well first ghost reflection shipped

- Corrected previous local-file-only response by pushing user's approved FIRST full-size reflection well painting into GitHub (real 448×274 WebP, original composition retained).
- Updated `RUN_CARDS["whispering_well"]` only; old WebP remains as rollback, event content and D328 Card DS3 unaffected.
- Added D315 image-integrity/hash/decode/dimension/catalog protection, handoff, registry, state, roadmap and decision record. Native Godot verification is separate.

## 2026-10-22 — D339: Grave Crossfire option 3 published

- Locked user's THIRD image of final Grave Crossfire triptych: crossfire flanks each have a skeletal bowman and the middle is blocked by a sword/shield skeleton.
- Exported original 1604×981 illustration without crop at 448×274 WebP; mapped `grave_crossfire` in live catalog while preserving legacy image.
- Extended D315 smoke to check exact SHA-256, decoding, native dimensions and catalog pixel match; documented locked art. D328 DS3, fight enemies, balance and gameplay untouched; post-commit native CI not yet verified.

## 2026-10-22 — D338: Bone Swarm second swamp artwork approved and shipped

- User picked exact second final swamp-swarm artwork (`скелетный_рейд_в_туманном_болоте.png`), four melee raiders in blue-gray marsh with hanging lamps.
- Published native 448×274 WebP from original 1536×1024 source with top-anchored composition crop; linked to `bone_swarm`, original legacy WebP retained.
- D315 regression enforces file SHA, WebP decode/size and catalog texture consistency; documented final visual approval. Card DS3 D328, combat and encounter definitions unchanged; native CI review is separate.

## 2026-10-22 — D337: Gallows Volley approved option 1 shipped

- Confirmed connected GitHub write access and published user-approved first (upper wide scene) Gallows Volley image as a unique 448×274 WebP; used a focal crop to preserve gallows, BOTH bowmen and shield fighter.
- Switched `gallows_volley` asset override only, without changing DS3 frame, UI text, combat mechanics or encounters; previous WebP retained.
- D315 integrity guard now verifies approved SHA, decode/dimensions and catalog pixel match. Saved current state, design decision, asset registry and new-chat handoff; native Godot run outcome requires separate verification.

## 2026-10-22 — D336: Ship exact already-approved Graveyard Ambush option 1

- Corrected unnecessary extra art exploration after user's prior approval and used the **exact PNG reattached by the user**.
- Added full-original 448×274 game WebP, bound `graveyard_ambush` to its own selected image, preserved old fallback for rollback.
- Extended native D315 QA with SHA-256, decoding, expected dimensions and catalog pixel comparison; no encounter, UI or gameplay changes.
- Updated current handoff, project state, roadmap, decisions and visual asset registry. Native Godot CI verification separate.

## 2026-10-22 — D335: User-selected pixelated Bone Ritual #3 shipped

- Selected exact third of the latest three more-pixelated ritual images; exported a real 448×274 WebP directly from 1604×981 approved original, not Canva thumbnail upscaling.
- Mapped `bone_ritual` by exact RunCardData ID to unique image; added D315 SHA/decode/dimensions/catalog regression and preserved old source.
- Updated project state, decision, registry, roadmap, handoff. Frozen Card DS3, Table mechanics and battle encounter unchanged; native CI result is a separate check.

## 2026-10-21 — D334: Consolidated new-chat handoff after successful D333 rollout

- Confirmed latest GitHub `main` state, active 4 approved scene-art mappings, and native D315/D316 [SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/39662338488).
- Authored `docs/D334_NEW_CHAT_HANDOFF.md`, indexed and synchronized Project State, Roadmap, Decisions, Visual Asset Registry and HANDOFF. Documentation only; **no art or gameplay code change**.
- Clarified that a purportedly shown `bone_ritual` option sheet was not verified; in new chat render and visibly show 3 fresh options before seeking approval. User's last request is to switch chats with zero context loss.

## 2026-10-21 — D333: User-approved Bone Patrol watchtower art live and native verified

- Published `bone_patrol_d333_approved_tower.webp` 448×274 from accepted last version of lookout-tower composition #3 and mapped `bone_patrol` card ID; previous fallback kept. GitHub Actions D333 import [success](https://github.com/zampolit73/Misdeal/actions/runs/39662185041).
- Extended D315 card-art integrity checks to third selected illustration; [D315/D316 native CI successful](https://github.com/zampolit73/Misdeal/actions/runs/39662338488).
- Runtime image uses lower-resolution signed Canva preview upscaled; preserve original high-quality approved PNG for future replacement; no gameplay changes.
- Showed 3 Bone Ritual art concepts (Invocation/Sacrifice/Circle); selection pending, no runtime `bone_ritual` art changed.

## 2026-10-21 — D332 native regression green

- [D315/D316 Godot smoke success](https://github.com/zampolit73/Misdeal/actions/runs/39658979922) after the D332 fix for runtime Reward `Portrait.stretch_mode` reversion. Previous BloodCoin failure no longer reproduces.
- No live DS3 frame/layout/text/art mechanics changes. Card art D331 stays published for Bone Crush/Blood Ledger.

## 2026-10-21 — D332: Correct runtime Reward portrait cropping

- Real Godot CI `BloodCoin` false-color/crop regression traced to unconditional `TextureRect.STRETCH_KEEP_ASPECT_COVERED` in reward card texture refresh paths.
- Both normal loot and hero upgrade update functions now preserve DS3 CENTERED mode after new textures; fallback DS2 flow unchanged. Source commit `08085a8`.
- D315 smoke asserts this contract; [run 39658979922](https://github.com/zampolit73/Misdeal/actions/runs/39658979922) initially pending. No DS3 design or gameplay modification.
## 2026-10-21 — D331 verification/cleanup

- Real two card assets uploaded and bound; temporary signed-CDN import workflow removed after successful export.
- D315 engine QA reached old Reward crop failure on BloodCoin (D322), matching failure from before D331: new image files and catalog mapping were not the blocker. Full native QA remains red.
- 448×274 engine images are derived from authorized Canva ~200px previews; full-resolution original authored crops remain available in current conversation and should supersede when possible.

## 2026-10-21 — D331: Publish two approved scene-specific card WebPs in main

- Actually committed chosen `bone_crush` ("Прорыв ворот" variant 2) and `blood_ledger` (final skeletal scribe) images as 448×274 WebPs to `assets/pixel/card_unification_v1/run/`; `CardUnificationV1.RUN_CARDS` picks these for real game and QA gallery instead of old atlas. Successful binary [import workflow](https://github.com/zampolit73/Misdeal/actions/runs/39657041960) created `cb03e65`.
- Image-source caveat: from Canva resized thumbnail previews, NOT original full-res approved master pixels. The authored 448×274 WebPs remain available in conversation for later lossless asset replacement. No unrelated DS3/encounter modification. D315 smoke now verifies exact mapping and expected dimensions; native Godot F6 review pending.

## 2026-10-21 — D330: Log two confirmed individual card-art choices for direct integration

- User approved the middle “Прорыв ворот” rendered Bone Crush composition; exact triptych file ID and game-sized crop recorded in project handoff/registry.
- Preserved the earlier selected final skeleton-scribe Blood Ledger image in the same art handoff, with exact file ID and game-ratio crop.
- No runtime art/code modification in this doc-only commit: approved WebPs were prepared locally but not transferred to GitHub due to binary transport gap. Remaining to ship via `CardUnificationV1.RUN_CARDS`; don't claim playable completion prematurely.

## 2026-10-21 — D328: Card DS3 visual baseline approved by user

- User explicitly accepted D327 layout («утверждаю»). Freeze current full-frame, true-color, no-inner-outline, optically centered Card DS3 visual design as approved baseline.
- This is a design approval, not a native CI result or 55-card individual-art completion. Keep progressing through separately approved image batches, preserving current UI mechanics and source assets.
- Synced project state, roadmap, visual design system, decision log and next-chat handoff; no gameplay/code change in this documentation commit.

## 2026-10-21 — D327: Real painted-frame optical centering and actual top tab

- User's enlarged real Godot F6 screenshot revealed a prior false assumption: `Button` math x136 center differs from physical asymmetrical `front_frame.webp` art center, so descriptions/title/CTA remained visibly left of printed art after D326.
- Shared + gallery copies now use x147; actual black category tab x150 instead of category drawn outside at x174. True Fate Roman numeral kept next to tab, no overlap; Reward x158 and inspected/Fate title art axes adjusted without changing functionality.
- Updated smoke assertions on 55 actual gallery text positions, upper tab, numeral and 3 Reward cards. Code commits `90aee64`, `094c15b`; actual new Godot screenshot/native CI status pending. Originals/card IDs/art palette preserved.

## 2026-10-21 — D326: Keep gallery descriptions fully centered after parenting

- Fixed DS3 full-gallery `Description` labels that retained an obsolete/global rect during reparenting: now reparent without old global transform, anchor each body to its full clipped centered CardTextClip and reapply horizontal/vertical centering.
- Normalize live Table description anchors before authored x43 centered placement. Preserve two-line previews and unchanged complete lore in reader.
- Native D315 smoke now asserts ALL 55 actual description text-box centers relative to the card, parent, anchors and dimensions, rather than only settings. Committed `895fc731`; native F6 acceptance pending.

## 2026-10-21 — D325: Align DS3 card copy on a consistent centerline

- Fixed mismatch between shared Table label boxes and F6 gallery overrides: title, short copy and action hint now share exact card x136 centerline with explicit horizontal/vertical centered typesetting.
- Kept category within upper-right tab; Reward live role/heading/effect/description forced centered x146; Fate title centered.
- Extended native D315 smoke on 55 gallery entries and all three real Reward cards; follow-up `e906827` fixed the actual node names so no checks silently skip.
- Art, shaders, single original frame, card data and mechanics preserved. User Godot F6 screenshot/CI not yet confirmed.

## 2026-10-21 — D324: Fix visibly crooked inner frames around DS3 card artwork

- Reviewed actual user F6 screenshot of reward/upgrade cards after D323; decorative external frame now complete but separate gold 1px art-well outlines float crookedly around aspect-fitted scene.
- Shared card skin `_new_art_well` now draws borderless flat `FACE_STONE` matte, retaining original one physical Gothic frame and unmodified full-source illustration. Affects gallery, Table, Reward, reader and Fate surfaces; no gameplay edits.
- D315/D316 native smokes now assert zero inner panel border on actual gallery, Reward, RMB inspector and Fate slot. Source code commit `8f07dad`. Runtime Godot F6 and CI post-fix not independently confirmed.

## 2026-10-21 — D323: Correct clipped right/bottom DS3 card borders

- Real user Godot F6 screenshot confirms missing right/bottom portions of the frame after D322: NOT approved. Fixed `CardDS3Skin._new_art` order so Godot ignores original frame 375×509 minimum before sizing to physical 272×338, preventing parent clipping.
- Applied same minimum-size correction to `_fit_art_in_well` for existing already textured Art, preserving D321 colors and D322 inset without cropping.
- Added explicit native size assertions to D315 55-card gallery/Reward and D316 Fate/held/discard smoke tests. Source commit `fcf5a099`; native post-fix screenshot remains pending. Existing gameplay untouched.

## 2026-10-21 — D322: Physically mount full scene illustrations inside DS3 card wells

- User requested implementation in GitHub, not another generated UI preview. Real `CardDS3Skin` now inserts a restrained dark/bronze art well behind the existing direct-child illustration; retains one D320 front frame.
- `STRETCH_KEEP_ASPECT_CENTERED` preserves each authored scene's full composition instead of cropped/overdrawn COVERED, applied to Table, Reward, real RMB inspector, Fate Spread and the 55-image QA gallery.
- Native D315/D316 regression smoke expanded for well/Art layering, full-aspect fit and separation from live title. Card IDs, mechanics, real description text, D319 selected Black Altar and D321 true colors preserved. Actual post-fix Godot screenshot/CI not yet confirmed.

## 2026-10-21 — D321: Restore approved original card colors in actual Godot shader

- Diagnosed severe darkness visible in real post-D320 F6 gallery as **double multiplication of the illustration texture** in shared CanvasItem fragment shader.
- Captured original vertex tint before Godot applies texture internally, then emitted a single source-grade multiplication, retaining alpha and live hover/selection tint.
- Reduced shared sepia/bronze grade from 30% to 10%, warmed without crushing cold moonlight or red altar light; preserved all 55 original texture mappings and D319 approved third Black Altar artwork.
- Added native D315 regression checks; original D320 single-front-frame structure, real two-offer Table, rewards, Fate I–XIII and combat code unchanged. Native F6/CI confirmation still pending.

## 2026-10-21 — D320: Fix double ornamental frame on actual DS3 cards

- Inspected original GitHub front and ink WebPs; found duplicate full gilded card-back border beneath the front face. Replaced face stone with non-ornamental deep background ColorRect throughout Table/gallery, Reward, full-card inspection, Fate Spread and held/discard, retaining exactly one painted front `DS3CardFrame`.
- Preserved the source framed back WebPs, original artwork, text, 12+XIII, all live buttons and game logic. No regenerated concept images or art replacements.
- Expanded D315/D316 native smoke coverage to guard against framed back under front across all major surfaces. Actual Godot 4.7.x F6/CI confirmation pending.

## 2026-10-21 — D319: Accept and integrate Black Altar third scene; fix actual gallery screenshot defects

- Reviewed user's two actual F6 D318 screenshots. Confirmed major text containment/reader improvement; diagnosed tooltip hovering across cards and barely-visible black-on-black titles.
- Commit `4831b93`: clear F6 gallery mouseover tooltip, brighten DS3 physical card title to ivory with fine outline and prevent tooltip regression in native smoke.
- User selected third/bottom Black Altar painting. Commit `a5cb905`: exact selected vignette crop 448×274 registered as a unique `black_altar` card image via `card_unification_v1.gd` (asset checksum validated in native smoke). Source event backdrop/legacy art preserved; no gameplay code changed.
- Record active art/regression progress in `docs/D319_BLACK_ALTAR_OPTION3.md` and handoff. Native D319 screenshots/CI still pending; only 1/55 individually repainted card images so far.

## 2026-10-21 — D318: Real DS3 card gallery readability and shared artwork contrast repair

- Reproduced D317 issues from the actual saved native Godot screenshot; source fixed in main `d6b2eda`: compact strictly bounded gallery preview, title/type dedicated niches, no fake I–XII enumeration, original unmodified full lore in a large scrollable click-to-read modal, ESC/close, independent illustration.
- Replaced black-crushing D315 shared color grade with warmer readable midtone lifting, maintaining approved crimson/aged bronze on actual Table/Reward/Spread/inspector/gallery art (new F6 visual validation required).
- Extended D315 F6 gallery native smoke with geometry, all 55 card slots, lore exactness, reader close, native Reward regression.
- Follow-up `61ca941` corrects actual live Table DS3 category into top-right tab and limits its two-line preview without changing original RunCardData, RMB lore, real I–XIII or any run interaction. DS2 text fallback retains old max length.
- Updated project handoff, roadmap, DS3 design rules and decision record. Native CI/screenshots not yet verified; **55 bespoke illustration repaints are still pending**, to follow D168 options-first after real screenshot.

## 2026-10-21 — D317: Save first real Card DS3 gallery screenshot and defect handoff

- Archived the user's real 1630×886 Godot full-gallery screenshot in `docs/qa/D317_card_ds3_gallery_user_screenshot.webp`, with 40 loaded cards, 15 additional images and 0 lookup gaps.
- Inspected real D315 gallery source and observed blockers: full multiline card text overflows adjacent cards, title/type panel conflicts, misleading modulo-12 Roman numerals, over-dark artwork and a tiny full-copy viewer.
- Added comprehensive new-chat handoff `docs/D317_CARD_DS3_GALLERY_SCREENSHOT_HANDOFF.md` and updated PROJECT_STATE, ROADMAP, DECISIONS and HANDOFF. Approved richer DS3 palette remains unchanged; actual gallery not accepted. No art, GDScript, mechanics or UI fixes made yet; next chat starts with the screenshot-grounded UI repair.

## 2026-10-21 — D316: Resume real GitHub Card DS3 implementation in small verified stages

- Compared current GitHub HEAD with promised work: existing D315 was **already substantial**, including 3 DS3 assets, red/black shader, original Table + Spread (12/XIII/held/discard) + Reward integrations, full 40-card + upgrade/reward F6 gallery and native regression definition. Did not duplicate this code.
- Locked user's first bright crimson/aged-bronze/parchment reference as Card DS3 in DESIGN_SYSTEM / DECISIONS; recorded exact implementation-vs-artwork audit in `docs/D315_CARD_DS3_AUDIT.md`, created `checkpoint/card-ds3-d315-audited-2026-10-21`.
- Added true DS3 physical card inside original right-click full-description/inspection reader; real card art/title/long scrolling copy and close remain interactive.
- Added real Spread and inspector native smoke `scripts/dev/d316_card_surfaces_smoke.gd` with D315 CI coverage. **No confirmed native Godot PASS or post-change user screenshot** yet.
- Shared style/shader is not the same as hand-authoring 55 new scene illustrations. Further illustration-specific redrawing will be guided by actual F6 visual QA; gameplay unaffected.

## 2026-10-21 — D314: Battle DS3 artistically accepted and release checkpoint preserved

- User explicitly approved ending the Battle DS3 visual iterations after D313. Accepted combined D303 carved command/Fight, D311 third Wizard portrait and D312–D313 corrected native labeling. Do not require a further Battle screenshot for aesthetic signoff.
- Created permanent checkpoint branch `checkpoint/battle-ds3-approved-2026-10-21` at D313 code commit `25878ca7023874e9ca96f412470241cc5496b775` alongside existing DS2 restore point.
- Reviewed current working Reward DS2 code; recommended new Reward DS3 art-first exploration (2–3 selectable concepts). No Reward code, event rules, combat balance or Fate Spread artwork changed. Native automated D313 certification remains separately unconfirmed.
- Recorded complete next-screen scope/guardrails in `docs/D314_NEXT_VISUAL_PASS.md`.

## 2026-10-21 — D313: Fix real Godot Wizard gold label crossing ornate lower border

- Reviewed user-provided actual D312 prep and live-combat screenshots; discovered `+15 золота` visually crosses the bottom bronze ornament, while failure text is correctly visible.
- Adjusted the genuine Battle Wizard rule to (56,44) 173×34, its gold reward to (65,80) 165×16 with slightly clearer muted ochre. Inset rectangles do not overlap and stay above lower finial. No changes to gameplay, reward payout, Battle art, actors or 3–5 tactics.
- Updated both native Battle and F6 smoke tests to assert new coordinates, non-overlap and reward bottom bound. Native engine/CI and post-fix user visual approval still pending.

## 2026-10-21 — D312 Wizard panel readability and reward hierarchy

- User approved the direction of a final restrained polish on selected third Wizard plaque in two concept images. Applied the adjustments to **real Godot UI code**, not just the illustrations.
- Recentered live title/condition text inside their corresponding D311 artistic wells, gave glyphs a minimal dark edge, and moved the preparation panel upward 4px.
- Added a quiet dynamic `D312WizardReward` label that extracts `+15 золота` from canonical objective text; hides on success/failure and does not alter reward calculation or side-objective rules.
- Expanded D306 genuine Battle and D308 direct F6 smoke checks. Native runtime D312 and final Battle visual approval remain pending. Source images, animations, AI, tactics, DS2 checkpoint unaffected.

## 2026-10-21 — D311: integrate user's selected third Wizard art module

- User selected third illustrated Battle Wizard plaque concept with hooded character medallion and restrained bronze/wood, replacing previous D307 ornate silhouette art direction.
- Extracted original selected painted panel from concept, removed all baked rule/heading lettering, published isolated RGBA source and game WebP binaries in `assets/pixel/ui/battle_ds3_d311/`.
- Reused fixed-size D309 drawing contract, draw at 258×138 instead of imported WebP 286×153; relocated live header/body labels in independent material wells for original dynamic rule/bonus/failure data.
- Updated real Battle and D308 F6 regression checks and CI asset triggers; original arena, animated units, stats, 3–5 tactics, actual Wizard payouts and DS2 restore point untouched.
- Awaiting native Godot smoke result and visual screenshots for final runtime approval.

## 2026-10-21 — D310 real Godot screenshots confirm D309 layout repair

- Inspected fresh user preparation and live-combat screenshots of `Могильный звон`: approved Battle modules unchanged, Wizard decorative panel now remains compact in both locations, no longer covers combatants or overflows screen.
- Live condition failure displays the correct text and state color within the artwork's header/body wells.
- Visual bug verified fixed from screenshots; no additional gameplay or asset change. Wizard/full Battle final artistic acceptance still pending, automated CI result not independently confirmed.

## 2026-10-21 — D309 Wizard art display-size regression fixed

- Diagnosed two real user Godot screenshots: oversized D307 Wizard decoration hid action HUD in prep and much of the battlefield during combat, with text left outside artwork.
- Switched the illustration from auto-sized TextureRect to explicit fixed 252×158 `draw_texture_rect` on a mouse-ignoring Control. Source WebP, original rule text, two live labels, reward and combat unchanged.
- Extended both native Battle and isolated F6 preview smoke scripts to assert source art, fixed coordinates, viewport bounds and combat safety. Godot CI/local visual recheck still pending.

## 2026-10-20 — D308 standalone Godot Wizard UI inspection scene

- Added `scenes/dev/d308_wizard_panel_preview.tscn` for F6 direct visual QA of D307 painted Wizard challenge against the real Graveyard arena artwork.
- Reuses production Gothic panel renderer, canonical source text, 3 encounter rule samples and prep/combat positions; preview controls simulate active/success/fail with no game-state changes.
- Added `Открыть настоящий бой` button to run genuine Grave Bell Battle in isolated test process, plus native headless preview smoke in the D291 Battle workflow.
- No change to default launch scene, HP/AI/rewards or approved D303 Battle art. CI/native screenshot and explicit art approval remain pending; see `docs/D308_WIZARD_PANEL_TEST_SCENE.md`.

## 2026-10-20 — D307 Gothic Wizard condition candidate implemented

- Published a new text-free illustrated `wizard_condition_game.webp` and full-resolution `wizard_condition_source.webp` directly as binary Git objects.
- Integrated the painted frame with separate dynamic title/body labels on the actual optional Battle Wizard challenge; retired overlapping legacy chrome only when art imports. Original ObjectiveLabel remains the sole canonical gameplay text source.
- Synced text after legitimate initial, failure, countdown and bellkeeper-first updates; no change to side wager reward, battle AI, tactical controls or arena.
- Extended real Grave Bell native regression and GitHub Actions asset triggers. User-local Godot rendering and explicit artistic approval remain pending.

## 2026-10-20 — D306: Real Grave Bell Wizard condition visibility and combat location

- Reviewed user screenshots of actual D303 illustrated Battle UI, with four tactics, Grave Bellkeeper, optional wizard challenge and combat.
- Fixed nested Wizard objective label obscured by the later-appended engraved overlay: moved live label above ornaments, increased contrast and added readable aged-bronze panel styling.
- Made the same optional objective panel move from left lower prep margin to unobstructed upper-left during real Fight, without changing rule text, +15-gold reward, enemy death order or HUD input.
- Added actual `grave_bell` native Godot smoke plus GitHub Actions gate for the objective's visibility/contrast, state and real Fight transition. CI/native D306 PASS and user in-game visual signoff remain pending.

## 2026-10-20 — D305: Verify direct GitHub publication of approved Battle DS3 modules

- Confirmed `main` commit `a933bc36` already published all five approved game-ready WebP skins and five full-size source WebPs plus manifest.
- Independently uploaded raw Git blobs from the approved local binary archive; their SHA1 identities matched existing GitHub artwork byte-for-byte. Duplicate commit unnecessary; user does not need to install or publish anything manually.
- Updated documentation to remove stale 'binary pending' action item. Actual Godot 4.7 native/visual approval remains pending; no combat or UI logic modified in this verification pass.

## 2026-10-20 — D304 approved modular Battle skin integration scaffold

- Added optional true full-panel user-approved D303 source-derived art skins under real Battle Controls, with no fake labels/buttons and safe D301 fallback when the binary source pack has not yet been installed.
- Kept the actual three-to-five tactical orders, click/selected and hover description logic, red Fight and targeting callbacks, original arenas/units/HP and RunState unchanged.
- Added a one-time Windows PowerShell installer/publisher with strict SHA256 checks and isolated path staging; user downloads genuine art ZIP and the script commits the source-derived images to GitHub, not general modified Godot files.
- Extended real Battle native smoke and Godot CI triggers to accommodate approved art/fallback. **Binary publication, native Godot evidence and in-game visual signoff remain pending**.

## 2026-10-20 — D303: user art approval of five modular Gothic Battle UI source images

- User signed off five independent artistically rich, transparent, empty Battle UI skins: command cabinet, Fight cabinet, tactic idle, tactic selected, crimson Fight action.
- Archived source PNGs in conversation-generated ZIP with native dimensions and SHA256 manifest; recorded scope, implementation rules and status in `docs/D303_BATTLE_MODULES_APPROVED.md`, PROJECT_STATE, ROADMAP, DECISIONS and HANDOFF.
- No runtime code or PNG binaries committed in this documentation pass, and no Godot visual/technical approval asserted. Next integration must preserve actual controls, dynamic 3–5 tactical states, existing arenas, user screenshot gate and DS2 rollback.

## 2026-10-20 — D301 Live Battle: in-panel order descriptions instead of overlapping native tooltips

- User's actual D300 `КОСТЯНОЙ ДОЗОР` screenshot confirms painted DS3 Battle ornaments render, but the default Godot tooltip covers the lower tactical description and repeats the same data.
- Removed five redundant native tactic `tooltip_text` values; added mouse-hover preview of unselected tactics in the existing actual `OrderDescription` Label and restoration of active tactic upon mouse exit. No fake UI, new panels or combat behavior.
- Expanded production Battle native smoke to test hover preview and selection isolation. Official Godot run / local screenshot still pending; checkpoint DS2 and prior art packs unchanged.

## 2026-10-20 — D300 Actual-Godot-screen material quality recovery

- Two actual 1280×720 screenshots prove D299 painted ornaments load, but embroidered banner/candles are fuzzy due to source thumbnail downsampling and aggressive WebP loss.
- Rebuilt the four original-reference material fragments with higher-quality encoding, less edge blur and native source dimensions: banner 111×189, medallion 88×113, candles 57×172, wax ribbon 84×178. Added isolated 23,510-byte packed WebP at `assets/pixel/ui/battle_ds3_d300/reference_fragments_hq.webp.pack.b64`; original D299 source preserved.
- Updated only source decoder constants, validated GitHub pack FNV and extended real-Battle native smoke for larger source sizes and transparency. Real live tactical UI, arena, units and all combat mechanics unaffected.
- Godot 4.7.2 CI/native render and art approval still pending. Pre-DS3 rollback unchanged.

## 2026-10-20 — D299 Reference-source Battle DS3 art integration

- User approved proceeding with the more artistic second Gothic `Могильный перекрёсток` concept instead of D298's simplified vector treatment.
- Extracted four transparent, scaled WebP decorations **from the approved image pixels**, not hand-rebuilt icon silhouettes: aged crimson banner, compass medallion, tall candles and worn wax ribbon.
- Added packed base64 material resource and GDScript caching decoder; live Battle swaps overlapping D298 SVG art for these genuine painted fragments, retaining empty command/Fight plates, dynamic labels, actual 3–5 tactics and all existing gameplay/arena.
- Extended real-Battle native smoke for texture decode, eight layers and no doubled emblem/click interception. Source pack length and checksum independently verified; **native CI and user screenshot remain pending**. [Details](../../D299_REFERENCE_ART_IMPLEMENTATION.md).

## 2026-10-20 — D298 Reference-level materials for selected light Gothic Battle DS3

- User requested actual game Battle to approach the richer **second illustrated reference** (D297 was visually functional but still flat).
- Authored six editable **text-free SVG artwork components**, each independent of real controls and gameplay, in `assets/pixel/ui/battle_ds3_d298/`: hanging torn-red banner, bronze progress compass seal, small metal floral finial, tattered crimson Fight fabric, engraved wood/metal empty tactical tray and lacquer/gold empty Fight tray.
- Integrated seven mouse-ignoring transparent decorative TextureRects in `battle_ds3_pass.gd`; repositioned dynamic header/party copy to clear banner, retired doubled progress emblem, preserved selected tactics as living Godot Buttons, aligned Fight decor with original callback.
- Fixed deployment-hint collision with actor feet by moving/wrapping into unused lower-left margin, conditionally raising it to open sky when the real wizard secondary objective occupies that margin.
- Expanded actual Battle native smoke for SVG decode/scene geometry/text clearance and noninteractive art. CI and true native screenshot aesthetic comparison **not yet confirmed**. Arena art, hero/enemy sprite files, balance, AI, RunState and DS2 backup are unchanged.

## 2026-10-20 — D297 Battle DS3: readable run modifiers and genuine order heraldry

- Reviewed user's actual D296 `ЗАСАДА НА КЛАДБИЩЕ` screenshot: material/typography now visible and battlefield unobstructed; right solo status copy still too dense.
- Expanded only the right progress plaque to 299×78, set status to 12px with two compact rows, left all original modifier text in a real hover tooltip and counted extra condition rows instead of overflowing onto the arena. `RunState`, solo/duo/trio tuning, Wizard modifiers and combat untouched.
- Added small individually authored vector insignia to existing Battle tactical Buttons when enough width exists (no fake baked UI/click overlays).
- Extended native real-scene smoke contract for actual solo modifiers, full tooltip, plaque geometry and input-safe engravings. Official native Godot result and user artistic QA are still open; DS2 rollback unchanged.

## 2026-10-20 — D296 Battle DS3: engraved material and serif UI after native screenshot

- User shared actual D295 `Костяной рой` preparation. Geometry/units/tactics readable, but top ledger and lower command bar still flat and typography plain, so screenshot is **not** artistic approval.
- Added native vector relief/patina/cut-corner chrome `battle_engraved_frame.gd`, attached as mouse-ignoring child Controls to real Battle plates and taktics; made upper inset plates translucent instead of drawing doubled black rectangles.
- Applied OS serif font with Cyrillic fallbacks only to key battle headings/order buttons and Fight, kept gameplay text/controls data-backed; retained D287 decorative image fragments and increased the single selected token mark.
- Extended real Battle native regression for etched pieces/fonts/mouse behavior. Official CI and native user screenshot still pending. Original combat, arena, motion, tactics, rewards and DS2 restore unaffected.

## 2026-10-20 — D295 Approved second DS3 Battle design direction, native Godot cosmetic layout

- After screenshot critique of D293, presented two Battle DS3 art concepts. User chose the second minimal Gothic overlay, *not* the ornate first one.
- Rebuilt runtime placement of real encounter/progress labels, centered the command tray, kept live 3–5 tactical Buttons aligned, separated the actual Fight/target-preview island, and moved optional side-objective left to avoid overlapping right action.
- Refined bronze/wood/steel overlays and aligned inset/description without baking mockup text or characters; reused accepted D287 small filigree and heraldic fragments.
- Added native scene smoke geometry assertions; official Godot 4.7.2 result and user-local visual approval are pending. No combat, arena, actor/HP, AI or RunState changes.

## 2026-10-20 — D293 Full material direction for DS3 Battle HUD

- User rejected the flat-box D292 Battle HUD despite technical PASS. Rebuilt the actual Godot cosmetic layer with blackened wood/bronze tactical command holder, inlaid scroll/hardware, a lacquered crimson Fight action decorated with the approved ruby crest, and physically engraved upper encounter/card ledgers.
- Reused previously approved D287 art fragments as **real PNG-free transparent WebP layers**; no AI-generated screen with fake health bars/buttons/text. Kept old scene geometry, actors/HP, 3–5 genuine tactics, handlers/RunState and all approved arenas intact.
- Expanded native Battle smoke for painted art decode and real Hunt→Formation selection. D293 official Godot 4.7.2 CI **PASS** ([run 39399922113](https://github.com/zampolit73/Misdeal/actions/runs/39399922113)); **new user visual signoff pending**, and no D292 art approval assumed.


## 2026-10-20 — D292 screenshot-led DS3 Battle readability

- Real Battle prep screenshot confirmed painted stone floor and correct actor/HP placement, but bottom UI too slab-like and selected tactic nearly indistinguishable.
- Changed scoped `battle_ds3_pass.gd` to give **only** selected tactic a warmer fill plus live state-synced bottom inlay; make tactical/fight lower panels lighter with single upper hairlines, increase placement hint contrast. No gameplay, arena or layout changes.
- Native Godot 4.7.2 D292 real Battle and Hunt→Formation visual-state QA **PASS** ([run 39398661063](https://github.com/zampolit73/Misdeal/actions/runs/39398661063)). Fresh user screenshot pending.


## 2026-10-20 — D291 DS3 Battle HUD pilot

- D290 real Table screenshot confirmed the single live deck numeral and slimmer header chrome; no changes to cards or Table needed.
- Added opt-in subdued DS3 battle chrome on existing six HUD panels and 5 actual tactical buttons, with dynamic selected states; styled Fight/Continue/Restart/Target Preview without changing active mechanics, UI geometry or arena art.
- Added actual Godot Battle-native smoke. After correcting headless test registration order and GDScript typing, official **Godot 4.7.2 PASS** ([run 39397929958](https://github.com/zampolit73/Misdeal/actions/runs/39397929958)). Battle visual screenshot and route QA not yet signed off.
- Preserved original DS2 restore point and unchanged other game screens.


## 2026-10-20 — D290 first native DS3 Table screenshot polish

- Corrected doubled baked/live left deck count ("КОЛОДА 22" plus true 37) using localized number matte while preserving all data-backed counts and art.
- Removed extra DS2 corner brackets from DS3-styled Table top bars only; now thinner single-bronze edges.
- Expanded D289 Table Godot QA to assert these fixes and unchanged two-card callbacks; official Godot 4.7.2 PASS: https://github.com/zampolit73/Misdeal/actions/runs/39396611590 .
- Await actual user D290 screenshot to approve visuals. Full DS2 backup branch still untouched.


## 2026-10-20 — D289 First DS3 real Table pilot

- Added per-screen `table_ds3_pass.gd` for thinner aged-bronze DS3 plates, warm live text and subtle control chrome on the actual HUD, Wizard, Squad, Fate Spread and Wager; original two painted encounter card Buttons untouched.
- Applied the DS3 pass after the old DS2 rollout to avoid altering any other screen. No RunState, selection, card art, balance, battle or rewards changes.
- Added official native D289 full two-card Table smoke for real game-state, card art, actions and Wager. PASS ([run 39393893259](https://github.com/zampolit73/Misdeal/actions/runs/39393893259)); D274 card-art smoke still PASS. User visual screenshot review pending.
- Pre-DS3 full-project rollback branch remains fixed at `4cbd206`.


## 2026-10-20 — D288 DS2 checkpoint and opt-in DS3 foundation

- Created and verified `checkpoint/ds2-pre-ds3-2026-10-20` at exact pre-migration Git HEAD `4cbd206` (full tracked project rollback; branch is isolated from future `main`).
- Added opt-in DS3 color/material/component kit, preserving accepted DS2 runtime screens and D287 dossier visuals.
- Migrated only the live D287 dossier panel factory to an identical DS3 shared style helper, and extended its official Godot native test — **PASS** ([run 39392900520](https://github.com/zampolit73/Misdeal/actions/runs/39392900520)). No changes to gameplay/card counts/arena/combat/RunState.
- Documented safe rollback instructions and staggered one-screen-at-a-time DS3 acceptance with native screenshots.


- User approved the richer last painting of the third dossier layout. Extracted only its transparent ruby crest, gold filigree corners and near-black Gothic bas-relief into three compact source-derived WebP decorative assets; no baked-screen data.
- Layered decor into actual Godot `squad_dossier_v3.gd` panels and portrait, gave upgrade badges bronze diamonds with real completion colors, made relic slots bronze medallions with real occupancy status and kept original V7 hero paintings and D286 full-height cropping.
- Upgraded native smoke to verify the art fragments decode and real 0/3 state remains unchanged. Native base integration and extended D287 visual-component smoke PASS ([run 39390304778](https://github.com/zampolit73/Misdeal/actions/runs/39390304778)); actual user screenshot still pending. No gameplay or RunState changes.

## 2026-10-20 — D283 Approved Bone Ritual + Firing Square production art

## 2026-10-20 — D286 Squad dossier real-screenshot polish

- Fixed tall portrait black bands by switching only the live `Portrait` TextureRect to aspect COVERED and panel clipping; original V7 Knight/Ranger/Mage paintings retained, with no baked UI.
- Improved readable stat size and vertical spacing, upgraded right-side progression/relic visual landmarks and split the long footer modifier onto its own line. True RunState counts and effects unchanged.
- Strengthened native smoke to assert fill mode/stat legibility and right-side marker layout. Godot 4.7.2 CI PASS; real user screenshot recheck pending.


## D285 — Squad Dossier third visual option integrated (2026-10-20)

User selected **third** of three rendered dossier design concepts (hybrid: left portrait roster, tall central hero card, clear middle stats and role text, right progression/relic panels, segmented party footer). Implementation is in `scripts/ui/squad_dossier_v3.gd`, wired to actual `scenes/table/squad_status.tscn` and `scripts/table/squad_status.gd`; real RunState data/role switching, upgrade counts, relics, solo modifiers and close preserved. Native Godot 4.7.2 regression initially failed due inferred `selected` boolean type; fixed in commit `2b9e2c5`. Native D285 Actions **PASS**: https://github.com/zampolit73/Misdeal/actions/runs/39386342756. **User screenshot visual validation still OPEN**: ask for one 1280×720 screenshot of real dossier and address only observed differences. This is not a pixel-perfect reproduction claim. No combat/balance changes.


- Integrated two explicitly selected **1280×720** painted arena illustrations from original 1672×941 PNGs, without new image generation or gameplay code changes.
- `bone_ritual` now uses sparse-bone moonlit ruined chapel; `firing_square` uses approved first execution-yard variant. Preserved old v1 files for rollback; other 14 arenas unaffected.
- Official D283 native Godot 4.7.2 texture smoke PASS ([run 39374993074](https://github.com/zampolit73/Misdeal/actions/runs/39374993074)); user subsequently confirmed **«Все ок)»**. D283 art pass accepted with no blockers; no separate screenshot or full-route QA claimed.

## 2026-10-20 — D282 Final ClassSelect UI chrome polish

- Kept approved full-HD clean cursed-table background and original three D278-framed hero portraits.
- Replaced heavy dark title plate with translucent aged-bronze trim; lifted Wizard commentary into a subtle standalone caption above the hands.
- Added proper persistent gold overlay for selected protagonist (independent softer hover), strengthened crimson/brass confirmation and improved bottom companion tip readability.
- Extended native Godot 4.7.2 tests for title/caption/footer/over-frame hover & selected rims. CI PASS; user visual re-check still pending. Gameplay selection and solo-confirmation remain unchanged.

## 2026-10-20 — D280 pure ritual table class selection

## 2026-10-20 — D281 Full-HD ClassSelect correction

- User screenshot REJECTED 640×360 (11KB) background stretched to 1280×720; returned to an actual 1280×720 high-quality clean wizard/table painting derived directly from the original 1672×941 art.
- Removed obsolete D280 base64 transport and loader; native WebP lives in `assets/pixel/class_select/d281_clean_table_hd.webp`.
- Keyed dark rectangular source backing out of the existing logo for ClassSelect only.
- All card portraits, D278 frames, HP/damage hover and solo confirm unchanged. Godot 4.7.2 CI PASS; native artistic screenshot acceptance pending.


- Integrated independent clean wizard/candles/rune-circle artwork under the three ClassSelect protagonist cards, without painted HUD, cards, Hold or counters.
- Removed temporary D279R screenshot concealment shader/plaques, fake FateTitle and duplicate emblem; inserted real logo and lighter header, moved Wizard reaction above cards.
- Retained all D278 character art and frames, real source data HP/damage hover, two-step selection and solo-hero routing.
- Official Godot 4.7.2 integrity plus actual scene and solo-confirm native tests PASS. User visual approval at 1280×720 still open.

## 2026-10-19 — D279R screenshot-proven baked background defect

- Reviewed user native Godot ClassSelect screenshots: the original D279 background is a **fully baked table screenshot** and visibly duplicates gameplay cards, HUD, Hold and Fate Spread controls under the three new hero cards. D279 visual quality rejected despite native functional success.
- Added scoped bronze header/counter/spread concealment and textured brocade behind the playable class cards, moving the title/Wizard line off the face; preserved active ClassSelect layout/stats/confirmation and original production Table.
- Added automatic Godot node tests for occlusion masks, but final native 1280×720 artistic screenshot acceptance remains open. A genuine clean tabletop source is still preferable long term.

## 2026-10-19 — D279 class-select tabletop UI

- Replaced the large black hero-selection modal with the approved full Variant C cursed table and three live D278 parchment/bronze character cards. Existing authored v7 class portraits are loaded independently, not baked into screenshot UI.
- Added source-backed HP/damage reveal on hover/selection, subtle card lift/choice dim, class-specific Wizard commentary and separate crimson confirmation button; arrow keys cycle and Enter confirms.
- Kept `RunState.choose_protagonist` exclusive to final confirmation, all combat numbers, starting solo-party contract, and original Table route. Added official native Godot import and interaction smoke; user art approval pending.

## 2026-10-19 — D278 native screenshot review

## 2026-10-19 — Act I «Обещанный рассвет» story bible (documentation only)

- Approved new story facts: Chancellor forged the protagonist's truthful no-relief dispatch; castle Commandant learned of the forgery yet maintained the lie; Commandant is the future Bone Warden XIII.
- Added [docs/ACT1_PROMISED_DAWN_STORY_BIBLE.md](../../ACT1_PROMISED_DAWN_STORY_BIBLE.md): draft 20-day siege timeline, 12 discoverable letters/records, verified unique hooks for **all 39** existing Act I cards, non-linear clue discovery, a tactile dispatch/seal comparison and conditional XIII dialog + three morally costly possible outcomes.
- No existing game code, card content, visuals, balances, Acts or finale were modified.

## 2026-10-19 — Act I siege mystery direction (design only)

- Recorded user-selected narrative reveal: the historic hero sacrificed a besieged castle to protect the country but sent an honest no-relief order; **someone else forged reassuring letters**. Culprit and motive deliberately left open for investigation.
- Created [docs/ACT1_SIEGE_MYSTERY_DIRECTION.md](../../ACT1_SIEGE_MYSTERY_DIRECTION.md) covering hooks for all 39 current cards, randomized clue delivery and unresolved story decisions. No runtime, art, card pool or balance changes.

- Reviewed user Godot screenshots for normal two-card deal, hover-raised offer and lore inspection: painted frame is live on both cards; Cyrillic, buttons and art remain legible, no visual blocking failure detected. Formal user approval still open; no gameplay code changed.

## 2026-10-19 — D278 separate painted transparent frame on live cards

- Replaced D277 procedural offer-card ornament display with a cropped artist-rendered, alpha-isolated real worn-bronze transparent image, reused by both actual 272×338 offer cards.
- Stored one 5088-byte 272×338 WebP in four GitHub-safe text fragments, with source SHA256 and Godot cached image loader; preserved all live card text, art, CTA, Hold, RMB lore and original RunState behavior.
- Extended official Godot smoke to verify byte-perfect WebP rebuild, dimensions, transparent center, overlays, mouse-pass-through and original actions. Artistic screenshot check still required.

## 2026-10-19 — D277 dark-fantasy parchment art pass

- Enriched the opt-in two-card parchment shader with uneven pigmented paper, foxing, fibers and singed edges while retaining ink contrast.
- Added restrained engraved bronze corners, borders and small rivets; hover brightens the existing crimson Choose face without changing its hit target.
- Added subtle bronze hardware and frame details to the compact separate RMB lore window. Updated native Godot component regression to cover the new engraving/hover states.
- No changes to core game, Fate Spread, event art, Act1 39/45 or any other UI skin; native screenshot/artistic approval remains open.

## 2026-10-19 — D276 compact lore and engraved offer-card trim

- Reviewed user-supplied native D275 screenshots: hover text no longer obstructs the table and the deliberate RMB lore window works, but the modal had too much unused space.
- Tightened full-text inspection from 760×440 to 720×364 with rebalanced content; removed redundant instruction copy beneath artwork and added restrained dark-fantasy linework.
- Added subtle card inner-frame/illustration-rim/choose-divider accents and improved the bottom RMB hint contrast. All game data, card arts and click/hold routes remain unchanged; new screenshot acceptance pending.

## 2026-10-19 — D275 deliberate card lore inspection

- Removed automatic offer hover tooltips after actual Godot screenshot showed even wrapped hints blocking both cards and embedded Choose controls.
- Added card RMB inspect overlay with original large card art, full lore with scrolling, ESC/close/outside dismiss and a discoverable table hint; LMB Choose and Hold behavior unchanged.
- Expanded D274 native smoke to exercise the new inspection panel. CI and user visual sign-off tracked separately.

## 2026-10-19 — D274R card-tooltip overflow repair

- Corrected screenshot-proven giant unwrapped stock tooltip across two parchment cards, preserving full Russian lore in a 318px wrapped tooltip.
- Darker readable text ink and hold tabs above hovered cards. Official Godot 4.7.2 custom tooltip native component check PASS; real visual acceptance pending.

## 2026-10-19 — D274 Table parchment offer UI

- User-selected hybrid two-card treatment in production Table: 272×338 parchment cards, preserved painted encounter art, ink text, bronze borders/hold tabs, crimson choose area, motion/hover states and complete card text in tooltips.
- Added a Godot 4.7.2 D274 UI import and component smoke workflow. Actual 1280×720 user visual QA remains open; no Fate Spread, RunState, battle, or Act1 39/45 changes.

# Changelog

## 2026-10-19 — D273 Court #39 RELEASED (39/45), native real-deal PASS

- User accepted real D271 painted character-free Court battle artwork. D272 independent 75-frame alpha audit found all approved D267 rich sprites unique and safely padded (minimum **3px** transparent margin; 15 spare cells alpha-clear), with 27 original-source warnings retained as possible visual review points rather than proven sprite corruption. Original D267 PNG→WebP rebuild sha contract PASS.
- **Act1 38→39/45**: connected `resources/cards/court_of_the_mute.tres` encounter path and appended `court_of_the_mute` to normal `RunState.ACT1_CARD_IDS`. Four original enemy actors (Magistrate, Scribe, Bailiffs×2), existing D262 verdict/2 formations/D268 local balance, actual approved D271 1280×720 painted arena and D264 exact floor unchanged.
- Added `scenes/dev/court_of_the_mute_d273_release_route_runner.tscn` testing ordinary Tier1 `RunState.get_offer_cards()` + `choose_card()`, real Battle/Fight, Reward claim, Table resolution. [Godot 4.7.2 native all-green CI](https://github.com/zampolit73/Misdeal/actions/runs/39264156351) also includes 6 real battle setups, 54/54 BattleUnit matches, D271 art identity, B/L/G QA controls; [independent original-rich CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/39264427458).
- Migrated existing historical sprite preview, F6 Battle launcher and native QA contracts to **39/45 released** without changing source artwork/other live encounters. Source-edge art flags preserved for future motion review when evidence warrants. D261 exact second card illustration, D260 #38, D264 floor, DS2/Fate Spread and KARAMBA73 frozen. [D273 release](../../D273_COURT_CARD39_RELEASE.md) / [handoff](../../D273_NEW_CHAT_HANDOFF.md).


## D271 — ACTUAL PAINTED COURT IN MAIN; Godot native PASS, artistic user verdict next

The previously rejected D270 SVG has been replaced in real **Court-only** QA Battle by the genuine full-resolution painted D271 WebP b64 (1280×720; SHA256 `1eb45164d9c7418fb9c459d18c0640935452266aeecbb04d1e9d7bd527af8784`). [Godot 4.7.2 full D271 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/39261648732): source bytes, 1280×720 texture, F6 **B** D265/D271 comparison, **L/G**, six real Battle setups, 54/54 Court BattleUnit simulations and QA-only Fight→Reward→Table. The old "not transferred" D271 notes below are HISTORICAL/SUPERSEDED. Need native visual acceptance from user, then rich D267 ×1 animation review/27 flags, then separate #39 ordinary-deal release. Card #39 still UNRELEASED, 38/45, D261/D264/#38/KARAMBA73 unchanged. [D271 verified report](../../D271_PAINTED_COURT_NATIVE_PASS.md).


## 2026-10-19 — D271 Court visual art correction (binary art transfer still pending)

- User screenshot demonstrated D270 editable SVG was visibly schematic/placeholder, despite valid Godot native functional tests. Mark D270 **ART REJECTED**, do not release #39 with that picture.
- Prepared a high-detail actor-free new Gothic tribunal background from generated painted art and reframed it into exact 1280×720 with a genuinely uninterrupted lower combat terrace. QA preview and WebP generated as chat artifacts. **Not yet committed or switched in GitHub**, so no runtime artwork replacement or CI claim.
- Next: copy exact painted asset binary-safe to GitHub and wire Court-only, run full native Battle/Balancing/Reward tests, solicit one real Godot visual review. #39 stays unreleased, Act1 **38/45**; D261 card, D264 floor, D267 original sprites and frozen KARAMBA73 unchanged.


## 2026-10-19 — D270 new actor-free tribunal QA stage in actual Battle

- Authored `assets/pixel/battle/arenas/court_of_the_mute_d270_empty_qa.svg`, editable independent empty Court with carved throne, justice scales, banners, elevated braziers, ruined arches and contiguous **D264 legal lower floor**, no embedded people, sprites, text or UI. Court-only Battle now previews its 1280×720 nearest-neighbor native SVG; original D265 `.webp.b64` kept as full rollback.
- Real F6 Court preview added **B** comparison old D265/new D270 in-place; existing **L** ambience and **G** floor toggles retained. Godot actual F6 checks SVG opaque floor and both B states.
- [Godot 4.7.2 D270 official CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/39255650012): SVG resource, all QA toggles, 6 Court Battle setups, 54/54 original BattleUnit diagnostic fights, direct QA-only Fight→Reward→Table. **No art-quality claim from CI.**
- D267 rich animated originals (75 poses/27 source QC review marks), D261 selected original card bitmap, D264 movement floor, D260 released #38 and frozen KARAMBA73 unchanged. **Card #39 remains unreleased (38/45 live)**; full painterly art verdict and native x1 motion review required. [D270 QA details](../../D270_COURT_EMPTY_ARENA_NATIVE_QA.md) · [handoff](../../D270_NEW_CHAT_HANDOFF.md).


## 2026-10-19 — D269 Court upper-tribunal atmospheric QA pass, verified

- User replied «Да, Все ок» to D268 native real battle check. Incrementally added Court-only upper-architecture cold shafts, warm four-brazier breathing, sparse dust motes; every effect remains safely above the D264 screen lower-floor start y532, **no changes to movement or unit cards**.
- F6 `res://scenes/dev/court_of_the_mute_d268_real_battle_preview.tscn` now has **L** light on/off compare and **G** precise lower battle zone overlay, both only in QA preview; added independent real F6 D269 floor/light contract and CI step.
- [Official Godot 4.7.2 Actions PASS](https://github.com/zampolit73/Misdeal/actions/runs/39252464563): D269 new L/G test, D262 six genuine Court Battle startup cases, D268 54 original BattleUnit balance simulations and QA-only Fight→Reward→Table. **Card #39 stays UNRELEASED, 38/45 LIVE.**
- **Art remains OPEN:** existing D265 actor-free provisional raster unchanged, newly brainstormed baked-actor/UI scene comps intentionally NOT used; need genuine rich empty Court painting and x1 review of all 75 D267 original rich poses/27 flagged sources. [D269 report](../../D269_COURT_UPPER_TRIBUNAL_ATMOSPHERE_QA.md) · [handoff](../../D269_NEW_CHAT_HANDOFF.md). D261 selected portrait/D264 floor/#38/KARAMBA73 unchanged.


## 2026-10-19 — D268 verified native Court QA, balanced local encounter, reward route PASS

- [Official Godot 4.7.2 workflow #9 SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/39249979969): parser, two combined F6 scene headless smoke tests, six real Court Battle startups, **54/54 original Court BattleUnit functional scenarios**, and direct QA only Fight→Reward→Table.
- Replaced erroneous Crypt arena fallback and ambience with Court's own empty D265 *provisional QA* art in real Battle. Added F6 selectable Court solo/duo/trio + 2 formations and 27 flagged-source-frame navigation in rich D267 three-character preview.
- Local Court-only difficulty adjustment: Magistrate damage **8→9** / movement **49→55**; Scribe damage **5→5.5**; Bailiffs damage **6.8→7.8** / movement **63→68**. New means solo/duo/trio **83.84% / 75.54% / 80.16%** HP, 2 individual trio fallen, **54 wins / 0 timeouts**; older baseline was 86.29/78.42/82.77%. No global AI/party changes.
- Corrected QA checker that sampled SpriteFrames before `add_child`; instrumented all live active marked-target ticks: **7,694/7,694 actual Bailiff target-hold**. Zero forced retarget counters expected when they already prefer the marked hero naturally. D262 forced-retarget contract separately passes.
- **Still art HOLD**: 27 D267 source-edge warnings need true Godot ×1 visual review and scene-appropriate rich character-free Court tribunal not yet authored. Normal #39 still unreleased: ACT1 **38/45**, card target_path empty, chosen D261 second illustration/D264 floor/D260 #38/KARAMBA73 preserved. [Detailed native run and balance metrics](../../D268_NATIVE_COURT_BALANCE_AND_ROUTE_PASS.md) · [current handoff](../../D268_NEW_CHAT_HANDOFF.md).

## 2026-10-19 — D267 continuity: verified source/art integration after interrupted connection

- Checked live GitHub main: all three approved original Court source PNGs, their rich full25 atlases and Godot ×1/×2 F6 preview are committed; [native Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/39242455779). No retransmission or accidental overwrite required.
- Archived **exact current next-chat handoff** in [D267_NEW_CHAT_HANDOFF.md](../../D267_NEW_CHAT_HANDOFF.md): 27 seam warnings by role, art review, actor-free arena and full Court Battle/Reward/54-case QA open; card #39 still QA only, Act1 **38/45** and frozen KARAMBA73 preserved.

## 2026-10-19 — D267 rich user-approved Court originals/75-frame atlas integration verified

- All three exact approved RGBA PNG sources and all three rich 25-pose QA atlases committed to GitHub. Recovered actual original artwork instead of D266 simplified procedural placeholders.
- Godot 4.7.2 CI source regeneration, 75-cel QA, three-role library registration and native combined rich ×1/×2 preview **PASS** ([CI](https://github.com/zampolit73/Misdeal/actions/runs/39242455779)).
- Source clipping warnings **27** remain visual-review items; background and full Court route unfinished. **38/45 LIVE**, #39 not released. [D267 handoff](../../D267_ACTUAL_RICH_ATLAS_IMPORT_QA.md).

## 2026-10-19 — D267: all three rich Court character art directions user-approved

- User explicitly approved the detailed transparent Judge, Scribe and Bailiff source pose illustrations (three 1374×1145 RGBA images). Archived exact source filenames/design description and no-more-reconcepting rule in [D267](../../D267_APPROVED_COURT_CHARACTER_ART.md).
- Original image import, seam-aware 75-frame atlas QC and native F6 not yet complete. D266 simplified QA prototype art not promoted to production. #39 still QA-only, 38/45 live, KARAMBA73 preserved.

## 2026-10-19 — D266 three Court 25-pose prototype animation atlases + QA

- Authored three entirely new 576x480 25-pose transparent skeletal animation atlases (Magistrate/Scrivener/Bailiff) under `assets/pixel/units/court_of_the_mute_qa/`, from source keyed joint and prop movement, not borrowed sprites or annotated montage.
- Independent **75/75** source QC and native Godot 4.7.2 **all-three ×1/×2 F6** preview PASS. Scene: `res://scenes/dev/court_of_the_mute_d266_three_animation_preview.tscn`.
- Current visual styling is simplified QA art, **not accepted final rich animated artwork or production library content**. #39 remains QA-only; 38/45 live and KARAMBA73 untouched. [Full D266 record](../../D266_COURT_ALL_THREE_ANIMATION_QA.md).

## 2026-10-19 — D265 Court richer empty arena / strict three-original-atlas readiness audit

- Reproducible `1280×720` actor-free richer tribunal QA source `tools/art/author_court_d265_rich_arena.py`, independent WebP rollback-preserving `court_of_the_mute_d265_rich_qa.webp.b64`; official Godot 4.7.2 F6 import and same D264 lower-floor overlay PASS.
- Added `tools/art/audit_court_d265_three_roles.py` + GitHub Actions to check 3×25 original Court alpha pose sheets together; [reported **0/75 real frames accepted**](../../qa/D265_THREE_ROLE_FULL25_AUDIT.json), all three original sprites missing. Successful audit script ≠ sprite art PASS. Generated labelled art montage intentionally NOT installed.
- D265 backdrop still QA schematic, not a completed production replacement. D261 chosen second court card, #38 release, 38/45 live, D262 verdict, DS2/KARAMBA73 unchanged. [D265 art hold](../../D265_COURT_RICH_ARENA_AND_ART_AUDIT.md).

## 2026-10-19 — D264: move Court walkable floor to user's red-marked lowest stone platform

- Applied explicit screenshot feedback to **actual** `court_of_the_mute` combat and F6 preview: shared screen bounds `(40,532)-(1268,710)` instead of former raised overlay `(110,380)-(1190,538)`. Stairs/throne no longer valid Court pathing.
- Scoped `Battle` combat bounds, preparation hero drag pocket and pre-Fight actor starting depth to lower terrace (visible above lower tactics HUD); rest of card pools and arenas unchanged. Green QA preview overlay shares the exact new bounds, title/hints moved away from feet.
- Godot 4.7.2 native F6 scene import/launch and six real Court solo/duo/trio×two-formation simulations PASS, including original verdict controller and existing 54-case released #38 regression. [D264 QA report](../../D264_COURT_LOWER_FLOOR_FIX.md).
- D263 original arena is STILL QA visual candidate and three 25-frame authentic character packs still not accepted. D261 chosen card bitmap byte-identical, #39 unreleased 38/45, KARAMBA73 preserved.

## 2026-10-19 — D263: QA-only empty Court battle arena authoring and native preview (art hold)

- Added reproducible original Court `1280×720` character-free pixel battle plate from `tools/art/author_court_d263_arena.py`; stairs, pillars, cracked tribunal, scales and wide walkable stone. Kept separate from production `BattleBackdrop` pending artistic quality.
- GitHub Actions Pillow source/QC PASS; native Godot 4.7.2 full image decode + D261 approved card reference in `res://scenes/dev/court_of_the_mute_d263_empty_arena_preview.tscn` PASS; G toggles floor footprint.
- Explored character montage poses but **NO THREE COMPLETE original 25-frame alpha-animation packs obtained or committed**. Incomplete/opaque source intentionally rejected; full artistic D263 release gate OPEN.
- No normal `ACT1_CARD_IDS`, UnitData balance, common sprite registration or original card art changes. **38/45 LIVE**, #39 QA-only, KARAMBA73 frozen. [D263 honest QA note](../../D263_COURT_EMPTY_ARENA_QA.md).

## 2026-10-19 — D262: Court new combat UnitData + encounter-scoped verdict mechanic (QA only)

- Added `mute_magistrate`, `ash_scrivener` and `bone_bailiff` wholly distinct skeletal `UnitData` and Court encounter with four enemy instances/two original formations.
- Added `CourtVerdictController` with red warned marked hero and temporary Bailiff-only target preference; Scribe death cancels, no shared `BattleUnit` AI modifications. Wired exact encounter setup/start/stop to actual Battle.
- Native Godot 4.7.2 CI **PASS**: warning/focus/expiry/Scribe-death contract, 1/2/3-party×two-formation (6) genuine Battle launches, D260 released #38 54-case regression.
- Original three complete 25-frame sprite atlases and playable Court arena **remain ART HOLD**, not replaced by generic sprites or baked-art scene; #39 card resource target_path blank and live pool **38/45** unchanged. Selected second D261 card art and KARAMBA73 untouched. [D262 QA handoff](../../D262_COURT_VERDICT_QA.md).

## 2026-10-19 — D261: second Court of the Mute art selected and wired into native QA

- User selected battle option A `Суд безмолвных` and **image #2** of the three rendered portrait concepts. Exported selected exact composition as 448×274 source-derived WebP, original selected portrait not restyled. Export SHA256 `704eef553a1ef528d2793b692462315048b06cf23ddaf17dff0c1fba0ed69d5c`.
- Committed `assets/pixel/card_unification_v1/run/court_of_the_mute_selected_v1.webp.b64`, strict `CardUnificationV1` art branch, QA-only `resources/cards/court_of_the_mute.tres` + `RunState.CARD_PATHS` entry (NOT `ACT1_CARD_IDS`), and `scenes/dev/court_of_the_mute_d261_card_preview.tscn`.
- Official [Godot 4.7.2 WebP exact-transfer and native preview CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/39212443418). Three new 25-pose original unit sets, underground arena and scoped `verdict_target` mechanic to follow in D262. Full [selected art QA](../../D261_COURT_SELECTED_ART_QA.md).
- Act1 live **38/45**, released #38, DS2/Fate Spread and KARAMBA73 unchanged.

## 2026-10-19 — D261: card #39 three-way concept proposal (no runtime changes)

- Following user acceptance of released card #38, drafted three intentionally different card #39 options: mute tribunal battle with new marked-target enemies, haunted memorial-garden ward combat, and stranger's epitaph event.
- Archived mechanics, new-enemy requirements, scope comparisons and D168 scene-first three-rendered-art selection gate in [D261 concept options](../../D261_CARD39_CONCEPT_OPTIONS.md).
- **No artwork generated or approved yet; no implementation, card pool modification or release.** Act1 remains 38/45, D260 untouched, KARAMБA73 frozen.

## 2026-10-19 — D260: RELEASED Black Lantern Road, Act1 38/45

- Released `black_lantern_road` into normal `RunState.ACT1_CARD_IDS` (new pool **38/45**), preserving five original 25-frame skeleton animations and previously selected D200 card illustration/D209 forest arena.
- Local Godot 4.7.2 balance assessment 54/54 scenarios, 0 defeats/timeouts, average HP solo/duo/trio ~79.7/69.2/74.6%, worst ~53/29.8/44.1%, 0/2/4 individual fallen heroes; accepted original five UnitData and travelling lanternlight ×1.16 for initial release with no inflated damage.
- Released normal Tier1 `RunState` deal/choose→actual five-role Battle win→Reward claim→Table **native headless PASS**. Repeated post-release 54-case balance matrix PASS; dedicated `res://scenes/dev/black_lantern_d260_released_battle_preview.tscn` for direct F6 preview with party and authored formation selectors.
- Updated original matrix 38-card contract, built repeatable Godot 4.7.2 release CI, preserved old D259 QA/history; KARAMBA73, Fate Spread and DS2 unchanged. [D260 full release note](../../D260_BLACK_LANTERN_CARD38_RELEASE.md).

## 2026-10-19 — D259: canonical five-role original animation library staging, card #38 release prep

- Added reproducible original D257 → canonical RIGHT-facing WebP exporter and CI source QA for Guide/Acolyte/Archer; all 25 distinct cels and five blanks per atlas retained.
- Shared strict `MisdealUnitAnimationLibrary` now supplies all **five original Black Lantern enemies**; existing D244 Sentinel and D224 Bearer unchanged. New D259 real Battle F6 and headless preflight use **no temporary sprite injection**.
- Wired unreleased `black_lantern_road` card's `target_path` to its actual five-role encounter; `RunState.ACT1_CARD_IDS` remains **37/45**, no production balance/light modifications.
- Official Godot 4.7.2 standard-loader smoke and **54/54** normalized functional combat PASS. Corrected invalid HUD Z indices (5090–5100) to legal 3090–3100; corrected QA-only headless observer creation. Final Godot 4.7.2 [CI](https://github.com/zampolit73/Misdeal/actions/runs/39206093134) **PASS** for the entire genuine Battle win→Reward→Table navigation and 54/54 normalized battle regression; test-only synthetic frame signal compensates for headless RenderingServer, not a visual proof.
- Previous art, DS2 and KARAMBA73 preserved. [D259 detailed handoff](../../D259_CANONICAL_FIVE_ROLE_RELEASE_PREP.md).

## 2026-10-19 — D258: original five-enemy Black Lantern real combat QA

- Staged all five original rich 25-pose characters in a separate D258 3v5 BattleUnit scene and real Battle→Reward→Table F6 launcher; Guide/Archer left-authored art normalized in QA only. D244 Sentinel and D224 Bearer unchanged.
- Official Godot 4.7.2 GitHub Actions **PASS**: GDScript parser, actual five-role 3v5, real Battle injection preflight and **54/54 normalized matrix cases** (54 wins/0 party defeats/0 timeouts; 0/2/4 individual hero losses). Full route and art judgement **not yet tested**.
- Preserved all original art and previous D249/D254 scenes; no production sprite library/RunState/card pool/balance changes. 37/45 live, KARAMBA73 frozen. [D258 QA evidence](../../D258_FIVE_ROLE_GODOT_QA.md).

## 2026-10-19 — D257: seam-aware repair candidates for all three approved D255 characters

- Added tracked source-aware Python art recovery, GitHub Actions build, **three newly generated QA-only WebP/Base64 25-pose atlases** and detailed per-pose machine QC.
- Cross-cell alpha ownership reclaimed **9/10/8** components respectively for Guide, Oil Acolyte and Archer; local lower-contour treatment staged. Static generator/format PASS: 75 unique frames, 15 transparent unused cells, 2px margins. **11 raw lower-source-boundary warnings remain**, and true art/motion PASS is pending F6.
- Added single combined D257 Godot x1/x2.1 gallery. Preserved all original D255 assets, both existing accepted-stage roles, 37/45 live card pool, normal game scripts, Battle→Reward→Table and frozen KARAMBA73.
- Complete next-chat context and limitations: [D257 atlas QA](../../D257_THREE_ATLAS_SEAM_RECOVERY_QA.md).

Current implementation summaries only; the exhaustive pre-cleanup change history lives at [CHANGELOG archive](../2026-10-15-pre-cleanup/CHANGELOG.md).

## 2026-10-19 — D256: complete self-contained new-chat handoff for D255 art checkpoint

- Consolidated user-approved *visual directions* vs pending animation approval; all 6 large D255 source/atlas blobs, deterministic generator, 75-cel static QA, unified F6 scene, and 34 source-border warnings in `docs/D256_NEW_CHAT_HANDOFF.md`.
- Updated legacy NEXT_CHAT_HANDOFF and INDEX to point at current D256, rather than old D238/D241 as latest; prepended concise current status to PROJECT_STATE, HANDOFF and ROADMAP.
- Docs-only. No character registrations, gameplay mechanics, balance, live 37/45 deck or frozen KARAMBA73 changed.

## 2026-10-19 — D255: complete original visual packs for three remaining #38 roles (QA source and sprites)

- User-approved visual directions for Guide/Oil Acolyte/Archer preserved in lossless Git source. Authored 75 original illustrated pose cutouts as three complete 25-frame WebP alpha candidates + Python generator + per-cell QC and combined x1/x2.1 five-state/two-facing Godot F6 gallery.
- Offline structural QC passed 25 unique per role, 5 fully clear unused cells per role, 2px safe margins and fixed transform without pose-by-pose whole-body shrink.
- **Internal art hold**: edge-overlap in original six-column images clips moving lamps/chains/cloth (12/13/9 source frame flags respectively), not visually release-ready. No global animation registration, #38 deal activation or game balance changes. One final full-pack native F6 should follow repaired atlas only.
- 37/45 active cards, D244 Sentinel/D224 Bearer, real D253 light, D254 QA launcher and frozen KARAMBA73 untouched.

## 2026-10-19 — D254: real #38 Battle→Reward→Table F6 launcher, live deck unchanged

- Added a dedicated F6-only front end to select party size and either formation, then instantiate full real Battle (preparation/tactics/intro/true D206 encounter light), navigate actual Reward and Table inside the throwaway debug process.
- QA card #38 is now look-up-able by ID in RunState.CARD_PATHS only, **not** included in 37-card ACT1_CARD_IDS. Inject original Guide/Oil/Archer technical animation into QA units only; accepted D244/D224 roles untouched.
- Generated Guide reference with opaque labels not promoted to animation; final genuine transparent 25-frame Style B remains required, along with 54-case matrix, visual QA and native full-route check. No live encounter rollout.

## 2026-10-19 — D253: scope already-tested lantern light into the real Battle scene

- Reused original D206 attack-interval boost controller exclusively for unreleased `black_lantern_road` in real Battle. Exact five original enemy-role guard, normal party/run modifiers, Fight-intro start and win/lose interval-restoring stop; other cards unchanged.
- Static source contract checked; Godot main Battle route with #38 NOT yet run; normal pool still 37/45, no unit art or stats changed.
- Local D251 Guide alpha fringe experiment rejected as insufficient; complete painterly 25-pose Guide, Acolyte, Archer and full integration/matrix QA remain before release.

## 2026-10-19 — D252: user-native D251 scene verifies BOTH five-enemy formations

- Reviewed ~27.76 sec actual Godot user recording. Native **ПЕРЕКРЁСТОК** and **МАРШ** each completed real isolated 3v5 fights at roughly 9.7 in-game seconds with all three heroes surviving; both encounter position variants and selector were actually exercised. Previous D250 second-formation PENDING is now CLOSED for **isolated QA**.
- Confirmed enemy labels hidden by default (optional ON untested), existing hero HP/names still have crowd overlap, D206 attack-buff phases and counters visible; no red QA FAIL on record.
- The D218 Guide remains oversized simplified technical art. D251 new rich character pack was NOT installed, and remains internally rejected, as stated in `docs/D251_GUIDE_RICH_ART_INTERNAL_FAIL.md`. Normal card #38 still unreleased, full balance and Battle→Reward→Table untested. Evidence in `docs/D252_D251_NATIVE_BOTH_FORMATIONS_QA.md`.
- No gameplay or asset changes; 37/45 live and frozen KARAMBA73 preserved.

## 2026-10-19 — D251: rich triple-lantern Guide structural pack, internally rejected as final; isolated QA HUD

- New original 1536×1024 rich B-style Guide reference has rigid overhead iron yoke and three chain-hung lamps; extracted 25 frame-wise illustrative poses into lossless alpha 576×480 with 25 distinct/5 clear/margins PASS, original source/reproducible offline author and QC staged in QA.
- **Internal art FAIL:** matte fringe, compressed chain motion in wide attacks, inconsistent animation proportions. No shared Guide registry switch and no player F6 requested for rejected candidate.
- D249 3v5 isolated test now shows explicit alternate-formation destination and optional enemy name overlays, OFF by default to reduce overlap without touching HP bars, units or production Battle. New Godot native test pending.
- Current released 37/45, unchanged unit stats, D209, DS2, Fate Spread and frozen KARAMBA73.

## 2026-10-19 — D250: actual user D249 3v5 native video review

- Independently inspected user's ~21.4s running Godot footage. D249 MARШ first encounter proceeds through 3v5 combat and light boost/off control, winning around 9.6s with 3 heroes alive, 0 enemies, attack count 17/6; a second MARШ run starts successfully.
- Remaining second ПЕРЕКРЁСТОК formation is **not** demonstrated in this video; no real Battle→Reward→Table/balance evidence. Document exact video evidence and boundaries in `docs/D250_NATIVE_D249_3V5_VIDEO_QA.md`.
- Noted major nonrelease visual defect: huge gray D218 Guide technical actor obscures accepted detailed sprites and labels in melee; B-style guide 25 original yoke/three-lamp frames remain required. No game code, active cards, original art, or KARAMBA73 modified.

## 2026-10-19 — D249: native original five-enemy 3v5 diagnostic scene staged

- User reports D248 real 1v1 technical Guide QA OK; D218 still NOT painterly Style B art. Internally rejected three new artwork sheets with wrong yoke/lantern identity and invalid game atlas structure, imported none.
- Added isolated Godot F6 D249 real 3v5 with original enemy data, two authored positions and working previously scoped lantern light controller. The 2 previously accepted-to-proceed characters come from the shared staged animation library; remaining three original, TECHNICAL art packs are injected into only the QA instances.
- Static source paths/contracts checked; native Godot D249 F6 pending, not a balance benchmark or actual release route. No ordinary 37/45 deck, production battles, hero progression, reward, KARAMBA73 or DS2 changes.

## 2026-10-19 — D248: Bearer staged, Guide real 1v1 technical QA added

- Recorded user's `«все ок»` after D247 actual Bearer Knight duel. Linked the original user-selected D224 25-frame asset blob into canonical Bearer `.webp.b64`; added Bearer to strict staged library alongside D244 Sentinel (two of five #38 roles).
- Added D248 isolated real BattleUnit Guide 1v1 on D209 to probe AI movement with the old D218 triple-lantern tech atlas; keeps all 25 frames local to one instance. New Godot F6 NOT RUN. D218 simplified geometry NOT accepted for production.
- Rejected off-identity exploratory shield-bearer illustration; did not import any new art for Guide. Future B-style 25-frame original Guide work remains required.
- Zero RunState, normal battle/unit stats, #38 pool, DS2, D200/D209 or frozen checkpoint changes. Live remains 37/45.

## 2026-10-19 — D247: rich Sentinel staged, Bearer real Knight duel ready

- User feedback D246 `«вроде все ок. продолжай»` authorizes moving forward with Sentinel B-style D244 on the QA-only #38 lane, not a complete game-release confirmation.
- Staged D244's **existing exact Git blob** in canonical Sentinel animation file, leaving D229 archived and updating its historical smoke into a D229-vs-D244 library comparison.
- Added Lantern Bearer D224 actual AI combat preview using one isolated instance of the already-approved illustrated original repack; 25-cel strict validation, side swap, actual shield range/attack, forced death and HP-only extension.
- Changed no live Act1 cards, five-role encounter, original UnitData, main battle, light mechanic or frozen backup. D247 native Godot test PENDING.

## 2026-10-19 — D246: real 1×1 Sentinel D244 combat preview (QA-only)

- Added Godot F6 scene `black_lantern_sentinel_d246_combat_preview.tscn` using real `BattleUnit` AI for exactly one D244 Sentinel and one Knight; authentic movement, auto-facing, melee hit effects and death on approved D209.
- Kept D244 art override on preview instance only; no shared animation-library/caching, live battle scene, `UnitData` or random-deal modifications. HP ×3 is clearly QA-only to prolong observation; buttons restart, reverse sides and trigger actual death.
- Added native QA instructions and source-of-truth D246 handoff. **Static source checks completed, native Godot F6 not yet verified**. Live 37/45; card #38 and frozen KARAMBA73 untouched.

## 2026-10-19 — D245: recorded real native Godot D244 gallery QA

- Evaluated user's 21.38s Godot screen recording frame-by-frame: ×1/×3 D209 stage, both directions, all five states, visible horizontal spear thrust, multi-stage falling body and attached amber lantern. Gallery rendering/motion reviewed as **native scene PASS**, not inferred from static 25-frame QA.
- Artistic motion substantially improved over D241; final user aesthetic acceptance not explicitly received. No actual #38 combat/matrix/navigation test and no real animation registry or run-pool change. Recorded constraints and next single overall art verdict at `docs/D245_SENTINEL_USER_VIDEO_NATIVE_QA.md`.
- 37/45 live cards and frozen KARAMBA73 preserved.

## 2026-10-19 — D244: original illustrated Sentinel 25-pose QA, native review pending

- Authored new detailed D235-inspired skeletal spear/held-lantern 25-frame illustrated source with true distinct whole-body poses instead of D243 flat vector geometry or D241 static cutout rotations.
- Packed one 576×480 25-state lossless WebP atlas via connected-alpha island extraction to avoid source overlaps, plus separate spear-tip perspective correction on two attack frames, 5 transparent unused cells and 2px pad.
- Static QA PASS on source segmentation, 25 unique frames, alpha, dimensions and lossless export. Godot F6, game motion and player artistic acceptance PENDING; new isolated preview does not change production sprites, card pool 37/45, selected card/arena or frozen KARAMBA73.
- Source/provenance, author script, machine report, isolated F6 and decision gates in `docs/D244_SENTINEL_RICH_ILLUSTRATED25_QA.md`.

## 2026-10-18 — D243: internal 25-pose motion study, not final painted art

- Drew 25 explicit articulated 96px motion frames with separately positioned armored joints, grounded spear thrust, visible lantern grip and staged kneel/fall/corpse. QA-only WebP atlas, Python source, machine checks and native Godot preview are staged.
- Offline structural QA PASS (25 unique, five clear, 2px margins, lossless). **Internal visual art FAIL**: too simplified against D235 accepted rich B-style. Native Godot NOT RUN; no user retest requested.
- `docs/D243_SENTINEL_MOTION_STUDY_ART_FAIL.md` records the blocker and next full character-redraw gate. No real Battle/Act1 pool/approved visuals or KARAMBA73 changes.

## 2026-10-18 — D242: Native D241 video proves visual animation FAIL

- Opened user's 16.6s Loom via connected Atlassian and inspected the actual attached ~17s MP4 frame by frame. Godot's D241 x3/x1 QA scene runs; walking ~5–10s is stiff, attack ~11–13s leaves spear raised rather than making thrust, death ~13–16s collapses into flattened poster-like smear. Full hit and both facings were not shown; not falsely marked tested.
- **D241 ART REJECTED**, despite technical 25 unique / 5 blank QC. D239 also rejected. Existing assets left safely in QA history; no character registry, card pool, game or KARAMBA73 changes.
- Wrote `docs/D242_SENTINEL_NATIVE_VIDEO_ART_FAIL.md` and aligned full new-char redraw acceptance/handoff. Next real milestone: independently drawn all-state whole-body spear Sentinel matching shipped D153/D183 motion fidelity. No repeated individual frame approval.

## 2026-10-18 — D240/D241: Rework Sentinel after user-native D239 art rejection

- User's native D239 F6 shows scene loads but **explicit art FAIL**: detached foreign-looking polygon legs and wooden weightless steps. Inspected previous released D153 Puppeteer/Marionette and D183 Ferryman original whole-body 25-frame atlases. Logged root cause: D236R hand-coded boot/greave overlay and D239 rigid body-splicing, rotating still for death.
- Added D240 reproducible internal foreground-extraction QA of selected rich D235 six full-body illustrated poses including **their original armored legs**; GitHub generated six transparent source frames and matte inspection. No new card art or live characters changed.
- Built D241 **entire QA 25-frame illustrated-body atlas** (idle4, walk6, attack6, hit3, death6 +5 clear) with original illustrated boots, reused D234 actual painted spear at hand pivot, reconstructed attack stances and visible horizontal grounded corpse poses. GitHub Actions source/strict alpha/unique/2px validation PASS. D241 full atlas sha256 `47078522c29d2f5d55418800054edff21ef70541ad3fe51db0db4eb26b422be1`.
- One isolated Godot F6 scene `res://scenes/dev/black_lantern_sentinel_d241_wholebody25_preview.tscn` compares ×1/×3 and both facings across five states on existing D209 forest. **No native engine execution or artistic PASS claimed**; full individual painting (especially spear thrust and death) may still be needed.
- No D229 production registry switch, no #38 release, active **37/45**, KARAMBA73 frozen. Canonical notes `docs/D240_SENTINEL_ANIMATION_ART_REJECTION.md` and `docs/D241_SENTINEL_WHOLEBODY_FULL25_QA.md`.

## 2026-10-18 — D239: Full 25-frame Sentinel illustrated-source QA package

- Generated and committed **actual 576×480 WebP/Base64 atlas** with 25 distinct roles across idle4/walk6/attack6/hit3/death6, five empty alpha cells and valid 2px margins, via a scoped GitHub Actions Pillow builder. Machine report `docs/qa/D239_SENTINEL_FULL25_QC.json`, SHA256 `79817fba4ee8469de6923fc9cdb30436db6852aa415533a25c93529f4fc49487`.
- Source-preserving art construction uses accepted D234 visible free-hand lantern and D236R gait, with pose-staged illustrated-source attack/hit/collapse. Not 25 independently full-body-painted cels; *visual completion still subject to one full-package native review*.
- Added `res://scenes/dev/black_lantern_sentinel_d239_full25_preview.tscn` on existing D209 forest, five state buttons, both facings, ×1/×3 and strict decoded-atlas QC. **Godot 4.7 F6 not performed here.**
- No production sprite or #38 pool switch; Act1 37/45, frozen КАРАМБА73, D200/D209/D196 and older staged art untouched. Full handoff `docs/D239_SENTINEL_FULL25_QA.md`.

## 2026-10-18 — D238H: Clean new-chat continuation and documentation consistency

- User requested all current GitHub context saved for resuming in a new chat. Added standalone compact `docs/D238_BATCH_ANIMATION_NEXT_CHAT.md` describing the **full 25-frame in one batch / one finished F6** workflow, each current source art reference, exact #38 work boundaries, and next code/art implementation action.
- Reconciled `docs/INDEX.md` and linked D238 from `PROJECT_STATE`, `ROADMAP`, `DECISIONS`, and `HANDOFF` so earlier D237 micro-approvals and D230 premature "final art" claims cannot be mistaken as active instructions.
- Documentation/handoff only; **no new 25-frame atlas implemented**, no current runtime code, card ID pool, art sources, or frozen KARAMBA73 modified. Act1 LIVE remains **37/45**, #38 QA-only.

## 2026-10-18 — D238: Restore batch-first original 25-cel character art delivery

- User explicitly requested the old workflow: finish all **25 real idle/walk/attack/hit/death poses** for the game in one batch instead of seeking approval for every minor animation increment.
- Added permanent character-animation policy to `AGENTS.md` and locked D238 in `docs/DECISIONS.md`: self-QA five states, 6×5 packing, image fidelity, hand/weapon grip, leg contact, x1 appearance, clean alpha and frame uniqueness **internally**, show ONE complete F6 preview per character. True fundamental art direction changes still require user input; D168 2–3 card art choices unaffected.
- Updated `PROJECT_STATE`, `ROADMAP` and `HANDOFF`: next is one full rich Road Sentinel atlas using approved D234 wrist-held lantern, D235 rich long-spear style and D236R walk, **not six-attack-only approval D237**. Complete pack not yet implemented in this policy-only commit.
- No Godot/runtime/regular deck changes, #38 QA-only and 37/45 live; untouched KARAMBA73.

## 2026-10-18 — D237 handoff: user accepts repaired six-phase gait

- User responded «пойдет» to the D236R A/B native visual comparison, so repaired D236R six-frame WALK accepted **for continued development**. Previous D236 gait still rejected.
- No new art or live code changed in this acceptance update. No full 25-frame premium Sentinel atlas, actual Battle/UnitData/RunState, final-art or #38 release PASS implied.
- Next art work: original 6-frame planted spear-thrust ATTACK pilot with windup, contact and recovery preserving D234 hand-held lantern and D235 richness; after that hit/death and full art integration.
- Synced HANDOFF, PROJECT_STATE, ROADMAP and DECISIONS for fresh chats; 37/45 live.

## 2026-10-18 — D236R: repair unnatural Sentinel walk reported by user

- User `не естествено` rejected D236 Godot walk QA, superseding offline six-unique test. Root cause: wide hard-coded straddle, abrupt A/B foot swap between phases and frozen torso.
- Created independent `tools/art/author_road_sentinel_d236r_walk.py`: physically phased A-foot support contact/weight/toe push then B-foot support, swing arcs, y91 aligned support soles, max ankle transition10px across all adjacent frames including loop seam, small torso bob to transfer weight. Kept complete rich D234 cloak, spear, attached lantern source and D235 accepted look reference.
- Committed `road_sentinel_d236r_walk6_support_cycle.webp.b64` with 6 genuinely distinct row1 WALK images and 24 empty slots, 2px borders safe, WebP SHA `bef95a03eb3da3996846e0826a5bf6fe53a1250b284ffa12f44d4d3fd50b73d5`; report `docs/qa/D236R_SENTINEL_GAIT_QC.json`.
- New isolated `res://scenes/dev/black_lantern_sentinel_d236r_gait_compare.tscn` old D236 left/new gait right, ×3 and ×1, both directions, 0.5× playback, ground guidelines. **Native F6 pending; still a rigging pilot, not six fully hand-painted rich D235 art cels.**
- No production sprite, Battle, RunState, #38 release or backup changes; live 37/45. `docs/D236R_SENTINEL_GAIT_REPAIR_QA.md`.

## 2026-10-18 — D236: real six-step gait PILOT with accepted D234 rich torso/held lamp

- Attempted extracting original D235 3×2 illustrated poster into real alpha animation; automatic background matting left visible brown gradients and truncated spear. **REJECTED**, not shipped as engine art.
- Added reproducible `tools/art/author_road_sentinel_d236_walk6_pilot.py` using approved D234 illustrator body/free-hand attached lantern and six author-controlled alternating boot and armored shin articulation states. Genuine moving legs, while upper body repeats D234 partial cels; therefore **not a complete individually illustrated D235-quality six-frame atlas**.
- Staged `assets/pixel/units/black_lantern_road_qa/road_sentinel_d236_walk6_pilot.webp.b64`: valid lossless 576×480 / 96×96, exactly **6 distinct row1 WALK** poses and **24 clear others**, zero boundary faults, WebP SHA `c37d8155925de2e6cad90140cbe5328b91fa489b7ed4da2c301cd30b8b1ac6fb`; `docs/qa/D236_SENTINEL_WALK6_PILOT_QC.json`.
- Added QA-only `res://scenes/dev/black_lantern_sentinel_d236_walk6_pilot.tscn` with original D209 forest, left D234 4-IDLE and right D236 6-WALK, x3/x1 and pause/flip. **Godot native F6 and style acceptance pending**, not integrated with real battle; only six walk cells, still no attack6/hit3/death6 rich originals.
- Full current handoff `docs/D236_SENTINEL_WALK6_MOTION_PILOT.md`; ordinary live 37/45, #38 QA-only, no changes to active actors, D200/D209 or frozen KARAMBA73.

## 2026-10-18 — D235: user accepts rich six-pose Sentinel WALK visual; source archived

- User explicitly **«принято»** on the new 1536×1024 3×2 richly illustrated skeletal Road Sentinel walk concept with real pointed long SPEAR, layered plate, burgundy cloak and separate amber **wrist-held lantern**. The selected visual direction is locked; retain D234 right-hand handle.
- Saved full-resolution near-original WebP-quality-95 visual reference as `assets/pixel/units/black_lantern_road_qa/road_sentinel_d235_approved_walk_concept_q95.webp.b64` and checksum/report `docs/qa/D235_SENTINEL_WALK_CONCEPT_REF_QC.json` so later project chats can inspect the approved reference without previous-chat media. Original PNG SHA `9fa8e48baed60364411e13e2a58d1549e052bbdc250c26b37933d2081442b181`.
- **NO game animation/production asset was changed:** poster 3×2/background is NOT six individually authored 96px RGBA walk frames, full 25-frame set, or Godot-native PASS. Next six actual walking poses/grounded movement and x1 F6, then attack/hit/death. Existing D229 technical registered atlas and 37-card pool intact.
- Full accepted-art note `docs/D235_SENTINEL_WALK_ART_APPROVAL.md`.

## 2026-10-18 — D234: free-hand lantern attachment and illustrated robe repair

- User observed **D233 FAIL**: skeleton did not appear to hold hanging lantern. Diagnosed source coordinates: original lantern under opposite knee, free hand far right; independent cutout movement made lamp visually float.
- Created reproducible `tools/art/author_road_sentinel_d234_hand_lantern.py`, relocated exact original illustrated lantern under right gauntlet, redrew continuous handle/iron ring to its wrist anchor and composited hand over the ring. Repaired cutout region with mirrored original cloth texture rather than flat paint. Four independent idle image variants, 26 unused empty cells; zero alpha-edge faults. `assets/pixel/units/black_lantern_road_qa/road_sentinel_d234_handheld_idle4.webp.b64`, `docs/qa/D234_SENTINEL_HAND_LANTERN_QC.json`.
- Added `res://scenes/dev/black_lantern_sentinel_d234_hand_lantern_compare.tscn` with old D233 LEFT/new D234 RIGHT, ×1 and ×3 and direction/pause on approved D209. Native F6 and visual approval pending; not a full 25-pose atlas.
- All code/assets for ordinary 37-card run and real D229 technical Sentinel role remain untouched; card #38 still QA-only. `docs/D234_SENTINEL_HAND_LANTERN_ATTACHMENT_QA.md`.

## 2026-10-18 — D233: rich Sentinel 4-frame idle cutout-motion proof, no fake 25-pose completion

- Continued D232 illustrated spear Sentinel visual recovery work without treating user «прододалжай» as artistic F6 approval.
- Added deterministic `tools/art/author_road_sentinel_d233_idle_proof.py`: reads **tracked D232 original source**, masks/sways hanging lantern and outer cloak independently, flickers amber glass, strengthens thin spear-wood continuity, generates **four** distinctive idle-only true RGBA 96px tiles + **26 transparent** slots, lossless 576×480 WebP/B64. Reproduced byte-for-byte from repo source and checked alpha margins/uniqueness in `docs/qa/D233_SENTINEL_CUTOUT_IDLE_QC.json`.
- Added `res://scenes/dev/black_lantern_sentinel_d233_idle_cutout_proof.tscn` with D232 still LEFT vs D233 moving 4-IDLE RIGHT, x3/x1, both directions, pause/resume on exact D209 arena. Native Godot F6 pending. **This is an illustration-cutout motion study, NOT 25 hand-authored full-body poses; walk/attack/hit/death have not been done.**
- No changes to `BattleUnit`, `MisdealUnitAnimationLibrary`, active #38, original D200/D209 art or frozen KARAMBA73. Live Act1 37/45. `docs/D233_SENTINEL_IDLE_CUTOUT_PROOF.md`.

## 2026-10-18 — D232: one high-fidelity Sentinel 96px still and real Godot-scale comparison

- Avoided repeating the D215–D229 error of calling procedural/test-pose sprites visually final. Generated new Style-B long pointed spear/hood/rust-plate/amber-lantern references; rejected decorative multi-panel `25 frames` compositions as NON-Godot animation atlases.
- Isolated **ONE** individual figure from the illustrated reference, cleaned background alpha and nearest-scaled to 96×96. Original 115×129 cutout plus versioned single transparent WebP/Base64 committed as `assets/pixel/units/black_lantern_road_qa/road_sentinel_d232_{reference_cutout,single_96px}.webp.b64`; alpha bounds and lossless verification recorded in `docs/qa/D232_ROAD_SENTINEL_SINGLE_POSE_QC.json`.
- Added `res://scenes/dev/black_lantern_sentinel_d232_art_direction_preview.tscn` (D229 LEFT vs D232 ONE-POSE RIGHT, each x3 and true x1, exact approved D209 forest). **User-native F6/art decision still pending**, no fake 25 pose scenes or full combat claims.
- `MisdealUnitAnimationLibrary` and 37-card ordinary deck remain unchanged; sprite art finality still OPEN for Sentinel and four other role designs. Full handoff `docs/D232_SENTINEL_SINGLE_FRAME_ART_REVIEW.md`.

## 2026-10-18 — D231: Correct D230 premature Sentinel sprite-art 'FINAL' claim

- User explicitly objected that original atlas was much more beautiful than the newly registered sprite and asked what happened. Inspected actual local originals: `пиксельный_атлас_скелета_стража.png` **1254×1254** has far richer armor/cloak/lantern but incorrectly carries an **AXE**, and D221 accepted `лунный_страж_проклятой_дороги.png` **1672×941** has valid long spear but embedded presentation/background. Neither was transformed into transparent 25-frame game atlas; D229 was procedurally painted from geometric code and looks much simpler.
- Corrected acceptance boundary: the user chose D229 over D228 within two TECHNICAL 96px drafts, **not** as permission to abandon the rich final art quality. D230 art-final statement **superseded** by explicit user concern. D230 selected candidate/loader is retained as unused #38-only staging, not a visually finalized approved sprite; 37 cards live unaffected.
- New full handoff `docs/D231_SENTINEL_ART_FIDELITY_CORRECTION.md`. NEXT: verify appealing spear-bearing armor and lantern in single true game-scale frame, not yet another simplistic 25-pose version; then genuinely new high-quality 25-cel asset with native QA and later #38 integration. No actual art or release code changed by this correction.

## 2026-10-18 — D230: User final choice for second D229 Sentinel; exact production animation registration

- User explicitly selected **D229 SECOND (RIGHT) side-by-side Road Sentinel** as final art («давай примем 2 вариант и уже закончим с этим»). **Stop further Sentinel cosmetic passes**; D221 detailed concept remains historical inspiration only, not permission to override current final user selection.
- Promoted the **identical** approved original 25-frame WebP/Base64 atlas into `assets/pixel/units/deck_expansion_v1/road_sentinel_frames.webp.b64`. Source/canonical GitHub re-fetch comparison exact, no resizing or painting changes.
- Registered only `road_sentinel` in `scripts/battle/unit_animation_library.gd`, adding strong original-frame count/uniqueness/padding/unused-tile validation without touching other character art or Act1 card IDs.
- Corrected `scripts/battle/unit.gd` role-specific LEFT-authored atlas flipping for enemy-to-hero target facing; old combat roles behave unchanged.
- Added `res://scenes/dev/black_lantern_sentinel_d230_approved_smoke.tscn` with actual animation library source + final atlas identity check and five synchronized states at 3×/1× in both directions. **Native F6 still not received**, this is engine integration verification pending, NOT another artwork approval vote.
- Full milestone documentation: `docs/D230_ROAD_SENTINEL_FINAL_APPROVAL.md`. #38 still QA-only, Act1 37/45; other 4 enemies require final artwork and real battle route QA; KARAMBA73 untouched.

## 2026-10-18 — D229: side-by-side old/new Road Sentinel native-scale animation gallery

- User instructed continue after D228 art staging without confirming its native F6; retained D228 status as **pending**, NOT implicit PASS.
- Repainted native 96px forge-steel chest planes, segmented pauldron, hood edge and pointed spear highlight on all 25 pose-authored cels. D229 transparent WebP/Base64 original 576×480 6×5, 25 unique+5 empty, zero 2px cell-edge warnings, bit-exact PNG/WebP; 12,880 different RGBA pixels vs D228. Source `tools/art/author_road_sentinel_d229.py`, art `assets/pixel/units/black_lantern_road_qa/road_sentinel_d229_art_candidate.webp.b64`, QC `docs/qa/D229_ROAD_SENTINEL_ART_QC.json`.
- New `res://scenes/dev/black_lantern_sentinel_d229_compare.tscn` side-by-side real x1 plus x3 art comparison (D228 left vs D229 right, all 5 animations and both facing buttons synchronized) on exact approved D209 forest. No new production sprite switching.
- Actual x1 aesthetic improvement remains subtle; final user approved D221 Style B detail bar NOT met/declared passed. Native F6 pending. Keep original armor SPEAR, 5 skeleton roles and 37-card live pool untouched; frozen KARAMBA73 preserved. See `docs/D229_SENTINEL_NATIVE_SCALE_AB_REVIEW.md`.

## 2026-10-17 — D228: Road Sentinel original armor/cloth/spear/lantern pixel art pass

- Continued user's selected original D228 polish pipeline rather than distributing effort across other skeletons; no artwork choices re-opened.
- Reauthored native pixel geometry in **all 25** Sentinel state cels through new self-contained `tools/art/author_road_sentinel_d228.py`: irregular layered forged cuirass and pauldron, ripped oxblood mantle, real narrow steel spear with strapped shaft and short trailing ribbon, metal-caged Gothic amber lantern, while keeping original physically different walk/thrust/hit/death poses.
- Committed QA-only `assets/pixel/units/black_lantern_road_qa/road_sentinel_d228_art_candidate.webp.b64`, `docs/qa/D228_ROAD_SENTINEL_ART_QC.json`; **25 individual frames, 5 fully alpha-clear cells, 0 border warnings**, changed 29,154 RGBA pixels vs D227. Transparent WebP SHA `7ef8f0833a17d06812f7f472b8946f2bdcadc49dd3c0caf28f91adc750663322`.
- Added `res://scenes/dev/black_lantern_sentinel_d228_art_preview.tscn` and its GDScript with 3x/x1 gallery, both facing buttons, five animations on exact D209 forest. **Native F6 and final Style B art acceptance pending**, D227 preserved for comparison; no production sprite registration or real #38 release.
- Added `docs/D228_SENTINEL_ORNAMENTAL_PIXEL_ART_QA.md`, updated source-of-truth handoff. Act1 live 37/45; D196/D200/D209, boss XIII and KARAMBA73 untouched.

## 2026-10-17 — D227: Native 25-frame original Sentinel detail repaint and F6 staging

- User «хорошо» approved proceeding from D226 screenshot feedback; NOT final D226 art acceptance.
- Enhanced 25 individually posed Sentinel sprite cels with actual 96px-authored asymmetric plate armor, skull depth, mottled oxblood layered cloth, reinforced spear tip, moved iron-caged separate amber hanging lantern, guard boots; same authentic walk/thrust/hit/death pose logic. No image generator's wrong-role panel imported, no source sheet resampling.
- Added new versioned `tools/art/author_road_sentinel_d227.py`, QA asset `assets/pixel/units/black_lantern_road_qa/road_sentinel_d227_art_candidate.webp.b64`, `docs/qa/D227_ROAD_SENTINEL_ART_QC.json`. Offline validated **576×480 RGBA, 25 distinct authentic frames, 5 alpha-empty cels, zero 2px edge warnings**; WebP SHA `f1b50b919c76f5af9173ea33c77e484188077dbd72aee98110329210d84f7fbc`.
- Added `res://scenes/dev/black_lantern_sentinel_d227_art_preview.tscn` for two facing directions and all five animation states on approved D209 forest. **Native Godot F6 and polished D221 art fidelity acceptance PENDING.**
- D226 candidate preserved, runtime Battle/UnitData/RunState/forest/other 37 live cards/KARAMBA73 unchanged. Full checkpoint: `docs/D227_SENTINEL_PIXEL_FIDELITY_QA.md`.

## 2026-10-17 — D226 native screenshot result and D227 fidelity gap

- User sent actual Godot screenshot of `black_lantern_sentinel_d226_art_preview.tscn`: accepted D209 arena and both 3×/1× Sentinel views visible; shown `ХОДЬБА · ← ВЛЕВО` with no red QA error. Confirmed **gallery loads and left-facing walk pose displays**; cannot infer complete 5-state animation/right-facing PASS from a still.
- Art inspection: D226 is still visually technical/simplified compared to selected D221 highly detailed style-B armored spear Sentinel — thin/plain skull/chest shapes, flat iron, simple square lamp and insufficient native x1 detailing. **NO final-art acceptance**. Next is genuine artwork improvement to all 25 native 96px poses, not interpolation, forced rescale or toggling pixel filter. Original D226 retained for comparison.
- Only documentation changed in this pass. No production asset/animation library, arena, Battle, card pool, or immutable KARAMBA73 changed.

## 2026-10-17 — D226: Sentinel B-style native pixel art and new two-facing F6 scene

- User responded «все ок. давай дальше» to the D225 left/right Bearer gallery test; noted user-reported direction QA PASS, not full final-art/gameplay integration.
- Art generation initially produced a wrong Oil Acolyte presentation board; REJECTED with no import or misleading sprite claim.
- Authored new original per-frame Road Sentinel **96×96** pixel details using existing D215 pose/movement joints with rich rust-red cloth, deep hood and layered copper iron; kept real pointed spear + small amber lantern. Full **25 separate poses**, 5 empty/transparent unused slots, **0 edge warnings**, no rescaling-induced blur. `tools/art/author_road_sentinel_d226.py`, `assets/pixel/units/black_lantern_road_qa/road_sentinel_d226_art_candidate.webp.b64`, and machine-readable `docs/qa/D226_ROAD_SENTINEL_ART_QC.json`.
- Dedicated `res://scenes/dev/black_lantern_sentinel_d226_art_preview.tscn` + GDScript with both left/right directions, enlarged/native views, all five states on exact D209 arena. **User-native F6/final art fidelity acceptance pending.**
- Added `docs/D226_SENTINEL_STYLE_B_ART_QA.md` and updated context. No live sprites, Battle, deck #38, D196 surf, D200 card art, D209 arena, DS2 or frozen KARAMBA73 changed.

## 2026-10-17 — D225: Both-direction Lantern Bearer art gallery for native QA

- User D224 Godot screenshot confirms original accepted shield-and-handheld-lantern B art loaded at x3 and x1, with shield-attack shown and no red QA error; it does not prove every state or both directions.
- User asked whether animation was bidirectional and agreed to add preview controls. Read `scripts/battle/unit.gd` target-facing code; actual battle already uses `art_sprite.flip_h` but the isolated D224 gallery did not.
- Added `← ВЛЕВО` and `ВПРАВО →` buttons to **same** D224 Godot QA scene script; both sprites mirror together, label indicates active direction, start facing left toward heroes. No separate 25 frames needed. **Native Godot after change pending.**
- Reconfirmed both previews already use `TEXTURE_FILTER_NEAREST` and x3 integer scale; visible softness is inherited from downsampling original 1374×1145 illustration into 96px frames, so did not claim a fake filtering fix or modify locked art.
- Added `docs/D225_BEARER_FACING_PIXEL_CLARITY_QA.md` and aligned handoff/state/roadmap/decisions. No production Battle, source image, live 37-card pool or KARAMBA73 change.

## 2026-10-17 — D224: approved original 25-pose Bearer art preserved, standalone native grid QA

- User approved D223 corrected Bearer design («да все ок») and new dark-fantasy style-B 25-pose shield/hand-lantern original image («подходит»). Saved selected **1374×1145 PNG-visible pixels losslessly as WebP/B64** in GitHub QA asset `lantern_bearer_d224_approved_original_lossless.webp.b64`; PNG and WebP origin hashes in `docs/D224_LANTERN_BEARER_APPROVED_ART_QA.md`.
- Adaptive-repacked the image to Godot 576×480 6×5×96px and committed `lantern_bearer_d224_approved_repacked_candidate.webp.b64`: 25 unique pose cels, 5 empty clear slots, 0 new 2px border failures, byte-verified against GH upload. The source layout includes **overlapping neighboring cel artwork**; cropping may lose individual source pixels, so these metrics are technical QC only, not native art QA approval.
- Added reproducible `tools/art/inspect_and_repack_lantern_bearer_d224.py`, QA source/region data `docs/qa/D224_LANTERN_BEARER_ART_QC.json`, and isolated original-style Godot gallery `res://scenes/dev/black_lantern_bearer_d224_art_preview.tscn`, with 3×/1× state buttons; **Godot F6 PENDING**.
- No changes to older D216 candidate, active animation library, real Battle, approved D209 arena, RunState 37-card pool, D196 waves, DS2, sealed boss or frozen KARAMBA73. D224 documentation added and handoff updated.

## 2026-10-17 — D223: corrected Lantern Bearer shield + separate lantern visual candidate

- After D222 rejected staff-bearing generated layouts, produced a new style-B Bearer composition and a cleanly **cropped, text-free character reference** `Misdeal_D223_Lantern_Bearer_Concept_B_Portrait.png` (388×386). Heavy iron-banded plank shield in one hand and an amber lantern in the separate free hand; no staff or spear. The background is still baked into the concept image.
- Presented design to user for **visual approval pending**. Not a native transparent atlas/25 frames, not committed as game art, no QA sprite replacement or card #38 release. Authored `docs/D223_LANTERN_BEARER_CORRECTED_CONCEPT.md` with source/crop SHA and next production gate.
- Retain D221 accepted Sentinel B look, D209 exact forest, normal pool 37/45 and frozen KARAMBA73.

## 2026-10-17 — D222: Lantern Bearer final-appearance concepts blocked by art QA

- After user requested to continue, attempted three B-style Lantern Bearer illustrations. All mistakenly added a long staff/diagonal pole and mounted lamp on wooden shield rather than separate heavy hand-carried lantern; assistant rejected concepts without requesting user accept compromised design. Those image panels contain simulated frame sheets and are **not actual 25-cel original sprites**.
- Logged precise rejection and next standalone full-body character look in `docs/D222_LANTERN_BEARER_FINAL_ART_REVIEW.md`; no art binary, Godot code, UnitData or release pool changes. Sentinel B look approval preserved; #38 QA-only, 37/45 cards live.

## 2026-10-17 — D221: group style B and detailed Sentinel character art accepted

- User selected illustration **B** as the cohesive dark-fantasy pixel direction for all 5 skeletons and replied «отлично» to the separately rendered plated/hooded long-spear Road Sentinel with suspended lamp.
- Approved the **visual character direction only**. The multi-scale concept image includes scene background and labels, **NOT a production 25-frame 6×5 transparent atlas**; no game art bytes or runtime animation registration changed.
- Added `docs/D221_SENTINEL_FINAL_STYLE_APPROVAL.md`; next character visual concept is Lantern Bearer in the same style, followed by real source-cel repaint/user approval. Live Act1 37/45, all other scenes and KARAMBA73 preserved.

## 2026-10-17 — D220: Isolated D219 user OK and hard final-art replacement gate

- User replied «все ок» after D219 standalone Lantern Archer preview F6 request. Treat as user-reported QA success only, not a full five-role motion video/production art acceptance.
- User explicitly asked whether five simple character sprites would later be replaced; confirmed YES. Locked that D215–D219 procedural 25-cel atlases are **temporary QA versions** and that ALL FIVE must be newly drawn to production dark-fantasy pixel-art quality, with real-size composition approval on D209 exact chosen forest BEFORE connecting finished characters into active battle/card #38. Preserve role-specific weapons/features, authentic 25 poses, alpha/foot QC; no upscaling or recycled skeleton sprites.
- Added `docs/D220_BLACK_LANTERN_FINAL_SPRITE_REPLACEMENT_GATE.md`; all changes to docs only. Act1 live 37/45, `RunState` and frozen KARAMBA73 unchanged.

## 2026-10-17 — D219: fifth original Lantern Archer 25-frame candidate and F6 gallery

- User gave positive feedback «отлично» after D218 Guide F6 request. This permits proceeding; native D218 full five-state motion still has no supplied detailed log.
- Created genuine QA-only 25-frame `lantern_archer` pixel-art atlas with curved bow, quiver, amber lantern, specifically differentiated six-frame draw/loose animation, two-grounded-step walk, recoil and collapse. Correct 576×480 alpha 6×5/96px in `assets/pixel/units/black_lantern_road_qa/lantern_archer_d219_candidate.webp.b64`, original reproducible `tools/art/author_lantern_archer_d219.py`.
- Addressed original bottom-bleeding death poses and unnatural upright quiver before export. Offline: 25 distinct nonempty, 5 unused transparent, zero 2px-border flags; GitHub Base64 exact text equality verified against local QA output.
- Added **QA-only** `res://scenes/dev/black_lantern_archer_animation_preview.tscn` / GDScript showing 3×/1× on accepted D209 arena with strict live image validation and five animation controls. Native F6 pending. No live sprite library, Battle, UnitData, projectile, card pool or KARAMBA73 changes. Detailed `docs/D219_LANTERN_ARCHER_ANIMATION_QA.md`.

## 2026-10-17 — D218 original towering Guide art/source and QA-only F6 gallery; D217 native post-fix PASS

- User replied «все ок» after the D217 original SVG death border fix and exact Godot F6 retest request. Treat D217 isolated user-native QA as PASS, not real combat.
- Added `tools/art/author_extinguished_guide_d218.py` (original 25 hand-directed pixel-frame configurations) and `assets/pixel/units/black_lantern_road_qa/extinguished_guide_d218_candidate.webp.b64`: 576×480 lossless alpha/WebP B64, 25 distinct populated cels, 5 entirely unused, zero offline alpha-boundary warnings after correcting original death drawing on extended canvas. Model has ragged large mantle, irregular armored shoulders, three chained lanterns on metal yoke, heavy attack/collapse.
- Added `scripts/dev/black_lantern_guide_animation_preview.gd` + `scenes/dev/black_lantern_guide_animation_preview.tscn`: exact D209 forest, original 1.8× Guide next to 1× Bearer at matched floor level, 2.8× detail and five QA state buttons with strict on-load checks. User-native D218 F6 pending; not a final battle-art approval. `docs/D218_EXTINGUISHED_GUIDE_ANIMATION_QA.md`.
- No production animation registry, collider, five-enemy stats, light bonuses or card pool changes; baseline 37/45 and KARAMBA73 remain safe.

## 2026-10-17 — D217 Godot border FAIL repaired in SVG art source

- User-native D217 F6 screenshot showed red QA FAIL on 0-based death row4 col4 and col5; backdrop D209 loaded fine. Investigated committed SVG and found exactly two late-death rib strokes extending into y94–96 outside the approved 96px-cell margin.
- Fixed only these SVG strokes in `assets/pixel/units/black_lantern_road_qa/oil_acolyte_d217_vector_candidate.svg` (commit `a8a80f1`). No tolerance changes to Godot's 25-frame/5-empty/border validator; post-fix GitHub geometry scan shows 25 groups and no predicted alpha-safe border violations. **Native Godot F6 recheck still pending.**
- Separate user D216 screenshot shows Lantern Bearer gallery renders at 3× + 1× and shield attack frame without red failure; five-state full artistic acceptance still not documented. All runtime scenes, card pool and KARAMBA73 unchanged.

## 2026-10-17 — D217: Oil Acolyte third original animation role, standalone QA only

- Drew a new 25-pose (idle4/walk6/attack6/hit3/death6) 576×480 RGBA Oil Acolyte **raster** candidate: light skeletal ritualist with separate green oil bottle, tiny amber belt lamp and curved open **sickle** instead of an early cleaver-like blade. Offline Pillow QA after edge fixes: 25 distinct visible, five transparent unused, zero edge contacts. This local raster PNG/WebP/B64 plus reproducible authoring code is available in a conversation ZIP, not committed as engine bytes.
- Added a **separate** original editable, transparent 25-state 576×480 SVG vector-cel QA candidate in GitHub: `assets/pixel/units/black_lantern_road_qa/oil_acolyte_d217_vector_candidate.svg`. Its graphics are **not byte-identical** to the raster candidate; do not substitute one QA result for another.
- Added `scenes/dev/black_lantern_oil_acolyte_animation_preview.tscn` and script; renders GitHub SVG using Godot SVG image decoder, does native post-decoding alpha/25-unique/5-blank/border inspections and displays all five states on the D209 accepted forest at 3× and 1×. **Godot F6 pending**.
- No new oil-burning mechanics, no modifications to `UnitData` stats, production animation library or live battle. D216 Bearer native F6 **still pending**, D215 Sentinel user accepted QA; deck remains 37/45, KARAMBA73 untouched. Detailed `docs/D217_OIL_ACOLYTE_ANIMATION_QA.md`.

## 2026-10-17 — D216: native D215 OK and QA-only 25-cel Lantern Bearer animation art

- User replied **«все ок продолжай дальше»** after D215 Road Sentinel animation gallery review; record user-native standalone gallery QA OK, not #38 battle release.
- Drew completely new flat pixel-art **Lantern Bearer** 576×480 RGBA row-per-state (idle4, walk6, attack6, hit3, death6), 25 individually articulated poses with wooden barricade shield and separately swinging amber lantern; 5 transparent unused cells and **zero border contact warnings** after shifting last falling poses.
- Committed lossless WebP/B64 under **QA-only** `assets/pixel/units/black_lantern_road_qa/lantern_bearer_d216_candidate.webp.b64`, confirmed GitHub encoded bytes match local source, source `tools/art/author_lantern_bearer_d216.py`, plus `res://scenes/dev/black_lantern_bearer_animation_preview.tscn` and controller. F6 native visual PASS **NOT YET REPORTED**.
- No shield mechanics, UnitData stat changes, production SpriteFrames registration, battle logic or regular deck changes. Detailed `docs/D216_LANTERN_BEARER_ANIMATION_QA.md`; Act1 37/45 and frozen `КАРАМБА73` preserved.

## 2026-10-17 — D215: First genuine spear Sentinel 25-frame QA candidate and native animation gallery

- Produced original 576×480 RGBA 6×5 atlas for D211 user-selected armored `road_sentinel`, through authored native-pixel limb/armor/spear/lantern cels rather than rescanning the rejected 5×5 axe sheet. **25 unique nonempty poses**, 5 alpha-empty, **zero cell-margin warnings** after death sprite adjustment; correct animation rows (4/6/6/3/6). First draft artistic fidelity is intentionally not described as user-approved.
- Committed lossless WebP/Base64 `assets/pixel/units/black_lantern_road_qa/road_sentinel_d215_candidate.webp.b64` and the reproducible offline `tools/art/author_road_sentinel_d215.py`. GitHub B64 matches generated source exact bytes.
- Added isolated F6 `scenes/dev/black_lantern_sentinel_animation_preview.tscn` and GDScript gallery, loads accepted D209 backdrop, performs cell checks and presents 3×/1× animations with state buttons. **Godot native test and final art sign-off pending**; no live animation library, battle scripts, UnitData or card pool changed.
- Current art QA gate: `docs/D215_SENTINEL_NATIVE_ANIMATION_QA.md`. Preserve accepted D200/D209 artwork and KARAMBA73. Live Act1 **37/45**.

## 2026-10-17 — D213/D214: Canonical original-animation master, full Lantern Bearer production spec

- User chose **D211 Armored Spear Sentinel option A** («а»), concept silhouette LOCKED only; five final sprite atlases remain uncreated/unapproved.
- Read actual `scripts/battle/unit_animation_library.gd` and found old chat's D212/D213 **sequential row-major** atlas layout contradicts the real per-state-row loader. Documented correct 576×480 RGBA, 6×5 cells, `idle4+2empty` / `walk6` / `attack6` / `hit3+3empty` / `death6`, 25 authored cels in `docs/D213_BLACK_LANTERN_MASTER_ANIMATION_BRIEF.md`. Do not use contradictory old chat diagram.
- Added `docs/D214_LANTERN_BEARER_PRODUCTION_SPEC.md`: thick-boned shield/plank escort with heavy lantern, detailed 25 individual animation-pose instructions, row-level correct Godot layout, alpha margins/leg placement/source-art/orientation QA and acceptance conditions. **Art brief only; no new shield gameplay.**
- Synchronized docs/DECISIONS, ROADMAP, PROJECT_STATE, HANDOFF and INDEX to preserve user approvals across chats. **No `.gd`/`.tres`/runtime sprite assets modified; Act1 37/45; D209 accepted forest and KARAMBA73 untouched.**

## 2026-10-17 — D211: Spear Sentinel A/B illustrated alternatives (art direction only)

- Created two isolated pixel-art **character silhouette concept crops**, both correctly show a LONG SPEAR unlike rejected D205 axe: A armored pauldron/lantern on shaft and B ragged hood/lantern on shaft. Comparison board `Misdeal_D211_Road_Sentinel_Concept_Options.png` contains native 96px cell scale sanity checks; source and board exist as conversation art only.
- **No real 25-frame atlas**, no isolated-alpha sprite and no native character motion approval; both diagonal spears reduce readable body size when forcing 96×96. User design choice A/B pending; next actual production needs new cel-accurate spearman, not cropping the concept sheet.
- Added `docs/D211_ROAD_SENTINEL_SPEAR_CONCEPT_OPTIONS.md` with strict exact-art/animation gate. No combat, card pool, accepted D209 arena or frozen KARAMBA73 changes.

## 2026-10-17 — D210: User-native D209 forest layout PASS; five-animation-sheet art audit

- User supplied screenshot of `black_lantern_road_arena_visual_preview.tscn` with correct third forest artwork, 3 hero + 5 enemy proxies, 2 legible light pools and replied «все ок». **D209 Godot visual-composition PASS** (not actual sprites/combat).
- Inspected all five D205 skeleton 5×5 concept atlases and their technical 6×5 remaps. Created conversation-only `Misdeal_D210_Animation_Review.png` and a QA ZIP/JSON summarizing states and frame-boundary warning counts 13/20/24/21/13; warns of Sentinel axe vs approved spear, missing distinctive bearer rig and oil-acolyte silhouette work. Art remains blocked; original animations not yet approved.
- Added `docs/D210_BLACK_LANTERN_ANIMATION_ART_QA.md` with acceptance contract; no new production sprite bytes, card pool changes, live combat wiring or changes to approved forest artwork. Baseline **37/45**, KARAMBA73 frozen.

## 2026-10-17 — D209: user-selected exact forest arena added to GitHub, native QA scene

- Imported **exact previously user-selected third** moonlit forest source as 1280×720 WebP/Base64 `assets/pixel/battle/arenas/black_lantern_road_arena_selected_v1.webp.b64`; 170,424 decoded bytes. Verified fetched GitHub blob SHA matches independently computed export Git blob SHA `6fad8192e4e2a9baa308db82e0ce84beeeb167ad`. No new art generation or substitute.
- Registered `black_lantern_road` in existing `scripts/battle/authored_backdrop.gd` loader without redirecting existing arenas, normal Battle scene or ordinary card offers.
- Added QA-only native `res://scenes/dev/black_lantern_road_arena_visual_preview.tscn` with the exact forest background, actual D206 lanternlight geometry/cue under 3 hero/5 enemy foot-contact envelopes (2× Guide), floor and pause controls. **Godot F6 not yet run**; not a playable card, rendered skeleton animation or art signoff.
- Details, hashes and next user test `docs/D209_BLACK_LANTERN_ARENA_NATIVE_QA.md`. D208 +22% speed trial remained reverted to +16%; live Act1 37/45 and frozen KARAMBA73 untouched.

## 2026-10-17 — D208 native QA PASS and local balance rollback

- User-provided Godot screenshot: D208 +22% scoped light trial **54/54 functional PASS**; 54 wins, zero defeats/timeouts, unchanged average HP 80/70/74%, worst HP 52/30/44%, and 13.2/14.6/13.3-second mean battles compared with D207 +16% (rounded displayed metrics).
- Measured actual attack exposure: **635 real enemy attacks, 59 under light (9.3%)**; 90 warnings, 11,433 active frames, 15,510 enemy-buffed frames, maximum 3 simultaneously lit. Increased raw attack-speed multiplier did not yield measurable aggregate difficulty difference at display precision.
- **Reverted +22% to prior validated +16%** in `scripts/battle/black_lantern_light.gd` (commit `cc624e3`), retaining D208 instrumentation for future route/zone timing analysis. No new post-revert instrumented native F6 is claimed.
- Next focus exact approved moonlit-forest backdrop/5 original skeletal atlas corrections and native readability, not stat inflation. Existing releases and KARAMBA73 untouched.

## 2026-10-17 — D208: Native D207 54/54 baseline and local light-risk pass

- User's real Godot screenshot confirms D207 54/54 completed, 54 wins, no party defeats or timeouts; 18 wins each by class and party size. HP avg 80/70/74%, worst 52/30/44%; individual deaths 0/2/4, durations 13.2/14.6/13.3s. Light 90 telegraphs, 11,434 active frames, 15,502 buffed-enemy exposure frames, max three buffed. Distinguish functional PASS from accepted difficulty/art.
- Made one controlled local change: `BlackLanternLightController.ATTACK_SPEED_MULTIPLIER` **1.16 → 1.22** for *lit enemies only*, no five-enemy global stat inflation or changes to existing live battles.
- Extended existing D207 54-case F6 matrix to label D208 and count *actual light-buffed enemy attacks* from existing `BattleUnit.diagnostic_attack`; new D208 Godot run pending. Full before/after source/QA notes: `docs/D208_BLACK_LANTERN_BALANCE_PASS.md`.
- Act1 stays 37/45, `КАРАМБА73` preserved, new arena/skeleton art still not imported/accepted.

## 2026-10-17 — D207: Native D206 contract PASS, isolated 54-case battle matrix staged

- User supplied **green native Godot F6 screenshot** confirming D206 five new UnitData, two five-enemy formations and enemy-only temporary light-buff/reset after typed-array fix.
- Added `scripts/dev/black_lantern_road_battle_matrix.gd` + `scenes/dev/black_lantern_road_battle_matrix.tscn`: deterministic **54 cases** with actual BattleUnit AI, 2 formations, Knight/Ranger/Mage, solo/duo/trio and 3 tactical orders, plus D206 scoped lanternlight. Captures wins/losses/timeouts, surviving HP, durations, casualties, illuminated enemy exposure, movement/clamp and buff cleanup.
- This is **diagnostic QA only**; battle simulation runs invisibly so no unfinished original enemy art is displayed or replaced by recycled sprites. No regular pool/real Battle route/source mechanics touched. D207 native F6 pending; code/source checks are not gameplay balance approval. Full contract: `docs/D207_BLACK_LANTERN_BATTLE_MATRIX.md`.
- Preserve existing live Act1 37/45, D196 waves and frozen KARAMBA73 checkpoint.

## 2026-10-16 — D206 hotfix: typed lanternlight arrays in Godot 4.7.2

- User-native F6 screenshot: runtime error in `scripts/battle/black_lantern_light.gd:109`, `Trying to assign an array of type "Array" to a variable of type "Array[Vector2]"`. Root cause was the conditional `get_pool_centers() if active else []` promoting the empty branch to an untyped array.
- Updated the staged encounter-only controller: initialize a strictly typed `Array[Vector2]` first, conditionally populate it, and avoid conditional expressions for typed zone arrays/returns. **Only the isolated QA light controller was changed**; regular battle remains untouched.
- Fixed in GitHub commit `9f751e7`; source review completed, **Godot-native F6 re-test pending**. Do not mark D206 smoke passed until user re-runs `res://scenes/dev/black_lantern_road_contract_smoke.tscn`.

## 2026-10-16 — D206: New five-enemy encounter data and scoped lanternlight source (QA-only)

- Created five **original** unbalanced `UnitData` candidates for `extinguished_guide`, `lantern_bearer`, `road_sentinel`, `oil_acolyte`, `lantern_archer`, plus a standalone `EncounterData` with two five-unit formations within existing battle bounds.
- Implemented independent, deterministic `BlackLanternLightController` (two moving light pools, telegraph, enemy-only temporary attack-interval multiplier, cleanup/reset). **Not wired into live battle or cards**; provisional parameters pending art and native balance.
- Added Godot F6 `black_lantern_road_contract_smoke.tscn` to verify resource identity, formations, buff scope and cleanup. Source committed, native run **NOT CONFIRMED**.
- Converted the user-selected exact option-3 forest scene to local 1280×720 WebP; exact original bytes and conversion hashes documented. **Neither local bitmap nor unresolved 5-role art candidates imported into GitHub.** Existing #34–#37, D196, DS2, Fate Spread and fixed `КАРАМБА73` backup preserved.
- Full contract and next handoff in `docs/D206_BLACK_LANTERN_ENCOUNTER_STAGING.md`. Live Act1 stays **37/45**, #38 QA-only.

## 2026-10-16 — D205 hotfix: Godot 4.7 parser type inference in lantern preview

- User screenshot showed Godot 4.7.2 parse error at `black_lantern_road_light_preview.gd:121`: implicit `opacity` inference from `abs(sin(...))` failed. Fixed with explicitly typed `float`, `absf()` and typed `v`/`eased` to prevent nearby inference issues. **Native re-test still pending**; change limited to isolated dev scene, no combat behavior or card pool changes.

## 2026-10-16 — D205: Selected forest artwork and isolated moving-lanternlight QA preview

- User selected **A: dead-forest bend** geography and then **the third** of 3 finished forest arena images (`лунная_дорога_через_туманный_лес.png`, 1672×941). Preserve as the selected scene source; no bitmap upload/engine stage claimed.
- Inspected five recent character concept sheets, each 1254×1254 RGBA in 5×5 format; remapped them offline to 576×480 6×5 candidate atlases, 25 distinct nonblank cells each with five blank cells. Detected 13/20/24/21/13 source-cell boundary risks and Sentinel's axe instead of approved spear. The generated animation QA pack is a chat artifact, not activated production media.
- Added offline developer helper `scripts/dev/stage_black_lantern_art.py` for deterministic candidate staging. **No new art bytes committed or live `unit_animation_library.gd` roles changed.**
- Added stand-alone QA-only `res://scenes/dev/black_lantern_road_light_preview.tscn` and controller. Two travelling pools, warning and pause button are demo-only; no combat buffs/damage/spawn/routing. Native F6 **NOT RUN**.
- Captured exact gates in `docs/D205_BLACK_LANTERN_ASSET_AND_LIGHT_STAGING.md`. Act1 **37/45**, #38 remains QA-only, `КАРАМБА73` frozen checkpoint untouched.

## 2026-10-16 — D204: Present three composition-only Black Lantern arena geographies

- Audited active repository and applied the four supplied DARK FORGE skill briefs. Rejected two accidental roadmap/infographic generations as unsuitable arena artwork; no incorrect bitmap enters the game.
- Created three distinct **conversation-only** 1280×720 pixel-style blockout PNGs: dead-forest bend, peat ford with dry central combat strip, and broken toll gate. Verified pixel dimensions and inspected the composition. These are technical **layout drafts**, not production background art and not user-approved assets.
- Documented A/B/C concepts and exact next art-approval gate in `docs/D204_BLACK_LANTERN_ARENA_BLOCKOUT_OPTIONS.md` and canonical handoff. **No runtime source/assets/Act1 pool changed**; frozen KARAMBA73 untouched, #38 still QA-only, Act1 37/45.

## 2026-10-16 — D203: Specialist-skill review of Black Lantern arena composition and combat clearance

- Read three user-supplied dark-fantasy designer, game-artist and developer SKILL.md archives and the art-style/QA references; project rules still override defaults.
- Rejected repeated fortress-on-hill/viaduct castle-scene generations as **not genuinely distinct** dark-forest arena options. No unapproved art imported.
- Verified existing D201 option #2 PNG at native 1280×720 and created a **conversation-only transparent staging-overlay test** with 3 hero proxies, 5 enemy proxies (2× Guide) and illustrative twin amber lantern zones. Floor region is derived from actual `battle.gd` coordinates; this is NOT Godot native F6 or implementation of the light mechanic.
- Documented 3 meaningful environment alternatives and artist/developer release criteria in `docs/D203_BLACK_LANTERN_ARENA_ART_QA.md`. Live Act1 remains **37/45**, card #38 QA-only, original D200 art and KARAMBA73 frozen restore branches unchanged.

## 2026-10-16 — D202: Freeze KARAMBA73 full GitHub-tracked project checkpoint

- User requested an explicit whole-project/context restore point tied to the recovery word **КАРАМБА73**.
- Frozen snapshot branch: `backups/KARAMBA73-2026-10-16`, including **all tracked** game code, scenes, Resources, `.webp.b64` art, `project.godot`, current docs and full Git commit ancestry. Source game mechanics and artwork unchanged by D202; only manifest/handoff/status/decision/index documentation added.
- Created `docs/checkpoints/KARAMBA73_2026-10-16.md` with the exact saved milestone (live 37/45, #38 QA-only, D200 art accepted, D201 arena approval pending) and **non-destructive** future restore steps: safety branch from then-current `main`, new commit using saved Git tree, no force push.
- Pending D201 concept art images produced in chat are **not part of the tracked game state**; they are not silently substituted as approved arena assets. User's untracked local files/caches likewise are not included in a GitHub snapshot.

## 2026-10-16 — D201: Record native card-art approval and start arena art selection

- User replied «вск ок» after requested native F6 preview of the exact D200 chosen third Black Lantern Road 448×274 card image. Mark **user-reported native card-art approval**; no independent Godot screenshot/log received.
- Next production stage is **2–3 original 1280×720 actor-free arena visual options**, clear road battleground with hanging lamps positioned outside fighter lanes. User must select one before it becomes the battlefield background.
- No gameplay, scripts, live deal registration, selected card art or opponent assets changed in this checkpoint; Act1 stays **37/45**, #38 remains QA-only.

## 2026-10-16 — D200: Install user-selected THIRD lantern-road card art for QA-only review

- User chose **third** of three newer standalone illustrated Lantern Road scenes after approving the five original skeletal enemy designs. Preserved exact chosen image (`лунный_марш_скелетного_легиона.png`) and exported it to text-free **448×274 WebP/Base64**. No rerender, replacement art or text in bitmap.
- Committed `assets/pixel/card_unification_v1/run/black_lantern_road_selected_v1.webp.b64` and strict cached `scripts/ui/card_unification_v1.gd` card-ID override; unchanged existing art catalog/UI.
- Added **QA-only** `resources/cards/black_lantern_road.tres` (Tier1 combat, encounter target still blank) and F6 `res://scenes/dev/black_lantern_road_card_preview.tscn`. It verifies exact 448×274 asset and confirms #38 is NOT in the 37-card live pool.
- **Native art preview QA pending**; arena, five original animation atlases and moving light zones are next. No gameplay/balance/#37 or Fate Spread edits.

## 2026-10-16 — D199: Approve Black Lantern Road five-skeleton concept for card #38

- User selected **gameplay proposal 3**, «Дорога чёрных фонарей» (Tier1 combat), then first among 3 moonlit forest-road image options. Rejected artificial detail noise and required Act1's skeleton-first enemy theme and **more than 3** actual enemy combatants.
- User then approved a cleaner road-scene revision and requested a **roughly 2×-height, truly distinct giant Lantern skeleton**. Last generated encounter/character sheet features **5 new skeletal roles** (large Погасший проводник; Носильщик фонаря; Страж дороги; Масляный служка; Стрелок фонарей). User approved with «последняя концепция подходит».
- Locked these choices in `docs/DECK_EXPANSION_D199_BLACK_LANTERN_ROAD.md`, `docs/DECISIONS.md` and the active roadmap/handoff. Moving, telegraphed lanternlight zones are the unique planned local mechanic; timings/damage stats still not implemented or balanced.
- **Reference sheet contains labels, therefore is NOT an approved runtime card bitmap or animation atlas.** Next production: clean standalone text-free 448×274 scene, walkable arena and five 25-pose original enemy sprites, with explicit art and Godot QA gates.
- **No runtime code or images modified by this documentation phase.** Live Act1 stays **37/45**, D198 released; card #38 remains concept-approved but not live.

## 2026-10-16 — D198 closeout: user-native card #37 release PASS; next D199

- After the requested Godot F6 full-pool `black_crossing_release_smoke.tscn`, the user replied **«все ок»**. Record **user-reported native release PASS** (not an independent engine log/screenshot). D197 Battle→Reward→Table route was already user-confirmed.
- `black_crossing` #37 is fully released in the **37/45** Act 1 pool. D191 54/54 combat still applies; D196 wave VFX remains the user's accepted-for-now presentation. No runtime code/art modifications in this closeout.
- Reconciled active project state, roadmap, encounter QA spec, decisions, visual registry, index and canonical handoff; next task **D199 gameplay concept choices for card #38** (8 cards remaining to reach 45).

## 2026-10-16 — D198: Black Crossing released into the 37-card Act 1 pool

- User confirmed the D197 native route (preflight → real battle → reward → table) with «Все ок». D196 surf is the approved current baseline for continued development; D191 native battle matrix 54/54 remains valid.
- Registered `black_crossing` as live Act1 **#37/45** in `RunState.ACT1_CARD_IDS`; card/encounter resource, scene art, original Ferryman/Drowned animation atlases and scoped wave mechanics unchanged.
- Updated D151, D152, D153, Bone Shepherd, D188 diagnostic/battle/release smoke guards, and legacy card/playtest previews for a **37-card** pool.
- Added `scenes/dev/black_crossing_release_smoke.tscn`: checks 37 unique real cards, originals, real full-pool random Tier1 offers across 80 seeded samples (NOT a forced two-card fixture), choice/completion/Fate Spread and sealed boss XIII.
- **Native D198 release smoke pending** — code in `main`, not yet a Godot PASS. Next: F6 the new scene; upon native PASS move to card #38.

## 2026-10-16 — D197: Black Crossing #37 release-route preflight

- User elected to leave D196 wave VFX as the current baseline and continue progression rather than tune surf further. D196 rendering and D191 battle logic untouched.
- Audited real Battle victory → Reward screen → RunState.complete_active_card() → Table code path. This is a source review, **not** native route confirmation.
- Added `scenes/dev/black_crossing_release_preflight.tscn` with production RunState/asset/encounter/deck/XIII audits and one button to launch real Black Crossing Battle→Reward→Table. Updated the existing Black Crossing playtest to support both QA-only 36/45 and future released 37/45 without changing its encounter routing.
- Kept `black_crossing` outside the ordinary random pool until native real reward route sign-off; D197 Godot preflight/result still pending. No gameplay or approved art changes.

## 2026-10-16 — D196: Advance Black Crossing breakers farther onto intact pier

- User native D195 screenshot: smoother foam, but the waves look static; requested a much more substantial forward-moving storm surge.
- Rendering-only: warning waterline advances from -91 to -62px relative to the foot contact; 1.6s impact begins continuously at -62px, covers 94px on screen rather than 37px, and then spreads semi-transparent, physically bounded runoff with moving broken foam across planks.
- No hitbox, warning/rest/slow timing, 43px left push, -30% movement, encounter stats, sprites, approved art or deck changes; D191 native 54/54 gameplay PASS remains valid. D196 visual F6 + real reward→table still required. Act1 36/45.

## 2026-10-16 — D195: Organic storm foam and breaker decay

- User native D194 Godot screenshot: wave size is an improvement, but evenly spaced light-blue triangular peaks look artificial; requested a professional animation pass.
- Rebuilt **render-only** foam from continuous asymmetric wave contours and three soft rounded irregular clusters per breaker. Denser 72-sample geometry, multiple flowing frequencies, quieter cold-blue tones, foam flecks, and visible wash/recede phase replace repeated polygon teeth.
- No changes to storm art, character animations, encounter balance, floor, wave hit lanes, 43px push, 30%/1.6s slow, or battle results. D191 **native 54/54** remains valid; D195 visual F6 and real reward→table route still require user confirmation, so live Act1 stays 36/45.

## 2026-10-16 — D194: Replace rejected spray scratches with true rolling breaker silhouette

- User D193 Godot screenshot and feedback: prior fragmented foam looked like tiny pale scratches on the deck despite the massive storm; not approved. D192 long turquoise banner was also rejected.
- Rebuilt encounter-only wave rendering as three offset overlapping storm swells with tapered 3D-like faces, raised and curling pale foam tops, animated chop, impact spray and a 38px shoreward sliding wash. Warning is darker and smaller than the impact.
- Left gameplay hit lane, knockback 43px left, 30% slow/1.6s, floor, animations, approved scene backdrop and original enemies **unchanged**. D191 native **54/54 FUNCTIONAL PASS** continues to apply, but D194 still needs Godot visual approval and real reward→table check. Act1 remains 36/45.

## 2026-10-16 — D193: Ground Black Crossing surf on planks

- Native D192 screenshot rejected: prior full-width bright turquoise water band appeared suspended at the far side of the board, above the foot line and distant surf.
- Replaced **only wave drawing** with shallow segmented tapering stormwater washes placed at the animated sole-contact level (+36px from UnitsLayer origin); staggered breaking foamy tongues, restrained bubbles and desaturated low-alpha blues; visible deck gaps throughout.
- No `BlackCrossingFloor`, battle unit, hit lane, push, slow or other combat logic change. D191 native **54/54 gameplay PASS** remains valid; D193 Godot **visual** approval and real reward→table are still outstanding. Live Act1 36/45.

## 2026-10-16 — D192: Fuller breaking surf, native 54-case confirmation

- User native D191 F6 screenshot **54/54 wins, 0 full defeats**; 18 wins for every party size and protagonist, mean HP 86/74/77%, worst 58/42/50%; 78 warnings, 62 wave impacts, 66 pushes and 66 slow resets.
- User real-battle screenshot still showed D189 wave as thin artificial line. Replaced *only* Black Crossing's procedural drawing with layered sea-body polygons, an advancing lifting crest, irregular curled whitecaps, swells, broken wake and restrained spray.
- Left `BlackCrossingSurgeController` gameplay timings, damage, hit lane, push/slow, floor bounds, enemy stats and original approved artwork unchanged. D192 native **visual** F6 is pending; reward→table and #37 release not yet approved. Act1 remains 36/45.

## 2026-10-16 — D191: Black Crossing native-QA parity hardening
- Inspected current GitHub `main` and D190 handoff; D189 surf/floor source exists, native Godot still unavailable in assistant environment.
- Updated Black Crossing 54-case smoke to mirror real battle solo/duo/trio hero spawn positions, floor-depth mapping, and initial placement clamp; replaced artificial hero positions.
- Set explicit release gate of 54/54 wins (not merely 54 completed cases), preserving per-frame plank legality and post-combat slow reset checks.
- No arena/card/unit bitmap, enemy stats, wave behavior, party scaling, or live deck change. Await native F6 playtest + matrix + reward→table confirmation; 36/45 live.

## 2026-10-16 — D190: New-chat checkpoint after D189
- Rechecked live GitHub source; **D189 surf-animation and safe-pier movement correction already committed**, so no duplicate gameplay patch.
- Rewrote canonical `docs/HANDOFF.md` with pre-fix Godot screenshot metrics, the exact two visual issues, D189 code paths and the **post-fix F6 retest still required**.
- Corrected stale status in `PROJECT_STATE` (Black Crossing QA-only `CARD_PATHS` lookup) and stale D187 preview-pending wording. No gameplay, stats or approved art changed; Act1 remains 36/45.

## 2026-10-16 — D189: Black Crossing rolling surf and intact planks fix
- User's native D188 smoke screenshot: historical 54/54 functional PASS (85/78/84% average HP; 81 wave warnings, 58 strikes, 71 pushes and 71 cleanup resets). Separate battle screenshot shows amber rectangle wave and actor soles standing on broken forward beams.
- Replaced overlay rectangles with animated irregular sea foam, crest, water body and spray. Shared `BlackCrossingFloor` gives consistent intact-deck movement bounds for battle spawn/AI, hero drag zone, wave knockback, and 54-case matrix; wave lanes moved to the middle of the deck.
- Strictly local D188 art/geometry change; does not modify enemy HP, run pool or accepted original art. **Native Godot retest after D189 is pending**; prior 54/54 is not a substitute.

## 2026-10-16 — D188: Original Black Crossing battle & scoped wave QA
- User confirmed D187 arena Godot F6 OK; unchanged user-approved selected storm plate and original 25-frame Ferryman/Drowned art.
- Added two unique UnitData and two-placement 1+2 Ferryman/Drowned encounter, QA-only card lookup (not live in Act1), and neutral warned wave strip with bounds-safe push and temporary 30% movement slowdown.
- Added 54-seeded real BattleUnit matrix and isolated real Battle→Reward→Table playtest. Subsequent pre-D189 native matrix confirmed 54/54 functional PASS, but visual/off-floor defects required D189. Act1 remains 36/45.

## 2026-10-16 — D187: Black Crossing storm arena selected and source-integrated
- User approved final clean stormy "Последний причал" after removing the repeated left ruin and right background pier-frame; exported exactly this final image to 1280×720 WebP/Base64.
- Added unique `black_crossing` arena lookup/presentation in existing authored backdrop and visual scripts and clean 1280×720 F6 preview. No crypt atmosphere, no sprites or UI baked into the art.
- Native Godot arena check pending. No encounter waves, enemies/resource data, battle QA or Act1 pool change (36/45).

## 2026-10-15 — D186: Black Crossing original animation visual QA accepted
- User reported «все ок» after F6 for `scenes/dev/black_crossing_animation_preview.tscn`, accepting original Ferryman B and Drowned C five-state animations; no gameplay, art bytes or balance edits needed.
- Began D187 original arena art direction; three distinct 1280×720 battle backdrops to be reviewed before importing anything. Live pool remains 36/45.

## 2026-10-15 — D185: Original Black Crossing combat atlases installed
- Uploaded full Ferryman and Drowned 576×480 atlas WebPs into Godot-compatible tracked `.webp.b64` under `assets/pixel/units/deck_expansion_v1/`; each has 25 distinct/padded cells and 5 unused blank cells verified after local decode.
- Removed visibly disconnected Drowned pixel fragments; retained approved source design and documented one Ferryman derived attack-transition pose.
- Confirmed GitHub blob SHAs match the local encoded raster bytes. Native Godot F6 original-enemy animation acceptance still pending; no #37 encounter, waves, battle or live-pool change.

## 2026-10-15 — D184: Approved Black Crossing combat art and staged original role loader
- User confirmed Ferryman B / Drowned C and approved both generated original animation sprite-sheet previews.
- Locally created two 576×480 atlas candidates, checked 25 distinct alpha-padded poses, five unused transparent cells, documented the Ferryman's originally missing sixth attack pose. Remote raster upload was subsequently completed in D185; native F6 remains unverified.
- Added strict no-fallback D183 role support to MisdealUnitAnimationLibrary and an isolated F6 gallery; **the two `.webp.b64` files have not been committed**. All existing characters, encounters and live pool (36/45) remain untouched.

## 2026-10-15 — D183: Black Crossing card-art native acceptance
- User F6 screenshot + «утверждено»: original third D182 card illustration PASS in the intended 448×274 framing.
- Next combat models need separate silhouette approval, full original 25-frame sprite animation sheets and native QA; no changes to live cards or encounters.
- Current live Act1 **36/45**; release #37 remains gated by original enemies, independent arena, wave mechanic and battle/reward route.

## 2026-10-15 — D182: Black Crossing #37 direction approved, QA-only candidate staged
- User selected new drowned ferryman + two drowned corpse encounter with timed, telegraphed waves, and card-art option #3 (diagonal pier composition).
- Added standalone `resources/cards/black_crossing.tres` and detailed handoff spec; **no live registry/pool change**.
- Approved exact option-3 448×274 image now committed as `black_crossing_approved_v1.webp.b64`; strict loader and F6 art preview added. Remote text matched source export exactly. Native preview and enemies/arena/waves are pending; Act1 remains 36/45.

## 2026-10-15 — D181: D153 release-routing smoke confirmed in Godot
- User screenshot confirms F6 `D153 / ACT 1 RELEASE — PASS`: 36 unique cards, Tier1 controlled offer/choice, encounter routing, Fate Spread resolution, boss XIII gate.
- No gameplay or source edits required. Release #36 verified with this deterministic route fixture; randomized multi-run offer frequency remains untested.
- Next original #37 gameplay and art concept selection pending; D143/D167/D168 remain mandatory.

## 2026-10-15 — D180: D153 releases as Act1 card #36 (native smoke subsequently passed D181)
- Added `threadbare_theatre` to the normal Tier1 `ACT1_CARD_IDS` pool; now 36 unique nonboss cards.
- Fixed former 35-card assumptions in D151/D152/D153 smoke scenes and playtests, avoiding false failure after release.
- Added `threadbare_theatre_release_smoke.tscn`: tests real RunState offer, card selection, encounter routing, Fate Spread choice and boss XIII gating in a deterministic two-card Tier1 fixture.
- Previously confirmed native D176/D177 54/54 combat matrix remains valid for unchanged D153 values. Post-release deterministic normal-deal Godot F6 was subsequently confirmed PASS (D181).

## 2026-10-15 — Documentation hygiene (D179)
- Archived exact pre-cleanup copies of AGENTS, PROJECT_STATE, ROADMAP, DECISIONS, CHANGELOG, old handoffs, visual registry and D153 working docs.
- Consolidated current-state, release gates and next steps into a short canonical set with `docs/INDEX.md` and `docs/HANDOFF.md`; preserved full historical decision references.
- Updated README to the current playable game instead of the original early prototype; clarified Godot/dev test boundaries.
- No changes to gameplay, card pool, unit stats, mechanics, accepted art, or scenes.

## 2026-10-15 — D153 post-balance QA (D176–D178)
- D176: encounter-only Puppet Master/Marionette HP/damage/cadence/movement pass; no global balance changes.
- D177: restored resource serialization, added exact-path `UnitData` diagnostic.
- D178: user native Godot F6 54/54 FUNCTIONAL PASS; average survivor HP 74/67/74% solo/duo/trio, worst 39/15/37%; 123 link / 91 break / 54 master-death breaks.
- Historical D178 state: D153 was QA-only outside the 35-card pool. D180 has activated it; normal-deal regression check pending.

## 2026-10-15 — D153 original art and real battle
- User-approved skeletal marionettes, original crowned puppeteer, 25-pose original animations, selected gothic theatre card scene and moonlit ruined-stage battle arena committed.
- Encounter-local ThreadTether integrated into the real Battle flow (32% mitigation/285px); user previously confirmed battle→reward→table.
- Pre-balance matrix: 54/54 functional PASS with ~85/82–83/86% remaining HP, prompting localized D176 tuning.

## Previous released milestones
- D151 Funeral Procession: original skeletal units/Last Rite, live card **34/45**.
- D152 Defiled Laboratory: original toxic-hazard encounter, environment-led art, live card **35/45**.
- DS2 and Fate Spread Variant C established; earlier events, arenas, tactical cards, UI passes preserved in the archive.
