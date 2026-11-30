# Cinematic Travel II — Batch 1

Candidate native presentation in the isolated Act II F6 route. No gameplay or Act I resource change. `scenes/dev/act2_travel_batch1.tscn` directly reviews all six outcomes and seven actual party combinations. Z/X scene; arrows branch; 1/2/3 size; Q/E roster; R replay; P pause; H hide interface. The separate full F6 deck also enters the film after the existing resolver succeeds. The film is read-only and returns to offers once on timeout or skip; if an asset is unavailable it falls back to offers without re-resolving.

| Catalog card | Resolved action | Film state |
|---|---|---|
| №1 Колеи на юг | guide | Deserter straightens, transferred purse; wheel remains. |
| | wheel | Wheel rolls out with party; deserter remains. |
| №7 Посевной мешок | save_seed | Purse toward headman; seed and ration stay. |
| | rations | Ration transferred and pocketed; seed stays. |
| №9 Подкова на двери | repair | Smith raises/strikes, buckle returned. |
| | iron | Smith receives iron; bundle ends by anvil. |

All actors use original HD side walk/idle assets, grounded using current frame soles and projected stature at each local depth. Two-step pose cuts, not new skeletal locomotion; movement of props is limited to the staged transaction. Scene-specific camera and forge light. Original approved card faces untouched. Scene authoring profiles `resources/travel/act2/batch1.json`.

## Origin

Original ImageGen backgrounds (1672×941) and character/prop sheets (1536×1024 RGBA), generated 2026-11-30 solely from the following internal card references at parent commit `7bd77fde69bb7e85486801b8f55e8294659130ed`:
- `assets/pixel/act2_southern_road/cards/act2_southern_ruts.webp`
- `assets/pixel/act2_southern_road/cards/act2_seed_sack.webp`
- `assets/pixel/act2_southern_road/cards/act2_horseshoe_on_door.webp`

Brief: original locations, pull back and give continuous lateral ground plane, remove baked people/interactive props, retain palette and architecture. Author 3×2 isolated transparent pose/prop sheets matching card NPC identities, adults with natural proportions. Keep ruts crouch-with-wheel source pose but do not use in film (would duplicate independent wheel). Preserve original sheets and plates losslessly in `assets/source_archive/act2_travel_batch1/`. Repack with `python tools/art/pack_act2_travel_batch1.py`: 1280×720 high-quality WebP plates, alpha-isolated trimmed cels with minor low-alpha noise removed, aspect ratio preserved; source remains intact. No external intake. Commercial release audit still outstanding.

## Verification

Godot 4.7.2 headless:
```
godot --headless --path . --script scripts/dev/act2_travel_batch1_smoke.gd
TRAVEL II: 1544/1544 checks; 0 failures
```
42 combinations, true resolver and roster; timed stage samples, frame soles, camera coverage, six physical branch states, reset visual state, no economy mutation by sampling; six full-deck fixtures and double-skip guard. This is self-check, not a human playtest. Native window, pose continuity and contact quality require player review; no native display available here.

Full deck regression: `godot --headless --path . --fixed-fps 60 --script scripts/dev/act2_southern_road_deck_smoke.gd` — 3157/3157 checks, no failures, victory over Gart with 20.125 HP on Ranger (same baseline).

License preflight: DEV; 367 changed resources, 367 registered paths, 0 errors, 8 existing legacy warnings.

## Direction and staging correction — 2026-12-01

Player reported backward walking and heroes hiding the animated interaction. Exact current HD atlas source SHA matched the repository; all three roles' original idle/walk art is right-facing. The old constant mirror was incorrect, and stop coordinates put the party in front of the NPC. Now signed horizontal velocity controls facing, resting heroes face the NPC, the lane approaches/returns on the clear side, with per-profile clearance edge and gaps. No new assets or shared code changes. Transfers attach to the side of the participant facing the NPC; wheel rolls alongside the waiting hero, and iron starts on the anvil within the protected action zone.

Godot 4.7.2 headless `godot --headless --path . --script scripts/dev/act2_travel_batch1_smoke.gd`: **5960/5960**, zero failures and no script errors. All 42 party/branch combinations, 13 time samples, checks for exact opaque silhouette bounds outside interaction zone, correct facing from movement, NPC visible during exchange, non-overlapping waiting heroes, and full-deck fixtures/skip. Visually inspected 30 geometric static composition samples exported from runtime coordinates and exact sprite textures (no native shader/audio/UI rendering). Native window and animation continuity require player repeat review. No art, gameplay or save changes.
