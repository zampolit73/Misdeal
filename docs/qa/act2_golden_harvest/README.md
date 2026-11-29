# Act II · Golden Harvest 1.0 — Two Uniforms

## F6 review

Open `scenes/dev/act2_two_uniforms_preview.tscn`. Choose 1–3 existing heroes and either enemy deployment. Native Battle, native per-hero tactical plan or classic orders, movable heroes, attacks and defeat/death. Native result/review returns to the selector. No active campaign card, Last Deal, reward, persistent profile or Act I route. The card resource is deliberately NOT present in CARD_PATHS/ACT1_CARD_IDS; the D168-approved option-3 illustration is installed in the production catalog and shown in the F6 selector using the existing DS3 Black & Gold card skin. This is not the live Act II transition or a balance approval. Gart's event is next.

- `act2_two_uniforms.tres` card → encounter → 2 UnitData resources, two fixed formations, ordinary movement/collision/targeting and physical hits. Shield 150 HP, 13 damage / 1.15s, 54 range; crossbow 88 HP, 15 damage / 1.6s, 250 range (min 100). Values are provisional review tuning; no new shielding/mechanical cover rule. New actors use standard Hunt target role and the normal melee/ranged attack flow.
- Runtime atlas loader opts in ONLY the two new human roles. Exactly 25 unique authored cels, 96×96, 6×5, 5 clear slots: idle4 / walk6 / attack6 / hit3 / death6. Each uses actual authored motion/grounding (sole y92.5), material-aware foley/hit/death, no skeleton fragments. Reuse existing melee/cloth/armor/bow SFX and courtyard bed, pending dedicated crossbow/field sound.
- New arena 1280×720, muted late-day palette, ground compatible with Act I combat bounds; no crypt haze or imported overlay; no environment movement yet. Existing hero D412 packs, native UI and tactical combat logic are reused directly, no source-art overwrite.

## Provenance

All three original generated source PNGs (ImageGen, 2026-11-29, from project references only):
- Arena source 1672×941 RGB, SHA256 `594c242631d399d7f44013e41e3c9e4456c2d41a98238284cc5e170034f1c398`. Brief: original Southern Road threshing yard amid wheat and windmill, muted dusk from existing road, broad empty hard-packed earth with arena camera/floor from Act I graveyard; trees, cart and fences outside playable ground, no figures/no UI. Resize 1280×720 LANCZOS, WebP Q92.
- Shield source 1374×1145 RGBA, SHA256 `9b987955131cdf1ead837c3af2dc48ffc03ba197b4f1ee7b7dc82f2beb94339e`. Brief: new live bearded human in open helmet, tarnished armor, worn wine-red surcoat, kite shield with stripe, sword; full 25 individually painted poses, consistent face and gear, same grid/camera as crypt guard only (not reskin).
- Crossbow source 1374×1145 RGBA, SHA256 `635b5d3af15aa2c0d29bdec38782d6034971fc5317e94a4c7c5101a4f39e0669`. Brief: new live bearded hooded soldier, muted grey-brown tunic, wooden horizontal-prod crossbow, 25 same-layout individual poses, bone archer used only for pose layout, not reskin.
- Pack construction: raw 229px row strips, largest distinct alpha-connected actor components sorted by x (4/6/6/3/6), component-adjacent two-pixel edge retention and alpha noise cleanup, crop/scale 0.397 max with 90px envelope, horizontal centering, common y93 exclusive floor, lossless RGBA WebP→base64. No duplicated pose, automated tween or interpolated frame. Raw source PNGs are generation receipts; shipped encoded paths/hashes below.

Pinned original project reference blob SHAs (all untouched at base b535977e):
- Graveyard `assets/pixel/battle/arenas/arena_redraw_v2/graveyard.webp` — `340afa922f3d0dd7decc7fea75470c34b2c3cb6b`.
- Southern Road `assets/pixel/intro/act2_gateway/road.webp` — `4726dc7ca93e3482e2bb43cb3d5b71ed4748fb91`.
- `assets/pixel/units/enemy_visual_polish/crypt_guard.webp.b64` — `1c0112fc8cb0dadec9220a6998908179942b34d8`.
- `assets/pixel/units/enemy_visual_polish/bone_archer.webp.b64` — `58e82ce3f874645e449ff93183bdb75db8b68900`.

