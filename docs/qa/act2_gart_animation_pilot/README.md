# Act II · Gart XIII — full human combat animation pilot

**Follow-up:** user tested the boss and reported he was too easy. The exact atlas is now shared by the full deck and isolated pilot, and difficulty is revised below; the initial preview record is preserved for provenance.

Continuation after the XIII background review is treated as acceptance of the **exact** existing plate and floor, not independent evidence of native-window review. All 22 distinct Act II F6 deck battle arenas are now connected (3 previously native, 19 per-card profiles). No other backdrop was redrawn. The new Gart character is a separate candidate: only the `g` slot in the isolated XIII pilot becomes `resources/units/gart.tres`; ordinary deck still uses the previous shield body until approval.

## Native review

Open `scenes/dev/act2_arena_gart_pilot.tscn` with F6. «АНИМАЦИИ ГАРТА · 25 КАДРОВ» displays the strict runtime SpriteFrames at 1.25× and 3.5×; choose one of five clips, hit/death/attack restart with each click. Back to XIII, both original encounter branches. Pick solo/duo/trio. First wave unchanged (shield and crossbow); second wave Gart + crossbow, or Gart alone if deserters left. Stats, range, attack interval, speed, collision/separation, camera, deployment, reserve, and outcome flow unchanged. Gart is a living human melee role with the inherited human sound/footstep/death routing; no shield, skeleton, helmet or new combat abilities. The normal deck's Gart remains provisional while this preview is pending.

## Original source and technical preparation

ImageGen original 2026-11-30. Internal references only:
- `assets/pixel/act2_southern_road/cards/act2_gart_xiii.webp` (approved XIII B, axe), blob `45bf10d6f993b256154e61e67ecf5b3044fa2854`.
- `assets/pixel/intro/act2_gateway/gart_mill.webp` (approved human identity), blob `aa974507a12c8a5210a37e590db3f4905caa1c6e`.
- `assets/pixel/units/act2_golden_harvest/royal_deserter_shield.webp.b64` (native style, grid, scale), blob `70ae7d9631c1dd6961f3ce66ab35a6fe8dbf36fb`.

Brief: one bearded curly-haired man in patched, ragged olive-brown cloak, burgundy scarf, tunic and belt pouch, holding the same compact woodcutter axe. Right-facing detailed dark-fantasy pixel art, whole body in 6×5 transparent grid. Four idle, six walk, six attack (lift/overhead/downstroke/recovery), three hit, six slumping/falling/dead poses, five clear cells. No external art, weapon swap or cloned filler. Original PNG `exec-9339e258-aea7-467f-b98b-814d4a52b428.png` 1374×1145, SHA256 `b7a1180005536e846b13c4f07bdec595305832c799c41e6debb53324b241ee14`. Source retained in five **pixel-exact** lossless 1374×229 RGBA WebP rows, `assets/source_archive/act2_gart_animation/{idle,walk,attack,hit,death}.webp`; concatenated decoded source RGBA SHA256 `cfd0870f4994d46cd251f3e1c92de997459b09c10544f74332b2e00be640f5d6`. Archive excluded from Godot import via .gdignore.

`python tools/art/pack_gart_atlas.py` verifies reproducibility without rewriting. Threshold alpha >16 to identify 25 main connected components, keep pixels near each component (two-pixel dilation, alpha ≥5), remove detached noise, crop, resize each at the common factor 0.39 using LANCZOS, zero alpha <10, horizontally center, align bottom ink to exclusive y=93. No individually normalized poses, no additional drawing, no synthetic intermediates. Strict 576×480 RGBA grid, 96×96 cells; idle 79–83 px ink → 98.75–103.75 native screen px at 1.25×. Maximum cell content 88×83, fully padded; each occupied cell distinct and remaining five transparent. Runtime `assets/pixel/units/act2_golden_harvest/gart.webp.b64`: SHA256 `4d2a170c32b372ba4564c6dd0d3365f22705788f1c2747d8f011039d61d7c453`; decoded lossless WebP SHA256 `4a448abbc17f4bc493fcfbf6892f0994be8ccf6f3a58cea5f240eecb2e2aecba`. Source and runtime registered under PROJECT-ORIGIN. Commercial release audit remains outstanding.

