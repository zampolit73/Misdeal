<a id="encounter-story"></a>
## Encounter story and the Wizard’s voice · B+D 2.0

Use the bundled Liberation Serif italic in warm ivory (`WIZARD_INK`, up to 23 px) for the Wizard. Keep narrative copy upright, up to 20 px. Adapt the placement to what the player needs to see.

- In Act I table rituals keep the eyes, hands and central prop clear. Put the spoken line and description in a left column. The reveal follows the deal clock. Cards accept input during the reveal.
- On the Southern Road keep the text above the choices. Use the authored context only when present. An empty line reserves no space. The 24 illustrated decisions share the same layout in the campaign and in the isolated route.
- Fit the title after the last live metric. Move the title below the strip when conditions use that space. Keep the original header available if the text cannot fit safely. Preserve all original copy, reader actions and focus order.
- For a short line on the 3D deal use the existing moving caption, italic and soft shadow. A previous road outcome keeps its own styling. Do not add a heading or empty story block for a single line.
- In the deployment header reserve separate rows for progress, encounter title, the Wizard and the current tactical hint. Reuse the authored intermission line once, keeping the left seal for the objective. Hide the opening when combat begins. Never display a generated mission description as speech.
- For travel keep the outcome upright and give it the full subtitle area when the Wizard is silent. When he speaks, fit one italic line below the narration. Both lines follow the existing reveal and skip clock, including the rear traveller and Jack on the bridge. Preserve the camp layout and its original type.

The event controllers own prices, restrictions, resolution, saves and travel. The standalone Act I layout and live combat commentary retain their own timing and geometry. Travel subtitles follow the scene clock, without changing camera or animation timing. There is no preview flag.

Run `godot --headless --path . --script scripts/qa/encounter_story_smoke.gd` with an isolated profile after import. It checks the original story strings, bounds, stats and receipt clearance for all three protagonists in Act I and the road deck with and without added conditions. Verify the actual 3D animation and the F/Esc reader return separately at 1280×720 and 960×540.

