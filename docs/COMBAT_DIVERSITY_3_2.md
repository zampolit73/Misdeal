# Combat Diversity 3.2 — Guard Kennels original hound animation candidate

2026-12-07, base `f5c158e`. Continue 3.1 using recommended **B as a reversible QA direction only** (not an owner choice). The two hounds still use their previous stand-ins in real battles until the role/physical contact integration is reviewed.

## Delivered

- [Original 25-pose source and provenance](../assets/source_archive/combat_diversity_kennels_hound/README.md): armoured bone mastiff, broad rib silhouette, unblocked articulated jaw, independent tail and four legs. Distinct authored idle 4, walk 6, bite 6, hit 3, death 6; five clear slots.
- [Export script](../tools/art/pack_kennels_hound_b.py) and exact [technical report](../assets/source_archive/combat_diversity_kennels_hound/export.json): 576×480, 96×96 cells, binary alpha, common scale, floor y=92, 25 material hashes, no duplicated cel. Original alpha noise removed during packing, source unchanged. Lossless WebP b64 round-trip pixel exact.
- Isolated F6 Act I → **АНИМАЦИИ** → search `diversity32` → **КОСТЯНАЯ ГОНЧАЯ · B · 25 КАДРОВ (QA)**. All five states, right/left simultaneously, actual stand-in sprite display factor 1.25×0.84×1.049 and ×3 inspection, pause/resume and frame controls; B arena as unselected preview background. The shared library's strict atlas gates are reused with no new registered role or cache mutation.

## Evidence and limits

Godot 4.7.2 local headless import; `KENNELS_HOUND_SMOKE_PASS` (five states, four actual AnimatedSprite2D, 25 strict cels, both facings, pause/step/resume, isolated route, no live registration), `OPT4_QA_HUB_PASS` 470 routes. Actual generated source and technical atlas visually checked on dark matte at 2×: silhouette readable, jaw open at preparation and closes on next pose, independent feet/leg positions, grounded decreasing death silhouette. Walk/attack cels have some mouth/paw angle variations; actual natural gait and contact are not established by unique hashes or static inspection. Native framebuffer absent locally; dedicated native gallery CI requests 25 actual 1280×720 selected-cel frames and hashes. Gallery capture is not motion/audio or battle acceptance.

No change to any existing battle/hero/resource/stat, F5, card draw, reward, save, approved Battery B/Orchard B or Kennels art alternatives. Source and atlas development registration does not change the commercial release gate.

## Next

Generate complete matching 25-pose B handler separately, with no attached leash, one coherent ordinary strike and distinct command cue. Then introduce an explicitly isolated role-pair battle route: exact existing Kennels A/B/C mechanical definitions and collision envelope, correct authored foot/bite timing, real contact, labels/HP placement, and matched natural combat regression. Keep all previous routes and 14.4 lifetime/rights lane.

Rights diagnostic: full immutable-baseline inventory unavailable in shallow checkout (exit 2). Separate HEAD-delta diagnostic with the unchanged registry checks: 5 changed resources, 798 registered paths, 8 legacy warnings, 0 errors. Full-history CI must re-run the committed revision.