## Verification

- Godot 4.7.2 headless editor import OK. `godot --headless --path . --script res://scripts/dev/act2_arena_pilot_smoke.gd`: **2329/2329**, 64 actual Battle setups, 22 completed trio battles. Both XIII reserve branches completed naturally (2→2 and 2→1); actual Gart role/strict human atlas, 175/15 trio stats, original movement/range/body, native height/sole, and return checked. Test exercises real animation review and back buttons, five clip counts, 25 distinct padded cells on common sole, playback, and no campaign progression.
- `godot --headless --path . --script res://scripts/dev/act2_southern_road_deck_smoke.gd`: **3137/3137**, nineteen exact per-card ordinary deck profile fixtures including XIII, which retains the shield proxy until acceptance.
- Source reconstruction verifies the exact runtime RGBA; packed contact sheet visually checked. License preflight: 282 changed resources / 282 registered paths, 0 errors, 8 inherited release warnings.
- A separate headless battle probe exported actual Wave II sprite textures and transforms, including Gart flipped toward the player. Static composite against XIII inspected for human scale/contact; the disposable probe exited without teardown (resource warnings), not the smoke runs. No native-window visual approval: player reviews the full animation pack and both supported boss branches in the existing F6 scene. After confirmation replace the `g` slot in the normal deck, retain temporary shield roles for other actors until their own art is ready, then continue Act II living enemies and Travel.


## Follow-up — boss balance pass (player: «Гарт очень лёгкий»)

New shared `gart.tres`: trio base HP 340 (was 175), hit 22 (15), interval 1.0 (1.15), range 60 (54), speed 78 (65), splash 72 world px around primary target / 45% damage to nearby living heroes only. Existing solo/duo enemy multipliers apply exactly once. New explicit `has_enrage_phase` is false for all other roles; true for Gart while `is_boss=false` preserves the human art/size. At ≤50% HP, if alive, once-only ×1.25 damage, ×0.82 interval and ×1.15 move speed. No new units summoned, no alteration of wave counts, route facts, Act I boss, cards, rewards, saves or art. Card action, wave intermission, enemy label and phase status describe threats. The no-escort branch remains easier.

Balance fixtures: real Battle, Godot 4.7.2, fixed-fps 60 at **Engine.time_scale=1.0** for XIII; seed 713, standard review Knight/Ranger/Mage, no upgrades, initial default assault. These are limited reproducible outcomes rather than a player win-rate estimate. Earlier 420/26 and 350/23 candidates were too punishing for duos/full seeded route and were not shipped. Final observed combined survivor HP at result (zero for fallen members):

| Party | Escort | Before (old) | Revised (new) |
|---|---|---:|---:|
| Solo Knight | yes | 223.6 | 110.8 |
| Solo Knight | no | 255.6 | 155.2 |
| Duo | yes | 176.4 | 45.9 |
| Duo | no | 212.4 | 72.9 |
| Trio | yes | 196.0 | 35.25 |
| Trio | no | 236.0 | 131.0 |

Trio additionally won with Formation and legal spread at intermission (35.25 HP in this fixture). Seven real XIII fixtures, 459/459 assertions: shared source resource, party scaling, exact branches, live phase, damage/stats, arena/floor, full 25-frame preview, unchanged Act I and result return. `godot --headless --fixed-fps 60 --path . --script res://scripts/dev/act2_arena_pilot_smoke.gd -- --gart-only`. Full deck including seeded route 713: 3137/3137, actual XIII at 1× with Formation/spread, no injected wins/health/loot; lone Ranger ~20 HP, epilogue reached. GUT `test_boss_enrage.gd,test_party_scaling.gd`: 13/13 tests, 63 assertions, including true Gart cleave proximity/ally exclusion, no lethal/double phase, exact threshold, legacy Bone Warden and hero exclusion. No native-window balance approval yet.
