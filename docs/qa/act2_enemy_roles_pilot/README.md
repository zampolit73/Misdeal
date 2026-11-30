# Act II — human enemy role pilot (2026-11-30)

## F6 review contract

Open `scenes/dev/act2_enemy_roles_pilot.tscn` and press F6. Two full animation previews (actual 96×96 SpriteFrames at normal 1.25× and enlarged 3.5×), three battles on already accepted arenas, 1–3 heroes. No game save, campaign progression, new card art, arena edits or Gart changes. Candidate rosters are confined to the isolated pilot subclass.

- №17 «Свист с вышки»: native target/index, eight seconds; the former crossbow spot is a bow scout. Existing `quiet_road` fact remains the ordinary card contract.
- №39 «Сигнальный рог»: same target/index, eight seconds, same second wave. Timely intercept reduces the reserve 2→1; otherwise 2. Both branches retain the existing card contract.
- №24 «Три удара по камню»: first shield wave unchanged; second wave crossbow + field medic (replaces second shield); select «Охота» to prioritize the healer. The medic calls the existing support timer, ally-only heal and link feedback. Heals each living wounded ally in range, never self or enemies, then waits three seconds. Native support link and heal audio are reused; new Russian label «ЛЕЧЕНИЕ» instead of the skeletal bell label.

Candidate base stats (existing party multipliers apply, no tier proxy override for authored new roles):

| Actor | HP | Hit | Interval | Range / minimum | Speed | Support |
|---|---:|---:|---:|---:|---:|---|
| Scout | 53 | 8 | 1.25s | 210 / 75 | 90 | existing encounter clock |
| Medic | 60 | 6 | 1.45s | 48 / 0 | 64 | 18 HP per nearby wounded ally, 205 px, 3s |

These are first playtest values, not accepted balance. Existing catalog, wave positions, route facts, reserve timing, reward and ordinary roster remain unchanged. On acceptance, map the new exact resources to those three IDs, then consider trapper/flanker and Travel.

## Art, provenance, reproducible packing

Misdeal project / OpenAI ImageGen, 2026-11-30. Original generated sprites using registered internal references only at parent `7f8d221484c13d0db1ad204a66ed6d6fa72ff782`. Scout reference: road deserter crossbow atlas, Gart atlas, #39; medic reference: shield atlas, Gart atlas, #24. Scout brief: light worn moss-green leather cloak, faded rust hood, practical boots, small visible brass signal horn at belt, quiver, short wooden bow; six distinct draw/release/recovery positions; no separate projectile. Medic brief: pale canvas hood, dusty gray-beige cloth, muted olive leather, conspicuous satchel and linen bandage roll, wrapped forearms, short wooden cudgel. Both: exactly six columns × five rows; 4 idle, 6 walk, 6 attack, 3 hit, 6 death; five empty cells; adult human proportions, 3/4 side view right, original dark-fantasy painterly pixel art; alpha, no text, shadows or backgrounds. No external references.

| Source | Original PNG SHA256 | Decoded RGBA SHA256 |
|---|---|---|
| Scout | `3abf7bea63873a498cebeb1d940ad56720b15adf99b22644343e75d861b8e177` | `9c9fa0364f9d497a99bfc5212719e0301210976cdfb6271abc18fc5c4e1caf1f` |
| Medic | `e2d2895812e5ac1ffc19ca38bad98d3a5659c36ab590651ca2bd9a04017883d8` | `5e22fa2ab63cbcb6f2f9a1932475b902007f4e4ea38b89480039f138da42e7e5` |

Original decoded 1374×1145 RGBA preserved losslessly in five 1374×229 WebP rows per role at `assets/source_archive/act2_road_{scout,field_medic}_animation/`; exact row reassembly verified against the original image. No poses invented in packing: connected silhouette (25), edge alpha preserved, disconnected dust removed, common resize factor .38 scout/.39 medic, Lanczos, horizontal centering, exclusive ink sole y93. 576×480 RGBA, 96×96 cells, nearest sampling in engine, five transparent unused cells. Scout idle heights 73–77 px (91.25–96.25 screen px), medic 82–84 (102.5–105 px). Both fit the previous human 90–125 screen px contract.

| Runtime atlas | SHA256 of committed base64 text | SHA256 of decoded lossless WebP |
|---|---|---|
| `road_scout.webp.b64` | `c4d635333b90d3730b7c3546e761155ade0818504880bcf428332899982f64d0` | `8c86020b1f8fbee4195eec36264bcfcc8587ad1da6785143703a944bdcd2923c` |
| `road_field_medic.webp.b64` | `81b08194589c6b19affaf2a857ad23f3ad1fc86960c8fe80410941428980369c` | `028073ed8f8959d91abc144e6c4b9621bd402152918f7ee6270329d8db7f417f` |

Reproduce: `python tools/art/pack_act2_living_roles.py road_scout` and repeat with `road_field_medic`. Exact runtime decoded RGBA verifies. See registry for individual source-row hashes. Static packed contact sheets inspected; native animation aesthetics, audio, balance and timing require player F6 review. PROJECT-ORIGIN, no commercial release clearance asserted.

## Verification

Godot 4.7.2, headless fixed-fps 60 normal game time:
- `godot --headless --fixed-fps 60 --path . --script res://scripts/dev/act2_enemy_roles_pilot_smoke.gd`: 192/192; exact added roles, arena and geometry, strict 50 unique/padded frames, actual animation review controls, all four real trio battles resolve victorious, ordinary-deck comparison. #17 and #39 naturally intercepted; #39 reserve 1, clock-expired fixture reserve 2. #24 reserve 2, real healing 18 HP; controlled ability fixture checks ally-only exact amount, cooldown/radius and native Hunt priority, restores all HP/positions/cooldown before combat resumes. Ground contacts remain within existing boot band. Native window NOT RUN.
- `godot --headless --fixed-fps 60 --path . --script res://scripts/dev/act2_arena_pilot_smoke.gd -- --gart-only`: 459/459, seven actual XIII battles, unchanged Gart balance and full art.
- Ordinary deck regression, same fixed-fps command with `res://scripts/dev/act2_southern_road_deck_smoke.gd`: first pass 3134/3136 (XIII lost with Gart at 4 HP and epilogue not reached); baseline 7f8d221 with the five touched existing scripts restored 3137/3137 (Ranger 20.125 HP), then exact candidate rerun 3137/3137 (Ranger 10.125 HP). Earlier battles, validated ordinary rosters and geometry pass. Close-fought full-route XIII result varies even with the same route seed; no claim of deterministic victory, no Gart tuning in this role package. Actual separate Gart fixture passed. Player balance review remains important.
- License preflight: DEV 296 changed resources / 296 registered paths, 0 errors, 8 preexisting warnings.
