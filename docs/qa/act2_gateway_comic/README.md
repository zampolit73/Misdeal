# Act II Gateway 1.5 · «За южные ворота»

## Review contract

Open `scenes/dev/act2_gateway_comic.tscn` in Godot 4.7.x and F6. The scene auto-plays 22 seconds (3.8 + 4.5 + 4.0 + 5.0 + 4.7), then holds the new table. 1/2/3/4 switch and replay independent synthetic outcomes (Knight solo neutral / Ranger + rescued Mage / Ranger solo left Mage / neutral trio), left/right, Space or click browse (pause), P pauses/resumes, R replays, Esc skips to the final table, H hides the review legend.

1. Exact XIII arena and empty throne patch at (487,0); exact boss art, DS3 frame and card back, native flip. No independently painted heraldry or substitute boss.
2. Exact original hero portraits; show original Well only when fixture outcome and party agree. Original castle is the subdued background.
3. Existing exact castle painting dissolves to the new road. The visible party is exactly the fixture composition: original HD rear-ne cels (row order Knight/Ranger/Mage, column zero), alpha crop only. Native positioning/shadow/tint on new scenery, no generated version of old heroes. Still cels, not a new walking animation.
4. Full-screen new Gart and woman by the mill, exchanging bread. Dialogue is native Russian text. Child, seal reaction and extra dialogue beats not yet separately authored.
5. Existing approved roadside background, original D281 source and matte/foreground shader, exact default muted grade and local wind. Caption is native text. Map match-cut, new card offers, real outcomes, persistence and live navigation are later work; no implication that genuine Act II cards exist now.

Old storyboard and separate real Fate Spread preview remain available. This is a visual candidate, not production integration. No F5 routing, RunState, saves, rewards, enemies, combat, existing sources or UI changes.

## Origin and preparation

Project-origin candidate images, Misdeal / OpenAI ChatGPT ImageGen, 2026-11-29. Input references: the existing project concept `docs/act2_southern_road/concept.webp` (SHA256 7c8e7c3f5a48f480bd8559398ea4f8a531074fc67aa0208a4e1f22a390a5ea6e) and approved `assets/pixel/table/act2_roadside/roadside_background.webp` (SHA256 20c323a3ac2d6396576ed15c0a3f7f881282cc55b9a814b42da2894627fee8c8); both pinned to `1b6910f8dae65bf76a961e31cd9e23baa5f0dc94`. No external art, model or runtime dependency. The original depicted people from Act I and castle are NOT regenerated.

- Road brief: wide 16:9 full-screen cinematic dark-fantasy pixel-art painting of the Southern Road after leaving the castle, worn winding cart track through rye fields, rough fence, distant farms, mill, dusky pale red/grey sky; muted ochre/brown palette, painterly pixel texture matching current project; no characters, old castle, wizard or text. Generated source PNG 1672×941 SHA256 `69771dc8a8cef65a684b0f1b0f3dfb8d1043e5caca7e256cc8308461aef81ec4`.
- Gart brief: new Act II character following the concept (rugged dark-haired bearded middle-aged man, patched olive cloak, dusty burgundy scarf) hands bread to a woman in a cream headscarf and humble brown/beige clothes, at the old mill, muted dusk, natural staging/scale, no old heroes, wizard, castle or text. Generated source PNG 1672×941 SHA256 `488461471701561378173e922a010e8193e53eb9ccef49022c751a039dfad0f6`.

Technical delivery: RGB resized to 1280×720 Lanczos, WebP quality 92 method 6; subtle new scenery tint native (0.91, 0.94, 0.97). Original source images referenced directly with no overwrites. Runtime candidate hashes:

| File | SHA256 |
|---|---|
| `assets/pixel/intro/act2_gateway/road.webp` | `487517baf7d0f09451e92906468fe6925b89e6b7c31ac3fbd1ac6226ee6da02d` |
| `assets/pixel/intro/act2_gateway/gart_mill.webp` | `aae16fa48709270452a790c50a880b481ad22489349c05ee44007b66d8dadf24` |

All reused files are byte-identical to Git base `1b6910f8dae65bf76a961e31cd9e23baa5f0dc94` (Git blob identity asserted). These are the exact working-copy SHA256 values:

