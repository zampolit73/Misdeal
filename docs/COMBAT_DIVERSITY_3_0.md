# Combat Diversity 3.0 — native visual baseline and role art gate

2026-12-07. First technical-art/QA increment, not an artwork delivery or an approval. Base `e1d3f2982c040c4e1c34c55a5fae3ddf4aff66c8`. 2.x experiments present; 2.6/2.7 results pending at start. **Verified Ferry 2.5:** exact main 3a7cfcb [CI 47764879737](https://github.com/zampolit73/Misdeal/actions/runs/47764879737), 2227/2227, 120 natural fights/40 triples, 467 live F6 routes. A/B/C 40 wins each; human loss 1005.4/899.4/879.4; B/C 10 completed pulls each. C 10 attempts, 4 ordinary hits/34 HP, zero hits after confirmed live-to-live redirect. Partial behavior, pressure hypothesis not established; diagnostic only. [Actual cases](qa/combat_diversity_26/cases.json). Court green; broad smoke cancelled by later revision.

## Native evidence

Independent workflow [combat-diversity-native.yml](../.github/workflows/combat-diversity-native.yml) captures the real F6 routes below in Godot 4.7.2 with a real Xvfb/OpenGL window, fixed 60 fps, 1280×720, seed 713, Ranger/Knight/Mage + real Jack, default legal deployment/Assault. Both authored layouts for each main candidate, plus three Kennels art alternatives in layout 0. This intentionally compares visual presentation, not equivalent difficulty across different encounters. Diagnostic C variants are not accepted; Battery B kept as reference because C harmed solo viability.

| Scenario | Route | Actual role visual work still required |
| --- | --- | --- |
| Weaver | diversity22:weavers_staged | net thrower and cleaver: clear held net, release and normal strike |
| Armory | diversity28:armory_c | empty cursed plate, weighty sweep and distinct recovery |
| Battery | diversity23:battery_b | artillery operator and physically legible bolt mechanism |
| Orchard | diversity25:orchard_c | living slinger, living ambusher, recognizable sling and blade |
| Kennels | diversity27:kennels_c | distinct quadrupedal bone hound and undead handler |
| Chapel | diversity24:chapel_c | blind servant and distinct guards, grounded floor light |
| Caravan | diversity21:caravan_c | actual rider/horse scale, travel direction and hoof contact |
| Ferry | diversity26:ferry_c | living hook carrier, visible chain and guard strike |

Kennels alternative routes diversity17:kennels_a/b/c are **not selected**. Battery/Orchard exact selected B plates remain. Other art temporary. Capture PNGs directly from root viewport; preparation and result required per case, first observed controller phases and 2/4/6/8s samples when reached. Never force a phase, manipulate an actor or claim a missing phase is observed. Manifest records exact actual role, UnitData, SpriteFrames path (if resource-backed), feet, radius, HP and animation state, phase ID, elapsed and result. Validator checks route/layout set, file uniqueness, exact PNG dimensions, revision and frame counts, writes SHA-256 manifest. Static evidence and dummy audio are not motion/audio acceptance. No screenshots of generated concepts or fabricated frames. Native run not yet observed.

## First original role package: Kennels

Prioritize bone hound + handler because both hounds currently use humanoid stand-ins, a severe silhouette/scale mismatch. Design and art direction: a low quadrupedal silhouette, skeletal rib cage and skull, believable load-bearing fore/hind legs, distinct from upright undead. Handler reads as a biped with leash/command gesture, no duplicated existing bailiff silhouette. Dark-fantasy pixel clusters, restrained palette and no neon baked bloom. Feet contact actual floor and movement faces actual travel direction. Do not alter hit windows, body radius or mechanics merely to fit art; review footprint and silhouette separately with actual scene. Use D238 25 distinct authored poses (idle4/walk6/attack6/hit3/death6) in the existing 6×5 96×96 contract with five clear cells; if quadrupedal fit needs a new canvas, document and review that change before implementation. No repeated translated poses sold as animation. Maintain exact source, origin, derivatives and rights registry. For new/replacement card/arena art show distinct D168 options in native context, preserve owner selection and rollback. Three existing Kennels alternatives remain reversible; no choice inferred.

## Gates

Before campaign: inspect native PNGs at 1× (readability/overlap/feet/scale), review actual motion and sound, rerun authentic inherited cohorts, resolve negative pressure evidence and solo losses, obtain exact new asset approval and check slot alternatives/odds/save/resume without changing 12+XIII. No F5, production, reward or save changes in this increment. Separate 14.4 rights lane remains. Native capture and final balance pending; do not call this art complete.
