<!-- threadbare-theatre-stage-v1: original Misdeal theatre with generated oak boards, docs/qa/arena_scale_pass/production.md -->

<!-- firing-square-v1: original Misdeal square with generated paving, docs/qa/arena_scale_pass/production.md -->

<!-- last-bell-v1: original Misdeal bell terrace with generated paving, docs/qa/arena_scale_pass/production.md -->

<!-- iron-wall-v1: Misdeal gate yard with generated paving, docs/qa/arena_scale_pass/production.md -->

<!-- ossuary-gate-v2: Misdeal remaster with wet paving and original parapet, docs/qa/arena_scale_pass/production.md -->

<!-- graveyard-ambush-v2: original Misdeal cemetery with generated paving, docs/qa/arena_scale_pass/production.md -->

<!-- bone-patrol-gallery-v3: generated Misdeal gallery, woodland ravine and D416 cloth, docs/qa/arena_scale_pass/production.md -->

<!-- crypt-guard-v4: generated Misdeal crypt with original D416 cloth, docs/qa/arena_scale_pass/production.md -->

<!-- bone-shepherd-pasture-v1: generated from Misdeal references, docs/qa/arena_scale_pass/production.md -->

<!-- death-wager-hall-v1: generated from Misdeal references, docs/qa/arena_scale_pass/production.md -->

<!-- act2-convoy-road-scale-v2: original Misdeal plate with localized generated road edit; docs/qa/arena_scale_pass/README.md -->

<!-- closing-market-motion-pilot: original shader, no third-party additions; docs/qa/closing_market_motion/README.md -->

# Misdeal — third-party notices (working inventory)

This initial notice consolidates existing documented credits; it is **not**
a completed commercial-release clearance or an export-ready exhaustive list.
See [License Policy](docs/LICENSE_POLICY.md) and [registry](THIRD_PARTY_ASSETS.json).
Preserve the actual upstream license/copyright text when distributing.

## Procedural shader math

