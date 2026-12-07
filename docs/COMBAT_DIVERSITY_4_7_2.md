# Combat Diversity 4.7.2 — living selected forge B

2026-12-07 · Godot 4.7.2 · exact base `90924895daea000958293400ab48215b847f0b2a`.

The player chose the exact original B forge painting in 4.7.1. This pass adds a restrained **QA-only** living candidate, not a new backdrop or production encounter. F6 → I / БОЙ → `diversity472` / «ПРОКЛЯТАЯ ОРУЖЕЙНАЯ · B · ЖИВАЯ КУЗНИЦА». Both enemy layouts; F9 replay, F10 return. The original static approved B and A/C comparisons remain under `diversity45`.

## Art and implementation contract

- Exact approved 1280×720 B raster, SHA-256 `c4b5a0efdb8ffb0f43483297e44c73acd6f68548a33339787d7f2f11888ca3e4`. No re-export or repaint, no external texture or shader code.
- The new original scene-local canvas shader `shaders/armory_forge_living.gdshader` acts only in x178–326, y187–298; the protected battle strip, window, anvil, armor, UI and all other artwork are not displaced or changed by the shader. The flame-tip region was traced on the actual painted opening above its grate, y208–236, with a soft anchor at the base and warm source pixel gating. The grate remains geometrically fixed. Existing warm flame/stone brightness varies modestly; three small phase-offset ember tracks fade inside the firebox. No foreground particles, added fog, large light disc, battle-reactive flash or floor motion.
- One material, no per-frame nodes/texture generation or gameplay RNG; an eight-second phase-coherent loop driven by the established authored backdrop local time, not shader TIME. The existing disable/pause/result freeze APIs work with the new material; no shared shader, production profile or encounter arena ID change. No performance claim without profiling.
- Explicit scene opt-in and exact plate path/label guard; static A/B/C use the previous path. No changes to battle stats, actors, mechanical geometry, warning/recovery, audio, rewards, save files or F5.

## Evidence

Local Godot 4.7.2 imported full exact main. F6 smoke passed 484 routes; four actual natural battles (two layouts, trio packed and trio + Jack spread) matched the full historical 4.4 case row, including motion and ordered harm digest, warnings, ordinary/sweep contacts, animation cels and results, without modification. **9868/9868** checks, 19953 caption rectangles, zero body intersections and ownership errors, verified source and local animation clock/toggle/pause/terminal freeze. [Exact headless report](qa/combat_diversity_472/cases.json). Independent Python verifier passed.

The native display is unavailable locally (X server socket could not open). That does **not** establish shader compilation, flame visibility, motion quality or pixel identity in the actual renderer. Added [independent CI](../.github/workflows/armory-forge-living.yml) for headless replay and both native 1280×720 real planner fights: five actual phases and isolated source/material native render probes at five timestamps, exact protected-pixel equality, distinct local poses and eight-second loop comparison. Native CI pending; normal-speed human review remains open. Shader code authored for this project; the chosen static texture/master retain their existing registration, with no new art import.

Latest 4.7 exact pre-slot CI [47807481102](https://github.com/zampolit73/Misdeal/actions/runs/47807481102) succeeded. Exact 4.7.1 all eight workflows green, including [slot pressure](https://github.com/zampolit73/Misdeal/actions/runs/47808181580), [native static arena](https://github.com/zampolit73/Misdeal/actions/runs/47808181597), [matched original battles](https://github.com/zampolit73/Misdeal/actions/runs/47808181570) and [broad smoke](https://github.com/zampolit73/Misdeal/actions/runs/47808181539).

## Next

Inspect the moving B forge at 1× in preparation and during the real 110° warning. Compare static B and confirm grate/floor stay still, the fire is noticeable without stealing the warning. Once accepted, use this exact visual candidate in 4.8 isolated actual campaign III–IV slot progression/Last Deal checks. IV untested; production pool insertion requires separate evidence. Preserve F5/12+XIII, Battery/Orchard B, Kennels alternatives and 14.4 rights lane.
