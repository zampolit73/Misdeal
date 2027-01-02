**Wizard 4.5 illustrations · 2027-01-02 · approved.** [36 images and atlas updates](qa/WIZARD_IDENTITY.md) from [`c0c5d747`](https://github.com/zampolit73/Misdeal/commit/c0c5d747acccb9e5a4004475979d3251f9bdf09d) match the in-game Keeper. D281 and D352 remain source references. See `wizard-45-illustration-identity` in the asset register for exact paths, provenance and hashes.

**Wizard 4.4 and 4.5 · 2027-01-02 · approved.** [Velvet and acting](qa/WIZARD_FATES.md) from `ae7ba60c` on both 3D tables. Cut B reuses the Aubergine texture and existing goldwork. The Keeper uses the existing rig. No new art, audio, models, imports or dependencies.

**Wizard 4.1–4.3 · 2027-01-02 · approved.** The [Keeper from `5c6fd04b`](qa/WIZARD_FATES.md) uses the approved 3.0 model, both hand casts and existing material inputs. Misdeal authored the new lock profiles, lag curves, eye and hand shading and focus timing in `keeper_groom.gd`, `dealer_body.gd` and `keeper_acting.gd`. No new textures, models, licenses or runtime dependencies.

**Act II · Pavilion hanging · 2027-01-02.** [Frame, runtime inset and wind response](qa/road_hanging.md) use the original F+B map under a separately registered prop and shader (`act2-pavilion-mount`, `act2-pavilion-light`). The reader and its original five panels are unchanged.

**Act II · Road tapestry F+B · 2027-01-02 · approved.** [Five textile panels, shader and source hashes](qa/road_tapestry_fb.md) from `d0d26a8d` are registered as `act2-road-loom-fb` and `act2-road-loom-shader`. The right panel reuses existing Southern Road art. Act I glass resources are unchanged.

**Wizard 3.0 · A+B+C · 2027-01-02 · approved.** [Keeper portrait](qa/WIZARD_FATES.md) from `9ceffa42` uses the existing rig, head atlas, hair surfaces and fitted jaw from `1cf0c506`. Misdeal authored procedural vertex displacements, hair guides, shading and pose curves in `dealer_body.gd`, `keeper_groom.gd` and `keeper_acting.gd`. The three concept portraits guided the design only. No imported texture, mesh, animation or additional dependency.

**Lord of Fates V2.1 · 2027-01-02 · approved.** [Costume fit](qa/WIZARD_FATES.md) reuses the Aubergine weave embedded in the original `tools/table_3d/body.glb` and the existing goldwork mask. `scripts/qa/keeper_pelerine.gdshader` shades the whole outfit. `keeper_garment.gdshaderinc` shares the garment deformation and canopy lighting across cuts. No new image or model assets.

**Hood B.1 · 2027-01-02 · approved.** [Fit and checks](qa/WIZARD_FATES.md). The hood uses two guide curves on the original Cowl. The crown and edge are plain velvet. The shoulder embroidery and clasp remain in place. Registration `wizard-fates-v21-velvet` tracks the updated shader. No external assets or concept images included.

**Lord of Fates V2 · 2027-01-02 · superseded by V2.1.** [Cut B](qa/WIZARD_FATES.md) uses original runtime geometry in `scripts/qa/keeper_pelerine.gd`, `keeper_mantle.gd` and `dealer_body.gd`. Goldwork, suit motifs and cloth are procedural in `keeper_pelerine.gdshader` and `dealer_fabric.gd`. The project rig is reused. No external model, concept image, reference artwork or texture is shipped with this study.

**Memory glass C+D · 2027-01-01 · approved.** [Memory viewer](qa/memory_glass_v2.md) uses three story atlases and two project shaders registered as `memory-glass-v2-panoramas` and `memory-glass-v2-light`. Medallions sample the original window. The viewer reuses its region map, existing dossier frame, chapel moon and bell. The source window is unchanged.

**Chapel V2.3 · 2027-01-01 · approved.** [Dealt cards in both acts](qa/chapel_v23.md) use eight lossless precomputed layers from study 7dc61908, tracked as `chapel-offers-v23`. The same live illustration drives the local arch and full inspection. The R3 back and Fate miniatures keep their existing assets.

**Camp B1 · 2027-01-01 · approved.** [Live hall, IV and XII](qa/camp_b1.md). The selected 481225ec picture relief uses the original `assets/pixel/ui/camp_abc/b.webp` and `scripts/table/camp_relief.gdshader` on a procedural mesh. The native 3D camera, dealer and table remain in place. See `camp-iv-relief-art` and `camp-iv-relief-light` for file hashes.

**Squad development A1.1 · 2026-12-31 · approved.** [Native comparison and provenance](qa/smoked_glass.md) at fe6ca6c1. The major upgrade screen combines `assets/pixel/ui/development_a1/glass.webp` and `paths.webp` with `scripts/reward/smoked_glass.gdshader`. See `smoked-glass-art` and `smoked-glass-light` in THIRD_PARTY_ASSETS.json for exact hashes. Printed bonus cards and reader art stay in use. Distribution review remains separate.

**CARDS 8.0 · 2026-12-31 · approved.** [46 Southern Road illustrations](qa/CARDS_80.md) use three shaders and one include registered as `cards80-southern-illustrations`. The reader shares each visible print. No new raster source, sound or card frame.

**CARDS 7.2 · 2026-12-31 · approved.** [Act I illustrations and capture checks](qa/CARDS_72.md) extend 7.1 to all 48 registered prints, including the boss and one QA-only entry. [Shader revision 9c747489](https://github.com/zampolit73/Misdeal/commit/9c747489f27c2ae58922b45396727f66d8deaf2e) supplies four Godot shaders and one common include. The `cards72-living-illustrations` manifest entry supersedes the pilot registration. Source prints, fonts, stock and card backs are unchanged. No third-party art, libraries or new audio.

**Living squad dossier · 2026-12-31.** The [approved book](qa/squad_dossier_codex/living.md) uses the recorded clean WebP backing, original two-sided mesh and portrait shaders, D413 portraits and existing relic artwork. All gameplay text comes from current run data. See THIRD_PARTY_ASSETS.json for hashes and origin.

**Living Southern Road · 2026-12-30.** Original Godot animation in `scripts/table/road_travellers.gd` (horse, dog, harness, spokes, rider), `road_traffic.gd` (rowing, lantern, birds, sales counter, blind) and `road_country.gd` (light, water, canvas, wind). [Sequence and camera](ACT2_SOUTHERN_ROAD.md). Source art is unchanged from `17f20eab5354398a81a32b1a0ebf865f0be33820`. The existing raw Travel family under `assets/pixel/travel/` provides `act2_batch2/bed/cart`, `act2_batch2/fish/{boat,hull_front,rower_0,rower_1}`, `act2_batch3/share/{grain,carter_carry}`, `act2_batch4/market/merchant_{idle,food,gear}` and `act2_batch6/flag/carter_reins` (all WebP). The stall blind samples the existing fair panorama. No new imported artwork or dependencies.

**Southern Road pavilion · 2026-12-30.** Original procedural oak braces, silk ties, lantern and mill details in `scripts/table/road_pavilion.gd`. Lighting, the reframed views, water highlights, pennants and cinders in `road_country.gd` and `road_traffic.gd` reuse the existing `act2-road-pavilion-hd` panoramas, boards and the project's existing velvet and character art. [Scene and review procedure](ACT2_SOUTHERN_ROAD.md). No new imported media or third-party dependencies.

**Keeper chairs · THRONE 2.1 · 2027-01-01 · approved.** [PR 190](https://github.com/zampolit73/Misdeal/pull/190) uses original procedural geometry and material code in `scripts/qa/table_3d_hall.gd`. `table_3d_stage.gd` drives the sprung back and `dealer_fabric.gd` limits the rear robe panel. `keeper_creak.gd` synthesizes both 16 kHz mono clips locally with a dedicated seed. No external models, textures, recordings or plug-ins. Both frames keep the 1.1 dimensions (3.16 × 3.477 × 0.44852). One surface per chair, 6,952 triangles in the hall and 5,104 on the road. [Approved views](https://github.com/zampolit73/Misdeal/actions/runs/53133884026) and [joinery close-ups](https://github.com/zampolit73/Misdeal/actions/runs/53133712830) share the same hall source as `cc44c010`.

**WIZARD 2.0 · I–IV · 2026-12-30.** [Approved Keeper, provenance, hashes and checks](qa/WIZARD_2.md). Misdeal authored the facial corrective layer, oral geometry, hair fitting, tailoring, cloth motion, acting and the 1024 × 768 linear mask `assets/table_3d/keeper_goldwork.svg` for its existing rig. Registry ID `wizard-2-keeper-goldwork`. Retain the original source and license in `tools/table_3d/PROVENANCE.md`. The authoring script, corrective data and runtime shaders are project work. No new external media, fonts, voices, motion capture or dependencies.

**Last Bell V2 · 2026-12-30.** Uses the [approved V1 terrace](qa/arena_scale_pass/production.md) in `shaders/last_bell.gdshader`. Original procedural silhouettes in `scripts/battle/last_bell_flock.gd`. No new imports, sounds or third-party material.

**Act I final nine · 2026-12-30.** Original procedural meshes, mechanisms and motion in `scripts/event/cabinet_stage.gd`, `cabinet_traders.gd`, `cabinet_forge.gd`, `cabinet_balance.gd`, `cabinet_debts.gd`, `cabinet_post.gd` and `cabinet_signal.gd`. Reference only: approved in-repo `assets/pixel/event/v7`, `v8`, `v9` and `assets/pixel/events/final_five` event art. Reuses the live hand solver, existing material grain, ash and sound cues. No external artwork or new binary imports.

**Borrowed Boots · 2026-12-30.** Original procedural lasts, stitched welts, laces, buckles, hobnails, leather purse, brass coins and carrying loops in `scripts/event/boots_kit.gd`. Motion and contact in `scripts/event/boots_rite.gd`. Shapes follow the approved in-project `assets/pixel/events/final_five/borrowed_boots` illustrations. Reuses existing PBR maps, ash, hand solver and sound cues. No new external assets.

**Death Wager V2 · 2026-12-30.** The gallery in `scripts/battle/wager_motion.gd` samples the existing [approved hall](qa/arena_scale_pass/production.md) and uses an original procedural rotating coin in `shaders/death_wager.gdshader`. No new imports, external assets or sounds.

**Seamstress · 2026-12-30.** Original indexed cloth, scissors, linen, skeletal hand and candle in `scripts/event/banner_cloth.gd`, `banner_kit.gd`, `banner_rite.gd` and `shaders/banner_weave.gdshader`. Heraldic mark, colour and wear follow the existing `assets/pixel/events/final_five/banner_seamstress/` illustrations. Reuses in-project surface maps, Keeper rig, ash reveal and audio. No imported assets.

**Rattling Bridge · 2026-12-29.** Original runtime geometry and motion in `scripts/event/bridge_kit.gd` and `scripts/event/bridge_rite.gd`, based on the approved in-project bridge illustration. Existing finish, ash, coin dies, hand rig and sound cues. No new external assets.

**Grave Bell V2.1 · 2026-12-29.** [Source and motion review](qa/arena_scale_pass/grave_bell_v21.md). `assets/pixel/battle/arenas/grave_bell_v21.webp` preserves the original cemetery and takes the paving from V2. Keep `qa_art_correction_84/grave_bell_b.webp` as the source of the suspended bronze. Owner approved V2.1 on 2026-12-29 for both Grave Bell formations.

**Jack · 2026-12-29.** Original runtime geometry and motion in `scripts/event/jack_kit.gd` and `jack_rite.gd`. Collar colors based on the existing `assets/pixel/events/jack/card.webp`. Uses project materials, ash, contact rig and existing sound cues. No new external assets.

**Gallows Volley V2 · 2027-01-01.** [Shader and combat checks](qa/arena_scale_pass/gallows_volley_v2.md). Original project shader `shaders/gallows_wind.gdshader` on the registered V1 terrace. Plain `gallows` keeps its original profile. No replacement image, card or audio.

**Gallows Volley V1 · 2026-12-29.** [Source and A/B protocol](qa/arena_scale_pass/gallows_volley_v1.md). Project artwork with a new paving inset in `assets/pixel/battle/arenas/gallows_volley_v1.webp`. Owner approved both Gallows Volley formations for Act I. The isolated arena ID retains the original painting. D337 card artwork is untouched.

**Archive 4.1 · 2026-12-29.** Tab insignia from one transparent 1254 × 1254 project generation (SHA-256 cff91e199a0fafe38bf5e2c44a170a25970f99a7bfb830b6d045881f68eecfe9) with the four approved Misdeal assets in assets/ui/table_hud_d as references. Chest, wolf, book and swords share a 192 × 192 RGBA sheet reduced with Lanczos. See archive-41-tab-insignia for the runtime hash. All lettering remains live Liberation Serif. The bevels, two-tone arrows and diamond counters are drawn in Godot. No shelf, creature, lighting or sound replacement.

**Ash Rest · 2026-12-29.** Original in-engine field equipment, pivots and motion in `scripts/event/ash_rest_kit.gd` and `ash_rest_rite.gd`. Reuses the Misdeal camp fire, ash, foley, procedural finishes, coin dies and approved upgrade portraits through the existing catalog. No third-party files added.

**Grave Crossfire V1 · 2026-12-29.** [Approved artwork and provenance](qa/arena_scale_pass/grave_crossfire_v1.md). The campaign encounter uses the project derivative `assets/pixel/battle/arenas/grave_crossfire_v1.webp`. The original courtyard remains available for isolated comparisons.

**Living Archive 4.0 · 2026-12-29.** Selected project prototypes and source ZIP SHA-256 values. Misdeal_Archive_B5_Source.zip (caff25d3a46bb250386019ceae9251ecd792c6aff90bec7ebb73efb9ee617581). Misdeal_Bestiary_03_Source.zip (8fa02c7a1d8cd60629c3bf2151e47d9e13d68035910928938e986f456edd60ef). The project-authored cabinet and hardware use B5 scene.png, seal.png and the B5 shelf, icon and shutter drawing routines. The 03 set supplies the eight portal backgrounds, cursor, gates, banners, attack effects and lights. The pose catalog joins actors.json to motions.json by stable unit ID. Forty identical existing .webp.b64 game atlases serve 42 entries. Existing game fonts and UI sounds only. Exact output hashes are in THIRD_PARTY_ASSETS.json under archive-living-cabinet-b5.

**Challenges 4.0 B · 2026-12-29.** Original Misdeal generations and compositing from Misdeal_Challenges_40_B_Source.zip. In assets/pixel/ui/challenge_sanctuary, nave.webp uses bg1.png (SHA-256 0d604f1cd1f853096032d97de263b30c561067ca5b100b87024dc8ec17516800), arcade.webp uses arcade.png (8be1ae520213e03a3d66df6992fbdbcbcb433832d85b002ab983b29c920fe10c), earned.webp and locked.webp use medals.png (a1f516b01f11fb8d56ecf9c9fdae54bb8856aa3f9003979faf4ba794afb2aa2b), candle.webp uses candle.png (08f84533a6d06f0aa591ee7fd19a93e3bddc1762c5003d570ce0e7ae0cabed19). Existing Chronicle effects, D412 actors, seals, typeface and audio are reused. See challenges-sanctuary-b in THIRD_PARTY_ASSETS.json for distribution hashes.

**Broken Crown · 2026-12-29.** Original Misdeal procedural fluted metalwork and garnets in `scripts/event/crown_smith.gd`, wear, fracture and melt in `shaders/crown_metal.gdshader`. `scripts/event/crown_rite.gd` builds a UV-mapped domed enamel insert and reuses project craft, coin, ash, upgrade art catalog and SoundDirector assets. No imported geometry, recordings or third-party art.

**Chronicle 4.0 B · 2026-12-29.** `assets/pixel/ui/chronicle_path/path.webp` composites the owner-selected Misdeal atlas and candlesticks, with text-free panels. Original project generations from the Chronicle prototypes, archived in Misdeal_Chronicle_B_Source.zip. SHA-256 for scene1.png is `9653be5c3c6f270a5636f11f1e4a6a5fbb07f1dd14b5cb26d817609b137e1794`, candle.png is `08f84533a6d06f0aa591ee7fd19a93e3bddc1762c5003d570ce0e7ae0cabed19`. The original effects atlas `effects.webp` contains 12 project-drawn tiles for fire, glow, smoke, route markers, podium, outcome badges and glint. Existing hero frames, UI typeface, artifact catalog and audio are reused at runtime. Distribution hashes in THIRD_PARTY_ASSETS.json under chronicle-path-b.

**Кровавая книга · 29 декабря 2026.** Original procedural ledger, hardware, quill, page relief, skull, lines, marginal tally marks and writing in `scripts/event/ledger_binding.gd`, `scripts/event/ledger_rite.gd` and `shaders/ledger_*.gdshader`. Layout study DF-000286 only. No manuscript, handwriting, text or external art imported. Existing Misdeal artifact and upgrade catalogs supply the committed entry. D331 untouched.

**Материалы города · 25 декабря 2026.** Original procedural oak, limewash, split slate and weathered stone surfaces in scripts/qa/table_3d_vigil.gd. No third-party textures.

**Масштаб города · 25 декабря 2026.** Original procedural parapet, bell supports, distant masonry, timber, eclipse rubble and lunar adjustments in scripts/qa/table_3d_vigil.gd. Existing D416 texture retained.

**Небо и туман · 25 декабря 2026.** Original procedural lunar shading, atmospheric scattering and layered cloud motion in scripts/qa/table_3d_vigil.gd. No external textures.

**Башни и караул · 25 декабря 2026.** Original procedural distant facades, tiered spires, dormers and three-lobed torch flame in scripts/qa/table_3d_vigil.gd. No external textures.

**Город в окнах зала · 25 декабря 2026.** Original procedural shutters, sills, iron lanterns, rose tracery, sky, masonry and slate shading in scripts/qa/table_3d_vigil.gd. No external textures.

**Знамёна первого акта · 25 декабря 2026.** Original procedural velvet, stitching and hem detail in scripts/qa/table_3d_scriptorium.gd. Unmodified shared D416 artwork.

**Город за окнами · CITYARC24 · 24 декабря 2026.** Original procedural Act I skyline, geometry, movement and lighting from the [approved study](https://github.com/zampolit73/Misdeal/commit/882498e1a7392af0bd8018c15ccdd1ba71c2ef97) in scripts/qa/table_3d_vigil.gd. Existing banner and stonework, no external inputs or new imports.

**Фонари на подоконниках · 25 декабря 2026.** Original procedural sill lantern geometry, projected flame, soot, forged metal and analytic bar shadows in table_3d_masonry.gd and table_3d_scriptorium.gd. No imported assets.

**Каменные проёмы · 25 декабря 2026.** Original procedural archivolt flowers, splayed masonry and city light response in scripts/qa/table_3d_scriptorium.gd. No imported assets.

**Свет верхнего города · 24 декабря 2026.** Original procedural aerial perspective, light scattering and standard edge illumination in scripts/qa/table_3d_vigil.gd. Existing standard artwork unchanged.

**Верхний город · 24 декабря 2026.** Original procedural skyline terraces, facade lighting and atmospheric shading in scripts/qa/table_3d_vigil.gd. No imported assets.

**Городские ворота и звонница · 24 декабря 2026.** Original procedural bell, belfry, gate arches, masonry and weather lighting in scripts/qa/table_3d_vigil.gd. No external assets.

**Пластика караула · 24 декабря 2026.** Original arm and leg articulation, collar, plates, procedural fabric folds and metal finish in scripts/qa/table_3d_vigil.gd. No third-party content.

**Караул · 24 декабря 2026.** Original procedural watch costume geometry, profile masks and pilgrim staffs in scripts/qa/table_3d_vigil.gd. No external assets.

**Раздача карт · CARDBC24 · 24 декабря 2026.** Original motion curves and parchment deformation in scripts/table/fate_table_3d.gd and scripts/table/fate_table_paper.gd. Preserves the existing art and rig. No new assets, imports or dependencies. [Comparison](https://github.com/zampolit73/Misdeal/actions/runs/51583252455).

**Хранитель печати · KEEPER56 · 24 декабря 2026.** Project-original shader, fibre geometry and bend forces in scripts/qa/dealer_body.gd and scripts/qa/dealer_drape.gd, using existing character maps and rig. No new imports, dependencies or third-party material. [Paired study](https://github.com/zampolit73/Misdeal/actions/runs/51574066675).

**Хранитель печати · KEEPER55 · 24 декабря 2026.** Project-original procedural character refinements in scripts/qa/dealer_body.gd, built on the existing rig and maps. Rest-space facial displacement, ocular reflection, hair guide changes, asymmetric fold field, embroidery and time-driven acting. No new external assets, runtime dependencies, texture files or mesh imports. [Native comparison](https://github.com/zampolit73/Misdeal/actions/runs/51565430078).

**Keeper XIII · 2026-12-24** Project-original 29-piece signet from `tools/dark_forge/signet/bench.py`, Sculta 0.5.0 used externally. [Approved export](https://github.com/zampolit73/Misdeal/actions/runs/51526347134) `sculta.obj` SHA-256 `438a6469ecbea9e19e9eb20a18c3122b048a456c2df184722af62189fe763797`. Rebuild from the `forge.py signet` output with `python3 tools/dark_forge/signet/bake_keeper.py path/to/sculta.obj scripts/qa/keeper_xiii.tres`. Resource SHA-256 `37a9852f80add10ef9d48d3b81b591b2ac5ab09923602b3838bcd3ca57be6b67`. Two indexed surfaces on SettingR, 5752 triangles. No external artwork, fonts, renderer or modeling library shipped.

**Keeper nail beds · 2026-12-24** Revision of the project-original keeper-cast-24. Blender 4.3.2, tools/table_3d/keeper_sculpt.py. No external inputs. Shared binding with side-specific geometry, normals and fold fields. Current scripts/qa/keeper_cast.tres SHA-256 `3e72eef93f40f7d0ec80fe3bde8f22ae0c0ee01dacdd7fb80e7cf6871dbc0d4e`.

**Keeper sculpt · 2026-12-24** Project original `keeper-cast-24`. Both hands and nail shells authored for the owner's Keeper B direction in Blender 4.3.2. No external geometry, images or fonts. The pinned dealer GLB remains unchanged. Run `blender -b --factory-startup -t 3 --python-exit-code 1 -P tools/table_3d/keeper_sculpt.py` from the repository root. Optional `-- Keeper.blend` saves editable rigged meshes. Output `scripts/qa/keeper_cast.tres` SHA-256 `0dc305bdb9c3b23ef025ceb66da1acc13f71d1eaa3adcbe7de82cc3c1497a522`. The two surfaces contain 6,066 skin and 1,690 nail vertices per hand. Mirroring, material slots, metalwork, controller and animation are supplied by dealer_hands.gd and dealer_body.gd.

**Fate spread · 2026-12-23** Project-origin material set `fate-velvet-seal`. The owner requested implementation of the selected in-chat mockup. Source chain is Misdeal_Fate_AB.png from the paired Godot recordings (SHA-256 db069b9dde7849785fd3a6c5470bfc74a87397a5adf7c4e9ac7245d8ff6ca61b), then a ChatGPT ImageGen layout study (0538c75eb45b0cba3fca126a55e26d73b7d6513283639ea7fb0e09024c17df9f). Brief combined the existing castle table, 12 history stations, XIII and the earlier 2D seal. Only this study was supplied to each texture generation. No external artwork. Source PNGs 1254×1254 encoded with FFmpeg libwebp quality 94, compression level 6 without resizing. Project use under the applicable OpenAI user terms for output. No exclusive-rights or distribution clearance claimed. Runtime digests in THIRD_PARTY_ASSETS.json.

- Velvet (8eaf14837298a69e7d3173b2c936e578b70afdc90e119f4d6e6e9495e2c754ad). Orthographic seamless black velvet with hand-worn oxblood edge, central astrolabe, facing crescents and gold stars. No props, type or bloom.
- Relics (4067df9bea93b738728e04c31e49cfc78f81241c69904ad72b3641f0b3a518a3). Isolated bronze skull clasp, red leather faceplate, wax-sealed grimoire and manuscript with pen, four quadrants on transparency. No chains, letters or card values. Chains, flame movement, metalwork, pulse and card inscriptions authored in code.

**Southern Road V1.01 · 2026-12-21** `act2-road-pavilion-hd`. Owner requested a floor and higher detail in all four views. OpenAI ChatGPT ImageGen, one image per location. Each sole reference is the corresponding 836×470 crop of act2-southern-horizons at e7847517, row-major from (0,0). Preserve composition, time and landmarks, clean painted dark fantasy planes and fine edges without dithering or UI. Oak generated independently from text, eight worn oak planks viewed from above with nail heads and bevels. FFmpeg libwebp q97, level 6, no resizing. Raw PNG SHA-256 below, runtime hashes in THIRD_PARTY_ASSETS.json. Pending owner review.

- harvest `cf7d73d7193c7e1449cb2f2b66b7d6572115530a36540ca33a28e22b757728ef`
- ferry `acca39a7e694ed397b4bd1a0f5249f3b80089f7b8412089799710291457cb1bf`
- fair `7675eec2823b2fcc26a9d7d4c71bde5f3a09d50f033e88d92042639822f9eaad`
- gate `bf817605fb8fe0c018a358fd0d08dabdbe8bc18ba527440d1f2c1f14bd27dcac`
- oak `12fdbe8c1e3362343718e20b6eb46ee9ad29ab99ba8d0c241c3531df9316aa95`

**Southern Road · 2026-12-21** `act2-southern-horizons`. The owner requested the full I–XIII environment plan in the Misdeal project. OpenAI ChatGPT ImageGen, sole reference `assets/pixel/table/act2_roadside/roadside_background.webp` at 68ef27585615693ac1d3bea09d1f5957f5cd515b (SHA-256 20c323a3ac2d6396576ed15c0a3f7f881282cc55b9a814b42da2894627fee8c8). Condensed prompt — four edge-to-edge 16:9 medieval landscape paintings in the supplied pixel-art style, 2×2, no foreground pavilion, people or UI. Reserve the middle for the dealer. Honey wheat and wheel ruts, copper-blue ferry with a red sail, evening market with brass and illuminated towers, moonlit gates with a grain wagon and barricade. Source PNG 1672×941 SHA-256 f46c87aed5c83b0dd128d424ffc2fc6f89ba1e92f460a844b2c918a2c6509bf2. FFmpeg WebP quality 96 compression level 6, no resize. Runtime file and hash in THIRD_PARTY_ASSETS.json. Pavilion samples the existing cloth, distant standards reuse the D416 crop. New meshes, vertex animation and roadside vignettes are project code. The original 2D asset is unchanged. New art awaits owner visual review and normal release checks.

**Table 3D · HUD D · 2026-12-21** `table-hud-d-3314` in THIRD_PARTY_ASSETS.json pins four lossless RGBA 96×96 sprites. Source returned by the owner: Misdeal_D_Icons.html (SHA-256 114ed0f8f8ee9d7631d3d7349c828d7aad1ca77adfd06a26f67c263ac13e2a3e). Image generation brief, condensed: original small readable dark fantasy resource pictograms in four rows, transparent background, no text. Original sheet SHA-256 c25751a0257aa63b1716ced4003e854d8179c3faea43aee5377f3ec721705bb0. Alpha bounds cropped, fitted with transparent padding for the selector. The owner chose D and requested in-game reuse of rows 3, 3, 1, 4 (stacked coins, three cloaked companions, open book and star, red eye). Exact PNG payloads i3_0, i3_1, i1_2 and i4_3 extracted without redrawing. No external art inputs or runtime HTML. Godot generates mipmaps. Progress card and track use original native drawing. Commercial release review remains separate.

**Table 3D V0.48 · 07417b9 (2026-12-16)** The interactive journal and archive are original GDScript geometry. The only added binary is `tools/table_3d/folio_contact.bin`, a 1280 × 640 grayscale field baked from the bindings, SHA-256 `7741a6288917f8b346c3b3cb3d98fa99b642ecb59bed7754f78190aa07f0a1e9`. [Source and authorship](../tools/table_3d/PROVENANCE.md) · [Model checks](qa/TABLE_3D_PROTOTYPE.md). QA only.

**Table 3D V0.35 (2026-12-15)** Recut open front, double shoulder panels, oxblood returns, paired garnet pins and a woven diamond border. The QA model at tools/table_3d/body.glb is 8,176,272 bytes, SHA-256 0362d2213991c2006141fcc620e44aeba4d69f837c20786ef07b3c27f6fc58a7. [Construction and hashes](../tools/table_3d/PROVENANCE.md). Same CC0 anatomical inputs and project source maps. No change to the default 2D table.

**Table 3D V0.33 (2026-12-15)** The seated QA dealer in tools/table_3d/body.glb is now 8,085,140 bytes, SHA-256 26399a09a94e7a737413a3e992db5f8b4b169a3f02ba123eb393236dfb10249b. [Blender sources and provenance](../tools/table_3d/PROVENANCE.md) retain the existing CC0 anatomy and project maps. New guide-based strands, nail coordinates, skin weights and shader logic use no additional external source. The ten meshes use 25 joints, 177,744 triangles and 20 surfaces carrying baked visibility. The review studio adds 2,831 curve strands and a 4096×2048 embroidery repeat. Only the 1024×512 repeat and the 656 modeled strips are used for these features in the QA runtime. No distribution clearance.

**Table 3D V0.32 (2026-12-15)** The optional table’s body.glb now includes four normalized visibility channels on 73,975 vertices. The first 6,641,500-byte export (V0.31) is the input to [bake_dealer_light.py](../tools/table_3d/bake_dealer_light.py). The underlying mesh, joints, UVs and three embedded maps are unchanged. The SHA-256 of the 6,940,720-byte output is 166d9434548fda7357d6a1c4fa2977109edd1f210670b253dda7660a8ff866ad. See [source record](../tools/table_3d/PROVENANCE.md), qa-dealer-hm08-031 and qa-dealer-body-014. No additional external assets. This is a shader-specific QA mesh.

**Table 3D V0.31 (2026-12-15)** QA study only. The anatomical data for the aged head and hands is derived from two MakeHuman CC0 assets. See qa-dealer-hm08-031 for the excerpt and combined model, qa-dealer-body-014 for the unchanged project textures, and [provenance](../tools/table_3d/PROVENANCE.md) for pins, editing details and author credits. The third-party asset license does not relicense the Misdeal character.

**Table 3D V0.30 (2026-12-15)** QA table only. See [creation record](../tools/table_3d/PROVENANCE.md) and qa-dealer-body-014. The GLB at 7c0fb76 includes new original procedural embroidery, skinned binding, hardware, cuff and face changes. The two V0.29 source images remain unchanged. No production approval.

**Table 3D V0.29 (2026-12-15)** QA only. The seated dealer now contains original scripted geometry with two project-generated inputs. Exact source and GLB hashes, image briefs and review limits are in [the creation record](../tools/table_3d/PROVENANCE.md) and THIRD_PARTY_ASSETS.json (qa-dealer-body-014). No change to D416 or approved production art.

## Travel 2.20 · Well refusal · 2026-12-16

Both cuff masks sample the original rim-grip pose. The registered stone front still hides the descending Mage. [Source hashes and review](qa/travel_road_v5/well_refusal.md).

## Travel 2.19 · Well blood rescue · 2026-12-16

Original Well rescue cloth and Lost Purse glove. The existing glove masks frame the cloth. A runtime drop and two ripples mark contact with the water. All six Mage poses, the background and the resting cloth come from existing assets. [Sources and QA](qa/travel_road_v5/well_blood.md)

## Travel 2.18 · Whispering Well gift · 2026-12-16

Runtime masks only. The well plate supplies the stone, the gift outcome supplies steel and water, and the purse grip supplies the gloved hand. Existing Misdeal art, unchanged at e6b7069. [Paths, source hashes and review](qa/travel_road_v5/well_gift.md).

## Act II · Grain V7 · 2026-12-16

[Sack under Canvas and Sealed Granary](qa/arena_scale_pass/grain_v7.md) use the approved project WebPs from 319bf91d. Original art and travel plates retained.

## Act II · Red Sails V5 · 2026-12-16

[Two approved project-origin battle WebPs](qa/arena_scale_pass/red_sails_v5.md) with the same pixels as 71231836. Separate original travel art retained.

## Act I · Arena scale · 2026-12-16

[Armory V3 and Laboratory V2](qa/arena_scale_pass/production.md) in assets/pixel/battle/arenas/scale_v3. Approved project-generated WebPs from 2aca99e7. Original B and Laboratory 8 retained.

## Act I · Bone Warden · 2026-12-15

[Bone Warden V3](qa/WARDEN_D420_30_REVIEW.md) adopted from b4a64a85. [Generated source, prompt, packing and audit](https://github.com/zampolit73/Misdeal/tree/44a94116c3b4e471b7440f5923ec1ea6bca48b20/assets/source_archive/act1_warden_d420_v3). Original D420 at ad9d28d9. All 24 [Act I hashes](qa/sprite_review/warden_d420_30_comparison.json) match the approved gameplay files.

## Act I · Crossing and Laboratory · 2026-12-15

[Four approved V3 sheets](qa/CROSSING_LAB_D420_30_REVIEW.md) adopted from aeb73bff. Masters d5d44afd, D420 originals b83941a1. [SHA-256 per role](qa/sprite_review/crossing_lab_d420_30_comparison.json). Only walk and attack rows changed.

## Act I · Ritual · 2026-12-15

[Five approved V3 sheets](qa/RITUAL_D420_30_REVIEW.md) adopted from 97dc3242. Masters 54355c88, D420 originals 97e6f59d. [SHA-256 per role](qa/sprite_review/ritual_d420_30_comparison.json). Only walk and attack rows changed.

## Defiled Laboratory V2 · 2027-01-01

The existing laboratory.webp painting stays unchanged. The project shader animates its liquid, exhaust, flasks, braziers and reflections. [Inputs and native review](qa/arena_scale_pass/laboratory_v2.md).

## Crypt Guard V5 · 2026-12-31

The existing lossless `crypt_guard_v4.webp` remains the only source texture. Original project code in `crypt_seal.gdshader` animates the chained seal, existing banner and candles, moonlit dust and low mist. No additional art, shader libraries, fonts or audio were imported. [Native review](qa/arena_scale_pass/crypt_guard_v5.md).

## Bone Patrol V4 · 2026-12-31

The original `bone_patrol_v3.webp` remains intact. `patrol_watch.gdshader` draws two distant keeps and a signal basket on the existing ledge, animates their fires and samples the painted banner, sconces and moon. All additions are original project shader code. No external assets, new audio or texture imports. [Native reproduction](qa/arena_scale_pass/bone_patrol_v4.md).

## Graveyard Ambush V3 · 2026-12-31

The approved `graveyard_ambush_v2.webp` stays intact. `ambush_wind.gdshader` samples that plate at the sky and rear gate. `ambush_roost.gd` draws original articulated ravens and windblown leaves over it. No new external art or audio. No change to the wet paving or the shared graveyard profile. [Native reproduction](qa/arena_scale_pass/graveyard_ambush_v3.md).

## Ossuary Gate V3 · 2026-12-31

Only the existing `ossuary_gate_v2.webp` is sampled, without changing the texture or its license. Three brazier pivots and the masks for the central relief and eight skulls use local coordinates on that plate. `ossuary_vigil.gd` and `ossuary_vigil.gdshader` animate those regions above y=288. No new image, audio or model. [Reproduce both formations](qa/arena_scale_pass/ossuary_gate_v3.md).

## Iron Wall V2 · 2026-12-30

The new moving grate, chain, bellows and the view of the inner wall are procedural. All texture samples come from the [approved Iron Wall V1](qa/arena_scale_pass/production.md) at `assets/pixel/battle/arenas/iron_wall_v1.webp` (Git blob 8739d71b247e007aa54cf452453fe097f2d8cf21). No new external media, rights or export dependency. The same release review applies.

## Theatre loft · 2026-12-30

Original procedural cord, brass fittings and wooden control bars in `theatre_loft.gd` and `thread_tether.gd`. The shader uses only the [existing stage V1](qa/arena_scale_pass/production.md) from 5feb8ae336eab520dae563cb032a54ef6808056d, Git blob `b01a3fb67b4e7b57697fdcf5db40bcdac3430c7a`. Same provenance and release gate. No new image, font or sound.

## Act I · Court and Puppets · 2026-12-15

[Five approved V3 sheets](qa/COURT_D420_30_REVIEW.md) adopted from 48004ce5. Masters 8689c08d, D420 originals d72e300c. [SHA-256 per role](qa/sprite_review/court_d420_30_comparison.json). Only rows 1 and 2 changed in the 96 px grid.

## Act I · Black Lantern Road · 2026-12-15

Adopted the five owner-approved [walk and attack sheets](qa/LANTERN_D420_30_REVIEW.md) from f1d9c543. Master archive d7bab791. Previous D420 sheets at 9fb9ac02. See [per-role SHA-256 values](qa/sprite_review/lantern_d420_30_comparison.json) and act1-*-d420-v3 entries for extinguished_guide, lantern_archer, lantern_bearer, oil_acolyte and road_sentinel.

## Act I · approved melee sprites · 2026-12-15

[Four D420 melee V3 atlases](qa/MELEE_D420_30_REVIEW.md) adopted from 1e11bd7c. Registry keys act1-skeleton-d420-v3, act1-crypt-guard-d420-v3, act1-bone-thrall-d420-v3 and act1-ossuary-lamb-d420-v3. Masters and packing scripts at a64ccf93. The baseline for all four files is a8fa49d7.

## Southern Road · approved enemy sprites · 2026-12-15

[Field medic, trapper and cutthroat V2](qa/ROAD_TRIO_20_REVIEW.md) adopted from 63cbf5ec. Registry keys `act2-medic-v2`, `act2-trapper-v2` and `act2-cutthroat-v2`. Original masters at f31edf98. Previous sheets at 6d7f519c.

[Banner and spearman V2](qa/BANNER_SPEAR_20_REVIEW.md) adopted together from cf4cf858. Registry keys `act2-banner-v2` and `act2-spearman-v2`. Original masters and packing at f183da0a. Previous sheets at 5d8ae34b.

[Scout and crossbowman V2](qa/RANGED_20_REVIEW.md) adopted together from be20e5f3, registered under `act2-scout-v2` and `act2-crossbow-v2`. Previous sheets at cd08194e. Generated source masters and packing at 60ae128b.

[Shield V2](qa/SHIELD_20_REVIEW.md) adopted from 0fe2dff0. The exact runtime file is registered under `act2-shield-v2`. The previous sheet remains available at 4dcb6f82.

[Cleaver V2](qa/CLEAVER_20_REVIEW.md) adopted from f73a1009. The exact runtime atlas is registered under `act2-cleaver-v2`. Original V1 source rows remain archived separately.

[Firepot V3.3 and Gart V2.1](qa/ENEMY_SPRITE_PAIR.md) replace the previous combat sheets in `assets/pixel/units/act2_golden_harvest/`. Production SHA-256 entries are `act2-road-firepot-v33` and `act2-gart-v21` in `THIRD_PARTY_ASSETS.json`. The original source rows remain archived.

## Travel 2.10 · 2026-12-15
[Bridge stride, fourth cel](qa/travel_road_v5/bridge_stride.md) corrected from 7af73d4. Existing registration travel-bridge-ranger-stride-v5 updated.

## Travel 2.9 · Bridge departure · 2026-12-15
[Local Ranger stride](qa/travel_road_v5/bridge_stride.md) uses recovery pose 6 from Travel 2.8. See travel-bridge-ranger-stride-v5 in THIRD_PARTY_ASSETS.json.

## Travel 2.8 · Bridge rescue · 2026-12-15
[Six local Ranger poses](qa/travel_road_v5/bridge_ranger.md) derived from the existing seated Ranger, used only for rattling_bridge recruit. See travel-bridge-ranger-recovery-v5 in THIRD_PARTY_ASSETS.json for the runtime hash and release review scope.

## Travel 2.6 · Bridge ravine
Procedural vapour and eight crown masks in shaders/travel_v3_local_motion.gdshader sample the existing 1280×720 rattling_bridge plate from d8c5d19. No external inputs or newly imported textures.

## Travel 2.3–2.5 · 2026-12-15
Runtime derivatives only, all inputs from 3663587. Bridge Polygon2D UVs and link masks use assets/pixel/travel/batch_02/rattling_bridge/layers/base_1280.png. The shadow and wrist pivot reuse pilot_01/lost_purse/animation/{safe_grip,purse_lift_grip}.png under assets/pixel/travel. Indoor drive uses act2_batch2/mill/{gear,plate}.webp and existing flour sprites under the same root. No new imported media or rights claims.

## Main Menu V4.1 — dedicated menu cards (QA only)
Four new registered 348×292 lossless WebP textures, actual 174×146 window, separate live title and original bronze physical card. [Master and crop provenance](../assets/source_archive/main_menu_v41/README.md). Exact binary transfer verified; native and owner review pending.

**Cards 3.2 — direct reference material transfer (2026-12-11):** owner says Cards 3.1 still differs from approved B; no additional concept generation or selection. Previous [48847774485](https://github.com/zampolit73/Misdeal/actions/runs/48847774485) both native and GUT jobs SUCCESS on `0e7e020`; not promoted because visual acceptance remains open. [0481993](https://github.com/zampolit73/Misdeal/commit/0481993114deab29c848c9eabecee8ad04d58cf3) on `qa/cards30-printed-tarot` replaces purely procedural wear with actual rectified border strips and a text-free parchment swatch from the user-supplied approved image `image(20261211-190515).png` (941×1672, SHA256 `c8b9640f519177f6dc7ded1b923267956043588684b34bd1d2792e95ea0483d3`). Cropped/rectified left card to 422×676, removed interior art/lettering, retained narrow edge pixels and blank swatch, exported compact 128×205 WebP `assets/pixel/ui/tarot_b2/reference_material_b32.webp` (1620 bytes, SHA256 `e4bfac7483c4cb21c19fca0b99bd320d2183556d84b90966bad6e88be7c12a69`, independently matched Git blob `734a440f06704610aedb664f479e5bef162667f3`). Reference material is an AI-generated owner-supplied concept derivative, not stock photo; release rights review remains open. Cached material blended with B2 grain/cut, darker printed upper spandrels with gold engraved ornament, more detailed corners, title divider, moon footer and italic serif copy. No replacement of source card illustrations, text, effects, input, geometry or R3 back; reference raster is deliberately material-only and does not replace the card control. Current B silhouette/scale retained, visual parity not yet verified; raster sample resized and blended rather than whole-card copy. [48864880141](https://github.com/zampolit73/Misdeal/actions/runs/48864880141) in_progress; next inspect native 1280×720/960×540 images, compare in game scale against the exact approved reference, check italic wrap, arch corner blend/hover and material edge. Do not mark accepted or promote until visual/native gate. Main runtime remains Cards 2.6, Act II and other surfaces deferred; Q08 paused, Kennels gated.

## Main Menu V3.8 — clean canon-based candidate (QA only)
Exact source and 1280×720 runtime PNG in [provenance](../assets/source_archive/main_menu_v3/README.md). Existing D281 stand-in retained; new candidate is not recovered A or approved final art. Native verification pending.

## Guard Kennels independent registered candidate · Combat Diversity 5.10 (7 December 2026)

Exact selected 5.4 card B, 5.2 living courtyard B and 5.0 strict hound/handler actor atlases and portraits bound to distinct card/encounter/UnitData identities. No new or edited source/runtime/imported art bytes; original provenance and unresolved commercial review unchanged. Review in F6 `diversity510`, not ordinary deck draw. [5.10](COMBAT_DIVERSITY_5_10.md).

## Kennels selected independent card B · Combat Diversity 5.4 (7 December 2026)

Exact original generated PNG recovered and archived; whole-frame lossless 448×274 WebP for the QA-only card. F6 `diversity54` real DS3 card and full reader, no F5 promotion. Registry `combat-diversity-54-kennels-card-b`; exact prompt unavailable, source/provenance family verified for DEV, commercial review open. [Source and evidence](COMBAT_DIVERSITY_5_4.md).

## Kennels selected living courtyard B · Combat Diversity 5.2 (7 December 2026)
Original local shader `shaders/kennels_courtyard_living.gdshader`, no new art bytes. Exact approved B source and two traced regions, F6 static/live controls. Registry `combat-diversity-52-kennels-courtyard-living`. [Evidence and acceptance gate](COMBAT_DIVERSITY_5_2.md).

## Kennels original actors on all exact 1.7 arena plates · Combat Diversity 5.0 (7 December 2026)

**5.1 owner decision:** exact existing B courtyard selected, A/C retained. No new media, crop, import or rights status. [Decision](COMBAT_DIVERSITY_5_0.md#51--owner-selected-b).

F6 `diversity50`, A/B/C, exact existing background textures and 3.2/3.3 original actor packs. No new source, import or art bytes. No owner selection inferred. [5.0](COMBAT_DIVERSITY_5_0.md).

## Cursed Armory live deck · Combat Diversity 4.13 (7 December 2026)

Approved A card, living forge B, three Armory atlas packs and archive portraits unchanged from 4.12a; now eligible in new ordinary Act I runs from III. No generated/imported asset bytes changed. [4.13](COMBAT_DIVERSITY_4_13.md).

## Cursed Armory registration · Combat Diversity 4.12a (7 December 2026)

Exact approved 448×274 A card art bound to the independent `cursed_armory` card (no new crop or bytes); exact B living forge and selected three actor atlas packs reused in the dedicated encounter, archive portraits from the same packs. Registered route is staged in F6; ordinary F5 deck gate not opened. [4.12a](COMBAT_DIVERSITY_4_12.md).

## Cursed Armory selected card A · Combat Diversity 4.11.1 (7 December 2026)

Owner selected the exact A master/export. The existing registered runtime is bound directly to the isolated III/IV QA card, not to production. B/C and old temporary crop retained in F6 as historical comparisons. No new file provenance or art change. [4.11.1](COMBAT_DIVERSITY_4_11.md#4111--owner-approved-a).

## Cursed Armory card art A/B/C · Combat Diversity 4.11 (7 December 2026)

Three independent original illustrations, pixel-identical decoded RGB masters, 448×274 lossless runtime crops, exact reference/prompt/export provenance. [Archive](../assets/source_archive/combat_diversity_armory_card/README.md); registry `combat-diversity-411-armory-card-art-candidates`. Actual DS3 F6 gallery only, owner selection and native approval pending; A recommended, B grip review. Existing QA card resource and F5 unchanged.

## Cursed Armory three original roles · Combat Diversity 4.2 (7 December 2026)

Owner-selected B atlas family now in three isolated real F6 A/B/C mechanics scenes (two layouts), using existing registered assets without source or export changes. Exact matched per-instance mechanical evidence, new native actual combat review pending. [Implementation/evidence](COMBAT_DIVERSITY_4_2.md). Temporary Iron Wall only; no production/arena/animation acceptance.

## Cursed Armory watchman B · Combat Diversity 4.1 (7 December 2026)

Original skeletal watchman, owner-selected family B, 25 independent poses, pixel-exact RGBA master and 960×520 padded 160×104 atlas; near-hand curved sword and bronze wide-brim helmet. [Source/prompt/packing](../assets/source_archive/combat_diversity_armory_watchman/README.md); registry `combat-diversity-41-armory-watchman-b-candidate`. F6 gallery only. Three B roles now total 75 poses; actual combat, native motion and owner animation approval open.

## Cursed Armory armorer B · Combat Diversity 4.0 (7 December 2026)

Original skeletal armorer, selected family B, 25 final authored poses (16 master + 9 targeted grip correction), both pixel-exact RGBA masters retained outside import. 960×520 padded 160×104 atlas. [Source, prompts and packing](../assets/source_archive/combat_diversity_armory_armorer/README.md); registry `combat-diversity-40-armory-armorer-b-candidate`. Isolated F6 only; actual combat/owner animation/native review open.

## Cursed Armory hollow plate B · Combat Diversity 3.9 (7 December 2026)

Owner chose exact B concept family; 25 original full-body poses, pixel-exact 1536×1024 RGBA master, 960×520 atlas with 160×104 padded cells, complete poleaxe. [Source, prompt and packing](../assets/source_archive/combat_diversity_armory_plate/README.md); registry `combat-diversity-39-armory-plate-b-candidate`. Isolated F6 gallery only, production/animation/native combat acceptance open.

## Cursed Armory role concepts A/B/C · Combat Diversity 3.8 (7 December 2026)

Nine original project-generated role concepts in a 1254×1254 RGB comparison, lossless pixel-identical master and exact prompt; no Godot import. [Source receipt](../assets/source_archive/combat_diversity_armory_roles/README.md), registry `combat-diversity-38-armory-role-concepts`. Hollow armor, armorer, watchman; B recommended, no owner selection, atlas, runtime binding or rights clearance. [Review and next gate](COMBAT_DIVERSITY_3_8.md).

## Guard Kennels handler B · Combat Diversity 3.3 (7 December 2026)

25 original full-body poses and source-only 1374×1145 master; exact alpha-aware whole-weapon crop and 576×480 lossless atlas. [Source/packing receipt](../assets/source_archive/combat_diversity_kennels_handler/README.md); registry `combat-diversity-33-kennels-handler-candidate`. F6 isolated gallery, no live role or battle binding, owner and native review open.

## Guard Kennels hound B · Combat Diversity 3.2 (7 December 2026)

25 original generated full-body poses, exact 1374×1145 transparent master and 576×480 lossless export. [Source/prompt and packing evidence](../assets/source_archive/combat_diversity_kennels_hound/README.md); registry `combat-diversity-32-kennels-hound-candidate`. F6-only gallery, no live role or battle binding; owner and native review open.

## Guard Kennels role concepts A/B/C · Combat Diversity 3.1 (7 December 2026)

One original project-generated 2172×724 RGB comparison, pixel-identical lossless WebP master and exact prompt in `assets/source_archive/combat_diversity_kennels_roles/`, excluded from Godot import. [Source receipts](../assets/source_archive/combat_diversity_kennels_roles/README.md); registry `combat-diversity-31-kennels-role-concepts`. Three distinct hound/handler pairs; B recommended, muzzle must permit bite. No owner selection, no atlas or runtime asset. [Native base and review](COMBAT_DIVERSITY_3_1.md).

## Guard Kennels arena A/B/C · Combat Diversity 1.7 (7 December 2026)

Three original recovered project-generated 1280×720 lossless WebP static candidate plates in `assets/pixel/battle/arenas/qa_combat_diversity_kennels/` plus full pixel-identical 1672×941 masters outside Godot import. [Source receipts and recovered brief](../assets/source_archive/combat_diversity_kennels_art/README.md), registry `combat-diversity-17-kennels-art`, static actor comparison. A vaulted stone cells / B guard courtyard / C breached kennels; B recommended, no owner choice. Exact 1.6 B mechanics in F6 only; preserve original reference/QA baseline. Exact prompt not recovered, no external intake identified, native and rights gate open.

## Abandoned Apple Orchard arena A/B/C · Combat Diversity 1.5 (6 December 2026)

Three original project-reference generated 1280×720 lossless WebP candidate plates in `assets/pixel/battle/arenas/qa_combat_diversity_orchard/` plus pixel-identical lossless source masters 1672×941 outside Godot import. [Exact references, prompts, crop and hashes](../assets/source_archive/combat_diversity_orchard_art/README.md), registry `combat-diversity-15-orchard-art`. A old orchard, B abandoned cider press yard, C breached wall; owner selected exact B on 2026-12-06; A/C retained for QA comparison. F6 visual review only, unchanged actual 1.4 B combat. No external intake, approved art replacement, native or rights clearance.

## Last Battery arena A/B/C · Combat Diversity 1.3 (6 December 2026)

Three original project-reference generated 1280×720 lossless WebP candidate plates in `assets/pixel/battle/arenas/qa_combat_diversity_battery/` plus pixel-identical lossless 1672×941 masters outside Godot import. [Source receipts, exact prompts, crop and hashes](../assets/source_archive/combat_diversity_battery_art/README.md), registry `combat-diversity-13-battery-art`. Owner selected B (Artillery Gallery) on 2026-12-06; A/C remain QA alternatives. Exact selected plate preserved, F6-only; no production art replacement or native review. No external source intake; release rights gate open.

## Relic expansion V1 (3 December 2026)

12 additional individual canonical 384×384 lossless RGBA WebPs in existing `relic_art_v2/` (25 total); source-only [atlas previews and hash manifest](../assets/source_archive/relic_expansion_v1/README.md). [Actual cutout QA sheet](qa/relic_expansion_v1/README.md). Registry: relic-expansion-v1 / relic-expansion-v1-qa; no external intake, native visual acceptance open.

## Relic Art V2 · C (3 December 2026)

13 individual lossless RGBA WebPs (384×384) in `assets/pixel/ui/relic_art_v2/`, owner-selected C, internal original item atlas and selected C reference only. Both artifact catalog interfaces prefer V2, preserve previous atlas fallback. Source review previews and exact original receipt/hash/cell bounds in [manifest](../assets/source_archive/relic_art_v2/README.md); registry `relic-art-v2-c`, `relic-art-v2-qa-sheet`. Native review blocked; contact sheet is a technical composition not framebuffer. Commercial rights gate open.

## Hero Development Art V2 · A (3 December 2026)

Nine original project-reference generated 608×388 lossless RGB WebPs under `assets/pixel/card_unification_v1/upgrade_v2/`; three selected neutral A crops and six additional skill illustrations. Authoring references are canonical `class_select/v7` only plus selected A tiles; no external intake. [Source manifest and prompts](../assets/source_archive/hero_development_art_v2/README.md), registry `hero-development-art-v2-a`. New shared override before original three and legacy atlas; no gameplay/geometry/other art changes. Review derivatives source-only .gdignore; original PNG receipt names/hashes recorded. Commercial release rights gate remains open.

## Physical Cards C · user bronze face 1.4

User-supplied existing Misdeal blank 971×1619 RGBA, lossless source archive and 520×908 runtime derivative `assets/pixel/ui/physical_cards_c2/bronze_face.webp` (SHA-256 `26070e80575afb9b5c22eeb20590a33a7d59d0ee20f6f7fa00c20fde631d8b13`). User selected the exact material for **open** cards; shared runtime face only changed, earlier ornate C2 and existing back/unknown stay tracked. No external intake or new illustration. [Provenance](../assets/source_archive/physical_cards_c14/README.md), registry `physical-cards-c14-user-face`. Development-use review; original creator and commercial clearance remain open.

## Physical Cards 1.1 · C2 working rollout

## Physical Cards C · 1.2 runtime behavior

No new illustration is introduced in this pass. The temporary C2 face at `assets/pixel/ui/physical_cards_c2/tarot_face.webp` remains the shared provisional face; original card illustrations, sealed backs and the existing Fate Spread unknown state remain separate. Runtime thickness/shadow and pointer/press response are generated by `scripts/ui/unified_card_skin.gd`; the event adapter delegates to it. The C2 source/reference and provenance remain in `assets/source_archive/physical_cards_c2/README.md`. Do not replace the shared face or individual artwork without a new visual review.


Reuse the same registered C2 blank `assets/pixel/ui/physical_cards_c2/tarot_face.webp` (520×908 alpha, SHA-256 `c429ad5fb758d2d5b50c3eb4b0dec8b972cfc734f4d162a380b21b45e238f4aa`) through the shared skin for all visible playable card faces, including both acts, rewards, class choice and revealed Spread. **No new runtime/source assets**, no replacement of approved art or hidden backs. [Source/provenance](../assets/source_archive/physical_cards_c2/README.md), record `physical-cards-c2-pilot` unchanged. User permitted a provisional rollout, not final art approval; native review pending.

## Battle · Objective & Action B

[Exact selected B reference](../assets/source_archive/battle_objective_action_b/README.md), generated from original Misdeal inputs; source-only .gdignore. Runtime uses procedural native translucent plates, D311 crest region masked at runtime, existing sword glyph and live text; no new runtime artwork. No changes to arenas or characters. Native visual review pending.

## Combat Planning · Command Ribbon A

[Exact user-selected concept A](../assets/source_archive/combat_planning_ribbon_a/README.md) is source-only, .gdignore, project-generated from Misdeal inputs. Native dock/slots/labels use code-created gradients and chamfered vector primitives, existing burgundy plate and class glyphs. No new external art or runtime screenshot. Native review pending.

## Battle HUD · Cinematic B

User selected B on 2026-12-02. [Approved source-only concept and provenance](../assets/source_archive/battle_hud_cinematic/README.md) in .gdignore directory; only project screenshot/arena inputs. Actual runtime uses native gradient/linework, localized Labels, existing role emblems. No generated UI bitmap in gameplay; no changes to arena or characters. Native visual review pending.

## Акт II · Cinematic Travel II — Batch 8 ранняя дорога

`assets/pixel/travel/act2_batch8/`: две чистые plate 1280×720 + девять независимых alpha cels, четыре lossless источника `assets/source_archive/act2_travel_batch8/`; точный №5 и действующее лицо №6 gateway art, точный прошлый empty-hand Gart и кошель переиспользованы. Калибровка по колесу и дверному проёму, реальные ящики для props, branch-only семейная передача. [QA и композиции](qa/act2_travel_batch8/README.md). Отдельный F6 сохранён; точные пять исходов также подключены в полную isolated F6 (24/63, 466/466 deck). Native review open; карты и ассеты не менялись.

## Акт II · Cinematic Travel II — Batch 7 кандидат у ворот

`assets/pixel/travel/act2_batch7/`: четыре 1280×720 plate + 24 независимых alpha cels; восемь lossless оригиналов в `assets/source_archive/act2_travel_batch7/`; точные внутренние источники №40/41/42/45. 2 несоответствующих cels ночлежки не задействованы; прежние тележка, кошель и living HD poses переиспользованы. Калибровка от геометрии, foreground, реальные branch-only props. [QA, briefs, композиции](qa/act2_travel_batch7/README.md). Отдельный F6 сохранён; точные десять исходов подключены к полной тестовой F6, native review open, карты не менялись.

## Акт II · Cinematic Travel II — Batch 6 кандидат у города

`assets/pixel/travel/act2_batch6/`: 3 plate 1280×720 и 16 alpha cels по точным №34/36/37, для отдельной книги дополнительно #29. 6 lossless оригиналов `assets/source_archive/act2_travel_batch6/`. Переиспользованы телега, точный список #23, кошель и утверждённые HD герои. Измеренный масштаб, движущиеся NPC с depth и foreground ворот/стола. [QA, prompt set и композиции](qa/act2_travel_batch6/README.md). Отдельный F6 сохранён; точные девять исходов подключены к полной тестовой F6, native review pending.

## Акт II · Cinematic Travel II — Batch 5 речной кандидат

`assets/pixel/travel/act2_batch5/`: 3 plate 1280×720, 17 alpha cels; 6 lossless источников `assets/source_archive/act2_travel_batch5/` по точным №27/28/32. Переиспользованы прежние колесо, кошель, телега и HD hero cels; измеренный масштаб, отдельный foreground стола. [QA, происхождение и композиции](qa/act2_travel_batch5/README.md). Изолированный F6, native review open, approved card faces unchanged.

## Акт II · Cinematic Travel II — Batch 4 торговый кандидат

`assets/pixel/travel/act2_batch4/`: 3 empty plate 1280×720 + 16 alpha cels, шесть lossless источников `assets/source_archive/act2_travel_batch4/` по точным внутренним картам №23/25/26. Прежние железо/кошель и HD hero cels переиспользованы. [Source and QA](qa/act2_travel_batch4/README.md). Scale correction: original plate/cels unchanged; runtime foreground polygons sample exact cart/counter plate pixels. [Updated composition evidence](qa/act2_travel_batch4/scale_review.jpg). Repeated native review open; original cards unchanged.

## Акт II · Cinematic Travel II — Batch 3 лесной кандидат

`assets/pixel/travel/act2_batch3/`: 3 plate 1280×720 + 18 alpha cels, 6 intact lossless originals in `assets/source_archive/act2_travel_batch3/`; exact refs #16/#20/#21; reused approved purse and HD living poses. [Source and QA](qa/act2_travel_batch3/README.md). Native review open; original cards unchanged.

## Акт II · Cinematic Travel II — batch 2 (F6 candidate)

`assets/pixel/travel/act2_batch2/`: три оригинальных plate 1280×720, прозрачные NPC и предметы, лодка с совпадающим передним слоем и двумя позами гребца; восемь lossless исходников в `assets/source_archive/act2_travel_batch2/`. По точным внутренним картам №10/11/14. Девять исходов, размеры и опоры по реальным силуэтам; переиспользованы кошель и железо из batch1. [Происхождение и QA](qa/act2_travel_batch2/MOTION.md). Native F6 review открыт; карта и боевые атласы неизменны.

## Акт II · Cinematic Travel II — batch 1 (кандидат)

`assets/pixel/travel/act2_batch1/`: три 1280×720 plate, 18 изолированных cels, исходные полные без потерь plate/sheet в `assets/source_archive/act2_travel_batch1/`; происхождение — точные внутренние лица №1/7/9. Профили, стопы и размеры по локации, шесть истинных веток. Оригинальные лица и HD-герои неизменны. Нативная приёмка открыта. [QA и упаковка](qa/act2_travel_batch1/README.md).

## Акт II · копейщик и головорез — в полной F6-колоде

`assets/pixel/units/act2_golden_harvest/road_{spearman,cutthroat}.webp.b64`: 2 полных оригинальных атласа 576×480/96×96, 25 уникальных кадров на роль, 5 пустых клеток, стопы y93. Lossless источники в `assets/source_archive/act2_road_{spearman,cutthroat}_animation/`; воспроизводимая упаковка, копейщик scale .35 + native art multiplier 1.16 для длинного оружия (рост 92.8–98.6 px), головорез .40 (95–100 px). Слоты №4/15 и №8/43. Без изменения коллизий/утверждённых ресурсов. Нативная приёмка открыта. [QA и происхождение](qa/act2_enemy_diversity/README.md).

## Акт II · 4 новые роли — подключены в полной F6-колоде

`assets/pixel/units/act2_golden_harvest/road_{trapper,cleaver,firepot,banner}.webp.b64`: 4 полных оригинальных атласа 576×480, 96×96, 25 кадров на роль (100), 5 пустых клеток, общая линия стоп y93, единый масштаб на роль. Исходные lossless RGBA-строки в `assets/source_archive/act2_road_*_animation/`, скрипт воспроизводимой упаковки `tools/art/pack_act2_living_roles.py`. Точные прежние ресурсы подключены в полной F6-колоде №3/18/35/44; нативная визуальная приёмка открыта, арены и лица не изменены. [QA](qa/act2_enemy_roles_batch2/README.md).

## Акт II · Scout + Field Medic — подключены

`assets/pixel/units/act2_golden_harvest/road_scout.webp.b64` — лёгкий дозорный с луком, колчаном и рогом; `road_field_medic.webp.b64` — лекарь с перевязочной сумкой и дубинкой. По 25 оригинальных кадров, атласы 576×480, клетки 96×96, общая линия стоп y93, 5 пустых клеток. `assets/source_archive/act2_road_{scout,field_medic}_animation/` — точные lossless RGBA-строки; `tools/art/pack_act2_living_roles.py` воспроизводит атлас. Точные прежние ресурсы подключены в полной F6-колоде №17/39/24, 50 кадров проверены; отдельная нативная визуальная приёмка впереди. [Происхождение и QA](qa/act2_enemy_roles_pilot/README.md).

## Акт II · Gart combat animation (подключён)

`assets/pixel/units/act2_golden_harvest/gart.webp.b64`: оригинальный образ по XIIIB и `gart_mill.webp`, короткий топор, латаный плащ, бордовый шарф. 576×480, 25 кадров 96×96 (4/6/6/3/6), пять пустых клеток, общий уровень стоп 93. Исходные RGBA-строки сохранены в `assets/source_archive/act2_gart_animation/`, проверка воспроизведения в `tools/art/pack_gart_atlas.py`. Точный атлас подключён в штатной колоде и XIII F6 после теста игрока; усиление босса не меняет рисунки, рост или коллизии. [QA и происхождение](qa/act2_gart_animation_pilot/README.md).

## Акт II · Southern Road Arenas 1.7 · XIII (подключена)

`gart_xiii.webp`: 1280×720, по точному выбранному XIIIB, вечерний городской въезд, два зерновых обоза, прежняя полоса стоп. Точный профиль подключён после команды продолжать; все 22 арены готовы. Боевой образ Гарта отдельно. [QA и источники](qa/act2_arena_gart_pilot/README.md).

## Акт II · Southern Road Arenas 1.6 · городские ворота (подключены)

`signal_horn.webp`, `false_pass.webp`, `two_captains_yard.webp`: 1280×720 по точным лицам 39A/43A/44B, непрерывная ходовая полоса и принятые размеры бойцов. Точные профили подключены после команды игрока продолжать. [QA и источники](qa/act2_arena_city_pilot/README.md).

## Акт II · Southern Road Arenas 1.5 · Вольная ярмарка (подключены)

`sealed_granary.webp`, `burning_hay.webp`, `guard_change.webp`: 1280×720, точные исходники 33B/35A/38B, прежний масштаб бойцов и непрерывная ходовая полоса. Приняты игроком и подключены точными профилями к обычной колоде. [QA и источники](qa/act2_arena_free_fair_pilot/README.md).

## Акт II · Southern Road Arenas 1.4 · дорога к ярмарке (подключены)

`white_dust.webp`, `three_stone_knocks.webp`, `convoy_in_ditch.webp`: 1280×720, по исходникам 22A/24B/31A, принятому масштабу и разным материалам земли. Приняты игроком и подключены точными профилями к обычной колоде. [QA и источники](qa/act2_arena_stone_road_pilot/README.md).

## Акт II · Southern Road Arenas 1.3 · лесные арены (подключены)

`watchtower_whistle.webp`, `snare_on_trail.webp`, `pine_marks.webp`: оригинальные подложки 1280×720 по выбранным 17B/18A/19B и принятому масштабу, точные фоны подключены к обычной колоде после команды продолжать. [QA и источники](qa/act2_arena_red_sails_pilot/README.md).

## Акт II · Southern Road Arenas 1.2 · мельницы, масштаб (принято)

Три новые подложки `mill_channel_scale_v2.webp`, `flour_on_boots_scale_v2.webp`, `water_gate_scale_v2.webp`, 1280×720, приняты пользователем и подключены к обычной колоде. Рисовались по утверждённым карточным лицам и фактическим размерам боевых спрайтов; исходники карт и старые подложки сохранены. [Пропорции, источники, QA](qa/act2_arena_mills_pilot/scale_v2.md).

## Акт II · Southern Road Arenas 1.1 · мельницы (preview)

Три новые подложки №12/13/15 по утверждённым B/A/B, 1280×720, только отдельный F6; исходные карточки неизменны. [Пакет мельничных арен и QA](qa/act2_arena_mills_pilot/README.md).

## Акт II · принятые арены 3/4/8

Три точных ресурса Southern Road Arenas 1.0 приняты пользователем и подключены в обычной F6-колоде. [QA](qa/act2_arena_pilot/README.md).

## Акт II · Southern Road Arenas 1.0 (pilot)

Новые кандидатные 1280×720 подложки 3/4/8 находятся в `assets/pixel/battle/arenas/act2_southern_road/`, только отдельный F6, не в полной колоде. Точные карточные источники и принятый ракурс «Два мундира», без нарисованных бойцов. [Пилот и QA](qa/act2_arena_pilot/README.md).

## Act II · all approved card faces

Approved 43A / 44B / 45B / XIIIB across `act2_false_pass`, `act2_two_captains_yard`, `act2_gart_last_offer` and `act2_gart_xiii`. Exact lossless panels, shared offer/reader/action asset; 45/45 ordinary cards and separate XIII. [Selection, sources and QA](qa/act2_southern_road_deck/free_fair_batch_4/README.md). Keep these accepted faces unchanged; arena views are separate new scene plates based on the approved card concepts.

## Act II · Free Fair — third approved card faces

Approved 39A / 40B / 41B / 42B across `act2_signal_horn`, `act2_two_wagon_seats`, `act2_last_lodging` and `act2_rope_under_bridge`. Exact lossless panels, shared offer/reader/action asset. [Selection and provenance](qa/act2_southern_road_deck/free_fair_batch_3/README.md). Final D168 options 43–45 and XIII staged, not runtime assets: [review](qa/act2_southern_road_deck/free_fair_batch_4/README.md); new Gart poses use exact registered mill portrait as reference, not replacement.

## Act II · Free Fair — second approved card faces

Approved 35A / 36B / 37A / 38B across `act2_burning_hay`, `act2_detainee_yard`, `act2_price_of_protection` and `act2_guard_change`. Exact lossless panels from registered D168 sheets, shared offer/reader/action asset. [Source and selection](qa/act2_southern_road_deck/free_fair_batch_2/README.md). D168 options 39–42 staged, not runtime assets: [review](qa/act2_southern_road_deck/free_fair_batch_3/README.md).

## Act II · Free Fair — first approved card faces

Approved 31A / 32A / 33B / 34B across `act2_convoy_in_ditch`, `act2_carters_in_ditch`, `act2_sealed_granary` and `act2_white_flag`. Exact lossless panels from registered D168 sheets, shared offer/reader/action asset. [Source and selection](qa/act2_southern_road_deck/free_fair_batch_1/README.md).

## Act II · Red Sails — final approved card faces

Approved 24B / 25B / 26A across `act2_three_stone_knocks`, `act2_marked_contractor` and `act2_salt_for_flour`. Exact lossless panels from registered D168 sheets, shared offer/reader/action asset. All 15 Red Sails faces approved. [Source and selection](qa/act2_southern_road_deck/red_sails_batch_4/README.md).

## Act II · Red Sails — third approved card faces

Approved 20A / 21B / 22A / 23B across `act2_hunter_shelter`, `act2_no_banners_fire`, `act2_white_dust` and `act2_debt_board`. Exact lossless panels from registered D168 sheets, shared offer/reader/action asset. [Source and selection](qa/act2_southern_road_deck/red_sails_batch_3/README.md).

## Act II · Red Sails — second approved card faces

Approved 16A / 17B / 18A / 19B across `act2_forest_share`, `act2_watchtower_whistle`, `act2_snare_on_trail` and `act2_pine_marks`. Exact lossless panels from registered D168 sheets, shared offer/reader/action asset. [Source and selection](qa/act2_southern_road_deck/red_sails_batch_2/README.md).

## Act II · Red Sails — first approved card faces

Approved 27A / 28B / 29B / 30A for `act2_grain_ledger`, `act2_river_healer`, `act2_false_receipt` and `act2_closing_market` are exact lossless quadrants from the registered D168 sheets. Both F6 scenes share the same files. [Selection and provenance](qa/act2_red_sails/README.md).

## Act II · Golden Harvest — fourth approved card faces

Approved panels 12B / 13A / 14B / 15B for `act2_mill_channel`, `act2_flour_on_boots`, `act2_fisher_smokehouse` and `act2_water_gate` are exact lossless crops reused across all three card views. [Options and provenance](qa/act2_southern_road_deck/golden_harvest_batch_4/README.md).

## Act II · Golden Harvest — third approved card faces

Approved B/B/B panels for `act2_horseshoe_on_door`, `act2_borrowed_bed` and `act2_silent_millstone` are exact lossless crops reused across all three card views. [Options and provenance](qa/act2_southern_road_deck/golden_harvest_batch_3/README.md).

## Act II · Golden Harvest — second approved card faces

Approved B/B/B panels for `act2_wheel_wager`, `act2_seed_sack` and `act2_night_collectors` are lossless crops. The offer, reader and action screen share the deck asset. [Options and origin](qa/act2_southern_road_deck/golden_harvest_batch_2/README.md).

## Act II · Golden Harvest — first approved card faces

Original approved panels A/B/A for `act2_southern_ruts`, `act2_sack_under_canvas` and `act2_broken_signpost` are exact lossless crops. Paths live on the deck entries and are shared by the offer and reader. [Selection and provenance](qa/act2_southern_road_deck/first_cards/README.md).

## Act II · Golden Harvest 1.2 — selected Two Uniforms card

`assets/pixel/card_unification_v1/run/act2_two_uniforms_approved_option3.webp.b64` — only the player-selected third, exact prepared 448×274 WebP; no repaint, no crop or color change after approval. Original RGB source matched player attachment pixel-for-pixel. Existing production DS3 card frame and catalog, isolated F6. [Hashes, approval and QA](qa/act2_golden_harvest/CARD_OPTIONS.md).

## Act II · Golden Harvest 1.1 — accepted battle, source-preserving Gart scene

Player accepted Golden Harvest 1.0 original arena and both 25-pose humans. `gart_mill.webp` directly reused in the F6 story and as two AtlasTexture crops for decision art; established Black & Gold UI frame. No new stored art in this event. [Event QA](qa/act2_gart_bread/README.md). Three new D168 card-image options rendered and shown; option 3 selected and installed in 1.2; other options remain uninstalled. [Candidate receipts](qa/act2_golden_harvest/CARD_OPTIONS.md).

## Act II · Golden Harvest — Two Uniforms candidate

`assets/pixel/battle/arenas/act2_golden_harvest/two_uniforms.webp`: original muted outdoor field plate, 1280×720. `assets/pixel/units/act2_golden_harvest/{royal_deserter_shield,road_deserter_crossbow}.webp.b64`: original independent human packs (6×5, 96px, 25 separate poses). Old original scene references and D412 hero art not altered; F6-only, visual review pending. [Generation, source and runtime checksums](qa/act2_golden_harvest/README.md).

## Squad dossier · Codex book plate

`assets/pixel/ui/squad_dossier_codex/book.webp` — text-free 1280×720 generated open-book background from the player's selected project reference, no character/relic art in the plate. D413 portraits and gilded frames, D414 icons and existing reliquary illustrations remain live layers. [QA, source hashes and rights review](qa/squad_dossier_codex/README.md).

## Travel V5 · Whispering Well canonical Mage (approved and live)
`assets/pixel/travel/cinematic_v5/road_batch/well_mage_recovery.webp.b64`: six 288px native-detail cels of the accepted Altar Mage gripping the existing lip, lifting himself, swinging his legs and recovering on the path. Production and preview select these cels for both rescue outcomes and leave_lost (reuse the rim-grip cel sinking behind the original stone rim); original art preserved. [QA/provenance](qa/travel_road_v5/well_mage.md).

## Travel V5 · Black Altar recovery poses
`assets/pixel/travel/cinematic_v5/rescue_batch/altar_recovery.webp.b64`: six 288px native-detail pose cels (96px logical) for the same playable Mage reclining, waking, sitting, sliding down, crouching and standing on dais. The two rescue outcomes use the six-pose animation; abandonment retains the same reclining cel. Original master, card art and other scenes unchanged. [Provenance/QA](qa/travel_rescue_v5/altar_recovery.md).

## Travel V5 · granary hinged storage
Three local assets in `final_polish/false_weights/`: `storage_gate.webp` (source-timber transparent grille), `storage_gate_occlusion.webp` (original jamb/scale), `storage_open.webp` (only the registered original aperture interior; local ImageGen edit). Previous storage layer and plate intact. [Provenance/QA](qa/travel_final_v5/polish_revision.md).

## Travel V5 · final-five continuous visual polish

`assets/pixel/travel/cinematic_v5/final_polish/`: five independent 1280×720 plates based on project masters and accepted V5 art references, registered original-source alpha regions for granary queue, fair/bribe, cloth/hand state, guard salvage and paper result. Original bird and exact card result textures reused directly. Replaces preview projection only; prior art retained. [Provenance and QA](qa/travel_final_v5/polish_revision.md).

## Travel V5 · final five source-art revision

Original approved masters from `last_dawn_posthouse`, `last_dressing_station`, `dead_rations_granary`, `pilot_01/last_signal` and `batch_03/scene_08_faceless_card` are directly projected into the continuous V5 scene. Existing source-local poses and state layers reused byte-for-byte, no new runtime art. The rejected regenerated `final_batch` bitmaps remain archived for rollback, no longer active in the preview. [QA](qa/travel_final_v5/source_revision.md).

## Travel V5 · final five continuous scenes

`assets/pixel/travel/cinematic_v5/final_batch/`: five 1280×720 continuous generated plates, five localized motion/result patches, shared 192px-cell props, card face and original card reward atlases. Reuse original source-detail characters, 20-cel bone pigeon, beak anchors and previously approved cinematic shaders/audio. No original card or V4 replacement. Preview only. [Source receipts and QA](qa/travel_final_v5/README.md).

## Travel V5 · gate toll, moon seal and echo crypt

`assets/pixel/travel/cinematic_v5/ritual_batch/`: three integrated generated 1280×720 continuous plates, two 201×327 registered guard patches, two 220×281 door patches, eight independently repainted 192px-cell props in a 768×384 atlas. Source-detail project heroes and adult Jack, previous standing gestures and scene shaders reused. Preview-only; original Batch03 card/scene sources intact. [Provenance](qa/travel_ritual_v5/README.md).

## Travel V5 · debtor alcove correction

Updated `relic_polish/debtor_bones/plate.webp` and `npc_gesture.webp`: 1280×720 integrated right-wall nook and 144×120 local forearm/hand pose at (1040,349), generated from pinned prior Misdeal art. Same resource UIDs. Crown footprint shader reduced in line with prop profile. Previous revision retained in Git. [Provenance](qa/travel_relic_v5/alcove_revision.md).

## Travel V5 · continuous relic scene polish

`assets/pixel/travel/cinematic_v5/relic_polish/`: three integrated 1280×720 plates, three transparent 192px-cell tabletop atlases (20 pieces), two registered transparent regional NPC cels, and 864×864 3×3 standing-gesture atlas (9 native 288px cels, 96px logical geometry). Runtime three local scene/reflection/liquid shaders, source hash receipt and exact file hashes. No reuse of old cinematic cutaway layer; the previous assets and V4 art are retained. [Review and provenance](qa/travel_relic_v5/polish.md).

## Travel V5 · relic transaction wide compositions

`assets/pixel/travel/cinematic_v5/relic_batch/<id>/`: three independently generated empty 1280×720 wide plates and thirteen source-registered 640×360 alpha worksite state cutouts in WebP. Shared source projections 0.29/0.34/0.23; original full-frame masters and local action cels used exclusively in the separate transaction insert. No replacement of old artwork or card illustrations. Registered under `travel-v5-relic-human-scale-wide-generated`. [QA/provenance](qa/travel_relic_v5/README.md).

## Travel V5 · Borrowed Boots human-scale wide composition

`assets/pixel/travel/cinematic_v5/boots_wide/`: 1280×720 generated empty wide plate, three 640×470 lossless worksite RGBA state cutouts and four 235×258 lossless registered pose patches from the original workshop and previous authored Squire cels. One 0.21 source-unit scale at (157,350); half-source cels render at 0.42 scale, original source rectangle retained. Same actor and equipment identity; replaces only previously staged close-up F6 composition. Old originals kept. [QA/provenance](qa/travel_camp_v5/README.md).

## Travel V5 · Borrowed Boots artisan work cels

`assets/pixel/travel/cinematic_v5/squire/{pull,thread,glance,press}.webp`: four 470×515 lossless RGBA source-space animation patches on `campfire_without_master/approved_reference.png` (1672×941), rect (230,145,470,515); original pose comes from the base. Local alpha feathering, original bony forearm, no moving seat/ground or replacement card art. Runtime: `scripts/travel/cinematic_v5/squire_v5.gd`. Preview-only until player review. [Asset provenance](qa/travel_camp_v5/README.md).

## Shared Travel actor source detail

`assets/pixel/travel/actors_hd/`: seven source-detail WebP atlas packages (288×288 cels, logical 96×96): side Knight/Ranger/Mage/Jack, rear NE/NW and living rescue actions. 98 actual source poses repacked from original project paintings, not procedurally generated or enlarged low-res sprites. Combat originals stay intact. Registered under `travel-actor-hd-source-repack`. [Full provenance, QA and rollback](qa/travel_actor_hd/README.md).

## Cinematic Travel V5 — rescue living-pose atlas

`assets/pixel/travel/cinematic_v5/rescue_batch/living_poses.webp.b64`: four distinct cels per Knight/Ranger/Mage/Jack on existing character references, 96×96 cell, 4×4 atlas, project-origin generated and registered. Cinematic-only kneel/rise/rest; existing combat art and painted card outcomes remain untouched. Jack standing size calibrated to the painted shelter. F6 acceptance pending. [QA and provenance](qa/travel_rescue_v5/README.md).

## Wizard Archive Visual V3

[Player-approved design reference](../assets/source_archive/wizard_archive_v3/approved_reference.webp) (ImageGen concept, archived WebP). Runtime reuses the four original V2/V2.1 plates and corresponding highlight textures with `wizard_archive_grade.gdshader`; menu primary/secondary plates and the original library stone supply the shared chrome. No replacement of live relic, enemy, portrait or seal images and no new baked copy. [QA](qa/wizard_archive_v3/README.md).

## System Dialog V1

No new runtime textures. Reuses `assets/pixel/main/menu_v2/{primary,secondary}.webp` with nine-slice corners, native stone/bronze panel and live text. The [approved concept](../assets/source_archive/system_dialog_v1/approved_reference.webp) is archived with .gdignore and is not used as a baked UI. [QA](qa/system_dialog_v1/README.md).

## Cursed Deck V3 — Black & Gold

Runtime `assets/pixel/ui/cursed_deck_v3/card_face.svg` (512×768 text-free SVG with native import metadata) is a clean independently drawn matte dark face and thin bronze lines based on the player-approved [concept WebP](../assets/source_archive/cursed_deck_v3/approved_reference.webp). Existing V2 card_back.webp and card_unknown.webp are reused unchanged; V2 front is retained for rollback. Shared native labels/actions are gold/ivory and actual art catalogs remain unchanged.

## Cursed Deck V2

Runtime `assets/pixel/ui/cursed_deck_v2/{card_face,card_back,card_unknown}.webp` (512×768 RGBA each; trimmed isolated card bases, WebP quality 94), derived from the user-approved `assets/source_archive/cursed_deck_v2/approved_reference.webp` art direction. Front is continuous blank worn paper; back is dark charcoal with moon compass; unknown is blank dark charcoal. Original illustration catalogs remain untouched. Printed CTA state rules are drawn as native cached ImageTextures; no text in the art. Prior V1 assets stay available for rollback.

## Unified Card System V1

Runtime `assets/pixel/ui/unified_card_system_v1/card_face.webp` (704×1008 RGBA, trimmed isolated clean generated face, quality 94), from player-approved `assets/source_archive/unified_card_system_v1/concept_candidate.webp` direction. The frame contains no card art or copy. Native resize handles art/copy split and compact unknown face; reuse the existing `reward_development_v1/runtime/states/button_0_*.webp` action states. All original approved illustration assets remain unchanged. See [QA](qa/unified_card_system_v1/README.md).

## Combat Report Visual V1

Runtime `assets/pixel/ui/combat_report_v1/report_plate.webp` (1635×962 RGBA, WebP quality 94) is the clean text-free master prepared from the user-approved reference. The original approved concept and master are archived under `assets/source_archive/combat_report_v1/` with `.gdignore`; buttons, emblems and all report rows are live. [QA](qa/combat_report_v1/README.md).

## Pause Menu Visual V1

The isolated lossless 740×1136 alpha WebP is in `assets/pixel/ui/pause_menu_v1/`. The exact approved concept, text-free clean master, offline layout proof and provenance are in `assets/source_archive/pause_menu_v1/`. [Godot QA](qa/pause_menu_v1/README.md).

## Wizard Wager Visual V1

`assets/pixel/ui/wizard_wager_v1/wager_plate.webp` is the isolated 744×475 RGBA contract plate. Approved concept, clean master and offline layout preview are archived in `assets/source_archive/wizard_wager_v1/`. Real labels and Buttons overlay the plate without replacing the Table.

## Card Inspection Visual V1

`assets/pixel/ui/card_inspection_v1/reader_plate.webp` is the isolated 1800×904 RGBA plate. Concept, clean master, offline layout preview and provenance are in `assets/source_archive/card_inspection_v1/`. The real locked DS3 front, existing source card arts and all labels remain independent. [QA](qa/card_inspection_v1/README.md).

## Final Visual Audit 1.0 · localized corrections

Three runtime plates receive six localized heraldry patches; sources/coordinates archived in `assets/source_archive/final_visual_audit_1_0/`. P1-03 adds three existing-approved-outcome-derived 384×160 WebPs in `assets/pixel/ui/approved_event_choice_polish/final_audit_v1/`. D343 original remains unchanged, localized color grade is runtime only. [Provenance and evidence](FINAL_VISUAL_AUDIT_1_0_FIXES.md).

## Combat HUD Visual V1

`assets/pixel/ui/combat_hud_v1/orders_frame.webp` is a text-free 377×249 lossless derivative of D413/V4 panel.webp for a variable-height nine-sliced live readout. Reuses D303 title material and V4 class emblems, with no new combat art. [Approved concept and provenance](../assets/source_archive/combat_hud_v1/README.md).

## Death Wager Reward Visual V1.2

The layout and three runtime WebPs are in `assets/pixel/ui/reward_death_wager_v12/`. The exact reference, clean master, provenance, manifest and layout preview are in `assets/source_archive/reward_death_wager_v12/`. The ten listed files were verified against the package manifest. The live relic uses the approved Reliquary atlas. [Wizard and banner references](ART_DIRECTION.md#wizard-and-castle-heraldry) · [Native QA](qa/reward_death_wager_v12/README.md)

## Camp Rest Visual V2

The approved reference, layout preview and package README are archived in `assets/source_archive/camp_rest_v2/`. The exact plate, layout JSON and twelve interaction overlays ship in `assets/pixel/ui/camp_rest_v2/` for the IV and XII checkpoints. [Native captures](qa/camp_rest_v2/README.md)

## Intro Visual V2

Six verified WebP plates and the dialogue JSON live in `assets/pixel/intro/visual_v2/`. The PNG masters and package manifest are in `assets/source_archive/intro_v2/`. Dialogue, hint and Skip are live controls. The previous art is retained for rollback.

## Hero Selection Visual V2

The clean plate is in `assets/pixel/class_select/visual_v2/`, and the approved reference and retouched master are in `assets/source_archive/hero_selection_v2/`. D413 portraits are used directly.

## Main Menu Visual V2

The text-free background, original logo crop and button plates are in `assets/pixel/main/menu_v2/`. The approved reference and two retouched masters are in `assets/source_archive/main_menu_v2/`.

## Merchant Visual V2

The clean plate and layout are in `assets/pixel/ui/merchant_v2/`. The approved reference and retouched master are in `assets/source_archive/merchant_v2/`. Relics use the existing reliquary catalog.

## Reward Cinematics 1.0 · Hero Development

The Hero Development plate, layout and states live in `assets/pixel/ui/reward_development_v1/`. The approved reference, clean master and previews are in `assets/source_archive/reward_development_v1/`. Upgrade illustrations use the existing catalogs.

## Reward Cinematics 1.0 · Elite Artifact

The Guardian Trophy plate, layout and selection states live in `assets/pixel/ui/reward_elite_v1/`. The approved reference and source art are kept in `assets/source_archive/reward_elite_v1/`.

## Reward Cinematics 1.0 · Normal Loot

The clean plate, 1280×720 coordinates and claim states live in `assets/pixel/ui/reward_loot_v1/`. The approved reference and layout preview are in `assets/source_archive/reward_loot_v1/`.

## Run End Visual V2 · Wizard's Verdict

Runtime plates, layout and action states live in `assets/pixel/run_end/visual_v2/`. The full verified package and approved references are kept in `assets/source_archive/run_end_v2/`. The scene uses the established dossier portraits and reliquary textures.

## Event Choice Visual V3.1 · pilot

`shaders/event_choice_bronze.gdshader` grades the existing Event Choice Visual V2 frame locally. The shared skin applies a companion tint to the existing dossier plate. [Native before/after captures](qa/event_choice_v31/README.md)

## Table Interface V5.1

The existing V5 book and glass textures remain the source art. `shaders/table_book_finish.gdshader` provides local contact shadows and patina for the books. [Approved reference and Godot frames](qa/table_interface_v51/README.md)

## Table Interface V5

`assets/pixel/ui/table_navigation_v5/` contains the supplied 1280×720 layout and transparent journal, grimoire, stained glass, glow and focus layers. `assets/source_archive/table_navigation_v5/` preserves the source concept, annotated production frame, previews and verified manifest. [Native captures](qa/table_interface_v5/README.md)

## Challenges Visual V2

The supplied `assets/pixel/ui/wizard_challenges_v2/` package includes the clean plate, 12 open and locked seal pairs and corresponding detail art, selection halo and layout. The concept, master, supplied preview and manifest are under `assets/source_archive/wizard_challenges_v2/`. [Native evidence](qa/challenges_visual_v2/README.md)

## Run Chronicle Visual V2

The supplied `assets/pixel/ui/wizard_chronicle_v2/` package includes the clean plate, row states, matching archive tabs and 1280×720 layout. The reference, master and provenance are under `assets/source_archive/wizard_chronicle_v2/`. Live portraits reuse the D413 artwork and relics reuse the Reliquary catalog. [Native evidence](qa/run_chronicle_visual_v2/README.md)

## Bestiary Visual V2

The supplied `assets/pixel/ui/wizard_bestiary_v2/` package uses a 1280×720 plate, 12 arch states, four matching tab textures, a hidden silhouette and layout JSON. The reference, package notes and provenance live in `assets/source_archive/wizard_bestiary_v2/`. The archive loads real D420 idle frames through the existing animation library. [Native captures](qa/bestiary_visual_v2/README.md)

## Wizard Archive Visual V2.1

The supplied `assets/pixel/ui/wizard_archive_v21/` package contains a clean 1280×720 plate, layout JSON, 13 arch states, four tab states and three generic silhouettes. Its approved concept and cabinet master are stored in `assets/source_archive/wizard_archive_v21/`. The relic art from V2 remains the live item catalog. [Provenance and native captures](qa/wizard_archive_visual_v21/README.md)

## Wizard Archive Visual V2

`assets/pixel/ui/wizard_archive/` holds the library, niche and parchment textures, a nine-item transparent atlas, four cutouts of existing relic art and a generic closed-niche shroud. ImageGen masters are archived under `assets/source_archive/wizard_archive_v2/`. The cabinet reuses the D413 bronze frame. [Asset map and native Godot frames](qa/wizard_archive_visual_v2/README.md)

## Event Choice Visual V2

`assets/pixel/ui/event_choice_visual_v2/decision_frame.png` is a 520×908 painted bronze frame with burgundy inserts, two blank parchment surfaces and an open illustration recess. It was prepared with built-in ImageGen from the approved «Кости должника» reference (source PNG SHA-256 `929c4785abf47d628da19773c7c60ae48ae4c83bf88351db830bc0d4f998dc71`). The event skin reuses the D413 obsidian material for the UI plates. [Provenance, approved reference and native evidence](qa/event_choice_visual_v2/README.md)

## Broken Crown small props — approved replacement

`assets/pixel/travel/batch_02/broken_crown/small_props/source/approved_master.png` is the user-approved smaller-prop scene. Runtime base and wear/break/melt alpha layers are under `small_props/layers`; leave uses the base. `provenance.json` records hashes and `source/prompts.json` records built-in imagegen edits. Original package remains untouched.

## Cinematic Travel Pilot Batch01 V3

assets/pixel/travel/pilot_01 retains exact V3masters,11RGBfinals, RGBAaction poses/masks and provenance; ZIP SHA256178ce003...a2358e45. No duplicate hero pack or browser/APNG runtime. [Contract](TRAVEL_PILOT_BATCH01_V3.md).

## Cinematic Travel Scene05 — The Granary of Dead Rations

`assets/pixel/travel/dead_rations_granary/`: exact approved1672×941 RGB source SHA256 `53322f3f1608f3988d91e48f9253c79dc97e70287234f1611d7fc9b87a545b91`, one bounded storage restoration crop, source-pixel aisle/props/coins cutouts, reproducible packer/provenance. [Contract](TRAVEL_DEAD_RATIONS_GRANARY.md).

## Scene04 — Campfire approved source and presentation pack

`assets/pixel/travel/campfire_without_master/`: exact1672×941 PNG SHA256 `ea21184b5a2792ce5ac3d4226f95656a5b812caab6bd345d19ef6d138d94a53a`, shelf-only state patches, original-pixel plates/overlap, provenance/prompts and18 NE rear-walk poses. Existing D412 and Scene03 packs unchanged. Source approval does not approve runtime animation/staging. [Contract/F6](TRAVEL_CAMPFIRE_WITHOUT_MASTER.md).

## Scene03 rear-walk presentation pack

`assets/pixel/travel/last_dressing_station/rear_walk/`:18 authored poses, six per Knight/Ranger/Mage, three-quarter rear/NW. Source PNG, exact built-in image_gen prompt, D412 reference hashes, runtime strips and measured soles retained. Scene03-only; no D412 or approved panorama edits. [Perspective contract](TRAVEL_LAST_DRESSING_STATION.md#party-calibration).

## Cinematic Travel Scene03 — The Last Dressing Station

Own authored aftermath for `banner_seamstress`: exact approved PNG, five planes with unified station/arches/linen, intact/stripped/ritual cloth states and one falling scrap. Real D412 party calibrated against the cot/seamstress; solo offset keeps clear of the wheel. Existing effects, saves, narration, Posthouse and original road unchanged. Native three-outcome/solo/trio/pause/skip and real Event → Travel → Table pass; full GUT288/288,72,235 assertions (19 existing warnings), selector18/18. Required final PR CI and user F6 artistic review remain authoritative. [Contract, sources and preview](TRAVEL_LAST_DRESSING_STATION.md).

## Echo of Siege — prepared art delivery guard (2026-11-10)

## Cinematic Travel Scene02 - The Last Dawn Posthouse

Own authored location for unsent_letters, selected by a small card-to-resource catalog map. Exact approved PNG retained; only ordinary-bird removal and two distant heraldry corrections in derived layers. One skeletal pigeon with20 distinct poses; release carries one envelope and flies, read animates opened paper, passed keeps the bird with subtle shutter/lantern motion. Seven depth planes reuse V2 UI, party gait, pause, skip and router. No event effects, save fields, D412 or original road artwork changed. Native43-frame matrix,20 clean replay/free cycles and actual three-choice/save/old-route checks pass locally; final CI and user artistic review remain authoritative. [Contract and F6](TRAVEL_LAST_DAWN_POSTHOUSE.md).


## Cinematic Travel V2 - parallax and visual polish

Six independent depth planes retain PR #104 source pixels for the castle, close wall, valley and road over reconstructed occlusion plates. Local-clock gait/contact shadows/step dust, valley fog and cloth, compact serif narration, 360ms entrance and removal under the existing SceneTransition veil. No changes to story outcomes, rewards, saves, party balance or D412 atlases. Local full GUT279/279,71,900 assertions; native26-frame solo/duo/trio/pause/resize matrix and20 replay/free cycles. Final required CI and local artistic review remain authoritative. [V2 contract, evidence and F6](CINEMATIC_TRAVEL_V2.md).


## Echo of the Siege — fifteen decision-specific illustrations

Player correction: each of the three choices in each of the five events now has a distinct illustration depicting its action. The prior shared image across three slots is superseded. `choices/<choice_key>.webp` maps through the existing stable choice key; 15 PNG originals/prompts and source/runtime hashes are retained. Approved cards and the five event backdrops stay intact. [Action matrix, QA and local F6](ECHO_SIEGE_CHOICE_ACTION_ART.md). Delivery [PR #102](https://github.com/zampolit73/Misdeal/pull/102), [required checks](https://github.com/zampolit73/Misdeal/pull/102/checks). Update the main user project after green RELEASE without resetting local files.

## Echo of the Siege — event choice illustration pass

Five dedicated event paintings extend the exact approved card references: bandaging seamstress, chest-closing postmaster with one skeletal pigeon, young half-undead squire fastening oversized boots, cheating quartermaster before straw soldiers, skeleton raising a cold signal basket. Source PNGs/prompts under `assets/pixel/events/final_five/sources/event_choice_v1/`; `event.webp` (448×274) appears in choices and `backdrop.webp` (1280×720) behind the existing UI. Approved `card.webp` and card source PNGs remain unchanged. Packer/manifest track separate event sources and prevent reverting backgrounds to the card scene. [Production/QA contract](ECHO_SIEGE_EVENT_ART.md). Delivery: [PR #101](https://github.com/zampolit73/Misdeal/pull/101); [required RELEASE checks](https://github.com/zampolit73/Misdeal/pull/101/checks).

## Echo of the Siege — five live paintings, final squire v2 (2026-11-10)

Five originally approved Siege Echo images are now GitHub runtime assets in `main` ([56c7a70d](https://github.com/zampolit73/Misdeal/commit/56c7a70d)). The only superseding painting is `borrowed_boots`: exact user-supplied young half-undead squire in camp, committed in [3ce01ac1](https://github.com/zampolit73/Misdeal/commit/3ce01ac1) with unchanged other 4 paintings. Immutable source PNG SHA256 `2ec39769890b2229255b62d46e7585186cf23b31b1c63a1da0c064c39f66d519`; derived card448x274 and backdrop1280x720 hashes are stored in `assets/pixel/events/final_five/manifest.json`. Earlier "pending visual delivery" registry entries below are historical. No native F6 visual acceptance has been recorded for the final revision. [Detailed QA and provenance](ECHO_SIEGE_BOOTS_V2.md).


## Echo of the Siege — Borrowed Boots v2 (2026-11-10)

Only `borrowed_boots` has a new user-approved illustration (young half-skeletal squire fitting enormous boots, not the previously approved boot-depot keeper). Exact source SHA256 `2ec39769890b2229255b62d46e7585186cf23b31b1c63a1da0c064c39f66d519` and image format/crop/manifest/push contract in [ECHO_SIEGE_BOOTS_V2.md](ECHO_SIEGE_BOOTS_V2.md). **V2 is packaged, not yet deployed**. Do not repaint, regenerate or touch the other four card illustrations.


Five approved source PNGs and their ten card/backdrop WebPs exist in the conversation ZIP, **not in the GitHub runtime yet**. A GitHub installer `scripts/dev/install_echo_siege_art.ps1` performs exact hash validation, copies only those files and updates the approved source manifest; `scripts/dev/pack_final_five_assets.gd` now respects the explicit approved source paths after import and refuses silent fallback. Full provenance in [ECHO_SIEGE_ART_ROLLOUT.md](ECHO_SIEGE_ART_ROLLOUT.md). Native QA is pending the binary import.

> A1V2 implementation supersedes the earlier concept-only status: final user-approved source, viewer, persistence and gameplay hooks. See [A1V2 QA](A1V2_MEMORY_STAINED_GLASS_QA.md).

## Memory viewer — approved Variant3

«Хроника осколков» integrated in production: original glass left, framed scrolling reader right, group tabs above, four fragment buttons/page below. Reuses dossier frame; all24 unlock/mask/save/reset rules retained. [Layout, native QA and F5/F6](MEMORY_VIEWER_CHRONICLE.md). RELEASE required before merge.


## D418 — Jack, selected option1 and complete canine pack (2026-11-09)

Exact approved source `assets/pixel/events/jack/approved_source.png`; full-composition card448×274 and backdrop1280×720 with dark fit margins, road/token crops from same painting. New separate dog source/strict25-pose576×480 lossless alpha atlas in `assets/pixel/units/jack/`; existing heroes untouched. Generated illustration batch, not hand-pixel-authored. [Prompts, hashes, provenance, native QA](D418_JACK_EVENT.md).

## D414 — native dossier symbols (2026-11-09)

Seven authored 24x24 SVGs in `assets/pixel/ui/squad_dossier_d414/`: heart, swords, cadence, range, speed, burst and party. Warm bronze vector strokes; no generated artwork or baked text. Used only in dossier stat rows/footer. Filled relics reuse `ArtifactArtCatalog` artwork; D413 approved portraits and original item sources unchanged. [Native QA](D414_DOSSIER_REFERENCE_QA.md).

## D416 — clean central Table surface (2026-11-09)

`assets/pixel/table/d416_clean_center/table_clean.webp` is the native1280x720 lossless runtime backdrop, replacing only the central Rect(380,316,520,340) of original Variant C. Built-in imagegen removes obsolete painted encounter cards/Hold/+ markers; generated `source.png` retained. Godot pack recipe feathers8px at the patch boundary and keeps all decoded surrounding pixels exact. Original `approved_variant_c/table_exact.webp` unchanged. [Prompt, recipe and QA](D416_CLEAN_TABLE_QA.md).

## D415 — reuse dossier portraits/material on ClassSelect (2026-11-09)

The three `assets/pixel/ui/squad_dossier_d413/{knight,ranger,mage}_thumb.webp`640x480 portraits now also supply protagonist-choice illustrations, decoded at native size with linear display filtering. Same approved D413 `panel.webp` feeds a center-transparent NinePatchRect bronze border. No source images changed or regenerated; old ClassSelect v7 portraits, D278 frame source and parchment shader preserved. [Native screenshots/QA](D415_CLASS_SELECT_DOSSIER_QA.md).

## D413 — dossier-only character portraits and panel material (2026-11-09)

`assets/pixel/ui/squad_dossier_d413/`: generated full-body Knight/Ranger/Mage portraits1024x1536 WebP, matching640x480 mini crops, blank768x512 obsidian/bronze panel and original PNG sources. Mapped only into squad dossier; class-select art, D412 combat sprites and original D287/v7 assets preserved. No text/counts baked into bitmaps. See [QA/provenance](D413_SQUAD_DOSSIER_QA.md).

## D412 — approved LIVE hero animation source (2026-11-09)

`assets/pixel/units/hero_c3_d412_polish/{knight,ranger,mage}.webp.b64` is now the active full 25-pose per-role source. Original D412 PNG sources and prior atlases remain for rollback. No D407/D408/D409 cel overlays apply to new source. `D412_APPROVED_ENABLED=false` restores the previous C3 stack. Source soleY90; accepted preview body normalization preserved.

## D409 — improved Knight walk posture, unchanged boots (2026-11-08)

Six 96px `assets/pixel/units/hero_c3_d409/knight_walk_{0..5}.webp.b64` isolated source cel corrections re-center upper-body shoulder/head silhouette by ~4–5px toward the grounded hips. Their rows67–95 are exactly identical to the original D406 Knight WALK cells, with sole row90 unchanged. Live C3 Knight WALK uses them with per-frame fallback, source D406 atlas untouched, accepted D404 frame timing untouched. This is an authored-pixel posture adjustment, not a new knight costume or full 25-frame illustration redraw. [D409 QA](D409_KNIGHT_WALK_POSTURE_QA.md).

## D408: Five standalone 96px lossless alpha source cels hero_c3_d408 (ranger_hit_0/1/2, mage_hit_1/2) retain C3 bodies and restore source-art bow/staff silhouettes. Knight D406 untouched; D401 Ranger/Mage originals untouched; D407 Mage final death remains. See docs/D408_C3_HIT_DEATH_BATCH_QA.md.

## D407 — C3 Mage dormant crystal in final DEATH pose (2026-11-06)

The real `17-13-13.mp4` F6 recording exposed an active-looking purple glow at the end of Mage's collapse. New isolated `assets/pixel/units/hero_c3_d407/mage_death_final.webp.b64` is a lossless 96×96 image derived from D401 Mage DEATH row4 col5 with localized reduced glowing crystal highlights. C3 Mage DEATH frame index5 uses this standalone `ImageTexture`; all other 29 source-cels remain the exact D401 atlas (untouched lossy WebP), avoiding global re-encoding. The dead body, staff and original costume identity persist. D406 Knight, D401 Ranger, D404 walk and D405 attack are unchanged. [D407 QA](D407_MAGE_DEATH_CRYSTAL_QA.md). F6 human approval open.

## D406 — Knight sword-to-gauntlet art join (2026-11-06)

Versioned active Knight source `assets/pixel/units/hero_c3_d406/knight.webp.b64` preserves the full actual D402 illustration-derived 576×480 RGBA atlas except one 96px ATTACK row2 col3: 125 native RGBA pixels at x48..63/y40..51 build a steel/brass gauntlet-to-sword-hilt bridge. The previous D402 red/gold shield, approved burgundy torn cape and remaining 29 pose tiles are pixel-identical to D402; D401 Ranger and Mage untouched. Loader falls back D406 → D402 → D401 → old-v2, with native test. This is narrow real pixel-source art retouch, **not** a repainted 75-frame pack or finished full art approval. [D406 QA](D406_C3_KNIGHT_GRIP_ART_QA.md).

## D402 — Knight attack shield continuity from in-game-scale F6 video (2026-11-06)

Added `hero_c3_d402/knight.webp.b64` (576×480, 6×5, 25 unique 96px illustrated frames), restoring Knight's sword-and-shield identity through all attack cels. Only attack row2 cols2–5 altered: shield mask is from D401 Knight's own WALK drawing. Ranger and Mage continue using `hero_c3_d401/`; D401 Knight is auto-backup for D402 data failure, then old v2. The Knight's torn burgundy cape remains unchanged; no other original costume changed. This is real alpha sprite editing, not an independent hand-pixel-painted 25-frame atlas. See [D402 QA](D402_C3_KNIGHT_SHIELD_QA.md).

## D401 — C3 weapon continuity polish after native 00-33-27 footage (2026-11-06)

Versioned currently staged `hero_c3_d401/{knight,ranger,mage}.webp.b64`, 576×480 25 distinct C3 visual frame images per class, source copied from D400 with **surgical Knight sword** corrections in attack row2 cols2/3 and restored original C3 **Ranger bow** in final attack col5. Mage D401 text asset is byte-for-byte the D400 image. No v2 recoloring and no replacement with decorative generated concept-board images; all earlier D400/D398 source assets remain for rollback. New GUT checks weapon silhouettes/visibility on exact pose cells. [D401 QA](D401_C3_WEAPON_CONTINUITY_QA.md). Full hand-painted source rework remains pending.

## D400 — versioned C3 alpha-art correction on player F6 video (2026-11-06)

New active hero source `assets/pixel/units/hero_c3_d400/{knight,ranger,mage}.webp.b64` (576×480, 6×5, 25 illustrated poses, 5 transparent spare tiles) corrects obvious detached fragments from initial D398 alpha extraction. Knight: floating torn-cape duplicates removed, C3 outfit preserved. Ranger: disconnected death scraps removed and final hood/head rejoined, *intact* olive cloak remains. Mage: stray violet fabrics removed in attacks/deaths, separate intentional spells preserved and *intact* violet clothing. Three original D398 files and generated storyboard retained as art provenance and rollback. Loader `C3_HERO_PILOT_DIR` points D400; no v2 recoloring. [D400 art QA](D400_C3_FRAME_ART_CLEANUP.md). Image-derived, not hand-pixel-authored, and still requires native motion acceptance.

## D398 — first LIVE C3 hero-animation art pilot (2026-11-05)

Three new image-derived `576×480` transparency-backed character animations (`assets/pixel/units/hero_c3_d398/{knight,ranger,mage}.webp.b64`) plus `source_storyboard.webp.b64` (composition for provenance, NOT a runtime atlas). Hero visual style: torn burgundy-cap knight, intact olive-cloak human Ranger, intact violet-robed male Mage. Pose grid 6x5, 25 visible frame drawings, 5 alpha-clear spare tiles. Generated illustration poses were manually isolated from a multi-pose board and downsampled: **not** 75 individually pixel-authored native cels. Active only via `C3_HERO_PILOT_ENABLED` in `scripts/battle/unit_animation_library.gd`, with auto-fallback to old v2. QA scene `res://scenes/dev/d398_c3_hero_animation_preview.tscn`, docs [D398 QA](D398_C3_HERO_ANIMATION_ROLLOUT.md). No claim of human F6 art quality pass yet.

## D360 — final art released and verified (2026-10-27)

D360 FINAL release verified: [PR #27](https://github.com/zampolit73/Misdeal/pull/27), squash main `6ee01f606d283e2f36823360ebc0178f134b4b34`, native [Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/40501281488) (import, GUT, D289/D315/D316, screenshots and evidence PASS; standalone RELEASE animation/battle matrix skipped). Exact approved final `firing_square_d360_approved_straight_arrows.webp` WebP 448×274 SHA256 `2d156da95541f8c31131581bb0a986384744c5b8fb1b49482aca745bd4cb6c72` / blob `0865337d3b76e8db5e744e4b4582b083d5eeeea3` present in main. User-approved third scene, revised to show bone archers shooting fallen skeletal bodies and straight shafts. D315 now guards 29 exact user-approved illustrations. No combat, DS3 or earlier art changed. Local gallery F6 + full A1P3 human F5 12 resolutions + XIII still pending. Planned art passes D356–D360 now complete.

## D360 — final corrected-arrow Firing Square art (2026-10-27, CI pending)

D360 «Расстрельная площадь»: user-approved FINAL third option, then corrected to show four skeletal archers firing at fallen skeletons and straight arrow shafts. Exact source `скелетный_рыцарь_в_огненном_дворе.png` (1536x1024, SHA256 `b32de7df8d9f9827221301ac977f5b900365e4551ba43490849f18c29d5908fc`). Runtime `assets/pixel/card_unification_v1/run/firing_square_d360_approved_straight_arrows.webp` (448x274, SHA256 `2d156da95541f8c31131581bb0a986384744c5b8fb1b49482aca745bd4cb6c72`, blob `0865337d3b76e8db5e744e4b4582b083d5eeeea3`). Only art override changed; the 4 archers plus sentinel stay mechanically identical. D315 now protects 29 selected illustrations. Native CI pending, not yet a release; next complete A1P3 F5 12+XIII human run and visual audit. See `docs/D360_NEW_CHAT_HANDOFF.md`.

## D359 — VERIFIED: «Последний звон» released to main (2026-10-27)

User-approved FINAL third D359 Last Bell illustration (two skeletal bellkeepers, central bronze bell, two skeletal sword raiders) was released in [PR #26](https://github.com/zampolit73/Misdeal/pull/26), squash merged `ee0982a98d022779f233f8572ba7f2f875feeb1b` after [real Godot 4.7.2 Actions run 40455007006](https://github.com/zampolit73/Misdeal/actions/runs/40455007006) **SUCCESS** (project import/GDScript, GUT, D289/D315/D316, real scene screenshots and artifact upload). Runtime 448×274 WebP `assets/pixel/card_unification_v1/run/last_bell_d359_approved_option3.webp` verified present on `main`, Git blob `801c513160358a23e9ecce101eee41c8a387f281`, SHA256 `d8ceeaf98209dc097ee8f291b44c81702091f5fb0b2bd54d16291766ed254bc1`. Exact original SHA256 `584ada89fe9f9c280ed6dd1ba0bb921ecda4d04f1f2f002271bc8bef3ef0c9ea`. D315 protects 28 individually selected paintings. No gameplay / DS3 / preceding art changed. Full RELEASE battle-animation matrix NOT run; A1P3 F5 human 12+XIII playtest remains outstanding. User: `git pull`, F6 `scenes/dev/d315_card_ds3_gallery.tscn`, check «ПОСЛЕДНИЙ ЗВОН». Next D360 `firing_square` options-first.

## D359 — Locked selected Last Bell art (2026-10-27)

**D359 — «Последний звон» approved image release candidate (2026-10-27).** User selected the third composition and approved its full-res refinement: two hooded skeletal bellkeepers above the central large bell, two skeletal sword raiders defending stone stairs, cold blue moonlit gothic tower and restrained burgundy cloth. Exact source `колокольня_четырех_костяных_стражей.png` 1536×1024 SHA256 `584ada89fe9f9c280ed6dd1ba0bb921ecda4d04f1f2f002271bc8bef3ef0c9ea`; runtime WebP 448×274 Q86 center crop (0,42)-(1536,981), SHA256 `d8ceeaf98209dc097ee8f291b44c81702091f5fb0b2bd54d16291766ed254bc1`, Git blob `801c513160358a23e9ecce101eee41c8a387f281`, file `assets/pixel/card_unification_v1/run/last_bell_d359_approved_option3.webp`. Only `CardUnificationV1.RUN_CARDS.last_bell` changes; `.tres` fallback remains intact. D315 adds exact SHA, decode, dimensions, live-pixel verification: 27 native approved WebPs plus D350 Base64 = **28 guarded arts**. Encounter four enemies / healing and tactical placements, prior arts and DS3 remain unchanged. CI must pass before PR merge. Next D360 «Расстрельная площадь» three art choices; A1P3 full local F5 12+XIII playtest remains outstanding.

## D358 — verified approved art on main (2026-10-27)

PR [#25](https://github.com/zampolit73/Misdeal/pull/25) squash-merged to main at `ac0a52180ed98a068334b5f4940d126f6eaff1b2` after [real Godot 4.7.2 Actions PASS](https://github.com/zampolit73/Misdeal/actions/runs/40451151255) (project import/GDScript, GUT, native smoke D289/D315/D316, GPU screenshot capture and evidence upload successful). Full authored RELEASE battle/animation matrix skipped; human A1P3 F5 12+XIII run still pending. Exact selected third `iron_wall` scene `assets/pixel/card_unification_v1/run/iron_wall_d358_approved_option3.webp` verified present in main: binary Git blob `b621374d1523ab8cef9040b94ca0cebfb90c023e`, 448×274 WebP, SHA256 `2d5ece6be4f3c4e4e695ea91899ce92aa6fd83f9d5b5ecd2a749ead91f2e3d99`. TWO armored skeleton guards with iron shields, ONE rear archer. D315 safeguards **27 approved images** (26 native WebP files and D350 encoded). No game mechanics, prior arts, or DS3 changed. Player: `git pull`, F6 `scenes/dev/d315_card_ds3_gallery.tscn`, inspect «ЖЕЛЕЗНАЯ СТЕНА». Next D359 `last_bell` and D360 `firing_square` (two remaining card art passes).

## D358 — approved third standalone Iron Wall artwork (2026-10-27; CI pending)

User approved the standalone final third "ЖЕЛЕЗНАЯ СТЕНА" artwork `скелетные_рыцари_в_крипте.png` (1536×1024, SHA256 `c29623adbe26853c81bd59191cbda467e33e6ca809bb52e3b9eda39a3bf39a71`): TWO imposing armored skeletal shield guards and ONE hooded skeletal archer behind in a vaulted ossuary. Exact game WebP `assets/pixel/card_unification_v1/run/iron_wall_d358_approved_option3.webp` 448×274 Q86 center-cropped from (0,42)–(1536,981), SHA256 `2d5ece6be4f3c4e4e695ea91899ce92aa6fd83f9d5b5ecd2a749ead91f2e3d99`, Git blob `b621374d1523ab8cef9040b94ca0cebfb90c023e`. Only CardUnificationV1.RUN_CARDS["iron_wall"] changed; original card Resource art fallback stays. D315 exact-image checks: 26 native WebPs + separate D350 encoded WebP = 27 approved illustrations (hash, size, WebP decode, live pixel equality). Combat composition, rewards, Godot DS3 and other art untouched. Native Godot 4.7.x CI pending; PR merge only after green GUT/D289/D315/D316 and screenshots. Next D359 `last_bell`, D360 `firing_square`; full A1P3 F5 12+XIII manual run still pending.

## D357 — VERIFIED live approved Ossuary Gate scene (2026-10-27)

D357 «Врата оссуария» exact user-approved THIRD image is live on main from [PR #24](https://github.com/zampolit73/Misdeal/pull/24), merge commit `578502b2a6a7d713de01837ca25c8ccae67b57a8`, native [Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/40398849776) (GUT, D289/D315/D316 and actual screenshots PASS). Live WebP `assets/pixel/card_unification_v1/run/ossuary_gate_d357_approved_option3.webp`, 448×274 SHA256 `24e7fec8df8ac4f4b4610eb4032b6066d1d50b1dcff89a17d10cb4959d339645` (Git blob `eda1cda2b6a3309f2afe38071054ee736360c3ce`), from selected original `неживой_дозор_у_лунных_врат.png` SHA256 `f4442f0261219f832521fc1657305c4ac91884eed6d0febec8ecd36aae3c48e1`. Four undead defenders: guard, bell keeper, archer, thrall. Total D315 protected paintings 26. No gameplay, DS3, prior art changes. User local: `git pull`, F6 `scenes/dev/d315_card_ds3_gallery.tscn` and inspect «ВРАТА ОССУАРИЯ». Next D358 «Железная стена», then «Последний звон», «Расстрельная площадь» (3 artistic passes remain); full manual A1P3 F5 12 cards + XIII still outstanding.

## D357 — approved option #3 Ossuary Gate painting (2026-10-27)

Locked original `неживой_дозор_у_лунных_врат.png` 1536×1024 SHA256 `f4442f0261219f832521fc1657305c4ac91884eed6d0febec8ecd36aae3c48e1`, generated AFTER choosing D357 option 3. Center armored skeletal guard with sword/shield; left skeletal bell keeper under large bronze bell; right skeletal archer; far-right bone thrall; bone-framed iron castle gate in background, cold slate night and muted burgundy flags. Runtime `assets/pixel/card_unification_v1/run/ossuary_gate_d357_approved_option3.webp`, crop (0,42)-(1536,981) to 448×274 WebP Q86, SHA256 `24e7fec8df8ac4f4b4610eb4032b6066d1d50b1dcff89a17d10cb4959d339645`, binary Git blob `eda1cda2b6a3309f2afe38071054ee736360c3ce`. RUN_CARDS override, native D315 26-approved-image guard. PR CI pending. Older empty-door triptych was REJECTED; do not substitute. Same four-enemy combat and DS3 preserved.

## D356 — VERIFIED approved Faceless Card art in main (2026-10-26)

D356 artwork user-selected FIFTH round-table composition shipped with [PR #23](https://github.com/zampolit73/Misdeal/pull/23), squash d9727dcc6ecf5b360f25cd926f2e6ee921842c16 and [Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40338354135). The file assets/pixel/card_unification_v1/run/faceless_card_d356_approved_option5.webp is present in main, binary Git blob 9bf6b31e3cd315ad1d27e1001adbb4770ab9bf36, 448x274, SHA256 7f811babefa69692614db472be8233ec70112551324e7774600b74bdc47f925c. Godot import, GUT, D289/D315/D316 and real screenshot capture/evidence passed. D315 protects 25 selected card illustrations. Choices, prices, DS3, balance and previous art unchanged. User git pull, F6 scenes/dev/d315_card_ds3_gallery.tscn, inspect 'КАРТА БЕЗ ЛИЦА'. D357 next: guard + bell ringer + archer + thrall at actual Ossuary Gate (reject old empty-gate triptych). Full Act1 12+XIII F5 human playtest is not yet done.

## D356 — approved fifth Faceless Card art lock (2026-10-26)

D356 «КАРТА БЕЗ ЛИЦА» approved option #5 ('готический_ритуал_с_чёрной_картой.png'): exactly one blank black card held over the ROUND Fate Spread Misdeal gaming table with red occult markings, brass rim, burgundy cloth, candles and gothic interior. Source 1536x1024 PNG SHA256 94e3f8d6d6471fd3e232b94be5c55b735043670aac3832138b34d532a23b64bb. Runtime res://assets/pixel/card_unification_v1/run/faceless_card_d356_approved_option5.webp = crop (0,42)-(1536,981), 448x274 WebP Q86, SHA256 7f811babefa69692614db472be8233ec70112551324e7774600b74bdc47f925c. Only CardUnificationV1.RUN_CARDS['faceless_card'] points to approved art; .tres fallback stays intact. Native D315 list has 24 native WebPs plus D350 separately, 25 exact approved illustration locks total. No event choices, costs, gameplay, balance, DS3 or previous illustrations changed. Native PR Godot CI and local F6 review pending. The old D357 three-door-only options were rejected as not depicting the actual encounter.

## D355 — VERIFIED live in main (2026-10-26)

[PR #22](https://github.com/zampolit73/Misdeal/pull/22) merged `0304f634`; [native CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40325370134). Selected THIRD Death Wager ossuary image `assets/pixel/card_unification_v1/run/death_wager_d355_approved_option3.webp` SHA256 `4ee5865a55d8dc0ebc35eb49b6572901dbeec24cf1878efbcf199a4add85ba7b` protected by D315 as 24th approved painting. No preceding locked art changed.

## D355 — Death Wager user-selected third standalone; release candidate (2026-10-26)

Final user-selected D355 standalone option #3 `стражи_проклятой_крипты.png`: five undead before sealed ossuary doors — an armored skeletal captain with heavy axe, two hooded skeletal archers on raised flanks, and two weaker skeletal fighters at front. Original 1604×981 PNG SHA256 `0e0283c8c94c6f9e708110b3968c7c8d341de3463d14b8122977488bc69a8472`. Exact resized 448×274 WebP quality 86 at `assets/pixel/card_unification_v1/run/death_wager_d355_approved_option3.webp`, SHA256 `4ee5865a55d8dc0ebc35eb49b6572901dbeec24cf1878efbcf199a4add85ba7b`. No crowns, bells, wizards or UI inside painting.

`CardUnificationV1.RUN_CARDS["death_wager"]` selects this approved art; prior Bone Patrol path in `.tres` stays as fallback. D315 native-file approved gallery list is extended to **24** entries and checks strict SHA256, WebP decoding, dimensions 448×274 and catalog pixel equality. No changes to the five-enemy encounter, elite rewards (gold/relic/extra upgrade), balance, DS3, or already approved art.

Native Godot 4.7.2 PR CI **PENDING**: require 48/48 GUT, D289 Table, D315 Gallery, D316 Card Surfaces and screenshot capture before merge. Local review after merge: `git pull`, F6 `scenes/dev/d315_card_ds3_gallery.tscn`, inspect «СТАВКА НА СМЕРТЬ». Full A1P3 F5 12+XIII manual run still pending. Next D356: new art options-first.

## D354 — VERIFIED live approved Grave Bell artwork on main (2026-10-26)

- [PR #21](https://github.com/zampolit73/Misdeal/pull/21) squash-merged `631e16a142b863e19e4be82a37aa284119c8470d` after [native Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40315124428) on head `0ba96e9da94995d6efa27a48aab5827a0c713314`: **48/48 GUT**, D289 Table, **D315 Gallery including exact user-approved 23rd `grave_bell` image**, D316 Card Surfaces and authentic 1280×720 Table/Gallery screenshot captures, evidence uploaded. Live WebP `assets/pixel/card_unification_v1/run/grave_bell_d354_approved_tower.webp` SHA256 `9eb40f8db8cb734a1283a90fc746d1b4d358f28ab27824394d803cb3a1c9cbef`. User-chosen standalone #2 (skeletal ringer pulling rope of giant cracked hanging bell); no change to Grave Bell fight/healing, DS3 or other locked paintings. User after `git pull`: F6 `scenes/dev/d315_card_ds3_gallery.tscn`, inspect «МОГИЛЬНЫЙ ЗВОН». Full A1P3 F5 I–XII+XIII manual player run still outstanding. Next D355 art options-first.

## D354 — approved SECOND Grave Bell tower, binary WebP (2026-10-26)

The user selected option #2 for D354 «МОГИЛЬНЫЙ ЗВОН» (overriding an earlier preference for #1), then explicitly approved the standalone `мрачный_звонарь_среди_руин_и_тумана.png` (1536×1024 PNG, SHA256 `0dfb72cdcc000e694e78d3d0f64ebbc7ee2dd4571466fc7c2e3de87f0275745d`). FINAL ART: burgundy hooded skeletal bell keeper pulling a rope beside a huge CRACKED bronze bell suspended from the shattered stone bell tower, fog and two lesser skeletons below. Preserve this exact standalone painting, NOT triptych, first option, or D353 Crypt Guard. Game export 448×274 WebP Q86 from original crop (0,42)–(1536,981) at `assets/pixel/card_unification_v1/run/grave_bell_d354_approved_tower.webp`, SHA256 `9eb40f8db8cb734a1283a90fc746d1b4d358f28ab27824394d803cb3a1c9cbef`. Only `CardUnificationV1.RUN_CARDS["grave_bell"]` changes. Original grave_bell.tres atlas fallback, actual Grave Bell combat encounter, healing values, DS3 and ALL previous approved art unchanged. Native D315 guards 23 approved images, checking the D354 exact SHA256, WebP decoding, size and CardArtCatalog pixels.

## D353 — LIVE on main; Crypt Guard variant two (2026-10-26)

- User-approved second composition is shipped by [PR #20](https://github.com/zampolit73/Misdeal/pull/20), [Godot CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40239294144). Exact binary WebP SHA256 `134f34e9dc515e258e210b8bda04258ac3581da8933714b5e0a312ec24b02740`, card catalog correct; 22 scene locks. Player F6 artistic review is separate. No prior asset, DS3 or encounter changes.

## D353 — Approved variant 2, Crypt Guard with two bone thralls (2026-10-26)

- Locked last standalone `a_dramatic_cinematic_high_detail_dark_fantasy_sc.png` 1536×1024 SHA256 `18ea3a8c2625c0ce99eab6618306cef3cb98af440e498b49c56fbb47ff45e0f5` (NOT prior 3-option collage). Heavy armored undead giant with axe front/center; two smaller skeleton thralls at left and right; dark crimson strips, cold slate crypt with warm torchlight. No baked text/UI.
- Runtime exact user-approved derivative: `assets/pixel/card_unification_v1/run/crypt_guard_d353_approved_option2.webp` 448×274 WebP Q86 crop y42..981 SHA256 `134f34e9dc515e258e210b8bda04258ac3581da8933714b5e0a312ec24b02740`. Live `RUN_CARDS["crypt_guard"]` override; previous `.tres` fallback untouched. D315 validates 22nd approved image SHA/decode/dimensions/catalog pixels. Gameplay and DS3 remain unchanged.
- Real native Godot CI and local F6 signoff are separate release gates; A1P3 full manual F5 12+XIII still open.

## D352 — VERIFIED live on main (2026-10-26)

- [PR #19](https://github.com/zampolit73/Misdeal/pull/19) shipped exact approved hooded, uncrowned Wizard Tithe illustration; [Godot CI](https://github.com/zampolit73/Misdeal/actions/runs/40237209321) passed all 48 GUT tests and D289/D315/D316. The original crownless image is protected by SHA/decoded pixels. No previously approved assets changed.

## D352 — LIVE candidate: approved hooded Wizard Tithe ritual, NO crown (2026-10-26)

- Final selected and approved image: `мрачный_ритуал_под_готическими_сводами.png` 1536×1024 PNG SHA256 `6f35ec7ccf215085d75aec08e5481e8a1ba7fe88df8ae3a2878797460c7adca6`: cloaked wizard with hood **without a crown**, hands apart behind blood chalice, gold coins, sealed contract; ruined gothic hall, burgundy banners and candlelight. Replaces only `wizard_tithe` card art, NOT the former crowned version.
- Game binary `assets/pixel/card_unification_v1/run/wizard_tithe_d352_approved_hooded_ritual.webp`, 448×274 WebP (full-width crop y42…981, Q86) SHA256 `3a7e29e7c519f2b3411afa552b725f51731cd08909f83912172c718c6affa746`. Native D315 image/pixel guard will cover the 21st accepted painting. Original `.tres`, event balance, DS3 and other art are unchanged; native CI pending.

## D351 — Bone Tax first portcullis guard (2026-10-26)

- **Approval:** first independently rendered bone tollkeeper; final standalone `скелет_страж_у_ворот_замка.png` 1536×1024 SHA256 `babeb15689f4b2a3c9d658f5eaec8440ac44e191b4f9c6e04878eb8b53ab65bf`. An armored skeletal gatekeeper with extended empty hand and poleaxe, a small shallow metal coin plate at lower left, iron castle portcullis, two torch sconces, burgundy tabard, slate blue castle ruins in distance. No UI/text. **Not** a dice scene, skeletal window clerk, or crosswise blocking halberd variant.
- **Live image:** `assets/pixel/card_unification_v1/run/bone_tax_d351_approved_gatekeeper.webp`, 448×274 binary WebP Q86 from (0,42)-(1536,981), SHA256 `d1ec73bfe982eaaac6abddf4b22c6bda3e778a09520df26dbc9235a08cbc8639`. `CardUnificationV1.RUN_CARDS["bone_tax"]` replaces atlas fallback, D315 exact SHA/decode/dimensions/catalog equality protects it. Mechanics/DS3/earlier paintings unchanged; Godot CI and user F6 acceptance are separate.

## D350 — Debtor Bones selected option #3: skeletal hand, three bone dice (2026-10-26)

D350 user selected **option 3** in the four-option follow-up board («кости/три броска»), then explicitly approved its SINGLE standalone generated illustration `кости_судьбы_в_замке_мертвых.png` with «отлично внедряй». Exact source: 1536×1024 PNG SHA256 `abf7c86352afa5c294b573a171b34ca0b567518f5a8a0d1a23239fdadb1f5cd1`. Visual LOCK: an oversized skeletal hand reaching from a dark burgundy sleeve to three decorative bone dice on a worn oak tabletop; a few bronze coins left, simple candle and sealed book right, distant blue-gray castle through an arch. No legible UI text or card border. Preserve this final close-up, NOT the earlier person-at-ledger image nor any Broken Crown repeat.

448×274 game derivative: full width center crop (0,42)–(1536,981), WebP Q86 source bytes SHA256 `8b08781cb21c56bbef50b01b3fda0d0de02248f0ecd22256d5761a31c3be8113`, Git blob content available as UTF-8 Base64 at `assets/pixel/card_unification_v1/run/debtor_bones_d350_approved_bone_dice.webp.b64`. The decoded bytes are the *exact original exported WebP*, packaged this way because the GitHub contents uploader accepts UTF-8 files; no manual transfer needed. The image is decoded at runtime by `CardUnificationV1.get_run_texture("debtor_bones")`, and native D315 guards true decoded SHA256, WebP 448×274 and live CardArtCatalog exact pixel equality. Original `resources/cards/debtor_bones.tres`, chance/rewards/event consequences, DS3 layout and previously locked arts unchanged.

A1P3 full manually played F5 12+XIII first-act run remains pending. User after release: `git pull`, F6 `scenes/dev/d315_card_ds3_gallery.tscn`, inspect «КОСТИ ДОЛЖНИКА». Next D351: select another card with unapproved placeholder and show 2–3 new actual art options before implementation.

## D349 — LIVE Broken Crown third «Цена короны» (2026-10-25)

- User selected option #3 and accepted standalone `разбитая_корона_в_руинах_трона.png` (1536×1024, SHA256 `8c02a841513c21637754fda0acdba2035602f8ad73b559c6fc81886fa1dee095`): fractured golden crown with red stones over dark burgundy cloth; damaged helmet/sword on right, two candles on left, cold gothic ruins beyond. No UI/text.
- Runtime `assets/pixel/card_unification_v1/run/broken_crown_d349_approved_last_relic.webp`, WebP 448×274 Q86, crop (0,42)-(1536,981), SHA256 `f6a7a41f5af91ea0fef62df4526dc64cfc457dd84cfc5d74beac30d378af164c`. `RUN_CARDS["broken_crown"]` overrides original gallery/atlas; D315 18-art authenticity SHA/decode/dimensions/catalog equality. Earlier approved art and card mechanics remain untouched.

## D348 — LIVE Curse Forge original half-skeletal smith (2026-10-25)

- Approved **user-reposted image.png** (not subsequent re-render), source 1536×1024 SHA256 `6a806375c96420519b161a331e5d91f88cd0d901e4b0e74294f8a3be7a3746b9`. Foreground half-human half-skeleton blacksmith with forge left, glowing sword on anvil, cold castle at right.
- assets/pixel/card_unification_v1/run/curse_forge_d348_approved_half_skeletal_smith.webp, 448×274 WebP Q86 crop y42–981, SHA256 `e49331f0cd7ce658a4390c2f9c1c95e04717c0435b70d9160cb1662812b90b24`. CardUnificationV1.RUN_CARDS["curse_forge"] takes priority over old event fallback. D315 exact hash/decode/size/catalog equality, game rules and previous art untouched.

## D347 — LIVE Last Camp third «Последний свидетель» (2026-10-25)

- **Exact user approval:** option 3 from proposed triptych followed by standalone clean painting `одинокий_ветеран_у_костра_у_замка.png` (1608×978). Living elder castle defender beside one small orange fire; aged crimson standard, shields and two helmets, one lantern, cold blue fortress beyond. No UI/text baked in. Distinct from `ash_rest`.
- **Game asset:** `assets/pixel/card_unification_v1/run/last_camp_d347_approved_last_witness.webp`, 448×274 WebP Q86 from original crop (4,0)-(1604,978), SHA256 `8a0be7170685a0db870c8f6bbaaf64675efed21413e4e3ec3950eed0a8f16243`. Live `CardUnificationV1.RUN_CARDS["last_camp"]`; original `event/last_camp.webp` fallback retained. Native D315 hash/decode/dimensions/catalog-pixel guard. No changes to event behavior, `last_camp.tres` or previous approved compositions.

## D346 — LIVE Rattling Bridge last image: one continuous fortress wall (2026-10-25)

- **Exact source approved:** `a_dark_atmospheric_high_detail_gothic_fantasy_sc.png` 1608×978 RGB, SHA256 `5caa7ed39672acffed934106b16a11c4cf6f7095196672f65fe1569cf4b1d719`. Third scene evolved from shattered foreground bridge to castle with contiguous left/center curtain wall. Do not restore a distant second bridge or extra castle exit; foreground broken bridge with skulls, chains, red banners, torches, deep chasm and mist remains.
- **Runtime:** `assets/pixel/card_unification_v1/run/rattling_bridge_d346_approved_continuous_castle.webp`, 448×274 Q86, crop (4,0)-(1603,978), SHA256 `bbc2fe880a837f022ec01e1473380c2dae98e11de3a6062dfd205030d18e491c`. Live `RUN_CARDS["rattling_bridge"]`, D315 original SHA + decodability/dimensions/catalog validation. Game event mechanics and previous images unchanged.

## D345 — Chained Prisoner SECOND «Старый знакомый», user-approved refined render (2026-10-23)

- **Approved original:** `a_cinematic_dark_medieval_dungeon_interior_scene.png` 1608×978 RGB (the final generated post-selection image), approved via «утверждаем и внедряем». Living man behind iron bars with old lion crest, chains, direct gaze, cold window upper left, single torch and old banner. Real scene, no title/UI/text embedded.
- **Live game asset:** `assets/pixel/card_unification_v1/run/chained_prisoner_d345_approved_old_acquaintance.webp` WebP 448×274 Q86, source crop (4,0)–(1603,978), SHA256 `ae8141e234c7a791fd9f2eb5780198cdf33eda3977177a1d4c302dfb2c4ef64a`. `RUN_CARDS["chained_prisoner"]` overrides legacy `event/chained_prisoner.webp`, exact D315 SHA/decode/dimensions/catalog equality prevents silent fallback.
- **Not approved:** other two earlier D345 prisoner options or the mistaken Candle Seller repeats.

## D344R2 — LIVE Candle Seller, last approved occult ritual revision (2026-10-23)

- **Source (LATEST):** `оккультный_ритуал_при_свечах.png`, 1536×1024, user approved after image-to-image revision of posted cabinet/candles screenshot. LEFT merchant in hood, outstretched hand; FRONT three compact dripping ivory, red and dusty-indigo candles lit amber above deep-red fabric; RIGHT wooden Gothic cabinet with vials, books, brass instruments and a skull. This is **not** the first D344 accepted thin-taper art and not the subsequent erroneous D345 prisoner generator output.
- **Runtime:** `assets/pixel/card_unification_v1/run/candle_seller_d344_rev2_approved_occult_ritual.webp`, 448×274 WebP Q86 center vertical crop (0,42)–(1536,981), SHA256 `75ce3cef0f956666089ff9423c8b9ec16b7e6738e22f728a89f240de45a396ec`, active `RUN_CARDS["candle_seller"]`, D315 strict hash + real catalog checks. Old D344 live WebP retained but superseded.

## D344 — Approved Candle Seller thin taper candles, new Gothic cabinet (2026-10-23)

- **Exact approved original:** `тайный_ритуал_в_свете_свечей.png` 1536×1024 RGB, source `file_000000005e748246bfbc4621fe0bc667` (user said «утверждаю это вариант»). Candle merchant in shaded hood on left, three thin ivory/red/blue-gray candles with predominantly amber flames on red cloth, one hand extended, dark carved Gothic cabinet of stocked candles right, no outside horizon. This is the final cabinet replacement after user picked third slim-candle concept.
- **Live:** `assets/pixel/card_unification_v1/run/candle_seller_d344_approved_slim_candles_new_cabinet.webp` 448×274 WebP Q86 from vertical (0,42)-(1536,981) crop, SHA256 `20f4c492dfb1068d2474741eabf790efda45347dc6d582c4954f0136fb3a630b`. `RUN_CARDS["candle_seller"]` and exact-image D315 hash/decode/dimensions/catalog check. No changes to `resources/cards/candle_seller.tres` or previous approved assets.

## D343 — Approved Lost Purse, dead head outside frame (2026-10-22)

- **Source chosen:** `закатная_добыча_на_кладбище.png`, 1536×1024 RGB, `file_00000000aed08246a94af27a36d8b769` (the user reposted and approved this identical illustration at `file_00000000f2a08246ac84200514e0813a`). HEAD OUT OF FRAME on lying dead body behind, close foreground rotted fingers draped from leather pouch with gold coins and one small medallion; red-orange cemetery sunset. No UI baked in.
- **Runtime:** `assets/pixel/card_unification_v1/run/lost_purse_d343_approved_headless_corpse.webp`, 448×274 from vertical crop (0,42)-(1536,981), quality 86, SHA256 `59337fc8570cbfdb34fd23f522b9714e7aa8d5f9cfdbbcf0123f4743e1dcbc97`; `RUN_CARDS["lost_purse"]` and native D315 SHA/decode/dimensions/catalog-pixel checks. Prior resources unchanged.
- **Avoid wrong variants:** `золотая_добыча_на_закате_мертвецов.png`, `золотая_добыча_среди_могил.png`, other earlier D343 drafts.

## D342 — Approved Ash Rest camp with cleaned distant horizon (2026-10-22)

- **Approved:** `wide_cinematic_fantasy_dark_medieval_landscape_sce.png` (1536×1024, file `file_0000000017d08246b3f51d01a0b20241`) — final image after removing **marked distant ruined towers/arches** from the right-side landscape; **not** the unedited user red markup preview or any initial D342 camp option.
- Image: foreground campfire with sword/backpack against OLD STONE WALL left, two empty bedrolls, kettle and mugs, delicate smoke; open hazy woods and winding sunlit lake, muted amber/cold blue dusk to right. The remaining close wall ruins are intentional.
- **Live runtime:** `assets/pixel/card_unification_v1/run/ash_rest_d342_approved_clean_horizon.webp`, WebP Q86 448×274 cropped from (0,35)-(1536,974), SHA256 `d09b1dcaf027b9eb06f9d9affb8d5ec163340cb5c5fc89e3627d1ff4bd735f7b`, `RUN_CARDS["ash_rest"]`. Native D315 SHA/decode/dimensions/catalog equality. Other approved images and DS3 D328 unchanged.

## D341 — Approved Gravedigger Shop cleaned final scene (2026-10-22)

- **Source:** `мрачный_торговец_на_кладбищенской_заставе.png`, 1619×971, `file_0000000054dc822fa7cb5f1e9c664c4b`. Last cleaned illustration, explicitly approved after user requested preserving warm/sunset cool/slate palette, slightly reducing AI landscape noise. **Living hooded white-bearded man** at crimson-stall selling medallion/scrolls under single lantern, graveyard and remote castle.
- **Runtime:** `assets/pixel/card_unification_v1/run/gravedigger_shop_d341_approved_cleansed_scene.webp` 448×274 WebP Q86, sides trimmed 15px/16px (crop (15,0)-(1603,971)), Lanczos. SHA-256 `94350b57bb999906664680a3b7cc7709b91b58817e07107b0636952de68b66b0`. Live `RUN_CARDS["gravedigger_shop"]`, legacy `run/gravedigger_shop.webp` kept. D315 exact binary/decode/dimensions/catalog pixel contract.
- **Excluded:** previous denser or skeletal stall versions, earlier D341 candidate renderings, future style changes without user permission.

## D340 — Approved Whispering Well #1 full painting (2026-10-22)

- **Exact chosen original:** `призрачное_лицо_в_старом_колодце.png` 1604×981 (file `file_00000000cb28824699f21a53bbd69375`); FIRST of last finished three-image set, no skeletons. Round ancient stone well under cloudy night in courtyard, face beneath ripples, bucket/rope at lower left, single warm lantern left background. The well fills the image.
- **Live WebP:** `assets/pixel/card_unification_v1/run/whispering_well_d340_approved_option1.webp`, 448×274 full-frame (uncropped) from original, quality 86, SHA256 `a6ee36b5c25c5fdc59937085921ed102cfcd8fa2d7be3e8e84b5ba36dfd64d8e`. `RUN_CARDS["whispering_well"]` mapped to it, legacy `run/whispering_well.webp` retained for rollback. D315 protects SHA and pixel rendering.
- **Do not substitute:** rough D340 sketch triptych, the two different finished `призрачное_отражение_в_старом_колодце.png` candidates, or repeated D339 skeletal crossfire scenes.

## D339 — Approved Grave Crossfire card artwork #3 (2026-10-22)

- **User selection:** third of last three new «Могильный перекрёсток» images, original `перекрёсток_костяных_стрелков_в_тумане.png` 1604×981, file ID `file_0000000016e08246bbd9378f0d47fd23`; two opposing hooded skeletal bowmen on left and right flank a single shield-and-sword guard on a misty cemetery crossroads.
- **Runtime:** `assets/pixel/card_unification_v1/run/grave_crossfire_d339_approved_option3.webp` native 448×274 WebP Q86, scaled from **entire original** (no crop); SHA256 `d5c98787d6240aa84a0a6a19bcb18d34c0ab5f3a30ce7c7e3b94eb764fe2576b`. Exact `CardUnificationV1.RUN_CARDS["grave_crossfire"]` override and native D315 SHA/decode/catalog check; legacy `run/grave_crossfire.webp` preserved for fallback.
- **Frozen:** other approved illustrations D319–D338, Card DS3 D328, original encounter compositions.

## D338 — Approved Bone Swarm swarm-in-swamp option 2 (2026-10-22)

- **Selected source:** second image of final side-by-side two output images; `скелетный_рейд_в_туманном_болоте.png`, 1536×1024, file ID `file_000000001a848246bde220ade4d36923` (user explicit «2 вариант утверждаем»). Four skeletal melee raiders in shallow foggy swamp, ragged cloaks and varied melee weapons; grounded orange lanterns and pale blue fog. Distinct from earlier castle charge cards.
- **Runtime:** `assets/pixel/card_unification_v1/run/bone_swarm_d338_approved_option2.webp` 448×274 WebP Q84 from source top-aligned crop (0,0)-(1536,939), preserving all four and raised weapons. SHA-256 `6100162c8d1cab6e1a9d7131c0f856180fff3f36008e45c16755ab191eeb8592`. Live `CardUnificationV1.RUN_CARDS["bone_swarm"]`; previous `run/bone_swarm.webp` unmodified.
- **Protection:** D315 native smoke hash + decodability + exact catalog pixel equivalence. Scene changes only after user asks; Card DS3 D328 and authored fight untouched.

## D337 — Approved Gallows Volley option 1 (2026-10-22)

- **Approved**: first of three shown «ЗАЛП С ВИСЕЛИЦЫ» concepts (wide **top** scene). Source `/mnt/data/gallows_volley_option_1.png`, 1535×473 RGB, file ID `file_00000000e9388246b9c97ecfcda8ec39`. Two skeleton archers flanking one shield warrior by wooden gallows; original panorama also shows the castle and torch-lit walls. **No newly-generated replacement art allowed without request**.
- **Shipped native art**: `assets/pixel/card_unification_v1/run/gallows_volley_d337_approved_option1.webp` 448×274, WebP Q85 from focus crop original (x320 to x1093, entire height). SHA256: `b273fce130e5ed7425bafff525972e1959f65387765f7fa26da4a6822b48550e`. This necessary DS3 fitting crop cuts distant side architecture; all three skeletons, bows, shield and gallows retained.
- **Actual runtime mapping**: `CardUnificationV1.RUN_CARDS["gallows_volley"]`. Previous `run/gallows_volley.webp` untouched for rollback; D315 native texture and SHA assertions. No Card DS3 nor encounter changes.

## D336 — Graveyard Ambush, approved image 1 (2026-10-22)

- **Selection:** first of THREE original “ЗАСАДА НА КЛАДБИЩЕ” scenes shown in chat, then explicitly reattached by the user as exact image. Original `/mnt/data/image.png` (`file_00000000741082469e2501e8e688e34a`), 1604×981 RGBA.
- Distinctive scene: two foreground skeletal sword/shield fighters leap from among grave markers, bone archer standing on stone tomb at right draws bow, large moon behind, dark tree left, cinematic medium pixel detail, blue-gray and quiet amber.
- **Active** `assets/pixel/card_unification_v1/run/graveyard_ambush_d336_approved_option1.webp` 448×274, original-source downscale WebP quality 82, SHA-256 `834248781820752530662925c47569dd36ae67c0fdff115db0a9822f6b558ea3`. `CardUnificationV1.RUN_CARDS["graveyard_ambush"]` exact override, former `run/graveyard_ambush.webp` retained, D315 smoke protects approved pixels.
- **Not approved:** subsequent three art suggestions/renderings depicting four rushing swordsmen with no archer, and any later remakes. No further D168 choice needed for this card.

## D335 — Approved Bone Ritual card art (2026-10-22)

- **Approved third** of latest pixelated horizontal options (NOT earlier vertical/dense concepts): `file_000000008e1c82468d5abc5d04c95cfa`, source `лунный_ритуал_некроманта_в_руинах.png` 1604×981.
- Scene: bone priest standing with staff and raised hand, three kneeling skeletons, single brazier on left, ruined courtyard, distant moonlit castle right. One story, fewer details, readable at small size; no baked DS3 frame/text.
- **Shipped game WebP**: `assets/pixel/card_unification_v1/run/bone_ritual_d335_approved_option3.webp` (448×274), from full-size original, NOT upscaled thumbnail; SHA-256 `2ba5743f2a49a961e6fa05e663fafe7359838c1c9b53e608fb63bf7eea04ac93`, plus `CardUnificationV1.RUN_CARDS["bone_ritual"]`. D315 native integrity contract updated; Godot result must be checked separately.

## D334 — Card art handoff audit: approved vs pending (2026-10-21)

- Confirmed runtime mapped in `CardUnificationV1.RUN_CARDS`: `blood_ledger` (bone scribe, D331), `bone_crush` (gate breach option 2, D331), `bone_patrol` (final cleaned valley/watchtower scene, D333), plus `black_altar` (option 3, D319). Native D315/D316 CI green [run 39662338488](https://github.com/zampolit73/Misdeal/actions/runs/39662338488).
- `bone_ritual` has **NO approved new art** or new override. Original `resources/cards/bone_ritual.tres` still references `assets/pixel/ui/combat_expansion_v1/cards/bone_ritual_card.webp`. Only conceptual directions defined, not accepted. Prior D333 claim a specific ritual triptych was shown is unverified; do not present the old Bone Patrol triptych as ritual options. Next step physically render and display ritual variants.
- D331/D333 high-res originals exist in previous chat files, but current real GitHub runtime images were transported via authorized ~200px Canva-preview URLs upscaled to 448×274. Fidelity-only replacement is separate and must match exact approved scenes; no arbitrary substitutions.
- Full latest current state and next-chat brief: `docs/D334_NEW_CHAT_HANDOFF.md`.

## D333 — Bone Patrol (Костяной дозор): approved and live (2026-10-21)

- Original final source: `file_0000000084148246b7d6f138f8600dee`, `a_dramatic_dark_fantasy_night_scene_a_cinematic.png`, 1604×981, scene with redundant middle fortifications removed per user red-outline feedback.
- Runtime file: `assets/pixel/card_unification_v1/run/bone_patrol_d333_approved_tower.webp` (448×274) and `CardUnificationV1.RUN_CARDS["bone_patrol"]`. Real source-of-truth GitHub Actions successful [D333 run 39662185041](https://github.com/zampolit73/Misdeal/actions/runs/39662185041).
- Caveat: runtime export is 200px Canva preview scaled to 448px; high-quality original exists for future fidelity-only replacement. Do not substitute different art.
- [D315/D316 PASS](https://github.com/zampolit73/Misdeal/actions/runs/39662338488) verifies gallery/card surfaces, selected WebP pixel mapping. Next `bone_ritual` three-image option sheet `file_000000002c888246b968180b5e2f339c`, user selection PENDING.

## D331 — Card image registry: 2 selected scenes LIVE (2026-10-21)

- `bone_crush` — `assets/pixel/card_unification_v1/run/bone_crush_d331_approved_option2.webp` (**448×274**). User-selected **middle "Прорыв ворот"** concept: lead armored skeleton shatters gate, undead behind. Runtime override in `CardUnificationV1.RUN_CARDS`, original fallback remains untouched. From authorized 199×122 CDN image scaled to 448×274; high-quality original selection available in conversation source `file_00000000e41c82468809214f2612a364` and original local WebP crop `d330_bone_crush_option2.webp`.
- `blood_ledger` — `assets/pixel/card_unification_v1/run/blood_ledger_d331_approved_scribe.webp` (**448×274**). User-approved skeleton scribe at bloodstained grimoire; runtime override as above. CDN source 200×133 upscaled after corresponding crop; original source `file_00000000a30c824683e1cace3f690672` and `d329_blood_ledger_scribe.webp`.
- GitHub Actions [D331 successful](https://github.com/zampolit73/Misdeal/actions/runs/39657041960). Preview-source upscaling should be upgraded when exact user-approved WebPs can be transferred in full resolution; selection itself is FINAL. D328 DS3 unchanged. No F6 visual acceptance after this binary export yet.

## D330 — Selections archived from chat for future shipping

- `bone_crush`: user selected variant 2 **“Прорыв ворот”**, middle panel of rendered triptych `a_wide_cinematic_triptych_fantasy_illustration_in.png` (conversation image file id `file_00000000e41c82468809214f2612a364`, 2048×768). Local cropped export 448×274 `d330_bone_crush_option2.webp`. Visual: skeleton bursts through splintering wooden gate with backup skeletons against blue moonlit castle. Source/master metadata preserved in `docs/HANDOFF.md`. **Asset not yet published to GitHub**.
- `blood_ledger`: user approved final authored skeleton scribe artwork `a_dark_cinematic_gothic_fantasy_interior_scene_in.png` (conversation file id `file_00000000a30c824683e1cace3f690672`). Local crop 448×274 `d329_blood_ledger_scribe.webp`. **Asset not yet published to GitHub**.
- D328 live physical card UI remains frozen. Both mappings in `scripts/ui/card_unification_v1.gd` intentionally unchanged pending real binaries.

## D319 — User-selected Black Altar card illustration option 3 (2026-10-21)

- `assets/pixel/card_unification_v1/run/black_altar_d319_option3.webp`: real approved third/bottom Black Altar temple-scene crop, 448×274 RGB WebP, 7,648 bytes, SHA256 `3e873813db79ba9f67df9de00be07e80e177ad1f6429af36d6592f13ac6bde0e`. Crop of original generated triptych source (1604×981), center of bottom panel: (510,650)-(1057,981), Lanczos downsample; no baked UI text. Unique `black_altar` card override in `scripts/ui/card_unification_v1.gd`; gallery and runtime Table use `CardArtCatalog` as before, independently from unmodified event background. Preserve legacy source as rollback.
- D319 supplemental UI: remove gallery native tooltip overlay and render real Table-style dark-card title in readable bone/ivory; no art changes to other cards. Real F6 screenshot after D319 is pending; scene skin remains DS3.

## D311 — Selected THIRD Wizard objective art (2026-10-21)

- `assets/pixel/ui/battle_ds3_d311/wizard_variant3_isolated.png`: transparent, text-free original-reference-derived material module: medallion with hooded Wizard portrait, horizontal blackwood inset wells, gold/brass framing and hanging crimson cloth. Derived from **third user-selected** Battle UI concept; 347×185 source crop preserved in isolation.
- `assets/pixel/ui/battle_ds3_d311/wizard_variant3_game.webp`: 286×153 transparent optimized raster; actual native Godot draw rect is fixed at 258×138 with `battle_wizard_plaque_canvas.gd`, to match 1280×720 interface scale.
- Text headings and rule/bonus/fail descriptions are **real GDScript-derived Godot Labels**. No static Russian labels baked into the art. Active in `battle_ds3_pass.gd`. Old D307 art preserved in repo for historical rollback, no longer selected.
- Selected **art direction approved**, real native UI screenshot/visual signoff still open. See `docs/D311_WIZARD_VARIANT3.md`.

## D307 — Optional Wizard objective Gothic module, visual QA pending (2026-10-20)

- `assets/pixel/ui/battle_ds3_d307/wizard_condition_game.webp`: 756×472, source-derived transparent illustrated panel with separate header/body wells, used by live optional `SideObjectivePanel` only when imported.
- `assets/pixel/ui/battle_ds3_d307/wizard_condition_source.webp`: 1586×992, high-resolution master illustration.
- `scripts/battle/battle_ds3_pass.gd` creates the image as mouse-ignoring child of the original Panel; visible text remains real Godot labels sourced from the original full rule text (success, failure and bonus). D306 D303 stage unchanged if texture unavailable.
- **Candidate art, not yet visually accepted in actual Godot.** No engraved text, fake reward or baked values.

## D300 — High-quality source-pixel Battle ornament pack (2026-10-20)

`assets/pixel/ui/battle_ds3_d300/reference_fragments_hq.webp.pack.b64` is the D300 production source for four independent non-UI alpha-matted WebPs cut from the same user-selected *second rich Gothic Battle reference* (NOT an image of fake cards/units/buttons). Encoded base64 char count **31,348**, decoded bytes **23,510**, FNV1a32 of encoded text **`1a64608f`**. Slices: `banner` 0:7454 (111×189), `medallion` 7454:5408 (88×113), `candles` 12862:4704 (57×172), `wax_ribbon` 17566:5944 (84×178). Renderer/decoder: `scripts/ui/battle_reference_fragments.gd`. At native 1280×720 these assets are now *downscaled or near-native*, not stretched up from previous 44–74px thumbnails. Old D299 art pack remains in Git for rollback. No other artwork or mechanics changed. D300 Godot UI screenshot acceptance pending.

## D299 — Approved-reference extracted Battle UI painted fragments

Art source: the user's latest accepted second Gothic `Могильный перекрёсток` 1672×941 painted concept. `assets/pixel/ui/battle_ds3_d299/reference_fragments.webp.pack.b64` holds **four separately alpha-matted exact reference-pixel WebP crops**: `banner` 74×127, `medallion` 74×96, `candles` 44×135, `wax_ribbon` 64×135. Pack raw bytes =10,084, encoded length 13,448 characters; stored FNV1a `a440ed74`. Runtime decode via `battle_reference_fragments.gd`; real scene overlays in `battle_ds3_pass.gd`. These are **decor only**: no fixed UI text, health, units or painted control states. Previously authored D298 SVG counterparts remain as rollback source; do not draw them simultaneously. [Full sizes, slices and acceptance gate](D299_REFERENCE_ART_IMPLEMENTATION.md). Native 4.7.2 and user screenshot pending.

## D298 — Editable Battle DS3 reference-inspired ornamental art (2026-10-20)

Selected user visual direction = **second restrained Gothic Battle HUD reference** (first ornament-heavy concept is not approved). Runtime now imports **six new manually authored SVG assets**, not a screenshot pasted over the battle:
- `assets/pixel/ui/battle_ds3_d298/battle_banner.svg` — 92×155, transparent textile/bronze banner at upper-left header.
- `assets/pixel/ui/battle_ds3_d298/battle_progress_seal.svg` — 78×99 bronze progress compass with short red ribbons, rendered off the left edge of actual RunHudPanel.
- `assets/pixel/ui/battle_ds3_d298/battle_filigree.svg` — 72×41 gilded finial reused twice on command board.
- `assets/pixel/ui/battle_ds3_d298/battle_fight_ribbon.svg` — 89×131 separate crimson silk hanging beside real Fight.
- `assets/pixel/ui/battle_ds3_d298/battle_command_plate.svg` — 692×134 empty engraved bronze-and-wood Command backdrop under TRUE 3–5 tactical Buttons and live description.
- `assets/pixel/ui/battle_ds3_d298/battle_fight_plate.svg` — 294×134 blank crimson-and-brass Fight holder under the TRUE Fight/Continue and target preview.

These asset drawings contain no Cyrillic, hero/enemy actors, card numbers, fake stats, baked selectable commands or fake Click targets. Source SVGs are still editable. `scripts/battle/battle_ds3_pass.gd` imports them with `TextureRect` and `mouse_filter=IGNORE`, retaining approved D287 gilt fragments for existing residual trim. **Not a literal pixel extraction or proof of fidelity**; user-local 1280×720 artistic QA and native 4.7.2 import/test are still required. Keep other arena and UI source assets intact.

## D287 — Isolated painted approved dossier decoration

The user approved the enriched squad-dossier variant 3 source art. Cropped *only source decoration*, cleaned mattes to transparent and committed **three native, small lossless WebP** pieces (not a whole composite mock with printed gameplay UI):
- `assets/pixel/ui/squad_dossier_d287/gilt_corner.webp` — 53×53 real gold filigree corner (2,528 bytes);
- `assets/pixel/ui/squad_dossier_d287/ruby_crest.webp` — 103×103 red-gold heraldic crest (13,418 bytes);
- `assets/pixel/ui/squad_dossier_d287/carved_knight_relief.webp` — 138×91 faint cathedral stone bas-relief (20,896 bytes).

Actual runtime visual layering: `scripts/ui/squad_dossier_v3.gd`. All source hero character art remains `assets/pixel/class_select/v7/`, no stat numbers/relic titles or progress icons are in these three files. D287 base native CI PASS ([run 39390179653](https://github.com/zampolit73/Misdeal/actions/runs/39390179653)). Local user screenshot is the remaining visual gate.

## D283 — Approved active battle arena art: ritual + execution courtyard

**Both production backgrounds live** in `assets/pixel/battle/arenas/approved_d283/` as native 1280×720 WebP, sourced from precisely approved PNGs (not re-generated): `bone_ritual.webp` = moonlit ruined cathedral/sparse bone altar, `firing_square.webp` = first approved walled execution courtyard. SHA256/size/image sourcing: [D283 manifest](D283_APPROVED_ARENA_REPLACEMENT.md). Old `arena_redraw_v1` remains for rollback; other 14 existing arenas unchanged. Native Godot runtime and artistic screenshot QA not yet confirmed.

## D255 — User-approved visual direction for all three missing #38 enemies; 75-cel QA pack staged, ART GATE OPEN

## D281 — Native 1280×720 pure background for ClassSelect

**Correct production asset**: `assets/pixel/class_select/d281_clean_table_hd.webp` (1280×720, 168,948 bytes, SHA256 `7464edde5990b53a6d1ec8d1646e96080c9944be0a4a79e04bdba6689d5f28e1`). High-quality export from previously generated 1672×941 clean wizard/table master, NOT upscale of previously damaged 640x360 art. ClassSelect loads it with `scripts/ui/runtime_webp_texture.gd`. Legacy `d280_clean_table_01..04.webp.b64` and `class_select_clean_backdrop.gd` deleted. Existing logo keyed with `shaders/class_select_logo_key.gdshader` on this scene. Native Godot test PASS; user visual re-review OPEN.

---


## D266 — Court three original 25-pose QA animation sources, visual art acceptance OPEN

`assets/pixel/units/court_of_the_mute_qa/{mute_magistrate,ash_scrivener,bone_bailiff}_d266_qa.webp.b64` contain three independent 6×5×96 transparent original pose series, idle4/walk6/attack6/hit3/death6 and five clear spares each. [75/75 structural QC](qa/D266_THREE_ROLE_FULL25_AUDIT.json) and native F6 x1/x2 PASS. **These original procedurally drawn character sheets are stylized simplified QA candidates, not visually approved game-ready rich characters**. No library registration, #39 still unreleased. [D266 report](D266_COURT_ALL_THREE_ANIMATION_QA.md).

## D265 — New richer Court EMPTY battle plate, original 3×25 character art still missing

`assets/pixel/battle/arenas/court_of_the_mute_d265_rich_qa.webp.b64`, original 1280×720 lossless character-free tribunal QA with added stone/lighting detail. Native F6 `res://scenes/dev/court_of_the_mute_d265_richer_arena_preview.tscn` Godot 4.7.2 PASS, **G** shows same screenshot-approved lower floor. D263 source and selected second D261 448×274 card image untouched. **Not artistically accepted as production**. D265 all-three [strict original 75-pose intake](qa/D265_THREE_ROLE_FULL25_AUDIT.json) = **0/75 accepted; Magistrate/Scrivener/Bailiff complete transparent sprite atlases not provided**. Do not register fake proxy grids. [D265 detailed art gate](D265_COURT_RICH_ARENA_AND_ART_AUDIT.md).

## D263 — Empty Court architecture QA candidate, NOT production/approved arena

User-approved SECOND D261 `court_of_the_mute_selected_v1.webp.b64` card image remains byte-identical. D263 source-authored empty `1280×720` Court architectural plate: `assets/pixel/battle/arenas/court_of_the_mute_d263_qa.webp.b64` (stage-only), giant scales, stone bench, arches, walkable floor, NO baked combat characters. Native F6 at `res://scenes/dev/court_of_the_mute_d263_empty_arena_preview.tscn` Godot 4.7.2 PASS; artistically simplified, **NOT yet approved or registered for real Battle**. Generated art montage has incomplete/small opaque pose grids; do not declare 25-frame Magistrate/Scrivener/Bailiff or substitute prior unit art; full three original 25-frame packs still pending. [Detailed D263 source/QC](D263_COURT_EMPTY_ARENA_QA.md). Live 38/45, KARAMBA73 frozen.

## D261 — Court of the Mute #39, user-approved SECOND portrait composition

User selected D261 A and specifically **image #2** of three rendered `Суд безмолвных` art options. Exact portrait source `мрачный_трибунал_у_трона_смерти.png` (1086×1448, SHA256 `3b1abff4...`) depicts judge center, scribe right, two bailiffs guarding, giant hanging scale and ruined tribunal. GitHub selected export: `assets/pixel/card_unification_v1/run/court_of_the_mute_selected_v1.webp.b64`, source crop x0–1086/y222–886 resized without distorting figures to 448×274. WebP SHA256 `704eef55...`; Godot 4.7.2 native art preview CI PASS. The selected scene is **card art only**; it is NOT a combat background and does not substitute new full-body sprites. Arena and full 25-frame `mute_magistrate`, `ash_scrivener`, `bone_bailiff` still pending, #39 QA only, Act1 **38/45 LIVE**. [D261 exact choice and crop report](D261_COURT_SELECTED_ART_QA.md). KARAMBA73 unchanged.

## D260 — Original Black Lantern Road card art/arena/five sprites LIVE

Act1 **38/45**: real released `black_lantern_road` uses unchanged exact user-chosen D200 moonlit skeleton column image and D209 forest battle artwork. Five original 25-pose character roles are loaded strictly via game `MisdealUnitAnimationLibrary`: Guide, Lantern Bearer, Road Sentinel, Oil Acolyte, Lantern Archer. D259 canonical exports preserve D257 rich 25-frame approved-direction poses; D244/D224 originals unchanged. Headless Godot 4.7.2 live deal→real Battle win→Reward→Table PASS, user last reported `«Все ок»`. D257 11 historical source-side crop warnings are retained as quality records, not proof of currently missing in-game frames. Details [D260 release](D260_BLACK_LANTERN_CARD38_RELEASE.md). KARAMBA73 unchanged.

## D259 — Three remaining Black Lantern original 25-pose atlases in canonical runtime staging

`assets/pixel/units/deck_expansion_v1/{extinguished_guide,oil_acolyte,lantern_archer}_frames.webp.b64` built reproducibly from **exact D257 approved-direction source artwork**, with left→right per-cel export for Guide/Archer and byte-identical Acolyte. 25 complete distinct frames, five blank, 2px margins per role; strict shared library now exposes all five roles (D244 Sentinel and D224 Bearer exact old assets retained). This is **staged combat content** for unreleased card #38, not proof that old 11 source-truncation warnings disappeared. CI native five-role scene pass and user D258 no-blocker feedback recorded in [D259 canonical QA](D259_CANONICAL_FIVE_ROLE_RELEASE_PREP.md). 37/45 live; KARAMBA73 unchanged.

## D258 — All five approved-direction Black Lantern original silhouettes in combat QA

The D257 full-25 Guide/Acolyte/Archer atlases join exact retained D244 Road Sentinel and D224 Lantern Bearer **only in D258 test 3v5 and real Battle launcher**. Right-authored facing normalization for original-left Guide and Archer is performed in-memory for QA; production library and bitmaps untouched. Godot 4.7.2 validates real five-role Battle injection; outstanding native x1 motion/11 source floor-boundary warnings mean **not final art release**. See [D258 QA](D258_FIVE_ROLE_GODOT_QA.md). 37/45 LIVE, KARAMBA73 frozen.

## D257 — Three reconstructed original-rich Black Lantern atlases (QA ONLY)

2026-10-19: Committed `assets/pixel/units/black_lantern_road_qa/{extinguished_guide,oil_acolyte,lantern_archer}_d257_seam_recovery_qa.webp.b64`, sourced from exact D255 approved transparent 25-pose illustrated sheets with component-level horizontal seam recovery and localized lower-contour repair. Full real-source GitHub Actions generation PASS (75 unique/15 transparent/2px borders) **does not certify appearance**: 11 original bottom-edge warnings and native F6 artistic motion review remain. Combined visual preview `scenes/dev/black_lantern_d257_three_character_art_preview.tscn`, detailed [D257 documentation](D257_THREE_ATLAS_SEAM_RECOVERY_QA.md). **No global registration, no card #38 release.** Live 37/45, KARAMBA73 unchanged.

2026-10-19: After user asked to finish all remaining character art and replied **«отлично»** to the three newly rendered transparent complete sheets, archived the exact **visual directions** for `extinguished_guide`, `oil_acolyte`, `lantern_archer`. Built reproducible **three 576×480 transparent WebP 25-frame QA atlases** (each 4 idle/6 walk/6 attack/3 hit/6 death, 5 alpha-empty cels) at fixed per-role scale, 2px cell borders, 75 distinct and machine QC PASS. Generated one **QA-only all-three at ×2.1 and ×1** preview `res://scenes/dev/black_lantern_d255_three_character_art_preview.tscn`. **Important internal ART HOLD:** source-sheet cell cut lines visibly sever airborne lamps/cloth/projectiles in 12 Guide, 13 Acolyte and 9 Archer cels by the source-edge QA heuristic; particularly attack motion. These are not accepted finished animation despite 75 hashes and one user aesthetic reaction. **No automatic game/production role registration or #38 release**; do not ask for micro-approvals, repair all three source-bleed defects within one combined batch and perform native motion check before requesting the single overall full-art verdict. Source images, complete atlas exports, deterministic author and per-cell machine report preserved at `docs/D255_THREE_RICH_CHARACTER_ATLASES.md`. Main released pool **37/45**; D244 Sentinel/D224 Bearer, D253 light, D254 route, KARAMBA73 untouched.

## D251 — Guide rich triple-yoke illustrated source and 25-pose structural QA, ART FAIL; D249 readability patch

2026-10-19: Authored detailed new Guide source with correct rigid iron yoke and three chained lanterns, saved lossless technical 25-pose alpha atlas **QA ONLY** + reproducible extractor + machine report. 576×480/25 distinct/5 blank/2px checks PASS; **internal motion-art FAIL** from background matting halos, wide ATTACK chain foreshortening and inconsistent proportions on death. Do NOT show as final, register shared Guide role or request native F6 yet. Updated D249 3v5 **QA-only** HUD: enemy names hidden by default (button toggles), formation switch explicitly reads **ПЕРЕКРЁСТОК → / ← МАРШ**. Godot F6 of the new controls NOT RUN. Source `docs/D251_GUIDE_RICH_ART_INTERNAL_FAIL.md`. D250 native MARШ-only smoke remains last verified result, PЕРЕКРЁСТОК still pending; normal pool 37/45, KARAMBA73 frozen.

## D249 — User says D248 Guide technical 1v1 OK; real five-role 3v5 QA staged

2026-10-19: User replied «все ок» after isolated D248 Guide vs Knight: technical combat no-blocker ONLY, not finished art acceptance. The three exploratory high-detail Guide generation attempts were rejected internally: chain lanterns carried by hand instead of rigid overhead triple-lantern yoke, inaccurate frame counts and opaque labeled backgrounds. NO such concept images enter GitHub assets. Added isolated res://scenes/dev/black_lantern_d249_five_enemy_combat_qa.tscn: real 3 heroes vs five original authored enemies, both encounter formations, exact D209 forest and authentic D206 scoped moving amber-light zones (+16% illuminated enemy attack cadence). D244 Sentinel and D224 Bearer use previously staged rich atlases, D218 Guide/D217 Oil Acolyte SVG/D219 Archer use original technical QA art injected only in these instances, strict original 25-cel frame checks. New F6 native user test PENDING, not automatically passed. No released #38 Battle or reward/table/balance functionality changed, no RunState/UnitData/main Battle edits, pool stays 37/45 LIVE; KARAMBA73 untouched. Guide still needs real richly illustrated full 25 original poses with its rigid three-lamp iron yoke; then Acolyte and Archer rich art. Details docs/D249_BLACK_LANTERN_FIVE_ROLE_REAL_COMBAT_QA.md.

## D248 — Bearer accepted and staged, Guide technical combat probe, rich art outstanding

2026-10-19: User replied **«все ок»** to D247 Knight-vs-Lantern Bearer real native QA; accepted-to-proceed, **not full five-role card release**. Copied exact same D224 25-frame user-selected original atlas into `assets/pixel/units/deck_expansion_v1/lantern_bearer_frames.webp.b64`; registered `lantern_bearer` (source RIGHT) alongside D244 `road_sentinel` (source LEFT) in strict `MisdealUnitAnimationLibrary`, with rollback QA source preserved. **#38 remains outside ordinary 37/45 Act 1 cards.** Next tall three-chained-lantern `extinguished_guide`: old D218 original 25-pose pixel atlas is **simplified technical art**, not matching approved rich B-style. Added isolated `res://scenes/dev/black_lantern_guide_d248_combat_preview.tscn` real Guide vs Knight AI fight (both directions, death, HP×3 only) with D218 injected exclusively in QA instance; **new native F6 not yet run** and no Guide global registration. A generated shield-bearer picture was rejected as wrong identity, not imported. NEXT production art gate: illustrate complete high-detail 25 poses for actual triple-lamp Guide, internally QA, then a single completed-pack native F6; remaining Acolyte/Archer and full 3v5+light/matrix/reward/table later. `docs/D248_BEARER_ACCEPTED_GUIDE_PROBE.md`. Frozen KARAMBA73, DS2, approved D200/D209 and 37/45 LIVE unchanged.

## D247 — Sentinel D244 staged in library; Bearer D224 real 1v1 QA next

2026-10-19: User's `«так вродвсе ок. продолжай»` after D246 is **provisional no-blocker feedback for single-Sentinel actual combat**, not explicit full-art signoff. Archived D229 unchanged, staged D244 **byte-exact** in `assets/pixel/units/deck_expansion_v1/road_sentinel_frames.webp.b64` for unreleased #38. Updated D230 archival gallery to compare D229 vs current D244 shared library. Next role is **user-art-approved D224 shield-bearing Lantern Bearer**, whose previously packed 96px animation has known possible seam cut loss. Created **real Knight-versus-Bearer QA 1v1** `res://scenes/dev/black_lantern_bearer_d247_combat_preview.tscn` to assess feet, shield contact, separate lantern and death under authentic BattleUnit physics. D224 injected **only into this QA actor**, not registered globally; HP×3 only locally. **Godot D247 F6 PENDING**; no full #38 fight/matrix/reward acceptance; **37/45 LIVE**. Full details `docs/D247_SENTINEL_STAGING_AND_BEARER_COMBAT_QA.md`.

## D224 — original rich Lantern Bearer approved; source + 96px QA repack committed, F6 pending

User approved D223 corrected plank-shield + freehand lamp, then accepted rich **1374×1145 RGBA sheet** («подходит»). Exact visibly-lossless source is now stored in GitHub as `assets/pixel/units/black_lantern_road_qa/lantern_bearer_d224_approved_original_lossless.webp.b64`, plus separate **576×480 25-cel derived** `lantern_bearer_d224_approved_repacked_candidate.webp.b64`. Static 25 distinct poses/5 clear/0 final-tile edge hits; **original source poses overlap across several nominal cells, native F6 might reveal visual clipping or foot slide**. QA-only native scene `res://scenes/dev/black_lantern_bearer_d224_art_preview.tscn`; user F6 NOT YET RECEIVED. No production library or #38 release. Full art/sha QA: `docs/D224_LANTERN_BEARER_APPROVED_ART_QA.md`. Act1 37/45, exact D209 forest unchanged.

---

## D218 — new giant Guide triple-chain lantern QA sprite staged (NOT production art)

The user-confirmed D217 post-border-fix F6 is PASS («все ок»). Original `extinguished_guide` sprite art in GitHub `assets/pixel/units/black_lantern_road_qa/extinguished_guide_d218_candidate.webp.b64` is 576×480 25 hand-authored original poses + 5 blank, 0 offline border issues. Its 3 lanterns and metal yoke differ unmistakably from the other 4 enemies; actual native visual 1.8× beside 1× Bearer comparison is staged in isolated scene `res://scenes/dev/black_lantern_guide_animation_preview.tscn` with the accepted D209 forest. **Native D218 F6/art QA still PENDING.** Full doc: `docs/D218_EXTINGUISHED_GUIDE_ANIMATION_QA.md`. No runtime sprite registry or Act1 pool change; still 37/45.

---

## D217 — Oil Acolyte 25-state vector-cel QA (new), raster variant remains conversation-only

In GitHub: `assets/pixel/units/black_lantern_road_qa/oil_acolyte_d217_vector_candidate.svg` is original source-only 576×480 transparent art with 25 original posed skeleton groups and five unused tiles. It has the **curved sickle, separate oil flask and amber belt lamp** silhouette. Standalone Godot F6 gallery `scenes/dev/black_lantern_oil_acolyte_animation_preview.tscn` uses Godot native SVG rasterization and post-render QC; native user PASS pending.

A separate **offline Pillow raster** D217 PNG/WebP candidate with 25 unique frames, five empty cells and zero edge flags is **only in this conversation's D217 ZIP**, NOT byte-identical to GitHub SVG and NOT installed in `MisdealUnitAnimationLibrary`. Do not claim an accepted production atlas or final role animation based on D217 staging. D216 Bearer F6 pending, D215 Sentinel user-native gallery accepted. Act1 still 37/45.

---

## D216 — New shield Lantern Bearer original animation atlas, QA-only, native F6 pending

Original true 25-cel `lantern_bearer` (576×480 RGBA WebP/Base64, 6×5, alpha margin clean) **in GitHub QA only**: `assets/pixel/units/black_lantern_road_qa/lantern_bearer_d216_candidate.webp.b64`. Separate wooden plank barricade + heavy amber lamp; authored source `tools/art/author_lantern_bearer_d216.py`; `res://scenes/dev/black_lantern_bearer_animation_preview.tscn` checks 3×/1× five-state motion over accepted forest scene. **Native F6 awaiting user.** D215 original spear Sentinel user said «всё ок» after native gallery instruction; no active #38 combat image switching. Details: `docs/D216_LANTERN_BEARER_ANIMATION_QA.md`.

---

## D215 — original spear Sentinel QA-only atlas, NOT approved active sprite

QA art-only GitHub asset `res://assets/pixel/units/black_lantern_road_qa/road_sentinel_d215_candidate.webp.b64` is **lossless WebP 576×480**. It contains original, authored native-size pixel skeleton poses (idle4/walk6/attack6/hit3/death6), 5 fully transparent cells; offline QC 25 unique, 0 border-contact violations. Reproducible generator `tools/art/author_road_sentinel_d215.py`; isolated native review `res://scenes/dev/black_lantern_sentinel_animation_preview.tscn`. The user selected D211 Armored Spear Sentinel option A; the D215 technical candidate follows spear/pauldron/lantern but is visually simpler and **NOT yet accepted by the user**. Do not add it to production animation loader until native F6/visual approval. D209 exact forest art is accepted, no need to choose again. Full stage gate `docs/D215_SENTINEL_NATIVE_ANIMATION_QA.md`. Act1 37/45, KARAMBA73 frozen.

---

## D210 — Approved #38 forest native, five original skeletal animation atlas roles QC BLOCKED

User-native Godot F6 screenshot and «все ок» (2026-10-17) accept the exact D209 third forest artwork in `assets/pixel/battle/arenas/black_lantern_road_arena_selected_v1.webp.b64` with 3 hero / 5 enemy proxy layout and two amber light circles, **visual-only**. The previous D203/D201 "arena pending" sections below are historical and superseded, not the current gate.

D205 candidate 5×5 sheets for five new distinct skeletons have 13/20/24/21/13 source-frame boundary contact warnings (Guide/Bearer/Sentinel/Acolyte/Archer); converted 6×5 preview art is not approved or in GitHub runtime assets. Road Sentinel is wielding an **axe**, contrary to locked **spear**; bearer shield rig, acolyte oil/sickle, Guide 2× scale/floor anchors and archer also need real animation review. D210 contact sheet and report are conversation attachments, not game imports. Acceptance conditions: `docs/D210_BLACK_LANTERN_ANIMATION_ART_QA.md`. Live Act1 37/45; no #38 battle or art switch.

---

# Misdeal — Active Visual Asset Registry

## D203 — D201 arena candidates audited but UNAPPROVED

The three old D201 wide environment images and several newer samples are **not** meaningfully distinct; repeated fortress/viaduct/lantern backdrops were rejected at the art-direction stage. A 1280×720 temporary **layout-only overlay** `d201_arena_gameplay_clearance_test.png` tested D201 option #2 against 3 hero + 5 new skeletal enemy proxy silhouettes and the 2× Guide plus two illustrative light pools; the playable floor fits in principle, but too many permanent orange highlights hurt mechanic readability. The image stays on the conversation surface; **no new card-38 arena asset is tracked in GitHub or approved by the user**. Detailed brief: `docs/D203_BLACK_LANTERN_ARENA_ART_QA.md`. Next art needs *forest, ford, toll gate* as distinct geography, no characters or baked tactical overlay. All existing approved art remains unchanged.

## D201 — D200 Black Lantern Road card art native-accepted; arena pending

The user responded «вск ок» to the D200 native 448×274 card preview. The exact selected THIRD art remains in `assets/pixel/card_unification_v1/run/black_lantern_road_selected_v1.webp.b64`. **This approves the card art only**, not any in-game arena. Next render 2–3 separate **empty** 1280×720 battle environment options; preserve readable level 2D ground and margins for hanging black lanterns. No existing selected sprites or combat art are to be overwritten before the user's selection.

## D200 — Road of Black Lanterns chosen THIRD scene art staged 448×274

User selected THIRD of a newer three-image production-scene group (`лунный_марш_скелетного_легиона.png`, generated ID `f1821747-a46a-4e58-9fd9-9fd2b0f0a214`, source 1604×981). D200 added the exact text-free scene converted to `assets/pixel/card_unification_v1/run/black_lantern_road_selected_v1.webp.b64` (448×274) and strict `CardUnificationV1` override, plus QA-only card and `res://scenes/dev/black_lantern_road_card_preview.tscn`. The user's selection approves the source composition; **native 448×274 F6 acceptance PENDING**. The five original sprites, 1280×720 arena and lanternlight encounter mechanic have NOT been implemented. Live pool remains 37/45.

## D199 — Road of Black Lanterns concept direction ACCEPTED; concept sheet not runtime art

User picked first of three moonlit lantern-road scene concepts for card #38, asked to remove AI detail noise, and required more than three skeletal enemies and a main Lantern Guide ~2× taller/distinct from others. Latest five-role character/encounter sheet was explicitly approved («последняя концепция подходит»). Reference image ID `6fadac31-7e69-40c7-878f-1cb7602bbd75`, filename `a_wide_detailed_pixel_art_concept_game_design_lay.png` from conversation, described fully in `docs/DECK_EXPANSION_D199_BLACK_LANTERN_ROAD.md`. That collage has **printed titles and panel UI**, so it is **not** an in-game 448×274 card illustration, 1280×720 arena or 25-frame animated sheet. **Clean D200 scene card art now exists in GitHub for native QA**, but the arena/five atlases are still NOT created. Live 37/45; do not put #38 into the normal deck.


## D182–D183 — Black Crossing card artwork (native F6 approved)

Chosen **third** image: diagonal ruined pier, ferryman above right, two drowned undead low left. `assets/pixel/card_unification_v1/run/black_crossing_approved_v1.webp.b64` (448×274 WebP from selected image; remote bytes verified). F6: `res://scenes/dev/black_crossing_card_preview.tscn` — user screenshot and explicit «утверждено», **PASS**. Original approved Ferryman/Drowned sprite atlases are shipped and user F6-approved (D186); the user-approved final stormy battle arena is now `assets/pixel/battle/arenas/black_crossing_storm_pier_approved_v1.webp.b64` (1280×720; native F6 accepted by user, D187). Live Act1 is **37/45** following D198 Black Crossing release; D196 storm-wave VFX is held as the current version. Native D198 random-deal release smoke was user-confirmed PASS; D196 surf remains the accepted-for-now visual baseline.

Updated: 2026-10-16 (D198). **Approved assets must not be replaced during cleanup.**

## D153 — approved production assets

- Card illustration (scene-led, 448×274): `assets/pixel/card_unification_v1/run/threadbare_theatre_approved_v1.webp.b64`.
- Battle environment (1280×720): `assets/pixel/battle/arenas/threadbare_theatre_approved_v1.webp.b64` — moonlit ruined theatrical backstage, asymmetric stairs/rigging, dark crimson fabric, clear unit floor. Approved after multiple lower-noise concept iterations.
- Skeletal Puppeteer atlas: `assets/pixel/units/deck_expansion_v1/threadbare_puppeteer_frames.webp.b64`.
- Skeletal Marionette atlas: `assets/pixel/units/deck_expansion_v1/bone_marionette_frames.webp.b64`. Both 576×480, 25 frames, approved redesigned character appearances.
- Old/rejected D153 atlas bytes remain in Git history/versioned backups for rollback. Do **not** swap to old generic mini-skeletons or copy the card bitmap onto the battlefield.
- Card-art quality bar: D167 scene-first; D168 show 3 actual art alternatives before finalization; avoid obvious replicated castles, micro-detail and generic AI decorative clutter.

## Prior visual registry (still useful for assets and rollback)

The detailed inventory of V1–V9 image paths, Godot loaders, DS2 details and prior Combat Expansion artwork below is a **historical inventory** and may include outdated release-status notes. Current gameplay state is always `docs/PROJECT_STATE.md`. Complete originally prefixed material is archived at `docs/archive/2026-10-15-pre-cleanup/docs/VISUAL_ASSET_REGISTRY.md`.

---

# Misdeal — Visual Asset Registry

Last updated: 2026-10-11

Purpose: make visual-source provenance and runtime mapping recoverable from GitHub without reading old chats.

## Canonical loading rules

- Dynamic text/state/buttons remain native Godot UI.
- Full-screen authored WebPs added through recent passes use runtime decoding through `scripts/ui/runtime_webp_texture.gd` or an equivalent battle-specific runtime decoder.
- New screen art should be native 1280×720 when it fills the viewport.
- Table-card art should stay near live display size or better; do not recreate the rejected 112×69 atlas approach.
- Source/master archives are not runtime dependencies.

## Production visual passes

### Card art

- v4: `assets/pixel/ui/visual_pass_v4/` — accepted corrected near-display redraw atlas.
- v5: `assets/pixel/ui/visual_pass_v5/` — completion batch for remaining table cards.
- v6 Bone Warden card: `assets/pixel/ui/visual_pass_v6/bone_warden_card.webp`.
- Broken Crown table card deliberately shares the approved Broken Crown artifact illustration.

All 25 active Act 1 cards resolve to current matching/object-specific art before legacy safety fallback.

### Battle arenas

Canonical live art: **Arena Redraw v2 (approved pack 1)**, integrated 2026-10-11. Ten arena IDs use native 1280×720 WebP assets in `assets/pixel/battle/arenas/arena_redraw_v2/`. The remaining two retain the prior v1 Base64-WebP payloads until pack 2 is approved and implemented.

| arena_id | Runtime source | Format |
| --- | --- | --- |
| `crypt` | `arena_redraw_v2/crypt.webp` | WebP bytes |
| `graveyard` | `arena_redraw_v2/graveyard.webp` | WebP bytes |
| `gallows` | `arena_redraw_v2/gallows.webp` | WebP bytes |
| `ossuary` | `arena_redraw_v2/ossuary.webp` | WebP bytes |
| `warden` | `arena_redraw_v2/warden.webp` | WebP bytes |
| `bone_crush` | `arena_redraw_v2/bone_crush.webp` | WebP bytes |
| `bone_swarm` | `arena_redraw_v2/bone_swarm.webp` | WebP bytes |
| `grave_crossfire` | `arena_redraw_v2/grave_crossfire.webp` | WebP bytes |
| `iron_wall` | `arena_redraw_v2/iron_wall.webp` | WebP bytes |
| `last_bell` | `arena_redraw_v2/last_bell.webp` | WebP bytes |
| `firing_square` | `arena_redraw_v1/firing_square.webp.b64` | Base64 WebP text |
| `bone_ritual` | `arena_redraw_v1/bone_ritual.webp.b64` | Base64 WebP text |

XIII uses two local PNGs alongside `warden.webp`. `warden_throne_pose.png` is the cutout of the original painted figure for the intro. `warden_empty_throne_patch.png` is the in-place artwork repair for the throne and adjacent steps. [Placement and native evidence](WARDEN_INTRO.md)

`scripts/battle/authored_backdrop.gd` is the authoritative live selector. It loads raw `.webp` bytes for the approved new pack and decodes legacy `.webp.b64` for the remaining two arenas; both paths create an `ImageTexture` and use nearest-neighbor fallback resizing. Live unit sprites, HUD, tactics, deployment and encounter data remain unchanged.

The new visual direction limits each environment to one dominant meaningful landmark, believable geography and a broad readable central combat floor. It preserves the existing Misdeal blue-black moonlight, warm firelight and restrained crimson gothic identity while avoiding repetitive AI-looking castles. The earlier `arena_redraw_v1`, `visual_pass_v4/v6` and `combat_expansion_v1` assets remain in Git history/repo for rollback. The 1672×941 PNG generation masters remain in the conversation package `misdeal_arena_redraw_pack1_review.zip`; the committed native WebPs are the complete runtime sources.

See `docs/ARENA_REVIEW_2026_10_11.md` for the approved arena-to-landmark map and local-validation checklist.

### Main menu

- Canonical main splash: `assets/pixel/main/approved_splash_hd/main_splash.webp`
- Runtime scene: `scenes/main/main.tscn`
- Runtime loader: `scripts/main/approved_main_backdrop.gd`
- Production size: 1280×720 WebP
- Accepted direction: restrained dark-gothic Wizard at the cursed table, reduced prop noise, red-black-gold foreground against cool moonlit city, live hotspot/UI kept outside the art.
- Superseded: the older compressed three-part splash and the intermediate over-rendered/off-model Wizard redraws.

### Wizard table

- Canonical runtime plate: `assets/pixel/table/approved_variant_c/table_exact.webp` (1280×720)
- Approved source master: `assets/source_archive/table/approved_variant_c/table_exact_master.webp` (1672×941)
- Approved normal-table composition: **final Variant C** — restrained oval ritual tabletop, Wizard centered behind it, two offer cards near the player, physical deck/discard holders at the sides.
- Superseded normal-table backdrop: `assets/pixel/table/visual_pass_v6/table_wizard.webp` (kept in repository history/assets, no longer referenced by `table.tscn`)
- Procedural `scripts/table/table_visual.gd` and `scripts/table/table_spread_visual.gd` remain available but are hidden on the canonical normal table.
- Scene/runtime logic: `scenes/table/table.tscn`, `scripts/table/table.gd`
- The full approved plate is the runtime visual foundation; run-specific cards, counts, Hold state, Wizard text and buttons remain live Godot UI aligned over it.
- Detailed run progress is not duplicated here; `РАСКЛАД СУДЬБЫ` owns the full I–XIII progression view.
- Important: authored table art bypasses the old heavy environment/card grade.
- Shared neutral card back: `assets/pixel/table/card_back_runtime.svg`.
- Runtime foundation rule: the two baked sample offer faces in `table_exact.webp` are permanently covered by neutral physical card backs beneath the live offer layer. Do not restore dark cleanup masks.
- Fate Spread Hold uses the same back when empty; Wizard Discard hides when empty and uses the back as the physical frame under the live top card when populated.
- Local status: the physical card-back pass is committed; local 1280×720 verification is pending.
- Visual lock: Fate Spread is frozen; the exact Variant C plate is the canonical normal-table art. Do not return to the procedural oval-table approximation.

### V7 high-visibility screens

- Knight portrait: `assets/pixel/class_select/v7/knight.webp`
- Ranger portrait: `assets/pixel/class_select/v7/ranger.webp`
- Mage portrait: `assets/pixel/class_select/v7/mage.webp`
- Reward: `assets/pixel/reward/v7/reward_backdrop.webp`
- Whispering Well: `assets/pixel/event/v7/whispering_well.webp`
- Curse Forge: `assets/pixel/event/v7/curse_forge.webp`
- Chained Prisoner: `assets/pixel/event/v7/chained_prisoner.webp`
- Black Altar: `assets/pixel/event/v7/black_altar.webp`
- Run End: `assets/pixel/run_end/v7/run_end.webp`

The same portraits are reused by Squad Dossier.

### Event choice mini-art

- Runtime mapping: `scripts/ui/approved_event_choice_art.gd`, consumed by `scripts/event/act_choice.gd` and `scripts/event/whispering_well.gd`.
- Visual rule: context art describes the event; mini-art describes the action. One dominant object/gesture/action is preferred over three repeated crops of the event image.
- Native 384×160 choice cells are preferred whenever an approved source already exists; the compact 192×80 sheet is now a fallback source, not the desired presentation size.
- Native Rattling Bridge source: `assets/pixel/event/choice/rattling_bridge_hd/` — 1152×160, three 384×160 cells: rescue / bag / walk away. Used exclusively for both branches of Rattling Bridge. Art Correction 8.0 removes generic bridge rescue/bag/leave aliases; four other events now reuse their own approved context.
- Native approved Well/Prisoner atlas: `assets/pixel/ui/approved_event_choice_polish/event_choice_atlas.bin` — 1152×320, six 384×160 cells. Provides whisper, coins, occult-card, broken-chains and body-search actions.
- Compact approved sheet: `assets/pixel/event/choice/approved_choice_sheet_v2/` — 576×320, 192×80 cells. It remains the source for the approved Black Altar blood-sacrifice and cursed-offering cells; runtime reconstructs it before use.
- Reusable action vocabulary exposed by `ApprovedEventChoiceArt.get_action_texture()`: `whisper`, `coins`, `occult_card`, `chains`, `loot_body`, `blood`, `cursed_relic`.
- Explicit semantic event mappings now include Rattling Bridge, Whispering Well, Chained Prisoner, Black Altar recruitment, Lost Purse, Debtor Bones, Wizard Tithe, Blood Ledger, Bone Tax, Ash Rest recruitment and Last Camp recruitment.
- Art Correction 8.3: fifteen 384×160 lossless RGB contextual exports under `assets/pixel/ui/approved_event_choice_polish/context_v83/` (Moon Seal, Debtor Bones safe/break, Broken Crown break/melt fallback, Echo Crypt conditional branches). Approved existing Travel sources only; no generation. Preserve neutral dice and actual offered relic/skill. [Source hashes and evidence](qa/anti_slop_art_correction/CONTEXTUAL_CHOICES.md).
- Art Correction 8.0: Ash Rest recruitment (three D342 region details), Lost Purse greedy (D343 region), prisoner abandonment (D345 region), and Wizard Tithe refusal (existing Batch 02 tipped chalice). [Context and QA](qa/anti_slop_art_correction/README.md). No new card binaries.
- Curse Forge continues to use actual artifact art because its three choices are concrete relics.
- Role-development choices continue to show the actual offered upgrade art.
- Broken Crown now shows crown / coins / actual offered upgrade (or cursed-relic fallback) instead of three copies of the crown.
- Superseded runtime path: `assets/pixel/event/choice/black_altar_recruitment.svg`.


### V8 secondary event screens

| card_id | Runtime art |
| --- | --- |
| `candle_seller` | `assets/pixel/event/v8/candle_seller.webp` |
| `gravedigger_shop` | `assets/pixel/event/v8/gravedigger_shop.webp` |
| `blood_ledger` | `assets/pixel/event/v8/blood_ledger.webp` |
| `faceless_card` | `assets/pixel/event/v8/faceless_card.webp` |

### V9 final generic-event screens

| card_id | Runtime 1280×720 art | Archived generated master |
| --- | --- | --- |
| `rattling_bridge` | `assets/pixel/event/v9/rattling_bridge.webp` | `assets/source_archive/visual_pass_v9/rattling_bridge_master.webp` |
| `lost_purse` | `assets/pixel/event/v9/lost_purse.webp` | `assets/source_archive/visual_pass_v9/lost_purse_master.webp` |
| `debtor_bones` | `assets/pixel/event/v9/debtor_bones.webp` | `assets/source_archive/visual_pass_v9/debtor_bones_master.webp` |
| `bone_tax` | `assets/pixel/event/v9/bone_tax.webp` | `assets/source_archive/visual_pass_v9/bone_tax_master.webp` |
| `wizard_tithe` | `assets/pixel/event/v9/wizard_tithe.webp` | `assets/source_archive/visual_pass_v9/wizard_tithe_master.webp` |
| `ash_rest` | `assets/pixel/event/v9/ash_rest.webp` | `assets/source_archive/visual_pass_v9/ash_rest_master.webp` |
| `last_camp` | `assets/pixel/event/v9/last_camp.webp` | `assets/source_archive/visual_pass_v9/last_camp_master.webp` |
| `broken_crown` | `assets/pixel/event/v9/broken_crown.webp` | `assets/source_archive/visual_pass_v9/broken_crown_master.webp` |

Original V9 generated filenames from the conversation:

- Rattling Bridge — `лунный_мост_над_проклятым_ущельем.png`
- Lost Purse — `лунная_дорога_среди_мёртвых.png`
- Debtor Bones — `лунный_алтарь_костяных_костей.png`
- Bone Tax — `лунный_костяной_алтарь_у_готических_врат.png`
- Wizard Tithe — `готический_алтарь_под_полной_луной.png`
- Ash Rest — `готический_лагерь_под_полной_луной.png`
- Last Camp — `одинокий_лагерь_под_готическим_собором.png`
- Broken Crown — `разбитая_корона_в_лунных_руинах.png`

The archived masters are 1672×941 Q95 WebP exports from those generated PNGs. The runtime copies are separate 1280×720 production assets.

## Rejected / superseded art paths

### Rejected low-resolution v3

The broad v3 integration used roughly:

- 112×69 card cells;
- 320×180 arena cells.

It was locally rejected because upscaling produced muddy/blocky presentation. Do not restore this pipeline.

### Strong double grading

Legacy environment/card grade on already-dark authored art caused black crush on battle/table/event screenshots. Current authored surfaces either bypass it or use substantially reduced fallback strength.

### Generated full-screen UI mockups

Approved mockups may guide composition, but baked gameplay values/buttons/text are not production runtime UI. Preserve live Godot controls.

## Source preservation

Earlier production passes (v4-v8 and battle/table v6) are already recoverable from their committed runtime assets and Git history.

V9 additionally keeps larger source masters under `assets/source_archive/visual_pass_v9/` because these were the last generated images immediately before the transition away from broad art replacement.

If a future pass needs a different crop or export, start from the archived master where available rather than regenerating a new scene.

## Combat Expansion v1 dedicated visual set — 2026-10-11

The six gameplay-test encounters now have approved dedicated arena and card exports.

| Encounter | Battle backdrop | Table card |
| --- | --- | --- |
| `bone_swarm` | `assets/pixel/battle/arenas/combat_expansion_v1/bone_swarm.webp` | `assets/pixel/ui/combat_expansion_v1/cards/bone_swarm_card.webp` |
| `grave_crossfire` | `assets/pixel/battle/arenas/combat_expansion_v1/grave_crossfire.webp` | `assets/pixel/ui/combat_expansion_v1/cards/grave_crossfire_card.webp` |
| `iron_wall` | `assets/pixel/battle/arenas/combat_expansion_v1/iron_wall.webp` | `assets/pixel/ui/combat_expansion_v1/cards/iron_wall_card.webp` |
| `last_bell` | `assets/pixel/battle/arenas/combat_expansion_v1/last_bell.webp` | `assets/pixel/ui/combat_expansion_v1/cards/last_bell_card.webp` |
| `firing_square` | `assets/pixel/battle/arenas/combat_expansion_v1/firing_square.webp` | `assets/pixel/ui/combat_expansion_v1/cards/firing_square_card.webp` |
| `bone_ritual` | `assets/pixel/battle/arenas/combat_expansion_v1/bone_ritual.webp` | `assets/pixel/ui/combat_expansion_v1/cards/bone_ritual_card.webp` |

Production sizing:
- battle: 1280×720 WebP;
- card: 448×274 WebP.

These exports were cropped from the six user-approved composite concepts generated for Combat Expansion v1. The former semantic card aliases are retired. Bone Raider and Crypt Sentinel still intentionally reuse existing production unit silhouettes pending mechanical validation.

### Combat Expansion v1 archived composite masters

The approved generated composites used to derive the live arena/card exports are preserved for recropping:

- `assets/source_archive/combat_expansion_v1/bone_swarm_composite_master.webp`
- `assets/source_archive/combat_expansion_v1/grave_crossfire_composite_master.webp`
- `assets/source_archive/combat_expansion_v1/iron_wall_composite_master.webp`
- `assets/source_archive/combat_expansion_v1/last_bell_composite_master.webp`
- `assets/source_archive/combat_expansion_v1/firing_square_composite_master.webp`
- `assets/source_archive/combat_expansion_v1/bone_ritual_composite_master.webp`

These 1055×1491 source composites contain the approved arena concept in the upper portion and the approved card illustration in the lower portion. Use these masters rather than regenerating the concepts if a crop or export needs adjustment.


## Art Correction 8.0 — Defiled Laboratory candidate B

`assets/pixel/battle/arenas/qa_art_correction_8/defiled_laboratory.webp` (1280×720), existing crypt geometry / D152 card identity reference. Original candidate source and prompt in [source receipt](../assets/source_archive/art_correction_8/README.md); project-origin registry hashes. B accepted 2026-12-03 and promoted encounter-locally in Art Correction 8.1 using the exact same WebP; F6 G still toggles B and original A. B has no mismatched crypt mask. [Promotion](qa/anti_slop_art_correction/LAB_PROMOTION.md).

## Art Correction 8.1 — Knight identity candidates

[Source board and receipt](../assets/source_archive/hero_development_identity_v3/README.md): six A/B options in one original 1254×1254 PNG under .gdignore, derived only from project D412/D413 and approved V2 references. Art Correction 8.2 promotes exact user-selected A/A/B crops to `assets/pixel/card_unification_v1/upgrade_v3/knight_{iron_oath,executioner,cleaver}.webp` (608×388 lossless RGB). Shared override precedes V2; retain original V2 assets as fallback. Ranger/Mage unchanged. [Evidence](qa/anti_slop_art_correction/KNIGHT_PROMOTION.md).


## Art Correction 8.4 — Grave Bell arena B/C

The exact B export at `assets/pixel/battle/arenas/qa_art_correction_84/grave_bell_b.webp` (1280×720 RGB WebP Q91) was selected by the user and is now the static encounter-local plate for `grave_bell`; its original arena ID remains `graveyard`. C remains a QA-only alternative. At the 8.4 checkpoint the original graveyard plate and its motion mask remained in use for every other shared graveyard encounter; see 8.5 for the later Funeral Procession override. Source PNGs, exact prompts and hashes remain in [source receipt](../assets/source_archive/art_correction_84/README.md); approved D354 card and original A untouched. F6 retains reversible A/B/C comparison. Project-origin is not commercial release clearance. [Promotion and QA](qa/anti_slop_art_correction/GRAVE_BELL_ARENA.md).


## Art Correction 8.5 — Funeral Procession context candidates

User selected B on 2026-12-04: exact `assets/pixel/battle/arenas/qa_art_correction_85/funeral_procession_b.webp` (1280×720 RGB WebP Q91) is the static production plate only for `funeral_procession`. C remains QA-only. Original PNGs, prompts and hashes archived in [source receipt](../assets/source_archive/art_correction_85/README.md). Exact D151 approved bell-free card and real Last Rite sprites unchanged. Original A and its living mask remain for Graveyard Ambush/Bone Shepherd, and F6 restores A. No new generated asset or export at promotion. [Review](qa/anti_slop_art_correction/FUNERAL_PROCESSION_ARENA.md).


## Combat Diversity 4.4 — directional Armorer B contact candidate

Four original authored impact/follow-through cels, 640×104 lossless packed WebP base64, separate from canonical armorer B; QA instance-only, selected by screen-space strike direction. [Source receipt](../assets/source_archive/combat_diversity_armory_armorer_contact/README.md), [paired QA](COMBAT_DIVERSITY_4_4.md). Project-origin DEV provenance; no owner animation/arena or release approval.


## Combat Diversity 4.5 — Cursed Armory original arena A/B/C

Three independent 1280×720 lossless RGB WebP scene-local alternatives (A vault, B forge, C repair hall) in `assets/pixel/battle/arenas/qa_combat_diversity_armory/`. [Full exact source archive](../assets/source_archive/combat_diversity_armory_arena/README.md), [matched battle evidence](COMBAT_DIVERSITY_4_5.md). Owner selected B forge on 2026-12-07 (4.7.1); F6 `diversity45` marks B selected. A/C and temporary Iron Wall remain comparisons. QA-only, no production or distribution clearance.


## Combat Diversity 4.7.2 — selected Armory forge living candidate

[Original procedural shader and evidence](COMBAT_DIVERSITY_4_7_2.md), F6 `diversity472` only. Exact selected B texture unchanged; localized fire/embers/light inside the hearth. Static B retained. Native and owner motion acceptance pending; no new external media or commercial clearance.