Supplemental attribution for arithmetic variants resembling [Hash without Sine](https://www.shadertoy.com/view/4djSRW).
Copyright (c) 2014 David Hoskins. Retain the [MIT notice](licenses/shader-math/Hoskins-MIT.txt).

## Godot — legacy-godot

Godot Engine 4.7.2-stable, Godot Engine contributors and Juan Linietsky, Ariel Manzur.
[MIT license](licenses/godot-4.7.2/LICENSE.txt) · [authors](licenses/godot-4.7.2/AUTHORS.md) ·
[third-party copyright notices](licenses/godot-4.7.2/COPYRIGHT.txt). Keep all three files with the Windows build.
[Official guidance](https://docs.godotengine.org/en/stable/about/complying_with_licenses.html).

## GUT 9.7.1 — legacy-gut / legacy-gut-fonts

Tom "Butch" Wesley, MIT; version and pinned upstream commit documented
[in the project GUT guide](docs/GUT_TESTING.md).
[Original bundled MIT license](addons/gut/LICENSE.md).
The vendored Anonymous Pro font notice (Mark Simonson, OFL-1.1) is at
[addons/gut/fonts/OFL.txt](addons/gut/fonts/OFL.txt).
Check notices separately for the remaining GUT fonts, images and dependencies.
The internal Windows export excludes GUT and its fonts. See the
[package review](docs/provenance/windows-package-review.md). This does not
extend MIT to bundled fonts or clear historical source redistribution.

## Third-party CC0 audio — legacy-act1-audio / legacy-combat-audio-v2 / legacy-combat-hotfix

Per-file authors, source links, edits and license evidence in the existing
[Third-party audio source ledger](docs/audio/THIRD_PARTY_AUDIO_LICENSES.md).
CC0-1.0 is declared there for contributions from Kenney, AntumDeluge,
bonebrah, Department64, JaggedStone, SketchMan3, artisticdude (submitted by
Ogrebane), Zane Little Music, Brian MacIntosh (BMacZero), Julie Damsgaard /
Spring Spring, Luke.RUSTLTD, saturdaysoundguy and JoeDinesSound.
[CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/).
[CC0 text](licenses/qc19-hound-vocal/CC0-1.0.txt). [Act I and Combat V2 grant review](docs/provenance/december-rights.md) covers 41 project files.
The four Kenney steps and the three edited archery recordings are credited in the audio ledger above.

## Recorded ambience — legacy-d373-ambience

[Attribution 3.0 Unported text](licenses/audio/CC-BY-3.0.txt).

- **Creaky light wooden door** by **fractilegames** —
  [source](https://opengameart.org/content/creaky-light-wooden-door),
  [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/).
  Cropped to two segments, normalized, downmixed, resampled and edited
  into the Castle composite `d369_castle_roomtone.wav`.
- **Bones 2** by **AntumDeluge** —
  [source](https://opengameart.org/content/bones-2),
  [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/).
  Two edited rattles in the Ossuary composite.
- **Ambient Water Drips**, **Blender Foundation**, from *Yo Frankie!* —
  [source](https://opengameart.org/content/ambient-water-drips),
  [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/).
  Cropped, mixed, resampled and edited into
  `d369_ossuary_roomtone.wav`.

See [D373 original source and output hashes](docs/D373_RECORDED_FOLEY_CREDITS.md).
D374 disabled default ambience playback, but the files are still tracked;
if distributed, these credits must accompany them.

## Project-origin road cinematic plate

`travel-v5-road-lost-purse-wide-generated`: Misdeal project / ChatGPT image generation, 2026-11-27. Only existing project reference art, no external ingredients. [Source and hashes](docs/qa/travel_road_v5/README.md); pending historical rights review is not commercial clearance.

## Project-origin rescue cinematic pose atlas

`travel-v5-rescue-living-poses-generated`: Misdeal project / ChatGPT image generation and sprite preparation, 2026-11-27. Four distinct poses per original character, generated from existing project-only references, packed to lossless WebP. [Provenance](docs/qa/travel_rescue_v5/README.md); historical source and tool rights review still pending for release.

## Project-origin Travel actor source-detail repack

`travel-actor-hd-source-repack`: Misdeal project / existing generated source artwork, source-detail packing on 2026-11-27. Seven 3× native-detail atlases derived from approved project characters, rear walks and rescue poses; no new external ingredient. [Source hashes and QA](docs/qa/travel_actor_hd/README.md). Legacy reference and tool rights review remains open for commercial release.

## Project-origin Borrowed Boots cobbler work cels

`travel-v5-squire-work-cels-generated`: Misdeal project / ChatGPT image generation and deterministic source preparation, 2026-11-28. Four original source-registered local work frames using only existing Misdeal artwork. [Source and hashes](docs/qa/travel_camp_v5/README.md); legacy source and tool rights review remains open.

## Project-origin Borrowed Boots wide cinematic

`travel-v5-boots-human-scale-wide-generated`: Misdeal project / ChatGPT image generation and deterministic source preparation, 2026-11-28. New empty wide environment and seven source-derived worksite/animation patches, project references only. [Provenance](docs/qa/travel_camp_v5/README.md); legacy reference and tool rights review pending.

## Project-origin Relic transaction wide cinematics

`travel-v5-relic-human-scale-wide-generated`: Misdeal project / ChatGPT image generation and deterministic source preparation, 2026-11-28. Three empty generated wide plates and thirteen original source-registered worksite cutouts. [Provenance](docs/qa/travel_relic_v5/README.md); legacy source and tool rights review pending.

## Project-origin continuous relic cinematic polish

`travel-v5-relic-polish-continuous`: Misdeal project / ChatGPT, 2026-11-28. Integrated generated environments, tabletop objects, gesture cels, native scene shaders and sampled evidence from the project's own references; no external assets. [Provenance](docs/qa/travel_relic_v5/polish.md). Historical source and tool rights review pending.

## Future entries

Add the registry ID, actual work title, author, original source, license,
changes and relevant copyright/NOTICE text before distribution. Use the
upstream license verbatim in the original license file rather than
reconstructing it from this summary.

Relic V5 debtor alcove and crown scale correction (2026-11-28): project-origin ImageGen edits of pinned Misdeal plate and hand crop; local authored shader and sampled frame proof. [Correction origin and rights review](docs/qa/travel_relic_v5/alcove_revision.md). No external new asset or dependency.

## Project-origin ritual and crypt V5

`travel-v5-ritual-crypt-continuous`: Misdeal project / ChatGPT, 2026-11-28. Continuous plates, registered guard/door motion and local props from existing project references. [Source receipts](docs/qa/travel_ritual_v5/README.md). No new third-party asset or dependency; historical rights review remains open.

`travel-v5-final-five-continuous`: Misdeal project / ChatGPT, 2026-11-28. Continuous plates, local work/result cels and card/prop atlases from project-only sources. [Recovered source receipts](docs/qa/travel_final_v5/README.md). No new third-party asset or dependency; historical rights audit remains open.

`travel-v5-final-five-source-art-evidence`: Misdeal project / ChatGPT, 2026-11-28. Source-art preview QA composite, existing project art only. [Provenance](docs/qa/travel_final_v5/source_revision.md).

## Project-origin Black Altar recovery poses

Six new local cinematic Mage poses (recruitment only), built-in ImageGen using pinned Misdeal original altar/entry and canonical HD Mage. Source hash, preparation, rights caveat and original rescue proof in [QA](docs/qa/travel_rescue_v5/altar_recovery.md). No external dependency.

## Project-origin Whispering Well Mage recovery poses

Six new local cinematic Mage poses for the two recruitment outcomes, built-in ImageGen using original Well and approved canonical Mage references. [Source hashes, preparation and rights review](docs/qa/travel_road_v5/well_mage.md). No external dependency.

## Project-origin Squad dossier Codex

`squad-dossier-codex`: Misdeal project / ChatGPT ImageGen, 2026-11-29. Open-book concept selected by player, blank book painting and resized QA reference. No external art or dependency. [Source hash and rights review](docs/qa/squad_dossier_codex/README.md).

## Project-origin Living Arenas V5 motion pilot

`living-arenas-v5-motion-pilot`: original project canvas shader additions and diagnostic clips from existing approved source plates/masks. No external asset or dependency. [Origin and evidence](docs/qa/living_arenas_v5/README.md).


## Project-origin Act II Gateway roadside preview

`act2-gateway-roadside-preview`: project-approved hybrid ImageGen reference, scenery-only plate, original project matte and shaders, unchanged D281 source and diagnostic composite. [Origin and evidence](docs/qa/act2_roadside/README.md). No external asset or dependency; existing source/output rights review remains open.

## Project-origin Act II Fate Spread background

`act2-gateway-fate-roadside-preview`: original matte, local shader and diagnostic from existing exact Misdeal Fate Spread/roadside plate. [Provenance](docs/qa/act2_roadside_fate/README.md). No external dependency or new artwork.


## Project-origin Act II Gateway comic plates

`act2-gateway-comic-plates`: Misdeal / OpenAI ChatGPT ImageGen, new Southern Road and Gart mill plates using existing project concept and roadside references. No external asset or dependency; exact source and delivery hashes and generation briefs in [Gateway 1.5 QA](docs/qa/act2_gateway_comic/README.md). Legacy/source/output rights review remains open.

## Project-origin Act II Golden Harvest — Two Uniforms

`act2-golden-harvest-two-uniforms-review`: Misdeal / OpenAI ChatGPT ImageGen, one new arena and two independent 25-pose human atlases, using only original Misdeal references for scale and continuity. [Source checksums, generation and QA](docs/qa/act2_golden_harvest/README.md). Existing approved hero art and original arena files unchanged. Rights audit remains open.

## Project-origin Act II Two Uniforms approved card

`act2-two-uniforms-approved-card`: Misdeal project / OpenAI ChatGPT ImageGen, 2026-11-29. Exact player-selected option 3, original project arena and enemy frames as references, Iron Wall style reference only. [Source and output hashes, approval](docs/qa/act2_golden_harvest/CARD_OPTIONS.md). No external artwork introduced or new generation after approval. Rights review remains open.

## Project-origin Act II Golden Harvest — cards 12–15

`act2-golden-harvest-fourth-approved-card-faces`: Misdeal project / OpenAI ChatGPT ImageGen, 2026-11-30. Exact lossless crops of approved 12B, 13A, 14B and 15B from the original project sheets. [Source and approval](docs/qa/act2_southern_road_deck/golden_harvest_batch_4/README.md).

## Project-origin final Red Sails card faces

`act2-red-sails-final-approved-card-faces`: Misdeal project / OpenAI ImageGen, 2026-11-30. Exact lossless crops 24B, 25B, 26A from registered original text-only illustrations; no new external references. [Source, selections and provenance](docs/qa/act2_southern_road_deck/red_sails_batch_4/README.md). Existing commercial release audit remains outstanding.

## Project-origin first Free Fair card faces

`act2-free-fair-first-approved-card-faces`: Misdeal project / OpenAI ImageGen, 2026-11-30. Exact lossless crops 31A, 32A, 33B, 34B from registered original text-only illustrations; no new external references. [Source, selections and provenance](docs/qa/act2_southern_road_deck/free_fair_batch_1/README.md). Existing commercial release audit remains outstanding.

## Project-origin second Free Fair card faces

`act2-free-fair-second-approved-card-faces`: Misdeal project / OpenAI ImageGen, 2026-11-30. Exact lossless crops 35A, 36B, 37A, 38B from registered original text-only illustrations; no new external references. [Source, selections and provenance](docs/qa/act2_southern_road_deck/free_fair_batch_2/README.md). Existing commercial release audit remains outstanding.

## Project-origin third Free Fair option sheets

`act2-free-fair-third-card-options`: Misdeal project / OpenAI ImageGen, 2026-11-30. Original text-only D168 card options 39–42; all sources, hashes and prompts in [the review package](docs/qa/act2_southern_road_deck/free_fair_batch_3/README.md). No external asset imported; awaiting player visual selection; commercial release audit remains outstanding.

## Project-origin third Free Fair approved card faces

`act2-free-fair-third-approved-card-faces`: Misdeal project / OpenAI ImageGen, 2026-11-30. Exact lossless crops 39A, 40B, 41B, 42B from registered original text-only illustrations; no new external references. [Source, selections and provenance](docs/qa/act2_southern_road_deck/free_fair_batch_3/README.md). Existing commercial release audit remains outstanding.

## Project-origin final Free Fair option sheets

`act2-free-fair-final-card-options`: Misdeal project / OpenAI ImageGen, 2026-11-30. Original D168 options 43–45 and XIII; 45/XIII use registered internal Gart identity reference. All sources, hashes and prompts in [the review package](docs/qa/act2_southern_road_deck/free_fair_batch_4/README.md). No external asset imported; awaiting player visual selection; commercial release audit remains outstanding.

## Project-origin final Free Fair approved card faces

`act2-free-fair-final-approved-card-faces`: Misdeal project / OpenAI ImageGen, 2026-11-30. Exact lossless crops 43A, 44B, 45B, XIIIB from registered original illustrations; no new external references. [Source, selections and provenance](docs/qa/act2_southern_road_deck/free_fair_batch_4/README.md). Existing commercial release audit remains outstanding.

## Project-origin Southern Road arena pilots

`act2-southern-road-arena-pilot`: Misdeal project / OpenAI ImageGen, 2026-11-30. Three original backgrounds, using only registered project card and arena references. [Provenance and hashes](docs/qa/act2_arena_pilot/README.md). Commercial release audit remains outstanding.

## Project-origin mill district arena pilots

`act2-southern-road-arena-mills-pilot`: Misdeal project / OpenAI ImageGen, 2026-11-30, three new original background plates from registered internal card and camera references only. [Provenance](docs/qa/act2_arena_mills_pilot/README.md). Not commercial release clearance.

## Human-scale mill arena revision — act2-mill-arena-scale-v2

Misdeal project / OpenAI ImageGen. Three new original candidate battle backgrounds based on exact internal cards and measured native actor/camera reference; no baked sprites, UI or external assets. [Source and QA](docs/qa/act2_arena_mills_pilot/scale_v2.md). Original plates preserved; commercial release audit outstanding.

## Red Sails forest arena pilot — act2-red-sails-forest-arena-pilot

Misdeal project / OpenAI ImageGen, 2026-11-30. Three original candidates from registered internal cards and measured native actor/camera reference only. [Provenance and QA](docs/qa/act2_arena_red_sails_pilot/README.md). Commercial-release audit outstanding.

## Stone road and convoy arena pilot — act2-stone-road-convoy-arena-pilot

Misdeal project / OpenAI ImageGen, 2026-11-30, three original environments from internal registered cards and native scale/camera reference only. [Provenance and QA](docs/qa/act2_arena_stone_road_pilot/README.md). Commercial-release audit outstanding.

## Free Fair arena pilot — act2-free-fair-arena-pilot

Misdeal project / OpenAI ImageGen, 2026-11-30. Three original environments from registered internal cards and native scale/camera reference only. [Provenance and QA](docs/qa/act2_arena_free_fair_pilot/README.md). Commercial-release audit outstanding.

## City gates arena pilot — act2-city-gates-arena-pilot

Misdeal project / OpenAI ImageGen, 2026-11-30. Three original environments from registered internal cards and native scale/camera reference only. [Provenance and QA](docs/qa/act2_arena_city_pilot/README.md). Commercial-release audit outstanding.

## Gart XIII arena pilot — act2-gart-xiii-arena-pilot

Misdeal project / OpenAI ImageGen, 2026-11-30. Original environment from registered internal card and native scale/camera reference only. [Provenance and QA](docs/qa/act2_arena_gart_pilot/README.md). Commercial-release audit outstanding.

### Act II — Gart combat animation pilot (2026-11-30)

Generated by Misdeal project / OpenAI ImageGen using only registered internal card, mill portrait and human atlas references. Runtime lossless atlas and exact lossless source rows: PROJECT-ORIGIN. [Provenance and QA](docs/qa/act2_gart_animation_pilot/README.md). Commercial release audit outstanding.

## Act II — scout and field medic animation pilots (2026-11-30)

Misdeal project / OpenAI ImageGen. Two original 25-pose human actor atlases, exact lossless source rows, registered internal reference art only, PROJECT-ORIGIN. [Provenance and QA](docs/qa/act2_enemy_roles_pilot/README.md). Commercial release audit outstanding.

## Act II — four living enemy role candidates

Misdeal project / OpenAI ImageGen, 2026-11-30. Four original 25-pose actor atlases (trapper, cleaver, firepot, banner), exact lossless source rows, registered internal reference art only, PROJECT-ORIGIN. [Provenance and QA](docs/qa/act2_enemy_roles_batch2/README.md). Commercial release audit outstanding.

## Act II — spear and cutthroat diversity

Misdeal project / OpenAI ImageGen, 2026-11-30. Two original 25-pose human actor atlases, lossless source rows, registered internal cleaver and scout reference art only, PROJECT-ORIGIN. [Provenance and QA](docs/qa/act2_enemy_diversity/README.md). Commercial release audit outstanding.

## Act II — Cinematic Travel II batch 1 (act2-travel-batch1)

Misdeal project / OpenAI ImageGen, 2026-11-30. Three original environments and three original transparent character/prop sheets from registered internal cards only; PROJECT-ORIGIN. [Provenance and QA](docs/qa/act2_travel_batch1/README.md). Commercial release audit outstanding.

## Act II — Cinematic Travel II batch 2 (act2-travel-batch2)

Misdeal project / OpenAI ImageGen, 2026-12-01. Original three backgrounds and five alpha source sheets/boat/rower inputs from registered internal reference cards, reproducible runtime cutouts; original local mill motion shader. PROJECT-ORIGIN; no third-party intake. [Provenance and QA](docs/qa/act2_travel_batch2/MOTION.md). Commercial release audit outstanding.

### Travel II Batch 3 · Forest
Original project ImageGen artwork based on exact internal approved card art #16/#20/#21; lossless original plates and alpha sheets, derived runtime crops and QA composite. Existing Misdeal purse and living cels reused. Provenance: `docs/qa/act2_travel_batch3/README.md`, exact SHA-256 in `THIRD_PARTY_ASSETS.json`. Commercial release review pending.

### Travel II Batch 4 · Roadside trade (act2-travel-batch4)
Original Misdeal project / OpenAI ImageGen art, 2026-12-01, based only on registered internal #23/#25/#26 art. Six original lossless plates/sheets, derived alpha cels and QA composite; approved iron/purse and HD hero assets reused. Provenance: `docs/qa/act2_travel_batch4/README.md`; exact SHA-256 in `THIRD_PARTY_ASSETS.json`. PROJECT-ORIGIN, commercial release review pending.

### Travel II Batch 8 · Early road (act2-travel-batch8)
Original Misdeal project / OpenAI ImageGen, 2026-12-01, exact approved #5 and #6 internal art and earlier Gart pose reference. Four lossless originals, two runtime plates, nine alpha cels and QA composite, prior exact Gart pose/purse/HD heroes reused. PROJECT-ORIGIN; [provenance and QA](docs/qa/act2_travel_batch8/README.md). Commercial release audit outstanding.

### Combat Planning Command Ribbon A (combat-planning-ribbon-a-reference)
Original Misdeal project / OpenAI ImageGen concept, 2026-12-02, from the project native preparation screenshot and previously approved HUD B. Exact user-selected reference only, excluded from import; PROJECT-ORIGIN. [Provenance](assets/source_archive/combat_planning_ribbon_a/README.md); exact hashes in THIRD_PARTY_ASSETS.json. Commercial release audit outstanding.

## Battle Objective & Action B (project-origin reference)

Original Misdeal ImageGen concept from the player's Grave Bell screenshot and approved project references, selected 2026-12-02. [Provenance and QA](assets/source_archive/battle_objective_action_b/README.md). Source-only image excluded from engine import; runtime uses native geometry and existing Wizard crest. Exact file hashes recorded in the registry; no claim of completed commercial clearance.

## Physical Cards C 1.4 — physical-cards-c14-user-face

User-provided existing Misdeal card surface, used by project-owner direction; exact RGBA source and technical derivative provenance in [source record](assets/source_archive/physical_cards_c14/README.md). Original creator/tool is not independently established; no external intake, no commercial clearance claimed.

## Hero Development Art V2 — hero-development-art-v2-a

Nine project-generated illustrations using the canonical Misdeal hero portraits as reference and the user-selected neutral A concept; no external intake. [Source provenance and hashes](assets/source_archive/hero_development_art_v2/README.md). Development-use project-origin review only; release gate remains separate.

## Physical Cards C 1.6 / 1.7 native QA — physical-cards-c16-native-qa / physical-cards-c17-native-qa

QA-only framebuffer exports from production Misdeal scenes (Godot 4.7.2). [C 1.6](docs/qa/physical_cards_c16/README.md), [C 1.7](docs/qa/physical_cards_c17/README.md). No external intake or runtime art; commercial release review of underlying assets remains open.

## Hero Development Art V2 native QA — hero-development-art-v2-native-qa

QA-only framebuffer exports from Godot 4.7.2, four production scene states. [Native captures and reproduction](docs/qa/hero_development_art_v2/README.md). Project-origin; no external intake.

## Relic Art V2 — relic-art-v2-c

Original project image generation in approved C style from Misdeal's canonical relic atlas only; 13 high-resolution transparent runtime relic icons, [source briefs and provenance](assets/source_archive/relic_art_v2/README.md). PROJECT-ORIGIN; development-use review, commercial release rights audit remains separate.

## Relic V2 cutout QA — relic-art-v2-qa-sheet

Technical contact sheet from the real project runtime textures; [review](docs/qa/relic_art_v2/README.md). PROJECT-ORIGIN, not an engine framebuffer.

## Relic expansion V1 — relic-expansion-v1 / relic-expansion-v1-qa

Twelve generated project-origin cutouts in approved C style, lossless WebP 384×384. Source and receipt hashes: [record](assets/source_archive/relic_expansion_v1/README.md); [technical catalog](docs/qa/relic_expansion_v1/README.md). No external intake; commercial release review remains open.

## Project-origin Lab arena candidate

`art-correction-8-lab-arena-candidate`: Misdeal project / ChatGPT image generation, 2026-12-03. Project-only crypt and D152 approved card references, no external visual ingredients supplied. [Source, prompt and conversion](assets/source_archive/art_correction_8/README.md). User accepted B in Art Correction 8.1; production laboratory uses the exact prior export. Not a commercial clearance.

## Knight development identity A/B options

`hero-development-identity-v3-options`: Misdeal project / ChatGPT image generation, 2026-12-03. [Original board, prompt and input hashes](assets/source_archive/hero_development_identity_v3/README.md). Project-only references; A/A/B selected by the user and exactly exported in 8.2. The comparison board remains source-only; three runtime WebPs are project-origin derivatives. Visual approval is not commercial clearance.

`hero-development-identity-v3-comparison`: technical V2/V3 source contact sheet, derived exclusively from project assets. [Evidence](docs/qa/anti_slop_art_correction/KNIGHT_PROMOTION.md).

## Contextual action art 8.3

`art-correction-83-contextual-choice-exports`: 15 lossless 384×160 WebP derivatives of 18 exact project-only existing Travel master/outcome assets at parent ce6aa441. No new generation or external intake. [Source manifest, crop recipe and verification](docs/qa/anti_slop_art_correction/CONTEXTUAL_CHOICES.md).

`art-correction-83-source-comparison`: technical comparison of existing generic and contextual project images, not native screen evidence. [Contact sheet](docs/qa/anti_slop_art_correction/context_v83_compare.jpg). Release clearance remains separate.

## Grave Bell arena A/B/C — Art Correction 8.4

`art-correction-84-grave-bell-arena-candidates`: Misdeal project / ChatGPT image generation, 2026-12-03. Two original candidate paintings from project-only D354 card and current graveyard backdrop; [source, exact references, prompt and conversion](assets/source_archive/art_correction_84/README.md). User selected B for the normal Grave Bell battle; C is QA-only. PROJECT-ORIGIN, not commercial clearance.

`art-correction-84-grave-bell-comparison`: [source comparison](docs/qa/anti_slop_art_correction/grave_bell_abc.jpg) of A/B/C and D354 card; not a native framebuffer.


## Funeral Procession arena A/B/C — Art Correction 8.5

`art-correction-85-funeral-procession-arena-candidates`: Misdeal project / ChatGPT image generation, 2026-12-04. Two bell-free original plates, from exact project-only graveyard and approved D151 card. Original PNGs, [prompts, source hashes and export receipt](assets/source_archive/art_correction_85/README.md). User selected B on 2026-12-04; exact prior export live only for Funeral Procession, C QA-only. PROJECT-ORIGIN, not commercial clearance.

`art-correction-85-funeral-procession-comparison`: [A/B/C source comparison](docs/qa/anti_slop_art_correction/funeral_procession_abc.jpg), no native framebuffer.

## Guard Kennels original hound · Combat Diversity 3.2

`combat-diversity-32-kennels-hound-candidate`: [exact source and export provenance](assets/source_archive/combat_diversity_kennels_hound/README.md). Project-only references, generated B candidate, no commercial rights clearance.

## Guard Kennels original handler · Combat Diversity 3.3

`combat-diversity-33-kennels-handler-candidate`: [exact source and export provenance](assets/source_archive/combat_diversity_kennels_handler/README.md). Project-only references, generated B candidate, no commercial rights clearance.

## QC-19 — hound vocal

`qc19-hound-vocal-bonebrah`: bonebrah, [Dog Growl](https://opengameart.org/content/dog-growl), 2023-05-04, [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/). Original dog recording; edited for a short attack (filter, trim, fades, mono PCM). [Exact source/edit provenance](docs/provenance/qc19-hound-vocal.md). No additional rights claim.

## Project-origin Main Menu V4.1 — dedicated card illustrations

`main-menu-v41-dedicated-card-art`: Misdeal project / ChatGPT image generation and deterministic packing, 2026-12-11. Four menu illustrations and exact generated source. [Provenance](assets/source_archive/main_menu_v41/README.md). No identified external ingredient; tool/reference rights review and final art approval remain open.

## Cards B2/R3 and printed reference paper

`cards-b2-r3-fate-astrolabe` and `cards-b32-reference-paper`: project-origin original engraving and owner-supplied generated reference derivative. [DEV provenance](docs/provenance/cards-b2-r3-printed-reference.md). Release review remains open.

## event-liberation-serif — Liberation Serif 2.1.5

Typography A: Regular, Bold, Italic and Bold Italic share one canonical licensed package in `assets/fonts/liberation/`.

Regular, Bold, Italic and Bold Italic from [Liberation Fonts](https://github.com/liberationfonts/liberation-fonts), unmodified. Digitized data copyright (c) 2010 Google Corporation with Reserved Font Arimo, Tinos and Cousine. Copyright (c) 2012 Red Hat, Inc. with Reserved Font Name Liberation. Distributed under the [SIL Open Font License 1.1](assets/fonts/liberation/OFL.txt).


## qa-dealer-hm08-031

The optional 3D table uses fitted head and hand geometry from [MakeHuman hm08](https://github.com/makehumancommunity/makehuman/tree/a8bc2d54ff0ac92e78ff71431b1023eda42bf482), base.obj and caucasian-male-old.target. The source asset license is [CC0 1.0](licenses/makehuman-hm08/LICENSE.ASSETS.md). Copyright (C) 2020 Data Collection AB, Joel Palmius and Jonas Hauquier. Original target copyright (C) 2014 Manuel Bastioni, transferred in 2016. Cropped, aged, reshaped and rigged for the seated Misdeal dealer. No upstream program code is bundled. The CC0 reference applies to those source assets only. See [provenance](tools/table_3d/PROVENANCE.md) for the additional project inputs.