## Relic Reward UX (3 December 2026)
**Typography 2.2 (2026-12-13):** Adopted title B and menu voice B from separate Windows native comparisons [49130409224](https://github.com/zampolit73/Misdeal/actions/runs/49130409224) (20 frames, 2/2 jobs) and [49131073489](https://github.com/zampolit73/Misdeal/actions/runs/49131073489) (16 frames, 2/2 jobs). Four ZIP SHA256 match provider and CRC clean; all 8 manifests expected revision and dimensions. Title B uses original data case (Act I authored uppercase remains), adaptive 22px max vs18, tested Act I two offers 18→22, Act II long Gart offer 15→18 and boss 17→22; physical reader tested long title 15→21. Reviewed 1280 paired table/long-title/boss/reader screenshots; larger hierarchy is clearer without obvious clipping. Menu greeting actual 19→23 BoldItalic, one line at both resolutions, existing responses measured together; reviewed 1280 pair. Table candidate stayed 16 with heavier face, not adopted; battle commentary hidden in captured prep frames, not visually validated; retain both A surfaces, no further variants. No art, game text, input, gameplay or geometry changes. Main runtime default adopts the two chosen changes (QA environment switches removed); post-integration CI and local F5 remain open, exhaustive card coverage not claimed. Release rights gate remains blocked; Q08 paused. Next prioritize visibly weak combat text or other high-impact visual improvement, not font selection.


**Typography A 1.9 — core rollout (2026-12-13): exact candidate `87d8f0c` passed [production Windows and Linux](https://github.com/zampolit73/Misdeal/actions/runs/49124677803): 535/535 GUT, campaign planning 22 encounters plus solo/duo/trio/fallback/two-wave handoff, 32 Windows native frames (16 each at 1280x720 and 960x540), DEV license inventory 893/893 registered, 8 warnings, zero errors. Native Windows ZIP 16681235614 SHA256 08d24d008dd6efa4802abebdf2de5c208164a164c9918a3d8fe06a979cd26b6b verified, CRC clean and both manifests matched; reviewed six actual 1280 frames (menu, table, class, planning, event, long-title reader) in contact sheet, no obvious clipping. Promote exact tested runtime and registry blobs, no QA workflow. Existing event assets reused; only new BoldItalic added, shared lazy cache uses `assets/fonts/liberation/`. Cards 6.11 retained. Scope: shared cards, main menu, class select, battle HUD, tactical panel, unit names. No changes to art, geometry, authored point sizes, combat rules or saves. Archive, damage numbers, unconverted labels remain out of scope. Post-main CI and local F5 review pending; release clearance/export check remains open. Next: visible text hierarchy pass (prioritize title/readability rather than another font selection), after main smoke. Q08 paused.**

**Typography A — owner selection (2026-12-13):** Liberation Serif selected from four artistic mockups. Use unmodified licensed Liberation Serif 2.1.5 (OFL 1.1), regular/bold/italic as appropriate; preserve approved art, geometry, copy and input. This approves typeface direction, not the generated layouts or a global runtime replacement. [QA pilot 76e7e9b](https://github.com/zampolit73/Misdeal/commit/76e7e9bb33e1fb055992a3fad99c39c6d7162093) compares actual shared card serif helpers and printed italic using exact upstream FontFile in runner, native 1280/960; fonts not yet vendored in main. Inspect fit and actual-scale results, then bundle exact verified fonts with license and migrate screen by screen. Existing defaults remain until native acceptance. No gameplay changes.


**Cards 3.1 — exact B reference direction (2026-12-11):** owner rejected the overly clean implementation and explicitly approved the aged B concept (screenshot IMG_3020, refined visual generation a8ea20cf-03a4-443b-a4c1-6729dddc1a27), requested direct transfer, no further concepts. [8a95788](https://github.com/zampolit73/Misdeal/commit/8a95788d8daec94fce99ccf2d7ec8297f24d3fb4) on `qa/cards30-printed-tarot`: new multi-scale stained warm parchment, edge wear and broken dark ink, lower corner flourishes, taller 191×181 arched aperture with 37px upper curve and 20px lower curve, engraved upper corners, darker printed titles/copy and simplified footer. Keeps actual existing color art textures (aspect-preserving center cover crop), live text, B 211×338 geometry, exact B2 alpha cut, R3 back/stacks, rules and motion. This is a procedural implementation targeting the approved image, not an exact raster extraction; visual parity remains unverified. Previous [48826144750](https://github.com/zampolit73/Misdeal/actions/runs/48826144750): GUT 517/517 real tests PASS; native failed at D274 after both card checks valid, later reader/layout check not isolated. New D274 uses 0.55s settle, approximate frame geometry and extra reader diagnostics; no removal of input/reader checks. [48846193224](https://github.com/zampolit73/Misdeal/actions/runs/48846193224) in_progress; inspect actual 1280×720/960×540 frames against approved reference, especially arch/ink during lift and long titles, then promote tested runtime to main without temporary workflows. No new illustration, gameplay or save changes. Main runtime remains Cards 2.6. No further design selection or Act II rollout before verified Act I transfer. Q08 paused, Kennels gated.

**Cards 3.0 — owner explicitly selected concept B (2026-12-11):** the middle Tarot design from the Cards 3.0 comparison, NOT D dark engraved example and NOT the old dark B2 open face. Light aged parchment, dark printed serif text, enlarged arched color art aperture, compact Roman/type/mark header, title and description on paper, small footer engraving instead of ordinary ВЫБРАТЬ. Preserve existing original color illustration files, IDs/rules/save/input and full reader; R3 back, B 211×338 geometry, tabletop stacks and C1.7 motion stay. [97d628f](https://github.com/zampolit73/Misdeal/commit/97d628fd03da0abc1ed87a2ef4b7639a87eb827c) on `qa/cards30-printed-tarot`: original procedural light stock derived from B2 grain and exact alpha cut; arched transparent overlay on existing Art node; centered aspect-preserving cover crop (no image replacement, cropping is a pilot decision requiring visual review); ordinary footer hidden visually, held/boss/repeat/substituted text remains visible. Candidate defaults to new open face on Act I Table only; legacy gallery/other surfaces unchanged. Original concept is a generated mockup, not exact runtime asset. [48822986570](https://github.com/zampolit73/Misdeal/actions/runs/48822986570) in_progress; planned 25 frames at each resolution, mounted D274, 17 visible card checks per size including contrast/arch/footer/fit, shared back/deal privacy, original reader and rank identities. No native 3.0 success or main runtime promotion yet. Next inspect actual frames, fix measurable issues, promote Act I pilot then migrate Act II/Fate/event/reward/reader consistently; preserve rollback to df5c4e7. Q08 paused, Kennels gated; full GUT retest still needed. Do not restart design selection.

**Cards 2.5 — Act I Table production pilot (2026-12-11):** [48794858653](https://github.com/zampolit73/Misdeal/actions/runs/48794858653) SUCCESS on `52bcf75`, 48 real frames; artifact 16527458202 independently downloaded, SHA256 `473d992fbfb33fe33eb57c22ac0aba93c9e269df6fe315357b02ea6e5d41a6f8`, CRC and both 24-frame manifests verified. Visually reviewed ordinary/elite/boss cards: restrained bronze/gold/copper-red rank ink; prior description truncation still visible, full reader preserved. Promote Act I Table B 211×338/B2/R3/type marks/rank ink/opaque deal as defaults, removing experimental environment switches; exact verified runtime blobs for other changed scripts and approved R3 vector, adapted matrix, no temporary workflows. Rank ink is delegated design choice, not separate explicit approval. Production integration itself awaits verification. Other screens, baked stack graphics and all-deck copy fit remain outstanding. No art, gameplay rules or saves changed. Q08 paused; Kennels gated.

Keep the approved physical C cards and relic art. The offer header gives a compact read-only current-build preview; full detail always lives in the card tooltip/reader. Neutral mixed tradeoffs; green only when all changed stats are beneficial; warn about competing held effects before complementary ones. The common post-claim receipt uses the existing bronze 9-slice dialog over a dark scrim (840×564 at 1280×720), canonical 310px alpha item, restrained warm reflected light, single 0.43s rise/scale reveal, actual before/after or conditional text, one relevant held link, count and truthful save status. Explicit Continue is navigation only. No rarity color, confetti, baked glow, new media or change to input geometry of the underlying cards.

## Relic Art V2 · C (3 December 2026)

Use isolated 384×384 alpha WebP, maximum visible dimension 344 px, recognizable physical silhouette, worn medieval materials, warm upper-left light; only localized cursed accents, never a baked background or generic neon aura. Render the same canonical icon in all presentation surfaces, retain layout/unknown mystery/real data. [Art QA](qa/relic_art_v2/README.md).

## Hero Development Art V2 · A (3 December 2026)

Use recognizable hero identities: as of Art Correction 8.2 the Knight development art follows canonical D412/D413 (closed round visor, burgundy cloak and scarf, dark steel/bronze trim, red kite shield with gold cross); Ranger olive hood/leather/longbow and Mage purple/gold hood, gray beard and violet crystal staff remain V2. Exact selected A/A/B Knight V3 crops supersede the blue-cloaked V2 Knight illustrations in this family only; class select, dossier and battle art are untouched. One distinguishable physical action per real skill. Neutral diffuse charcoal / earthy smoke, restrained warm rim light, no identifiable castle, moon, chapter/faction scenery. Landscape 608×388 full bleed, only existing native art window and original live text; each upgrade has a unique texture. Preserve the C 1.7 physical behavior and all gameplay. [Series brief and provenance](../assets/source_archive/hero_development_art_v2/README.md).

## Physical Cards C · rollout 1.7 (3 December 2026)

Accepted 1.6 now applies to all open physical cards I/II, including read-only Fate and reader previews and gallery. Single projective face, live original art/copy, silhouette cut, independent stationary cast shadow; 0.20 s lift, 0.12 s lean, 0.085 s contact, 0.18 s rest. Table retains 24 px/1.05/550 focal and -9° ±6° pitch/±11° yaw; normal card up to 18 px/1.035, event 14 px/1.023 (top clearance 4 px), compact 14 px/1.025 (12 px), training 7 px/1.012 (9 px), miniature 4–10 px/1.035 (12 px); Fate spread uses positive pitch and zero top excursion to protect its Roman numerals. CPU corner projection caps upward excursion; keep the authored hitbox, selected z order and nested selector fixed. Disabled, closed and unknown stay at rest. Read-only previews are silent, never activate gameplay. Shared interactive card sound uses original procedural lift/lay on UI at -22 dB, 150 ms cooldown; Table I retains its own approved audio. No new runtime media. [Native frames](qa/physical_cards_c17/README.md).

## Physical Cards C · Table lift pilot 1.6 (3 December 2026)

Table offers only (existing two Buttons and their authored single-offer layout): project each live printed CanvasItem using the same world-space vertex projection about the card pivot. Focal length 550, lift 24 px in .20 s, scale 1.05, pitch -9° ±6° and yaw ±11°, lean .12 s independent of elevation; press contact -2 px height, scale .988, zero pitch/yaw. A separate table-space rounded soft cast shadow at rest + (11,16) px while raised, radius 22 px, lower opacity; no duplicate moving stock shadow. Printed alpha-matched cut remains; directional matte upper/left edge light. Native hitbox stays fixed while raised, return restores all existing materials, stock and z-order. Phase-based lift/lay cues, -10 dB vs Table audio, combined 150 ms cooldown, no repeats on pointer motion. Original code-generated shader/audio, no new runtime imported visual/audio assets. Native review: while projected, Label screen-space clip is disabled, restored with original size at rest. Fixed 116×27 Hold controls placed at (388,247) and (776,247) beside Fate Spread, clear of the raised face. [Native frames](qa/physical_cards_c16/README.md). Other screens keep accepted 1.5.

## Physical Cards C · material depth 1.5 (3 December 2026)

Keep the exact 1.4 bronze face. `PaperStock` retains the existing contact shadow; `PaperCut` is three alpha-matched colored plies behind the face: dark end grain #30221a, muted core #8b6844, face seam #493428. At width 260 the nominal displacement is (1.7, 3.2) px, scaled by width; core and seam use .74 and .42, respectively. Raise/press interpolate displacement with the existing shadow tween. The light mask follows the actual upper/left contour on hover/focus, not an inner printed or geometric frame. Shared 9 px lift (Table 10), 1.022 hover scale and independent ±0.026 rad lean. Retain art/copy, card dimensions, input regions and authored dealing. Closed/unknown faces do not receive the new cut or edge light. No new asset or 3D dependency. Native approval pending.

## Physical Cards C · user bronze face 1.4 (3 December 2026)

The project owner supplied the exact earlier dark card surface: quiet thin bronze inner line, worn rounded cut and matte charcoal grain. Shared open face is now `assets/pixel/ui/physical_cards_c2/bronze_face.webp` 520×908 lossless; this supersedes the ornate provisional C2 material, not the 1.3 behavior. Keep all existing card rectangles, art regions, typography, semantics, motion and CTA. Closed moon-seal back and unknown resource are unchanged. Old C2 is retained as rollback. [Source](../assets/source_archive/physical_cards_c14/README.md); native visual review pending.

## Physical Cards C · contact polish 1.3

Keep the C2 face and current shape. The paper stock style is retained per card; its shadow interpolates between resting (6 px), raised (12 px) and pressed/contact (3 px), scaled by card width, with matching offset and opacity. Pointer lean has its own short tween; rapid mouse motion must not restart lift/scale or shadow. Keep original Table deal transforms and stable hitboxes for shared choice cards. No new art, card geometry or gameplay. Native player feedback pending.

## Physical Cards C2 Tarot — provisional shared rollout (2 декабря 2026)

## Physical Cards C · tactile interaction 1.2

Shared implementation: `scripts/ui/unified_card_skin.gd`. The C2 Tarot face remains a provisional common surface. `PaperStock` exposes a restrained 2–3 px lower/right stock edge and a shared soft shadow; it is not a second decorative frame. Hover/focus raises decorative layers by 7 px, scales to 1.018 and follows the pointer with a maximum ±0.014 rad lean. Press compresses to 0.986 and sinks 2 px. The clickable Button remains fixed for shared choice cards; the live Table keeps its authored deal layout and button transform, adding cursor-directed lean and press feedback. Events use the same shared motion helpers. No art, text source, card ID, hidden-card state, click handler or gameplay rule is changed. Reduced-motion preference is not yet wired to a project setting; motion is intentionally short and low-amplitude.


The user selected C2 and then authorized the rollout despite not liking the pilot fully. Treat this as a working style, not final visual approval. [Original reference](../assets/source_archive/physical_cards_c2/approved_c2_reference.webp). The shared face lives in `unified_card_skin.gd`: existing generated 520×908 matte face, printed corner ink, proportionate stock depth/shadow and 1px focus ink. Table and old reward entrances retain their authored motion; standalone cards and event choices use decorative lift/1.6% scale/1.5% press compression with stable input bounds. Event choices retain separate real cost and consequences, explicit gold gains and bounded healing, red actual payment/HP loss/debt, muted sage positive where proven, neutral refusal/uncertain effects. All essential copy retained, dense cards expand the text space by reducing the art window across the row. Known Spread miniatures and reader have the same face; unknown/back remain unchanged. No mandatory drag, no hover-only required information, no new assets or game actions. Non-card contracts, kiosks, book pages/seals and combat command chrome keep their materials. Native acceptance pending.

## Battle Objective & Action B (selected 2026-12-02)

[Approved reference](../assets/source_archive/battle_objective_action_b/README.md). Preserve Cinematic B top and Command Ribbon A dock. Replace only the optional challenge and primary strike material: charcoal transparent beveled plate with a thin engraved bronze rim, standalone 60×60 Wizard crest cropped from D311 (no hanging banner), left-aligned gold heading, ivory italic rule, separate amber reward, red failure. Planning bounds (32,145) 250×108; classic preparation (22,571) 216×108; combat (98,165) 242×108. At 1280×720 the live native start button remains 202×33, with slim burgundy lacquer, restrained gold contour, end diamonds, existing sword glyph, distinct state feedback. Classic and F6 planning share the presentation. No screenshots used as controls. Native review pending.

## Combat Planning · Command Ribbon A (selected 2026-12-02)

This supersedes the V4 lower-panel **material and chrome**, not its interaction contract. [Exact approved reference](../assets/source_archive/combat_planning_ribbon_a/README.md). At 1280×720 retain shared dock origin x=28, bottom=714, overview height=37+38×party size, edit=130, field/picker=44; fade extends to screen edges, never intercepts input beyond the dock. Use a native vertical dark gradient (alpha .08→.56→.74→.82), no enclosing frame, no hanging banners. Hero identity x=20, row y=32+38n, role emblem and live name, remove action retained. Stage slots x=192+340n, 328×35, native translucent chamfered gradient, fine subdued strokes, gold Roman rank/tactic glyph, 14pt heading/13pt ending; distinct dashed add slot and small diamond separators. The full error/fallback notice stays visible (overflow tooltip); ordinary instruction lives in actionable order tooltips. Title 22pt gold serif, understated utility controls, burgundy 202×33 start affordance. Editor keeps live dropdowns and explicit target, adjacent transition/limit controls, dark translucent surfaces with light text, focus, hover and pressed contrast. Both acts reuse the same UI; no changes to encounter, geometry, simulation, saves, upper HUD B, or result. Native visual review pending.

## Campaign UI parity · Acts I & II (2026-12-02)

Use approved Act I table scene and shared skin, 1280×720 coordinate system, 272×338 offer cards at (349,329)/(659,329), boss at (504,329), existing HUD, squad/archive/memory props and physical Fate Spread. Keep the Act II road backdrop as story context, not a divergent interface. HUD and Fate Spread accept real act-specific progress/state/history. Reuse event-choice presentation, common travel title/gradient/caption/skip, Menu V2 and battle result action materials for shared screens. Do not reproduce a screenshot as interactive UI or introduce Act I rules in Act II merely for appearance. Native review pending.

## Squad dossier · open-book Codex (selected 2026-11-29)

The chosen gilded leather codex replaces only the live dossier presentation. Native 1280×720 grid: horizontal roster, left hero portrait/stats; right development and relics, native scrollable details; full-width party footer. Preserve serif hierarchy and aged gold on charcoal pages. Use live labels and controls, never a painted UI screenshot. D413/D414 asset identity and prior layout fallback preserved. [Approved reference](qa/squad_dossier_codex/approved_reference.webp).

## Achievement System V2

Use Archive V3 materials and existing seal motifs. Challenges keeps 3 hero-style slots, 4 original preview seals with no tiny captions, and 5 oath slots. Archive — Achievements UI V3 opens from the native “Все достижения x/24” button (252,343,292,41). The subview reuses the Bestiary 4×3 cabinet, 12 seals per page, two pages, active Challenges tab and native details; 68 px seals above 16 px/2-line captions in a 48 px text area. Three short display aliases only; titles at 24 px/2 lines and conditions at 19 px stay complete on the right. Native Prev/Next and PageUp/PageDown, local “К испытаниям [Esc]” and return focus; dedicated x/24 and page x/2 separate from overview x/32. No new runtime textures. Toast: non-interactive 398×118 native plate at (22,142), shows up to three first-earned names, 3.4 seconds visible time, paused under scene transition; queued names do not alter focus or intercept gameplay. RunEnd: optional 558×116 top-left plaque at (24,25) shows only new ID names from the run, scrollable, existing cinematic foreground and right-side summary/action unaffected. Native visual review pending.

## Wizard Archive Visual V3

Use `scripts/ui/wizard_archive_visual_v3.gd` with the local `wizard_archive_grade.gdshader` and the existing Menu V2 plate styles. At 1280×720, retain the existing four page layout JSONs, shared title/back/tab controls and 13/26 collection geometry. Darken wood, temper orange gilding and saturated red velvet; dark stone detail surfaces with #E8CB95 headings, #E5DBC4 copy, #B99B80 secondary labels and #E7A299 defeat. Primary burgundy denotes selected tab and live counter; native bevel focus, no extra rectangular outline. Native item artwork, data and hit areas are not filtered. [Approved concept](../assets/source_archive/wizard_archive_v3/approved_reference.webp).

## HUD Visual V2

Use `scripts/ui/hud_visual_v2.gd` and the shared alpha-contoured `SystemDialog.plate_style`. At 1280×720: Table statistics (312,13,656,54), expanding upward to (312,0,656,67) for conditions; Wizard (336,66,608,40). Five bold 14/24 px label/value groups (13/21 with conditions), thin rules and 17 px italic dealer dialogue with adaptive fit and overflow tooltip. The shared command row uses 37 px high plates at y247, 16 px Hold labels and a 19 px Fate Spread label with a separate R key. The 3D stack captions use 17 px bold type and a divider before the live 18 px counts. F4 restores the original painted 2D labels. Battle Cinematic B (user selected, [reference](../assets/source_archive/battle_hud_cinematic/README.md)): frame-free native header with vertical gradient (0,0,1280,236), centered 19pt progress (440,6,400,23) and 36pt encounter (350,29,580,44), understated engraved leaf/diamond rules, 20pt side captions, 16pt italic status at (26,85,308,44) fitting up to three lines, full overflow tooltip. Real modifier rows at (934,84,322,51) visible only during preparation; all actual values retained. Wizard epigraph (350,83,580,46) with speaker + 17pt italic copy, fits in two lines; ends before y130 special role and objective notices. All native text fits after assignment. Preserve historical decorations and table HUD unchanged; no solid upper panels. Native approval of implementation pending. Keep existing card/arena/planner geometry and input behavior. [Approved references](../assets/source_archive/hud_visual_v2/README.md).

## Combat Intro Visual V1

A short 520×130 title plate at (380,265) in the 1280×720 reference area, over the existing arena scrim. Reuse the same alpha-contoured Main Menu V2 secondary nine-slice as Battle Result V2. Warm gold serif caption, ivory actual encounter, one quiet bronze divider. `СХВАТКА` and `ВОЛНА II` share the plate. It is non-interactive, fades with the original 0.22 s entrance / 0.36 s hold / 0.20 s exit, and must be fully hidden before live combat. Keep boss throne intro, sound, combat timing, order execution and preparation UI unchanged.

## Battle Result Visual V2

Use `scripts/battle/battle_result_visual.gd` with shared `SystemDialog.plate_style` (original menu textures, transparent bevel and focus). At 1280×720: victory 640×360, Last Deal 744×466, final defeat 680×360; all centered over a 52% scrim, with live arena below. Gold/bone headings, muted encounter, ivory description and pale negative price detail. Burgundy marks the primary action, neutral plate the report/refusal; no duplicate chrome or new bespoke art. Retain the exact live costs/payout, fit explicit line breaks, report inside panel only in planned mode and safely focused.

## System Dialog V1

Use `scripts/ui/system_dialog.gd` for the two production confirmation dialogs: centered 620×454 New Game or 620×306 Return to Menu over a 58% scrim. Nine-slice Main Menu V2 secondary plate for the stone/bronze frame, secondary/primary plates for native neutral/burgundy buttons; live serif bone and ivory text. Cancel initially focused; cyclic navigation and single dismissal restore the opener. Black & Gold physical cards retain their separate material.

## Camp Rest · Black & Gold V3

Both IV/XII cards use `unified_card_skin.gd`, the same dark face and native CTA as Table/events/rewards, with gold title/ivory effect and pale red restriction. The original camp plate remains the environment; original illustrations are AtlasTexture regions, old baked finials fully masked by card rects defined in the layout JSON. Keep three full-card Buttons, a separate hero selector above training CTA, and tooltip only on overflow. Non-card header/footer remain approved V2.

## Cursed Deck V3 — current Black & Gold front

Use the common `unified_card_skin.gd` and text-free `cursed_deck_v3/card_face.svg`: #211C19 matte charcoal-brown, subtle #806749/C7A46E hairline borders; #E8CB95 headings/type/action, #E5DBC4 body, #B8D49A benefit, #F0A299 penalty/restriction, #B7AA95 disabled action. The native action is a label with a quiet top rule and distinct hover/focus/pressed state. Preserve geometry, fitted localized text, V2 moon-seal backs/charcoal unknowns, sealed XIII and all source illustration art. Separate non-card cinematic plates retain the approved materials. [QA](qa/cursed_deck_v3/README.md).

## Cursed Deck V2 — historical front; retained backs/unknowns

A single old-paper family: muted gray-beige matte substrate, thin dark printed border, worn rounded edges, original artwork and dark ink serif headings. The exact V2 board is archived. Use `unified_card_skin.gd` and the three separate native textures: face, moon-seal back, unmarked unknown. Text is live, not painted; action is a printed line on paper and keyboard/mouse focus/selection has a quiet outline. Two-line miniature titles may wrap within the paper block; unknown wells are hidden. Keep existing safe-area/hit-area geometry and cinematics. Cabinet and two-sided wizard contract are not physical cards. V2 supersedes V1's metal frame style. See [QA](qa/cursed_deck_v2/README.md).

## Unified Card System V1

Shared bronze face, charcoal category band, landscape recess, warm parchment and existing burgundy CTA texture states. Use `unified_card_skin.gd` for every new full-choice or physical card; only content/layout variants may differ. Physical Table 272×338, reader card 250×340, full event 260/312×454, reward slots preserve authored dimensions. Live Fate miniatures use an explicit reveal state and no CTA; never show unknown/future art. Use centered art fit for relic cutouts, covered landscape for scene illustrations; never distort an illustration. Keep existing cinematic plates and layout for the wizard wager/cabinet. See [design contract](UNIFIED_CARD_SYSTEM_V1.md).

## Combat Report Visual V1

Centered 1000×588 text-free parchment/leather/bronze plate above the actual battle result (CanvasLayer 60). Muted ink serif text, authentic existing V4 hero emblems and narrow nameplates, scrollable dynamically wrapped chronological event rows with separated wave/time and description. One live «ЗАКРЫТЬ [ESC]» control; keyboard scroll and focus return. Keep all text and UI state native.

## Pause Menu Visual V1

Use the centered 370×568 antique charcoal/bronze pause plate over a 52% black scrim, with live ivory serif controls. Preserve the burgundy primary resume plate, smaller footer for status or failure messages, muted disabled states and clear keyboard focus. The background always remains the actual paused scene.

## Wizard Wager Visual V1

Preserve Table V5.1 behind the isolated 744×475 contract at (268,232). Aged bronze, charcoal, deep burgundy and bone/ink serif copy; separate transparent Buttons overlay painted controls, with hover, focus and press states. Risk/reward at equal width; safe initial focus on refusal. No baked text and no extra reward choice.

## Card Inspection Visual V1

Use the 900×452 antique leather and bronze reader with a left recessed original DS3 card (250×340) and a right blank vellum page. Render the title, complete type/role and full original copy on the page in dark ink; optional real mark/hold notes sit below the separator only when present. The close plate is a real Button. Keep the current scene visible behind the 60% scrim; no selection action. [Reference](qa/card_inspection_v1/README.md).

## Death Wager Visual V1.2

Use the supplied panel and layout at 1280×720. Put bone text on dark surfaces and ink on parchment. Keep the full card interactive with muted bronze focus, hover and pressed states. Use the existing offer data and the Reliquary image for the offered relic. Wrap the debt explanation and retain it through confirmation.

## Battle HUD B+C · 1 January 2027

[Glass and medallions](qa/battle_hybrid.md) is the default campaign layout for both acts. Keep the per-hero glass controls at the lower edge, clear of deployment. During combat show one medallion per party member. Retain the original faction badges, enemy health bars and threshold notches. Use the existing speed selector and let the player expand the timer list beneath it. Transition reasons remain visible with the list closed. The V1 block below describes the original standalone panel.

## Combat HUD Visual V1

Cinematic B revision: a passive borderless overlay at (932,85), width 328, height 51/72/93 for actual living heroes; radial diffuse shade, V4 role emblems, engraved caption ornaments and bone serif copy; Roman stage, tactic and right-aligned time remain separate real labels. The 2.7-second transition strip follows the last row. Keep the original arena and all other Battle DS3/V4 components intact. [Reference](qa/combat_hud_v1/README.md).

## Camp Rest Visual V2

Use the supplied 1280×720 plate, coordinate map and transparent per-card states. The parchment displays live effects and unavailable reasons. Keep labels and the training selector in their mapped areas and show full descriptions through card tooltips.

## Hero Selection Visual V2

The hero-selection cards stay aligned with the bronze frame on the approved plate. Use muted insets for hover and focus and the separate burgundy seal for selection.

## Merchant Visual V2

Use the merchant plate at 1280×720 with live parchment, offer art, price tags and return controls. Put restrictions inside the affected price tag. The screen uses no separate party health panel.

## Run End Visual V2 · Wizard's Verdict

Use the supplied result plate and layout, with separate live controls. Keep the painted frames exposed, use bone text on dark surfaces and ink on parchment, and let long result text scroll within its own area.

## Event Choice Visual V3.2

ActChoice and WhisperingWell use the shared aged bronze, deep burgundy, parchment and ivory palette for all 24 events. Keep the finish on the frame layer, including expanded frames. Preserve contrast on locked choices and keep illustrations on their own layer.

## Table Interface V5.1

Use matte dark wood, thin aged bronze and warm bone type for the live status, Wizard and short action plates. Keep the Hold footprint and let the two text plates grow for wrapping. Apply the book patina and contact shadows locally. [Approved reference and native frames](qa/table_interface_v51/README.md)

## Table Interface V5

The supplied cutouts and 1280×720 placement are used over the approved table. The books and architectural window have real, transparent Button hit areas, live plaque typography and supplied contours for hover and focus. Keep their outlines clear of the deck and discard. The Archive uses the same four pages and closes back to its caller. [Reference and native frames](qa/table_interface_v5/README.md)

## Event Choice Visual V2

Use the [approved «Кости должника» reference](qa/event_choice_visual_v2/approved_reference.webp) for the live decision cards. The silhouette pairs bevelled bronze corners and a burgundy Roman/category crest with a separately framed art window, two parchment cartouches and a lower quatrefoil. Draw the current illustration below the open window. Place every value and label above the texture. Keep all cards in a row aligned; expand the parchment and reduce the illustration height together when any option needs more copy space.

At 1280×720, center the two-to-four-card row between the compact obsidian header and the result strip. Repeat the restriction in the strip on hover and keep it visible on the card. Available actions lift by four pixels on hover, and keyboard focus brightens the metal. On confirmation, show the chosen card and its real outcome. The physical Fate Spread card faces have their own DS3 skin. [Event contract and native gallery](EVENT_CHOICE_UI_VNEXT.md)

## Combat Planning Visual V4

The player-approved [command board reference](qa/combat-planning-visual-v4/approved_reference.png) governs the lower Combat Planning panel in the PR #117 pilot. Filled orders use blank parchment sampled from the DS3 card title material, dark serif text, a Roman numeral and an ink glyph. The empty add slot uses dark metal. The frame reuses D413 dossier bronze, D300 red banners and D303 metal and fight plates. Hero medallions and tactic glyphs are drawn by the Godot UI. Their geometry is separate from the original sprites.

Overview and edit occupy the same bottom dock. The picker collapses the dock to one line. The lower controls retain real hover, press, focus, selection and disabled states. The reference is documentation only. [Native comparison and geometry notes](qa/combat-planning-visual-v4/README.md).

## D417 — interface motion (2026-11-09)

## Memory viewer — approved Variant3

«Хроника осколков» integrated in production: original glass left, framed scrolling reader right, group tabs above, four fragment buttons/page below. Reuses dossier frame; all24 unlock/mask/save/reset rules retained. [Layout, native QA and F5/F6](MEMORY_VIEWER_CHRONICLE.md). RELEASE required before merge.


Modal entrance: cubic ease-out10px rise in220ms, opacity180ms. Table offer hover:8px/1.018× over160ms; ClassSelect hover7px/1.022×, selected3px/1.012×, no accumulating transforms. Action feedback: press0.975×/70ms, return130ms, focused/hovered1.012×. Explicit `ui_motion.gd` adoption only; no global UI-kit replacement. Real-time feedback ignores gameplay time scale; original action callbacks execute immediately. Existing scene transitions and deal/choice choreography preserved. [Native QA](D417_UI_MOTION_QA.md).

## D415 — protagonist-choice dossier consistency (2026-11-09)

ClassSelect opts into D413 portrait identity, obsidian caption wells and bronze nine-slice borders. Serif title/class names/confirm, bone/gold text and a persistent burgundy selected seal distinguish committed selection from temporary hover. Keep the approved Wizard tabletop visible; no full-screen panel. All content and controls remain live, existing two-step confirmation/solo rules unchanged. Native1280x720 QA: [D415](D415_CLASS_SELECT_DOSSIER_QA.md).

## D328 — Card DS3 APPROVED baseline (2026-10-21)

Following D327 the user wrote «утверждаю» and accepted its visible card layout. Official visual baseline: complete ONE outer ornate frame; source-color artwork in seamless unoutlined recess; titles, snippets and CTA centered to frame's optical x147 rather than Button center; type at top tab x150; real Fate numerals in adjacent slot; Reward body x158. **No autonomous changes to this baseline.** New per-card scene artwork must follow established approval workflow and fit the frame without baking UI into the illustration. Technical smoke/CI remains a separate validation axis.

## D327 — Optical centers of real DS3 painted frame (2026-10-21)

**Do not equate Button center with visual center of illustrated `front_frame.webp`.** The card front has asymmetric transparent gutters/ornament. At 272×338 Table/gallery dimensions the common visible Title/Description/CTA axis is x=147; the existing black top category tab is visually x=150 (Type label box x=123..177). Put Russian type words inside that tab, not at x174 outside it. Live numbered Fate Roman stays visible in a separate adjacent field left of the tab. At 292px Reward front title/effect/description center x158; other physical card titles similarly use the painted optical center rather than 50% width. Never change card effects, textual content, selected illustrations or D321 color shader as an alignment workaround. Native screenshot review still needed.

## D325 — Unified DS3 text alignment (2026-10-21)

Table/gallery: all physical Title/Description/CTA labels geometrically centered to x136 at 272px card width with explicit horizontal and vertical alignment. Long English upgrade/reward names still fit via original gallery font selection; short preview remains max 2 lines in clipped well. Type has its own little top-right tab center. Real Reward at width292 uses x146 for role/title/quick effect/description and forces centered alignment after restyling. Fate titles center. Original D319 art, D320 single frame, D321 corrected colors, D323 full frame and D324 borderless well unaffected. Native Godot review remains pending.

## D324 — Flat inset art matte for every DS3 face (2026-10-21)

Remove the extra bronze outline applied to `ArtWell` in D322. A filled background `FACE_STONE` matching the main card is still useful behind letterboxed landscape paintings, but should have NO visible second rectangle. Retain `front_frame.webp` as the one original decorated frame, accurate full aspect art and true red/blue illustration colors. Applies to all real DS3 card types; native F6 confirmation pending.

## D323 — Actual frame rectangle must match physical DS3 card size (2026-10-21)

The front decoration is not a natural-size image pasted inside `Button.clip_contents`. Original `front_frame.webp` is 375×509. Disable `TextureRect` intrinsic texture-size constraints BEFORE setting `size` to the card's actual pixel dimensions, and set size AFTER parenting; keep `STRETCH_SCALE` for frame, `STRETCH_KEEP_ASPECT_CENTERED` for artwork. All four sides of ONE bronze frame must remain visible; a truncated right/bottom edge is a bug. D315/D316 native tests assert sizes on gallery, Reward, Fate and held/discard.

## D322 — Inset DS3 illustrations (2026-10-21)

Keep a single external `front_frame.webp` and an unframed dark stone substrate (D320). Insert a subdued dark `ArtWell` with 1px bronze inner edge **behind** real scene art (not a second full ornamental outer frame), and show full original aspect via `KEEP_ASPECT_CENTERED` (not destructive COVERED crop). Preserve original `Art`/`Portrait` node paths, D321 authentic scene colors, independent text/UI controls and all gameplay input. Shared across gallery, actual Table/Reward, inspector, I–XIII Fate Spread and held/discard; native screenshot validation pending.

## D321 — True-color DS3 illustration rendering (2026-10-21)

Original scene pixels are visually authoritative. In `card_ds3_ink.gdshader`, Godot fragment `COLOR` already contains `TEXTURE` — never multiply a second manual `texture(TEXTURE, UV)` sample against fragment `COLOR`. Preserve vertex tint in a varying if respecting actual button modulation, apply only one texel color and alpha, and keep warm unification **subtle (10%)** rather than darkening moonlight and bone. This fixes source color loss on all real DS3 card surfaces while preserving the D320 one-frame geometry and all real card content.

## D319 — Card DS3 native screenshot follow-up and approved per-card art (2026-10-21)

Actual D318 Godot screenshot validates shorter gallery preview and functioning independent full reader. Native default tooltip covering multiple cards and nearly-black title on the actual dark frame are **not part of design system**: disable gallery hover tooltip and render front-face title in warm bone/ivory with subtle dark outline. Original illustration area must remain free of UI text. User locked **third/bottom Black Altar** scene and approved direct implementation; `black_altar_d319_option3.webp` is the first individual replacement in card unification. Keep every other card's existing approved scene pending its own distinct options-first replacement. Color system remains scarlet, obsidian, warm bronze and ivory, no new 3-card gameplay or combat changes.

## D318 — Legibility implementation for approved Card DS3 (2026-10-21)

Actual D317 user F6 gallery screenshot rejected for overlapping long lore and nearly black scenes. D318 uses a short visually bounded preview in the card's lower text well, unmodified original prose available in the large scrollable reader (RMB in live Table, click in QA gallery), centered title in its parchment recess, **short category in upper-right vacant framed tab** (full authored combat subtype remains in RMB reader), no numerals in alphabetical gallery. True Fate I–XIII untouched. Shared D318 graded scenes have a calibrated lift to restore midtone silhouettes while preserving approved scarlet/bronze. Applies as code to all actual DS3 surfaces; visual runtime retest needed. Full per-scene illustration repaint remains a separate D168 options-first batch process.

## D316 — CARDS: user-APPROVED DS3 color, materials and live layout (2026-10-21)

**Card visual baseline is LOCKED by explicit user approval.** Color direction is the *first* `MISDEAL CARD DESIGN SYSTEM DS3` reference shared in chat: near-black scarred stone, deep crimson occult diagrams and flame, warm aged bronze-gold borders, worn pale parchment title strips and readable bone/ivory effect text. Match its punchy red/black contrast; avoid the cooler/desaturated later card studies. Physical frame has star/rhombus corners, a restrained Roman-number crest where a card genuinely has an ordinal, large unique illustrated scene, centered title well and readable effect well. The matching card back uses a gold astrolabe emblem on obsidian with fine red arcana lines. Reuse the **exact runtime frame, back, substrate and shader already in** `assets/pixel/ui/card_ds3_locked/`, `shaders/card_ds3_ink.gdshader` and `scripts/ui/card_ds3_skin.gd`; don't redraw generic fake cards or bake source text into art.

Applies to actual physical cards: two tabletop offers, dealt backs, all I–XII/XIII Fate Spread visual slots, held/discard, Reward choices, and the individual physical illustration inside the full-text RMB inspect reader. **Not every event-option button is a Fate card**; keep event/shop/menu UX and genuine effects independently legible. All 40 `RunCardData` resources and independent authored run-card scene illustrations, nine development and six reward catalog artworks are retained. Per-card Roman label applies only to its real fate ordinal; never confuse art-gallery enumeration with true run order. Do not change **two tabletop offers, original three Reward buttons/modes, 12 Fate cards + XIII seal**, payouts, event routing or mouse handlers.

**QA honesty:** D315 source code and F6 all-card gallery already exist. D316 adds shared art to the original RMB full-card reader and a native regression for Spread and inspect. This is consistent card **skin/grade rollout**, not yet proof that 55 unique illustrations were *individually repainted*. The user's visual direction is approved; implementation awaits Godot 4.7.x live screenshot and CI confirmation. Canonical audit: `docs/D315_CARD_DS3_AUDIT.md`.

## D290 — Real source-art vs live-control collision rule

Screenshot revealed native approved Table art has a permanently painted left deck numeral 22. Real live DeckCount is authoritative: mask the baked numeral only, preserve the caption, never force source numbers. For migrated panels, do not layer old DS2 _MisdealChrome brackets over new DS3 borderlines; hide only that former component's decoration. Design fidelity is checked in actual Godot screenshots, code contracts in CI. Applies specifically to D290 Table.

## D289 — The Table uses DS3 as physical chrome, not a painted mockup

Adopt DS3 on the real table only at the edges: aged bronze/obsidian for live HUD, Wizard speech plate, Squad/Fate Spread buttons, counters and existing Wager. The central two authored parchment encounter cards, physical backs/hold, in-world table paint and 12-step Fate Spread must retain original content and spacing. No 3-card concept art overlay, no new painted HUD text, no repeated bright gold ornament covering hand-painted scenes. Existing `scripts/ui/misdeal_ui_kit.gd` remains intact. Apply `scripts/table/table_ds3_pass.gd` after the older scoped DS2 `table()` call. Screenshots, not green Godot tests, determine visual acceptance. See `docs/DS3_FOUNDATION.md`.

## D288 — DS3 staged migration (DS2 kept intact)

Current active DS3 overview is [DS3_FOUNDATION.md](DS3_FOUNDATION.md). The immutable DS2 full-repo restore branch, commit/tree and non-destructive restoration steps are in [DS2_CHECKPOINT.md](DS2_CHECKPOINT.md). All historical DS2 design approvals below remain authoritative for screens not explicitly migrated. Do not use the generated 3-card Table or turn-based battle mockups as gameplay specs.

---

## D287 — Approved dossier art should be layered, not baked (2026-10-20)

The user's final accepted (richer third-variant) visual target has muted dark-Gothic bronze cornerwork, a small ruby/bronze Knight crest above a **full-height readable portrait**, a dark sculptural relief behind development, three clear stateful upgrade diamonds and medallion-style relic holders. Exact visual fragments were isolated from the user's chosen concept into `assets/pixel/ui/squad_dossier_d287/{ruby_crest,gilt_corner,carved_knight_relief}.webp`. Use them as non-interactive `TextureRect` adornments of **separate Godot panels**, with `mouse_filter=IGNORE`. They never contain painted-on status, item slots, values, hero portraits or text. Dynamic `RunState` counts and item details override every decorative state. Preserve D286 `STRETCH_KEEP_ASPECT_COVERED`; no re-render or scaling from low-res mockup. Native CI passing checks programmatic health, not appearance; request real 1280×720 user screenshot before final art approval.

## D282 — Final ClassSelect chrome principles

## D286 — Full-height dossier portraits must use COVERED, not CENTERED

D285 native tests passed while actual screenshot showed **~120px top/bottom voids** around landscape 640×480 Knight art in its portrait-oriented view. Keeping source asset is correct, but `TextureRect.STRETCH_KEEP_ASPECT_CENTERED` is incorrect for the tall hero card. Use `STRETCH_KEEP_ASPECT_COVERED` with panel clipping and a soft filtered scaled image, accepting horizontal crop of scenery, not stretching the hero. Use live text: aim 15pt main stats and separate long party modifier line; keep progression/relic empty states recognizable and never invent unlocked effects. Verify visually in actual Godot, not CI alone.


Keep D281 actual approved-looking full-HD clean tabletop, all authored hero portraits and 272×338 D278 card frame fixed. UI-only: a **thin translucent bronze** heading frame, Wizard commentary above his hands at approx. Y103–131, accessible 13pt bottom companion reminder and a tangible crimson/brass confirm with clear disabled state. Crucially the selected hero needs a **persistent readable gilt overlay ABOVE the illustrated frame**, distinguishable from a soft temporary hover ring; dim nonselected cards modestly. Do not add heavy opaque windows, painted stats into the background or a second logo. Final visual approval requires actual Godot 1280×720 screenshots despite native CI PASS.

---

## D280 — Pure ClassSelect tabletop art; no UI embedded in bitmap

## D281 — Never stretch 640×360 artwork to a 1280×720 game screen

The user's real D280 screenshot revealed severe blur: 640×360 / 11KB background was stretched 2×. Fullscreen painterly backgrounds must be at least **native 1280×720** and sufficiently detailed, not interpolated from a tiny destructive copy. Correct D281 asset: `assets/pixel/class_select/d281_clean_table_hd.webp` (1280×720, 168948 bytes, directly made from original 1672×941 clean table art). Use the reusable runtime WebP loader; do not reinstate D280 Base64 or opaque screenshot logo. ClassSelect-only matte shader keys source logo PNG onto clean scene. New user screenshot required; no other game mechanics changed.

---


Use dedicated ClassSelect UI-free dark-fantasy wizard/ritual-table background loaded by class_select_clean_backdrop.gd. Never use approved_variant_c/table_exact.webp as ClassSelect background because it has baked HUD, encounter cards and labels. No D279R cosmetic masks or fake button labels: all portrait cards, text, source-validated stat panel, Wizard comments, logo and confirm action remain separate interactive Godot controls. DS2 black/crimson/aged bronze palette and real D278 decorative frame. Native artistic 1280×720 review still pending despite passing component regression; artwork may be upgraded to higher resolution without changing mechanics.

---

## D279R — Character select background must be free of baked UI

User's actual Godot D279 screenshots proved that canonical approved `table_exact.webp` and older `table_wizard_layer.png` include old tabletop HUD, printed card text and game buttons. They are **not clean reusable backgrounds** for a new UI. Stopgap ClassSelect-only screens (D279R) now mask these specific elements behind a thin bronze header plaque and partly covered matching brocade tabletop area; source Table game is unchanged. This is not a final clean-plate art solution. Future ClassSelect backdrop should be an approved 1280×720 **empty** ritual table in exact dark crimson/blackened wood/aged gold DS2 palette, wizard/hands/candles intact but with NO baked HUD, UI, cards, counters or inscriptions. Newly generated clean background candidates cannot be assumed approved or committed just because native regression tests are green. Re-review 1280×720 in actual Godot after any class-select art replacement.

---

## D279 — Three physical protagonist cards, no opaque character modal

User selected the more restrained **actual DS2 tabletop** rendering of the three existing starting classes. Approved visual intent: keep the existing Variant C backdrop/wizard and D278 parchment/bronze cards (do not use generated whole-screen mockup as game background); show idle class portrait/title/role/short narrative; HP + damage sourced from real UnitData appear on hover or selected state, not all three by default. The Wizard commentary line changes per focused role. A card click is selection only; a separate blood-red `ПРИНЯТЬ ЭТУ СУДЬБУ` explicitly launches the existing one-hero run. Existing Knight/Ranger/Mage portraits stay independent and unmodified. No stats/perks/dialogue branches introduced. Native 1280×720 screenshot required for final art signoff.

---

## D278 — Painted reusable frame, never a baked gameplay card

Only the TWO live normal-deal Table cards receive the D278 independent alpha-metal frame asset. The source is an isolated drawing of aged bronze fittings; its center is transparent and **no card art, names, status, description, Hold or Choose text** are embedded into the asset. The original Godot UI keeps all input/animation semantics. Avoid stacking D277 code-drawn corner engravings with this painterly rim. Keep the frame visually subordinate to 448×274 encounter illustrations and Cyrillic text. A complete screenshot generated as source inspiration is NOT a runtime tabletop background. Inspect real Godot 1280×720 output before accepting artistic quality.

---

## D277 — Scope of the accepted antique-card styling

The user approved the existing two-card table UX and requested production visual polish. D277 is opt-in to normal offer cards only: richer aged-paper material and restrained engraved bronze without replacing authored encounter illustrations, introducing new icons/roles or baking text into artwork. Current card dimensions 272×338, their legibility, internal crimson Choose area and the separate RMB read-more screen remain fixed. Avoid excessive procedural decoration or a fake painterly stand-in for original card-art assets. Visually review native Godot at 1280×720; CI is only a parser/component contract.

---

## D274 — Approved hybrid Table offer interface

Selected on 2026-10-19: TWO large cards on parchment with independently loaded scene-first illustration, dark ink title/type/short description, crimson choose band as part of each card Button, bronze hold controls above; no new three-card layout. Keep original approved Variant C Table background, Wizard, physical deck/discard and Fate Spread I–XIII. Artwork is not replaced with a screenshot that bakes text or controls. Native visual QA pending; apply only as an opt-in tabletop UI skin.

---

## D168 — card-art option review workflow (2026-10-15)

Before a **new or redrawn card illustration** enters production, show **three visibly different image concepts** by default (at least two meaningful choices). Each already meets the D167 scene-first worldbuilding standard: integrated action, spatial depth, real environment, restrained DS2 palette and no embedded interface. Show actual picture previews, not merely textual moodboards. Wait for explicit user selection before integrating a final bitmap, then commit only the selected image via GitHub (448×274 export-safe `.webp.b64`, versioned for rollback); user only performs `git pull` and Godot F6 check. D152 exception: its already-rendered alchemical-laboratory image was explicitly approved by user on 2026-10-15, so install that exact illustration without another round of options. Runtime card UI, fonts, margins, DS2 and Fate Spread remain unchanged.

---

## Accepted card-art quality rule D167 — 2026-10-15

Encounter illustrations in Misdeal must be believable **dark-fantasy scenes**, not showcases of unit sprites. The environment must tell the story through location-specific props, practical/occult light, believable shadows, contact with the floor and atmosphere. Characters must inhabit the same physical scene, not float in front of a blurred backdrop. At native **448×274** size, the player should immediately identify the encounter and its mood. Keep existing DS2 / Fate Spread Variant C interface, bronze/obsidian/parchment materials and reserved green magical highlights. Do not bake titles, frames, buttons or playable choices into art. This rule is **mandatory for D153 and all future encounter cards**, and guides opportunistic scene-driven polish to legacy encounter cards. See `AGENTS.md` and `docs/DECISIONS.md` **D167**.

---

## Bulk DS2 UI implementation — 2026-10-12

The user authorized a single large implementation pass for remaining UI. Production new opt-in helpers `scripts/event/act_choice_ds2.gd` and `scripts/ui/misdeal_ds2_rollout.gd` extend the previously approved DS2 materials to non-shop ActChoice event cards, Class Select, Squad Dossier, Run End, Battle HUD and tabletop HUD/Wizard Wager chrome. Current approved Fate Spread Variant C art/layout is **never modified**. Existing approved Reward, Whispering Well and Gravedigger Shop have their own styling paths. Main/Intro retain original authored splash/frame art. Existing gameplay/signals/RunState must remain unchanged. Visual readiness is **source-integrated only**, not runtime-certified; verify multiple event states and combat/table workflows at 1280x720.

---

# Misdeal Design System 2.0 — Fate Spread Canonical Direction

Status: **Art direction approved by user 2026-10-12; implementation phased and opt-in.** The 1.0 component implementation and its local QA caveats remain valid below.

## Canonical visual reference

The user's approved **«MISDEAL — РАСКЛАД СУДЬБЫ» / Fate Spread Variant C tabletop** is the *primary art-direction standard* for every future screen. User explicitly loves its colors, graphical treatment, material texture, illumination and composition. **Do not repaint, recolor, reposition or simplify this original Fate Spread composition** as part of the design-system revision. Do not treat earlier UI critique as a mandate to redesign it.

Source of truth for actual scene and art: existing approved Fate Spread/tabletop assets and code in GitHub. The motivating 1280×720 screenshot was provided in chat on 2026-10-12; this document specifies its direction, not a replacement art asset.

### Material-first visual grammar

1. **Obsidian / blackened wood:** very dark textured ground, near-black stable readability plates; avoid generic smooth gradients.
2. **Blood-red ritual marks:** restrained ominous carved circles, wax, Wizard interference, danger; the occult red of the Fate Spread is a signature identity.
3. **Worn bronze and antique gold:** weathered metallic borders, typographic hierarchy, card fittings, interactive hardware; avoid shiny modern gold.
4. **Aged parchment:** readable warm ivory card faces, ink-dark labels, tarot-like illustration frames; do not flatten cards into contemporary UI panels.
5. **Cold steel-blue moonlight:** environmental contrast and distant shadows, secondary examination tools; class colors remain semantically distinct.
6. **Warm practical light:** candles, ember, flicker and depth, used sparingly without obscuring controls.
7. **Physicality and asymmetry:** cards can tilt and cast subtle shadows, deck/held/discard slots occupy tangible places. Irregularity belongs in authored art, not in the usability of click targets.

### Reference palette — opt-in extension

These are **provisional, art-derived semantic targets**, not sampled/pixel-measured replacement values for existing gameplay components:

| Token (new, opt-in) | Color | Role |
| --- | --- | --- |
| `TABLE_OBSIDIAN` | `#100C0D` | Dark carved table / neutral backing |
| `RITUAL_CRIMSON` | `#62201E` | Wizard mark / occult inlay |
| `AGED_BRONZE` | `#A66636` | Worn metal trims / hardware |
| `PARCHMENT_WARM` | `#DFB77E` | Warm card stock reference / highlighted ink labels |
| `MOONLIT_STEEL` | `#334758` | Cool ambient accents / secondary visual metal |

Keep `GOLD`, `BRONZE`, `EMBER`, `STEEL`, `TEXT` and class/status colors backward-compatible during migration. Contrast, state distinctions, Cyrillic legibility and Godot 1280×720 QA still apply. **No live screen should change automatically by adding the new tokens.**

### Screen adoption contract

- **Freeze original approved Fate Spread** (layout I–XIII, center boss XIII, Held/Rejected placement, illustrations, texture, colors, lighting and current interaction).
- Main/Intro/Class Select: eventually adopt aged material framing and restrained ceremonial accents, preserving authored splash art, silhouettes and text visibility.
- Table and event/choice UI: physical deck/ink/parchment conventions; no new generic flat-card treatment or invented route information.
- Rewards, forge, merchant: tactile inventory, coin, brass and parchment, with strong readable content hierarchy.
- Battle HUD: borrow **material UI** from the table, not its circular composition. Preserve pixel-art battlefields, floor space, tactical buttons and enemy readability.
- Run End / Wizard stake: theatrical wax, ritual crimson and antique gold; significance over decoration.

### Safe implementation stages

- **Stage 0 — approved and recorded (this checkpoint):** document the Fate Spread as canonical, add opt-in palette tokens, record a binding design decision. No live screen restyling.
- **Stage 1 — to review:** draft a single **isolated preview** of a reward/event material surface using opt-in primitives, screenshot it at 1280×720 in Godot and ask user approval.
- **Stage 2 — after sign-off:** migrate one approved live screen at a time via `MisdealUIKit` helpers, verify events, text and click/hover/press/disabled states.
- **Stage 3:** extend to remaining UI only from approved screenshots. No wholesale batch art remakes or changes to cards' meaning, layout, encounter flow, or battle physics.

### Non-negotiables

- Treat the Fate Spread screenshot as a style *anchor*, not as a texture to copy into every scene.
- Do not claim completed 2.0 production migrations until they are actually in GitHub and reviewed in Godot.
- Avoid ornamental noise and excessive glowing borders; the rich texture lives in the art, the UI stays legible.
- New scene-specific art requires separate visual acceptance before switching runtime resources.

---


## Stage 1 implementation — isolated Reward material preview (2026-10-12)

**Committed to main, local Godot review pending**. F6 scene: \`res://scenes/dev/design_system_v2_reward_preview.tscn\`; controller: \`scripts/dev/design_system_v2_reward_preview.gd\`. This is NOT the production \`scenes/reward/reward.tscn\` and does not call \`RunState\`, award upgrades, change saves or navigate away.

The review uses existing Variant C \`assets/pixel/table/approved_variant_c/table_exact.webp\` as background (no edits to source), 3 genuine reward illustrations via \`CardArtCatalog.get_reward_texture()\` with keys \`gold_windfall\`, \`relic_wager\`, and \`bonus_upgrade\`, and the real Death Wager's three category choices as **representative static text**. The 3 selectable cards demo hover, focused state, persistent selection, and a button that only updates explanatory demo text.

Opt-in \`MisdealUIKit\` functions \`apply_v2_material_plate\`, \`apply_v2_parchment_plate\`, and \`apply_v2_reward_card\` use the approved blackened timber / aged bronze / parchment palette; no legacy UI functions or production callsites were restyled.

**User acceptance test:** \`git pull\`, open \`scenes/dev/design_system_v2_reward_preview.tscn\` in Godot 4.7.x, run F6 at 1280×720; compare against the favorite Fate Spread screen. Check art loading, card labels and legible Cyrillic, three hover/focus/selection states, bottom button, no text clipping and no action beyond text feedback. If any screenshot looks less like handmade tabletop materials, tune only the isolated preview until approved. Godot executable was unavailable to connector-side author, so do not assert runtime success.


## Stage 2 — Production Reward implementation (2026-10-12)

**Committed in main, runtime QA pending:** user approved Stage 1's material direction and card text fit, then requested real Reward adoption. `scripts/reward/reward.gd` now uses existing `MisdealUIKit` DS2 helpers on the original gameplay buttons, art and labels. `scenes/reward/reward.tscn` uses the approved Variant C runtime table image as its backdrop; **the original Fate Spread asset and presentation remain unchanged**. All five reward modes preserve their business logic: normal loot, major upgrades, bonus upgrades, Death Wager, elite/crypt-guard rewards.

Presentation contract: 3 framed clickable cards when three rewards are offered, one centered card for ordinary loot; retained real portrait/reward textures, dark gothic exterior, parchment text panel. Title/effect/description wrap into bounded areas; lengthy upgrade effects are allowed extra space and full text remains in native tooltip. Reward claiming still occurs with the original single click; the isolated preview's inspect button was NOT transferred to gameplay.

Production commits: `9a5594b` (controller), `5d121d8` (existing backdrop reference), `29a797d` (long upgrade effect layout). Local Godot engine validation was unavailable. **Required QA:** complete a normal fight for centered loot; a tier's major-upgrade → loot chain; Death Wager's three choices; bonus upgrade; an elite fight's relic picks. Confirm Cyrillic fits, animation remains tasteful, correct RunState effect occurs and routes back to table, no missing image or clipped text. Do not call DS2 Reward visually accepted until a screenshot and a real choice flow are verified.


## Reward major upgrade · A1.1 (2026-12-31)

[Approved in Godot](qa/smoked_glass.md). Use one to three smoked glass panes for `major_upgrade`. Link illustrations to upgrade IDs. Keep projections visible under each pane, reserve the warm glint for focus and show the XIII seal on confirmation. Preserve the printed illustration in details. Bonus upgrades keep printed cards.

## Historical screenshot — Reward major upgrade (2026-10-12)

**D124 · superseded by A1.1 for major upgrades.** User supplied an in-engine Godot 1280×720 screenshot of the live Reward screen in `major_upgrade` mode («РАЗВИТИЕ ОТРЯДА») with a **two-hero** party and three real upgrade cards («ЖЕЛЕЗНАЯ КЛЯТВА», «ГРАД СТРЕЛ», «ПАЛАЧ»), and said **«Все отлично! Фиксируй»**. The displayed header, three framed illustrations, bronze/blackwood framing, warm parchment copy sections with fitted Cyrillic, effect lines and footer are **accepted**. Do not casually alter these live positions, material colors, illustrations or content hierarchy. This validates the pictured major-upgrade appearance, not full Reward gameplay or other reward modes. Functional claim/navigation and the distinct one-card ordinary loot, wager, bonus and elite reward variants still require separate smoke tests.

See D123 for the overall style and D124 for the original approval.


## Stage 3 candidate — Whispering Well event F6 review (2026-10-12)

A separate DS2 event preview has been added at `res://scenes/dev/design_system_v2_well_preview.tscn`, backed by `scripts/dev/design_system_v2_well_preview.gd`. It reuses existing illustrated Well background and three choice illustrations while presenting *actual recruiting-state consequences* (blood rescue, gold payment, walk away) inside parchment-card surfaces identical in material language to the approved Reward. A simulate-no-gold control demonstrates dimmed/disabled paid choice; selecting/inspecting changes only explanatory text. No game state, award or production Well presentation is affected. Godot 4.7.x F6 approval at 1280×720 required before migrating the real Well screen, and all recruit/no-recruit variants must remain functional. Do not apply the art of the Fate Spread verbatim as a generic replacement for every event illustration.


## Stage 2 — Whispering Well production event migrated (2026-10-12)

User approved the isolated event treatment and authorized the production Whispering Well migration (D125). Real `scenes/event/whispering_well.tscn` now references the same approved Variant C table backdrop; `scripts/event/whispering_well.gd` uses opt-in DS2 aged bronze, darkwood and parchment UI helpers with three physical choice cards. Existing choice art, dynamic Wizard text, current gold/party status and result text remain. Choice cards render each **real live** offer's title, cost and outcome; full original offer remains available as tooltip, with disabled-state reasons and a selected-border flash before the original clicked handler runs.

**All seven preexisting gameplay/availability/claim/navigation method bodies remain byte-for-byte unchanged** after migration. Do not interpret the F6 preview's mock choices as new mechanics. Source verification passed; running Godot 4.7.x game event screenshot and click-flow validation remains open. Check recruiting Mage by blood vs 25 gold vs rejecting, plus post-recruit revisit for extra upgrade/relic/fallback, including insufficient-gold disabled states and return to Fate Spread. Do not modify original Fate Spread or previously approved Reward major-upgrade visual baseline as part of event QA.


## Historical Design System 1.0 specification (retained for backwards compatibility)

# Misdeal Design System 1.0 — Foundation (historical implementation baseline)

Status: **Packages 1–3 implemented in a conservative core-screen pass; local Godot review pending** (2026-10-12)  
Godot: **4.7.x / GDScript**  
Canonical runtime tokens: `scripts/ui/misdeal_ui_kit.gd` (`MisdealUIKit`)  
Review scene: `res://scenes/dev/design_system_foundation_preview.tscn`

## Intent

Make Misdeal feel like **one handmade dark-fantasy game**, not a set of separately generated screens. The cursed table, the Wizard, tarot-like cards and the tactical arena share one material/typographic language. The Foundation records already-accepted values; it **does not** redesign approved scenes or alter the gameplay loop.

The existing `MisdealUIKit` already styles the table and combat interface. We extend it rather than introduce a second incompatible styling framework. All new UI should use its tokens. Old authored `.tscn` dimensions and battle-specific modular HUD chrome remain until a separate reviewed screen pass.

## 1. Color / semantic roles

| Token in `MisdealUIKit` | Color | Purpose |
| --- | --- | --- |
| `VOID` | `#020102` (approx.) | Full-screen backing behind art, never a bright gradient |
| `GOLD` | `#EDAD5C` | Headlines, selectable fate/reward, restrained attention |
| `BRONZE` | `#AB4F30` | Standard panels, quiet card frames and controls |
| `EMBER` | `#E04021` | Critical decision, risk, destructive/wager action |
| `STEEL` | `#6B99B8` | Secondary action, inspection, neutral tactical utility |
| `KNIGHT` | `#619CE0` | Knight class/identity; not generic button blue |
| `RANGER` | `#6BB863` | Ranger class/identity |
| `MAGE` | `#AD6EDB` | Mage class/identity |
| `TEXT` | `#F0D6B3` | Default readable light text |
| `TEXT_ON_DARK` | `#F7EDE0` | High-priority copy over consistently dark surfaces |
| `TEXT_SECONDARY` | `#CCBAA6` | Help, descriptions and supporting information |
| `TEXT_MUTED` | `#7A7373` | Disabled/de-emphasized *nonessential* information only |
| `STATUS_SUCCESS` | `#6BBF75` | Positive state (plus icon/wording) |
| `STATUS_DANGER` | `#E65240` | Hazard/negative state (plus icon/wording) |

Rules:
- Primary text belongs on a dark, steady panel; **never** over a fire, busy banner, high-contrast cobblestone, or animated VFX without a legibility surface.
- Aim for WCAG-like contrast of **4.5:1 for body-sized copy** and **3:1 for large display text** on real textured screenshots. Pixel art has brighter patches than a solid design token, so verify against the actual scene.
- Gold is for hierarchy. Do not make every frame, body label and decorative line gold.
- Team colors, HP bars and enemy red do **not** rely on color alone. Keep silhouettes, icons, value, spacing or positioning.
- Avoid glowing neon borders and infinite ornate microdetails.

## 2. Typography

Owner selected Liberation Serif (Typography A). Core rollout uses the four bundled Liberation Serif faces via `scripts/ui/misdeal_typography.gd`; existing unconverted labels retain their fonts. Migrate screen by screen, never blindly replace Cyrillic glyphs. Apply roles with `MisdealUIKit.apply_text_role(label, role, color)` in newly built UI.

| Role | Token | Reference size @ 1280×720 | Typical use |
| --- | --- | --- | --- |
| `display` | `TYPE_DISPLAY` | 36px | Rare major result/act splash |
| `title` | `TYPE_TITLE` | 28px | Encounter title, modal header |
| `section` | `TYPE_SECTION` | 20px | Panel grouping, category headings |
| `body` | `TYPE_BODY` | 16px | Description and decision text |
| `meta` | `TYPE_META` | 14px | Battle metadata, unit labels |
| `caption` | `TYPE_CAPTION` | 12px | Short secondary labels |
| `micro` | `TYPE_MICRO` | 10px | Nonessential dense metadata **only**; not primary instructions |

Rules:
- Prefer one title, one section hierarchy, and short descriptive copy. Never compensate for an overcrowded HUD by shrinking actionable text below caption scale.
- Use 1–2px dark text shadow where necessary for readability, not giant glowing glyphs.
- Russian strings must be checked at full width; do not abbreviate tactical orders. Font assets, if added later, must demonstrably support Cyrillic.
- Existing authored scene sizes are grandfathered in. This document specifies **new and migrated** screens, not a claim that all legacy labels already comply.

## 3. Spacing, dimensions, corners

Base increments: `SPACE_1=4`, `SPACE_2=8`, `SPACE_3=12`, `SPACE_4=16`, `SPACE_6=24`, `SPACE_8=32` (pixels).

- Reference canvas: `BASE_VIEWPORT=1280×720`, matching `project.godot`. Author at native viewport; test window scaling separately.
- Outer HUD safe inset: **24–32px** when possible; intentional full-bleed artwork is exempt.
- Panel internal padding: **16–24px**; separate component groups by **12–24px**.
- Action button minimum: **40px height**, important confirmation: **48px**. Use `apply_button_minimum` for new layouts only.
- Standard controls: `BORDER_NORMAL=2` (pixel style), quiet line `BORDER_HAIRLINE=1`, emphasized `BORDER_STRONG=3`; `CORNER_RADIUS=0`. Prefer restrained squared hardware to glossy modern pills.
- Keep strong touch targets large enough without covering half the battlefield. Battle's existing five-order layout is an explicit content requirement.
- The arena's wide center is **reserved for readable units and floor**; panels must not drift into the tactical playing field.

## 4. UI layering / readability

Advisory UI bands for **new** Control/CanvasLayer screens: `LAYER_WORLD=0`, `LAYER_GAMEPLAY_FEEDBACK=10`, `LAYER_HUD=20`, `LAYER_MODAL=40`, `LAYER_TRANSITION=60`.

These are organizational labels, **not** automatic settings for existing nodes. In the autobattler, `BattleUnit.z_index` still follows world depth and must **not** be overwritten by this global UI table.

- Art/backdrop first, then units + contact shadows, then short-lived gameplay feedback, then deliberate modular HUD, then modal/result and transition screens.
- Deployment hints remain **drag-only** and derived from real legal rectangles; no baked tactical grids on arena illustrations.
- Unit HP/name labels must not overlap other creatures or disappear into high-frequency scenery. Fight HUD must keep order names and the Fight button legible.
- The Wizard's commentary takes priority only when it adds gameplay meaning, not as a permanent large black slab over the environment.
- Physical Fate Spread and approved Variant C tabletop composition stay canonical; UI sits on top of that scene, not a replacement background.

## 5. Motion conventions (targets for later component pass)

- Hover response: **100–160ms**, clear visual contrast rather than scaling all cards wildly.
- Card reveal/selection: **180–320ms** if it does not delay interaction or obscure state.
- Battle impact/feedback remains controlled by battle FX, not shared generic UI animation.
- Respect reduced-motion/fallback requirements when motion settings are later introduced.
- These are guidance, **not an assertion** that timers/settings already exist in current code.

## 6. Implementation and migrations

Already implemented:
1. `MisdealUIKit` contains the existing canonical color palette and new semantic colors, type scale, spacing, stroke, button minimum and advisory layer tokens.
2. `MisdealUIKit.apply_text_role` and `apply_button_minimum` are **opt-in** helpers. Existing `apply_panel`, `apply_action_button`, `apply_card_button`, `apply_title`, and `apply_subtitle` remain compatible.
3. A dedicated **non-gameplay review scene** demonstrates real Godot panels, colors, buttons and type: open `res://scenes/dev/design_system_foundation_preview.tscn` via Godot and run **Current Scene (F6)**. It is not routed from Main/Menu/Table and does not alter combat.

Current rollout:
- **Package 2 — Components (implemented):** shared panel/button/card/tooltip variants, battle StyleBox migration and a live interactive preview (Section 7). **Awaiting local Godot review.**
- **Package 3 — Screen pass (not started):** review battle/table/class-select/menus against actual 1280×720 screenshots, prioritize tactical readability and preserve accepted artwork. Change layout only after approval.

### Smoke check

- Open normal Main → Table → battle: no visual/logic change should be caused by adding Foundation tokens.
- F6 preview scene: should show nine swatches, one title hierarchy, bronze/steel panel examples and primary/secondary/tactical buttons.
- No new fonts, external addons, changes to `project.godot`, combat or art resources.

Design decision: **the shared kit is the one runtime source of design token truth**, not a parallel Figma-only specification or a replacement renderer. See `docs/DECISIONS.md` (Foundation entry).

## 7. Package 2 — live component library (2026-10-12)

Source: `scripts/ui/misdeal_ui_kit.gd` and opt-in `scripts/ui/misdeal_tooltip_button.gd`  
Interactive preview: `res://scenes/dev/design_system_components_preview.tscn` (Godot F6)

The UI kit styles **native Godot Controls**. It is not a disconnected mockup or a replacement component framework. Call the shared helper **once** when the component is initialized (and after relevant state changes); styles are duplicated on each control rather than sharing mutable `StyleBoxFlat` instances.

| Component | Entry point | States, purpose |
| --- | --- | --- |
| Card-decision button | `apply_card_button(button, BRONZE)` | normal / hover / pressed / disabled, existing tactile tabletop card chroming |
| Standard / main action | `apply_action_button(button, accent, strong)` | same four states; risk in `EMBER`, neutral in `STEEL`, rare headline reward in `GOLD` |
| Selected tactical/choice action | `apply_selected_button(button, selected, GOLD)` | optional persistent selected border/fill; **visual only**, does not change `button_pressed` or game state |
| Modular battle panel | `apply_battle_panel(panel, accent, alpha)` | low-opacity original battle HUD surface; retains the approved **2px corner** from the running game |
| Battle action button | `apply_battle_button(button, accent, primary)` | same normal/hover/pressed/disabled values as pre-migration battle code; no gameplay layout changes |
| General panel / compact chip | `apply_panel(control, accent, strong)` / `apply_chip(control, accent)` | existing card/table framing plus slim status chip |
| Inset event/card surface | `apply_card_surface(panel_container, accent, selected)` | 2px/3px frame and 16px insets; no replacement for the hand-painted card artwork |
| Readable tip/description | `apply_tooltip_panel(panel_container, STEEL)` | high-opacity legible short text panel with insets |
| Native hover tooltip | `make_tooltip(message, accent)` | returns a new unattached `PanelContainer` with text; intended for `_make_custom_tooltip` |

To enable **native Godot popup tooltip** on a *new* button, instantiate
`res://scripts/ui/misdeal_tooltip_button.gd` (extends `Button`) and assign `tooltip_text`. Existing buttons intentionally keep their current tooltip behavior until explicitly migrated. Do not parent the newly created tooltip returned by `_make_custom_tooltip`; Godot's popup manager takes ownership.

The live `battle.gd` uses **`MisdealUIKit.apply_battle_panel` and `apply_battle_button`** instead of maintaining 100+ lines of duplicate `StyleBoxFlat` setup. The numeric color/transparency/border/corner rules were copied *verbatim* into shared helpers; changing the module location is not permission to redraw the user's approved modular battle HUD.

### Test scenario (Godot 4.7.x)

1. `git pull`; run `res://scenes/dev/design_system_components_preview.tscn` with **F6** at reference 1280×720.
2. Hover card/action buttons. Check contrast and pressed feedback; disabled action should remain unavailable.
3. Press **НАТИСК / ОХОТА / СТРОЙ**; exactly one retains selected visual highlight, clicking must switch it.
4. Hover **НАВЕДИ НА МЕНЯ**; ensure the native tooltip appears with readable Cyrillic, no clipping.
5. Compare inset card samples and modular battle HUD against actual tabletop and battle screens.
6. Smoke Main → Table → battle: no visual size/position shift, and `БОЙ`, all 3–5 tactics, event cards, stakes and rewards still work.

This preview is a **review gate**: the Godot executable was unavailable during connector-based implementation. No runtime claim is made before the user's local F6 test.

### Next — Package 3 screen pass

Only after visual approval, migrate select widgets and local sizes/spacing on table, battle and menus to these shared helpers. Battle unit positions, art and floor geometry are out of scope. If a shared default causes regressions, preserve the existing screen geometry and fix the variant rather than restyling the entire screen.

## 8. Package 3 — Production Screen Pass (2026-10-12)

**Scope:** selectively connect proven Component Library styles to the **real** `Main`, `Intro`, `ClassSelect`, `Table`, `Battle`, and `RunEnd` scripts without changing their approved `.tscn` positions or art.

The user explicitly requested this package before the earlier local component-gallery gate was reported as passed. Treat code as committed but the **visual gate as still pending**. Do not infer that the Godot runtime has been exercised.

| Production screen | Implemented migration | Explicitly preserved |
| --- | --- | --- |
| Main / splash | `apply_splash_hotspot` for semantic font colors, focus/disabled states | existing fully transparent normal button and painted splash |
| Intro | same hotspot for skip area, `apply_screen_copy` for high-contrast help | original intro images, timings and click handling |
| Class selection | shared copy readability for Wizard line, rules and status | knight/ranger/mage colored cards and character art |
| Table / fate cards | `apply_offer_card_frame` replaces duplicate `StyleBoxFlat` logic; shared HUD text contrast for progress/count labels | artwork, card pivots, deck/deal animations, held/marked/boss frame colors, Wizard speech |
| Tactical battle | `apply_battle_order_choice` highlights **only** current 3–5 selected order using existing button style; shared copy contrast improves hint, description and run metadata | all tactical effects, enemy AI, positions, modular HUD size, floor and fight flow |
| RunEnd | summary and Wizard explanation use shared readable text styling | result conditions, exact data, animations and approved background |

### Screen-pass components

- `apply_screen_copy(label, color, emphatic)`: text color and 1px shadow **only** — keeps every Label's authored font size, position and line wrapping, avoiding accidental UI overflow.
- `apply_splash_hotspot(button)`: **font color overrides only**. Never call `apply_action_button` on a transparent hotspot over a painted splash.
- `apply_offer_card_frame(button, boss, marked, held)`: single semantic card-frame implementation, reproducing the actual original normal/hover/pressed palette and 3px/4px borders. `RunState` stays outside UIKit. The priority remains **boss → wizard marked → held**.
- `apply_battle_order_choice(button, selected, accent)`: preserve compact battle button styling and overlay a more readable selected accent. `toggle_mode`, `button_pressed`, combat order selection and unlocked/order-count rules continue to live entirely in `battle.gd`.

### Required local review

1. `git pull` and Godot 4.7.x: enter normal Main → Intro → ClassSelect → Table → Battle → Results.
2. Main start and intro skip hotspots remain transparently on top of authored illustrations. Mouse hover and keyboard focus continue working.
3. Class selection: all three classes keep their authored accent and click/hover/confirm animations; Russian rule/status text remains legible.
4. Table: check normal, held, Wizard-marked and boss cards (including hover), stakes, cards dealing/returning; verify the new shared card-frame helper preserves old highlights.
5. Battle: choose НАТИСК → ОХОТА → СТРОЙ; where available check ЖЕРТВА and НЕПОВИНОВЕНИЕ. Only selected order should have the persistent accented state. Launch battle, confirm abilities/target preview and rewards unchanged.
6. RunEnd: success and death data display with no clipping/overlap at 1280×720.
7. Open both `scenes/dev/design_system_foundation_preview.tscn` and `scenes/dev/design_system_components_preview.tscn` with F6 if not already locally verified.

No engine executable was present in the connector execution environment, so source-level checks are **not** a substitute for these visual and interaction tests.

### Next after acceptance

Fix any reported local UI visibility or error regression **before** new art passes. Future polishing should be scoped and screenshot-driven (especially dense card text and 5-order battle states), not a fresh wholesale redesign or new UI framework. Keep `MisdealUIKit` the one source of style truth.