Runtime paths, SHA256 (registered PROJECT-ORIGIN):
- `assets/pixel/battle/arenas/act2_golden_harvest/two_uniforms.webp` — `8159d4259d1014003656101494e0dff156c432f0c6e5814abbf2ca029073d6ca`.
- `assets/pixel/units/act2_golden_harvest/royal_deserter_shield.webp.b64` — `fc1e2318bd62defff0667406ed161eae1f2057c61a5aa1dc5463f69ad811e760`.
- `assets/pixel/units/act2_golden_harvest/road_deserter_crossbow.webp.b64` — `cb7f4aa112584c4d65591b4d320d77bd904648d3310945e118204dc443dbca5f`.

## QA

`godot --headless --path . --script res://scripts/dev/act2_two_uniforms_smoke.gd`

Godot 4.7.2 actual Battle, not a mock: **177 passed, 0 failed**, no script/runtime errors or audio leak at exit in final headless run. Six combinations (1/2/3 heroes × 2 formations) loaded native Battle, both authored atlas roles, arena, roster and production planning. 50 actual frame regions checked. Solo/formation 0 and trio/formation 1 naturally resolved through the real combat loop (both victories); remaining four cases explicitly exercise victory/defeat return branches, not four additional simulated fights. Paths of RunSaveService, MemoryProfile, WizardArchive stayed empty; Act I card list unchanged and no active card/Last Deal. This proves functional review, not native GPU visual acceptance, sound mix, or balance for all team builds.

2026-11-29: user accepted battle/arena/both human sprites ("все ок. продолжай"); no repaint. Player subsequently selected exact option 3 from [source receipts](CARD_OPTIONS.md); installed in 1.2. [Gart Bread](../act2_gart_bread/README.md) is staged separately.

Golden Harvest 1.2 regression (2026-11-29): **184 passed, 0 failed** in Godot 4.7.2. Seven additional checks cover exact approved asset identity/hash, 448×274 decode, absent Act I registration, native DS3 skin, displayed catalog texture, and card title/type. All six review configurations, two natural combat outcomes and four result-route checks still pass. Selector shows the actual card beside test controls; clicking the card or launch button starts the selected test. Native GPU visual review remains open.

## Linked F6 route 1.3

Open `scenes/dev/act2_golden_harvest_slice.tscn`; exact accepted muted roadside table (original layer + matte + existing palette), approved option-3 DS3 card, test party and formation picks. Native Battle planning and real combat. Select «ДАЛЬШЕ» on victory → existing Gart intro / native choices / result / branch consequence → «К ИТОГУ» on the same table. Defeat instead ends the segment; restart starts a new fixture. No event card artwork or new images produced. Fixed two-episode route is a vertical-slice review, not two dealt slots or the entire I–IV pool; 35 gold and −26 HP per hero are openly labeled QA inputs, not Act I carryover rules. No normal combat rewards. On victory, apply the existing RunState.record_battle_health and heal_party_after_victory exactly once, using the real combat actors (including normal downed fraction). Same party, HP and gold enter the unchanged event logic, no reset between episodes. Stable witness lead survives until restart; no fabricated documentary proof. No active card, deck pool, run schema, persistence, Last Deal, or production balance changes. Both standalone preview scenes retain their previous behavior.

Godot 4.7.2 headless:
- `godot --headless --path . --script res://scripts/dev/act2_golden_harvest_slice_smoke.gd`: **82 passed, 0 failed**, including blocked persistent launch, original table art, card/panel bounds 1280×720, native card button, actual trio victory, second controlled victory with exact wounds/downed actor, controlled defeat, real result buttons, both existing event choices, actual capped health/gold, no repeated grants, branch/summary, replay, paths empty and no Act I advancement.
- Regressions: `act2_two_uniforms_smoke.gd` **184/184** (two natural victories, four explicitly forced routes), `act2_gart_bread_smoke.gd` **69/69**. All final logs clean. Native GPU screenshot/visual acceptance, live transition, more cards, full Act II rewards/checkpoint and river content are not yet implemented or validated.