| Source | SHA256 |
|---|---|
| `assets/pixel/battle/arenas/arena_redraw_v2/warden.webp` | `3923a470834e65d8a67790294399ea8379d48eb3d927da640b6fefd06ec607fb` |
| `assets/pixel/battle/arenas/arena_redraw_v2/warden_empty_throne_patch.png` | `7cf923825dec80b7ad25512b7546b359684007b197012e85178742d33e863921` |
| `assets/pixel/card_unification_v1/run/whispering_well_d340_approved_option1.webp` | `a6ee36b5c25c5fdc59937085921ed102cfcd8fa2d7be3e8e84b5ba36dfd64d8e` |
| `assets/pixel/class_select/d281_clean_table_hd.webp` | `7464edde5990b53a6d1ec8d1646e96080c9944be0a4a79e04bdba6689d5f28e1` |
| `assets/pixel/table/act2_roadside/foreground_matte.svg` | `829e0ebf8d929825fbd9984bfe15e8ad56ff7fe5cd338c387119ad813b511eb3` |
| `assets/pixel/table/act2_roadside/roadside_background.webp` | `20c323a3ac2d6396576ed15c0a3f7f881282cc55b9a814b42da2894627fee8c8` |
| `assets/pixel/travel/actors_hd/rear_ne.webp.b64` | `02bf74bc410412f18aea1ad546d8002ec77146ba223317d943c72d8e558db7b6` |
| `assets/pixel/travel/ruined_castle_road/source.png` | `17dfbcf2bc97045483c1ec03b92317d2feaefc43fe3f6b6ca750c75963f2f035` |
| `assets/pixel/ui/card_ds3_locked/card_back.webp` | `de26e9c90e162d2660ba9bd99cadae7b312ae41677914cbe2c75a8b5588c4d4b` |
| `assets/pixel/ui/card_ds3_locked/front_frame.webp` | `e75a8e86b9649ecddfb3d3cf2de8a99c21140d652c4b320b9f7b152a5ad53c07` |
| `assets/pixel/ui/squad_dossier_d413/knight_thumb.webp` | `477362278bc0fcf91101581bfbae1b6636e5ea0f22987c714e509cc9826799e4` |
| `assets/pixel/ui/squad_dossier_d413/mage_thumb.webp` | `3fcc584f76ca6956f5284c950f0e773817b8fa3848c553e6dafbac19d930e7a9` |
| `assets/pixel/ui/squad_dossier_d413/ranger_thumb.webp` | `5d5ca29b4bbbfaafbaf61b34aac4cf1da1c0ae94f6b13f54b8d98f9c64f6b2a7` |
| `assets/pixel/ui/visual_pass_v6/bone_warden_card.webp` | `d870a809f2e1d9a5162d525c24d6ec3019853749fe71366d988ace16f0071f68` |
| `scripts/dev/act2_gateway_storyboard.gd` | `a7dc85be9f87107925cbc3ce996dc9c145ca94feb51fafd711f5c79c8901c3b1` |
| `shaders/act2_roadside_foreground.gdshader` | `96cc85965b70ef63dd35c2cece2dca3aab8f509724f0f0460d1628e8ec50f086` |
| `shaders/act2_roadside_wind.gdshader` | `136a8dd7728134fbfa77d8a813b0ed33b4b3dfdc216630e225fdcafacccf60fa` |

## Verification

Godot 4.7.2 isolated fixture with copied exact dependencies, headless scene startup and `scripts/dev/act2_gateway_comic_smoke.gd`: **206/206**. Covers all texture loads, source dimensions, exact existing table resources/materials, all four party/outcome gates, 20 frame/fixture combinations, manual navigation, paused state, 22 s timeline, end hold and replay. Source hash equality checked independently. New art was visually reviewed as source images, but **native GPU motion/composite/text placement and full F5 were not exercised here**. Player F6 visual acceptance pending. No new audio, no real run transition yet. The previous Fate overlay candidate has not received explicit separate visual acceptance.

License: PROJECT-ORIGIN, source/outputs and legacy review remain subject to full release audit; visual approval is not legal clearance.
