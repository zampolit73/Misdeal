## Акт II «Южная дорога»

[История Гарта, концепт-лист, 45 карт, новый стол и план](../../../ACT2_SOUTHERN_ROAD.md) · [Первый пакет работы](../../../ACT2_SOUTHERN_ROAD.md#7-как-продолжить-работу-из-нового-чата)

## Commercial licensing

[License policy and local preflight](../../../LICENSE_POLICY.md) · [machine-readable third-party registry](../../../../THIRD_PARTY_ASSETS.json) · [distribution notices](../../../../THIRD_PARTY_NOTICES.md). Open legacy review; no clearance claim.

**QA Hub:** [единый F6-каталог, карты, Travel и управление проверкой](../../../QA_HUB.md).

## Cinematic Travel Batch 02 V2

[Seven locations /31 outcomes: implementation, verification and F6](../../../TRAVEL_BATCH02_V2.md) · [native31-state contact sheet and corrected frames](../../../qa/travel_batch02/README.md).

## D418 — latest event

- **A1V1 concept, pending visual review:** [Act I Memory Stained Glass — 24 narrative shards](../../../ACT1_MEMORY_STAINED_GLASS_CONCEPT.md). Design/handoff only, not yet a Godot feature.

[Jack: selected art, three choices, canine animation, native QA and F6](../../../D418_JACK_EVENT.md).40/45 ordinary Act1 cards; event requires Ranger.

## Current visual-polish delivery (2026-11-09)

[Release QA and local launch](../../../VISUAL_POLISH_RELEASE_QA.md) · [native audit](../../../VISUAL_POLISH_AUDIT.md) · [interactive before/after](../../../qa/visual_polish/compare.html) · [user brief](../../../requests/2026-11-09-visual-polish-plan.md) · [current handoff](HANDOFF.md). D414–D417 are merged; historical pending notes below are superseded by current state.

## D391 — D390 pixel figures rejected; source-pixel QA pilot removed (2026-11-04)

[Historical D390 QA](../../../D390_HERO_C3_NATIVE_PIXEL_QA.md) is rejected by player after actual F6; D390 asset, scene and test have been removed from main. Previous [D389 C3 still comparison](../../../D389_HERO_C3_96_STILL_QA.md), `res://scenes/dev/d389_hero_c3_96_preview.tscn`, remains an **unapproved** art reference. No gameplay art changed. [Current handoff](HANDOFF.md).

## D390 — native C3 pixel-art miniature QA (2026-11-04)

[D390 QA / art provenance and F6](../../../D390_HERO_C3_NATIVE_PIXEL_QA.md) — three original 96px **static** transparent Knight/Ranger/male Mage poses, source `assets/pixel/units/hero_c3_keyposes_qa/c3_native_d390_96.webp.b64`, F6 `res://scenes/dev/d390_hero_c3_native_preview.tscn`. Production sprites unchanged; art approval and animation still pending.

## D389 — C3 three-hero 96px art trial (2026-11-04)

[Full QA and provenance](../../../D389_HERO_C3_96_STILL_QA.md) · `res://scenes/dev/d389_hero_c3_96_preview.tscn` F6. New concept-derived 96px alpha stills beside actual production heroes; previous 48px samples preserved, live game unchanged. Native and player art signoff pending.

## D388 — C3 preview grounded after real F6 screenshot (2026-11-04)

[QA and local F6 checks](../../../D387_HERO_C3_KEYPOSE_QA.md) · [merged PR #54](https://github.com/zampolit73/Misdeal/pull/54) · [Godot 148/148 PASS](https://github.com/zampolit73/Misdeal/actions/runs/41719054033). Same-floor current/C3 pairs, labeled two-scale toggle, no live hero replacement. Further C3 sprite production requires original 96px art rather than 48px extracted concept cutouts.

## D387 — C3 hero miniature isolated key-pose QA (2026-11-04)

[D387 preview and constraints](../../../D387_HERO_C3_KEYPOSE_QA.md) · F6 res://scenes/dev/d387_hero_c3_keypose_preview.tscn. Three static alpha concept poses beside real current heroes over approved Firing Square arena. **Not 25-frame atlases, not production replacement.** [Current handoff](HANDOFF.md).

## Hero miniatures design system — visual proposal (2026-11-03)

[Hero Miniatures Design System v0.1](../../../HERO_MINIATURES_DESIGN_SYSTEM.md): unified art grammar, palette chips and animation review gates for Knight, Ranger and male Mage. Draft only; no sprite changes. [Current handoff](HANDOFF.md).

## D385 — Screenshot-driven wave break UI fix (2026-11-03)

[PR #53](https://github.com/zampolit73/Misdeal/pull/53) · [native Godot 145/145 and screenshot evidence](https://github.com/zampolit73/Misdeal/actions/runs/41693963970) · [current handoff](HANDOFF.md). D384 first-target prediction now stays in its one-line DS3 plate, authored wave warning no longer clips from left, and survivor sprites separate after wave-I clamp. Live on main; awaiting user's F6 review.

## D384 — Wave intermission briefing & collision-free redeployment (2026-11-03)

[Implementation & F6 acceptance](../../../D384_WAVE_TACTICAL_BRIEFING_QA.md) · [PR #51](https://github.com/zampolit73/Misdeal/pull/51) · [Godot 144/144 tests and native screenshots](https://github.com/zampolit73/Misdeal/actions/runs/41684975966). Existing Iron Wall/Firing Square only: read-only predicted first targets update as heroes move and orders are previewed; intersecting survivors separated on legal prep floor. **Human F6 signoff pending.** [Current handoff](HANDOFF.md).

## D383 shipped Firing Square two-sided wave combat — 2026-11-03

[Approved and implemented crossfire design + solo/duo/trio F6 QA](../../../D383_FIRING_SQUARE_WAVE_DESIGN.md) · [PR #50](https://github.com/zampolit73/Misdeal/pull/50) · [Godot 139/139 GUT plus two real 1280×720 Battle images](https://github.com/zampolit73/Misdeal/actions/runs/41680950521). Firing Square joins Iron Wall as the **second selective** two-wave arena; Wave II attacks from left-rear and right after a visible telegraph. No new art or enemies. **Human F6 review still pending.** [Current handoff](HANDOFF.md).

## D383 proposed Firing Square crossfire (2026-11-03)

[Proposed second selective wave arena design, **NOT live**](../../../D383_FIRING_SQUARE_WAVE_DESIGN.md): preserve all five original enemies, first right-side line → second **left-rear/right** crossfire with explicit warning and reposition; distinct from accepted D382 Iron Wall. Pending user approval prior to coding. [Current handoff](HANDOFF.md).

## D382 optional Iron Wall two-wave pilot — 2026-11-03

[Full design and F6 acceptance](../../../D382_IRON_WALL_WAVES_PILOT.md) · [PR #49](https://github.com/zampolit73/Misdeal/pull/49) · [Godot 133/133 native GUT](https://github.com/zampolit73/Misdeal/actions/runs/41602412061). Scoped only to Iron Wall, one intermission with survival HP and redeployment, ordinary tactic changes, one final Reward. Open `res://scenes/dev/d382_iron_wall_wave_playtest.tscn` (F6) for solo/duo/trio. **Human evaluation still pending; do not expand waves to other arenas without feedback.** [Current handoff](HANDOFF.md).

## D381 Fate Spread native visual fix (2026-11-03)

[User screenshot bug, implementation and F5 QA](../../../D381_FATE_SPREAD_QA.md) · [PR #48](https://github.com/zampolit73/Misdeal/pull/48) · [Godot 128/128 tests + 4/8 real screenshots](https://github.com/zampolit73/Misdeal/actions/runs/41593955768). Baked-reference duplicate counters, wrongly printed VI, Roman V overlap and miniature parchment title wraps corrected; **approved artwork unchanged, human F5 signoff open**. [Current handoff](HANDOFF.md).

## Windows Godot import / Git status recovery (2026-11-03)

[Local Git hygiene guide](../../../LOCAL_GIT_HYGIENE.md) · [PR #47](https://github.com/zampolit73/Misdeal/pull/47) · [read-only local audit PowerShell script](../../../../scripts/dev/local_git_hygiene.ps1). Avoid ignoring Godot .import/.uid metadata or bulk cleaning; A1M2 F5 acceptance still open. [Current handoff](HANDOFF.md).

## CURRENT 2026-11-03 — A1M2 Castle Memory expanded

[Actual clue sources and F5 QA](../../../A1M2_CASTLE_MEMORY_EXPANSION.md) · [PR #46](https://github.com/zampolit73/Misdeal/pull/46) / [native Godot 4.7.2 CI SUCCESS, 124/124 GUT](https://github.com/zampolit73/Misdeal/actions/runs/41518216229). Ration, southern march and silenced witness clues on existing Act I events; Bone Tax 20/25, Last Camp healer 30/35. Player's local F5 story/legibility review remains open. Next-chat instructions: [HANDOFF](HANDOFF.md).

## CURRENT (2026-10-31) — live F5 audio source inspection

[D377 audio isolation steps](../../../D377_LIVE_AUDIO_SOURCE_DIAGNOSTICS.md) / [D378 next-chat checkpoint](../../../D378_NEW_CHAT_HANDOFF.md). [PR #40](https://github.com/zampolit73/Misdeal/pull/40), [Godot 4.7.2 native CI 86/86 PASS](https://github.com/zampolit73/Misdeal/actions/runs/41191238662). User heard no difference after ambience rollback; source/channel and local build version still require player verification.

## Latest 2026-10-29 — D374 silent-first audio release

[Current continuation](../../../D376_NEW_CHAT_HANDOFF.md), [reason and QA](../../../D374_SILENT_FIRST_AUDIO.md). [D374 PR #39](https://github.com/zampolit73/Misdeal/pull/39) and [Godot 4.7.2 native CI 84/84](https://github.com/zampolit73/Misdeal/actions/runs/40854842019). The user rejected prior audible location loops in real gameplay; new default is silent, human F5 confirmation pending.

## Current 2026-10-29 — D373 real recorded location audio

[Current handoff](../../../D374_NEW_CHAT_HANDOFF.md) / [D373 attribution, original source SHA and acoustic test](../../../D373_RECORDED_FOLEY_CREDITS.md). [PR #38](https://github.com/zampolit73/Misdeal/pull/38) / [Godot CI SUCCESS 81/81](https://github.com/zampolit73/Misdeal/actions/runs/40823152431). The Courtyard preference is preserved; new Castle/Ossuary user listening NOT YET APPROVED.

## Current — D372 environmental audio redesign (2026-10-29)

[New-chat handoff](../../../D373_NEW_CHAT_HANDOFF.md) / [D372 audio spec and F6 QA](../../../D372_SPATIAL_AUDIO_SCENES.md). [PR #37](https://github.com/zampolit73/Misdeal/pull/37), [Godot CI 79/79](https://github.com/zampolit73/Misdeal/actions/runs/40769450969). Acoustic naturalness **awaits player listening**; no automatically assumed acceptance.

## D371 audio verification (2026-10-29)

[Audio diagnostics and player test](../../../D371_SOUND_DIAGNOSTICS.md) / [latest project handoff](../../../D372_NEW_CHAT_HANDOFF.md). [PR #36](https://github.com/zampolit73/Misdeal/pull/36) / [Godot 4.7.2 CI 78/78](https://github.com/zampolit73/Misdeal/actions/runs/40767000965); no human audibility approval yet.

## D370 sound-audibility hotfix — current (2026-10-28)

[Audibility root cause and test steps](../../../D370_AUDIO_AUDIBILITY_FIX.md) / [current handoff](../../../D371_NEW_CHAT_HANDOFF.md). [PR #35](https://github.com/zampolit73/Misdeal/pull/35) native [CI 75/75](https://github.com/zampolit73/Misdeal/actions/runs/40732846429). D369 had inaudible mixing; F6 now autoplays ambience and offers a diagnostic tone, acoustic confirmation still open.

## Latest audio handoff — D369 released (2026-10-28)

[Current D370 continuation](../../../D370_NEW_CHAT_HANDOFF.md) / [D369 location ambience QA](../../../D369_AMBIENCE_PILOT.md). [PR #34](https://github.com/zampolit73/Misdeal/pull/34) and [Godot native CI 72/72 PASS](https://github.com/zampolit73/Misdeal/actions/runs/40711701797); human audio F6/F5 review open. D368 battle SFX and approved B Oak remain unchanged.

## Latest audio release (2026-10-28)

[D368 combat sound QA / implementation](../../../D368_COMBAT_FOLEY.md) and [D369 current new-chat handoff](../../../D369_NEW_CHAT_HANDOFF.md). D368 merged to main via [PR #33](https://github.com/zampolit73/Misdeal/pull/33), [Godot CI 65/65 PASS](https://github.com/zampolit73/Misdeal/actions/runs/40705404555); F6/F5 ear acceptance still pending.

**CURRENT NEW-CHAT HANDOFF (2026-10-27):** [D367 — Audio 1 pilot, current exact release and next auditory approval](../../../D367_NEW_CHAT_HANDOFF.md). PR #31 merged; Godot 4.7.2 CI 56/56 PASS; three A/B/C WAV samples await user audition in F6. Older "CURRENT" handoffs below are historic.

**Latest visual handoff (2026-10-25):** [D346 «Гремучий мост» final approved scene](../../../D346_NEW_CHAT_HANDOFF.md). A1P3 live F5 playtest still pending.

**CURRENT WORK (2026-10-23):** [A1P3 live Act I stage-handoff testing and F5 playtest](../../../A1P3_NEW_CHAT_HANDOFF.md) — [PR #13](https://github.com/zampolit73/Misdeal/pull/13); [concrete manual checklist](../../../A1P3_LOCAL_PLAYTEST.md). Automated tests do **not** replace a real 12+XIII run.\n\n**CURRENT HANDOFF (2026-10-23):** [A1P2 — verified state and next real Act-I playtesting steps](../../../A1P2_NEW_CHAT_HANDOFF.md). A1P2 was **merged** as [PR #12](https://github.com/zampolit73/Misdeal/pull/12); [43/43 Godot GUT native PASS](https://github.com/zampolit73/Misdeal/actions/runs/39960631781). Older handoffs below are historical.\n\n**GUT1 (2026-10-23):** [Godot 4.7.2 GUT 9.7.1 module tests and local/GitHub usage](../../../GUT_TESTING.md). [13/13 real tests initial PASS](https://github.com/zampolit73/Misdeal/actions/runs/39951474299) in [PR #8](https://github.com/zampolit73/Misdeal/pull/8).

**OPT1 + OPT4 (2026-10-23):** [Smart QA modes and F6 QA Hub](../../../QA_HUB.md): [PR #7 merged](https://github.com/zampolit73/Misdeal/pull/7), [8/8 native + 5/5 real screenshots PASS](https://github.com/zampolit73/Misdeal/actions/runs/39944961444). No main game/menu changes.

**Latest art handoff:** [D345 approved Chained Prisoner](../../../D345_NEW_CHAT_HANDOFF.md) (2026-10-23). Existing CI5 Battle and native QA history remain valid.

**CI5 (2026-10-23):** [Live Court trio / Grave Bell duo and three original 25-pose animation atlases](../../../CI_AUTOMATION.md) — [8 original Battle frames + 75 frame audit PASS](https://github.com/zampolit73/Misdeal/actions/runs/39939170351). Existing game graphics unchanged.

**CI4 (2026-10-23):** [Native Godot Battle motion frames and review artifacts](../../../CI_AUTOMATION.md) — original production combat PNG + motion CSV, real [CI4 PASS](https://github.com/zampolit73/Misdeal/actions/runs/39937515858), [PR #5](https://github.com/zampolit73/Misdeal/pull/5).

**CI3 (2026-10-23):** [Native Godot 4.7.2 visual QA capture setup](../../../CI_AUTOMATION.md) — [4 real screenshots artifact, SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/39934851995); manual rerun after merge; no game-art approvals changed.

**CI2 (2026-10-23):** [Seven-scenario Godot 4.7.2 PR validation and Wizard art text geometry fix](../../../CI_AUTOMATION.md) — [7/7 native PASS](https://github.com/zampolit73/Misdeal/actions/runs/39933674652) and [D291 main PASS](https://github.com/zampolit73/Misdeal/actions/runs/39933807515). Visual F6 remains separate.

**CI1 (2026-10-23):** [Browser-led GitHub + Godot native PR automation](../../../CI_AUTOMATION.md) — project-wide Godot 4.7.2 gate, original class/table/battle/card smokes, retained logs. This is technical QA, **not** visual approval. D344R2 and D345 art context below remains authoritative.

**Latest handoff:** [D344R2 replacement Candle Seller](../../../D344R2_NEW_CHAT_HANDOFF.md) (2026-10-23).

**Latest handoff:** [D344 approved Candle Seller](../../../D344_NEW_CHAT_HANDOFF.md) (2026-10-23).

**Latest handoff:** [D343 approved Lost Purse](../../../D343_NEW_CHAT_HANDOFF.md) (2026-10-22).

**Latest handoff:** [D342 approved Ash Rest edited horizon](../../../D342_NEW_CHAT_HANDOFF.md) (2026-10-22).

**Latest handoff:** [D341 approved Gravedigger Shop](../../../D341_NEW_CHAT_HANDOFF.md) (2026-10-22).

**Latest handoff:** [D340 approved Whispering Well](../../../D340_NEW_CHAT_HANDOFF.md) (2026-10-22).

**Latest handoff:** [D339 approved Grave Crossfire](../../../D339_NEW_CHAT_HANDOFF.md) (2026-10-22).

**Latest handoff:** [D338 approved Bone Swarm](../../../D338_NEW_CHAT_HANDOFF.md) (2026-10-22).

**Latest handoff:** [D337 approved Gallows Volley](../../../D337_NEW_CHAT_HANDOFF.md) (2026-10-22).

**Latest handoff:** [D336 approved Graveyard Ambush](../../../D336_NEW_CHAT_HANDOFF.md) (2026-10-22).

**Latest handoff:** [D335 approved Bone Ritual](../../../D335_NEW_CHAT_HANDOFF.md) (2026-10-22).

# Misdeal Documentation Index

**D334 CURRENT · 2026-10-21:** [D334 consolidated new-chat handoff](../../../D334_NEW_CHAT_HANDOFF.md). D333 approved `bone_patrol` FINAL cleaned watchtower scene SHIPPED, D331 approved `blood_ledger` + `bone_crush` shipped, Card DS3 D328 frozen; latest real [D315/D316 Godot native PASS](https://github.com/zampolit73/Misdeal/actions/runs/39662338488). Next new chat: visibly render and show three **Bone Ritual** (`bone_ritual`) candidate illustrations; no choice yet. The D333 older claim that ritual triptych already appeared is unverified.\n\n
**D294 CURRENT · 2026-10-20:** Start from [D294 new-chat handoff](../../../D294_NEW_CHAT_HANDOFF.md). D293 material-based Battle DS3 has native [Godot 4.7.2 PASS](https://github.com/zampolit73/Misdeal/actions/runs/39399922113) but **requires user's first D293 visual screenshot** (D292 flat-black UI rejected). [Full DS2 restore point](../../../DS2_CHECKPOINT.md) unchanged. The older “CURRENT” entries below are historical.


**D273 CURRENT · 2026-10-19:** **Act1 card #39 «СУД БЕЗМОЛВНЫХ» officially released; 39/45 live.** User accepted D271 painted arena; D272 independently verified 75 original approved D267 alpha frames with safe 3px+ margins, 27 original SOURCE warnings retained for evidence-led future motion review. [Godot 4.7.2 native real ordinary-dealt card → Court Battle → Reward → Table PASS](https://github.com/zampolit73/Misdeal/actions/runs/39264156351), 6 real battles + 54 functional cases. [D267 approved-rich SHA rebuild PASS](https://github.com/zampolit73/Misdeal/actions/runs/39264427458). [D273 current handoff](../../../D273_NEW_CHAT_HANDOFF.md) · [D273 release report](../../../D273_COURT_CARD39_RELEASE.md). All historical notes below saying #39 is QA-only / D271 not uploaded are **superseded**. Next D274 prepare #40 with *new* original enemy identities/mechanic and D168 2–3 art concepts, unless user chooses other priorities.

**D270 CURRENT · 2026-10-19:** Original **editable empty Court SVG** staged in real QA-only Battle, original D265 rollback retained. F6 Court **B** art A/B, **L** upper light, **G** D264 lower floor guide. [Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/39255650012): D270 native SVG + B/L/G, six real boots, 54/54 original Court BattleUnit cases, direct QA Battle→Reward→Table. Still requires **visual art-quality approval**, D267 x1/27 rich sprite-source warning review and separate #39 release; live **38/45**. [D270 latest handoff](../../../D270_NEW_CHAT_HANDOFF.md) · [D270 QA report](../../../D270_COURT_EMPTY_ARENA_NATIVE_QA.md) · [new editable Court environment](../../../../assets/pixel/battle/arenas/court_of_the_mute_d270_empty_qa.svg).


**D269 CURRENT · 2026-10-19:** User accepted D268 native real Battle F6. Court-only subtle upper ambient depth (cold shafts, brazier breath and sparse dust), F6 **L** light A/B / **G** exact green walkable-floor highlight; [Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/39252464563) checks D269 native F6, 6 real boots, 54 original Court BattleUnit fights, direct QA Battle→Reward→Table. **Real richly illustrated ACTOR-FREE arena remains needed**, D265 texture remains provisional, 27 original rich D267 source frame flags need artistic ×1 review, card #39 not live (38/45). [D269 handoff](../../../D269_NEW_CHAT_HANDOFF.md) · [D269 QA record](../../../D269_COURT_UPPER_TRIBUNAL_ATMOSPHERE_QA.md) · [D269 F6 scene](../../../../scenes/dev/court_of_the_mute_d268_real_battle_preview.tscn).


**D268 VERIFIED CURRENT · 2026-10-19:** [Godot 4.7.2 native 54-case Court + QA Fight→Reward→Table SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/39249979969); mean hero HP 83.84% / 75.54% / 80.16% solo/duo/trio after narrow Court-only balance. [Latest next-chat handoff](../../../D268_NEW_CHAT_HANDOFF.md) · [complete D268 native/balance report](../../../D268_NATIVE_COURT_BALANCE_AND_ROUTE_PASS.md) · [F6 actual Court battle](../../../../scenes/dev/court_of_the_mute_d268_real_battle_preview.tscn) · [D267 rich animation x1/gallery with 27 warning-point controls](../../../../scenes/dev/court_of_the_mute_d267_rich_animation_preview.tscn).

**WHAT REMAINS:** true x1 original sprite artistic inspection + 27 QC source flags, **finished rich character-free Court tribunal instead of provisional D265 geometry**, final art QA, intentional #39 release to 39/45 with ordinary dealt-card smoke. **Currently 38/45 live, #39 unreleased, target_path empty.** Older D267 approvals/import status are historical; their three user-approved original PNG and 75 animation frames are already committed and remain locked.

## Read first (current, short, authoritative)

1. [Development rules](../AGENTS.md) — project goals, GitHub workflow, engine, art gates.
2. [Concept](CONCEPT.md) — high-level design pillars and Fate Spread.
3. [Current Project State](PROJECT_STATE.md) — **what is implemented now**; live Act1 38/45; both D197 real Battle→Reward→Table and D198 ordinary-deal native release smoke user-reported PASS; next card #39.
4. [Roadmap](ROADMAP.md) — completed milestones and next priorities.
5. [Active Decisions](DECISIONS.md) — binding summarized requirements and links to original decisions.
6. [Canonical Handoff](HANDOFF.md) — only one active next-chat continuation pointer.

## Fixed project backups

- [КАРАМБА73 — full GitHub-tracked project checkpoint and safe restoration procedure](../../../checkpoints/KARAMBA73_2026-10-16.md) — restore trigger, exact project status and immutable-branch policy.

## Specialist references

- [Design System](../../../DESIGN_SYSTEM.md) — DS2/Variant C and historic UI patterns.
- [Visual Asset Registry](../../../VISUAL_ASSET_REGISTRY.md) — accepted image paths and legacy inventory.
- [D153 encounter specification](../../../DECK_EXPANSION_D153_THREADBARE_THEATRE.md).
- [Black Crossing #37 encounter, battle QA and release gates](../../../D188_BLACK_CROSSING_ENCOUNTER.md).
- [D199 approved card #38: Road of Black Lanterns concept, five skeletons and production gates](../../../DECK_EXPANSION_D199_BLACK_LANTERN_ROAD.md).
- [D219 Lantern Archer original bow animation F6 QA](../../../D219_LANTERN_ARCHER_ANIMATION_QA.md) — current fifth-role gate, native Godot pending.\n- [D218 Extinguished Guide original 25-frame art / towering visual native F6](../../../D218_EXTINGUISHED_GUIDE_ANIMATION_QA.md) — current QA stage; guide 1.8x vs bearer 1x, not combat live.
- [D217 Oil Acolyte original SVG animation QA and local raster source review](../../../D217_OIL_ACOLYTE_ANIMATION_QA.md) — new Godot F6 gallery; not production art.
- [D216 original Lantern Bearer 25-pose atlas & isolated F6 gallery](../../../D216_LANTERN_BEARER_ANIMATION_QA.md) — **current QA gate**; not live battle sprites.
- [D215 original spear Sentinel animation candidate and F6 gallery](../../../D215_SENTINEL_NATIVE_ANIMATION_QA.md) — user-reported isolated F6 gallery OK, not live art.
- [D213 canonical five-skeleton animation master production brief](../../../D213_BLACK_LANTERN_MASTER_ANIMATION_BRIEF.md) — **correct 6×5 Godot state-row layout, supersedes chat D212/D213 row-major layout**.
- [D214 Lantern Bearer art production specification](../../../D214_LANTERN_BEARER_PRODUCTION_SPEC.md) — 25 original cel descriptions, shield/lamp identity, pixel QA; awaiting production sprites.
- [D211 long-spear Road Sentinel two illustration concepts](../../../D211_ROAD_SENTINEL_SPEAR_CONCEPT_OPTIONS.md) — **user selected option A**, not yet animated sprites.
- [D210 five skeletal animation source QC and acceptance requirements](../../../D210_BLACK_LANTERN_ANIMATION_ART_QA.md) — current #38 art stage.
- [D209 approved original forest scene and native lanternlight/footprint QA](../../../D209_BLACK_LANTERN_ARENA_NATIVE_QA.md) — native composition F6 approved.
- [D208 54-case baseline and local lanternlight balance candidate](../../../D208_BLACK_LANTERN_BALANCE_PASS.md) — historical D208 simulation comparison, both native functional PASS.
- [D207 54-case native BattleUnit matrix](../../../D207_BLACK_LANTERN_BATTLE_MATRIX.md) — historical D207 native 54/54 functional PASS.
- [D206 staged encounter resources, isolated lanternlight and native contract smoke](../../../D206_BLACK_LANTERN_ENCOUNTER_STAGING.md) — historical D206 isolated contract PASS.
- [D205 selected forest arena, sprite concept QA, and light preview](../../../D205_BLACK_LANTERN_ASSET_AND_LIGHT_STAGING.md) — earlier art stage notes; D209 arena F6 already approved.
- [D153 D176 balance/QA](../../../D153_BALANCE_D176.md).
- `UNIT_ANIMATION_PACK1.md`, `UNIT_ANIMATION_PACK2.md` — sprite frame contracts, where relevant.
- `NEXT_CHAT_HANDOFF.md`, `SESSION_CHECKPOINT.md`, `D153_NEXT_CHAT_START.md` — intentionally short compatibility pointers to canonical `HANDOFF.md`.

## Immutable pre-cleanup history

[Archive index](../../2026-10-15-pre-cleanup/README.md) contains **12 original complete files unchanged**, including the long dated audit/handoffs and all historic D001–D178 decisions. Current working documents supersede obsolete status text in archived records; older accepted design requirements remain valid unless explicitly overridden.

## Maintenance convention

**One status update per session**, rather than pasting the same status paragraphs into six unrelated files:
- `PROJECT_STATE.md`: facts actually in `main`, observed/native QA results and unresolved gates.
- `ROADMAP.md`: next milestones/priority and checkbox state only.
- `DECISIONS.md`: important new decisions (and link to archive for existing rules).
- `CHANGELOG.md`: concise committed change summary.
- `HANDOFF.md`: exactly one updated next-step brief.
- `AGENTS.md`: permanent development/art rules **only**.
Retain commit history and add a dated archive when a working file again accumulates too much obsolete session narration.
