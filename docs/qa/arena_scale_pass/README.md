# Arena scale pass · Act I + Southern Road

21 December update. [Death Wager V1](production.md) has its own open steps. The shared parapet checks below now apply only to the original ossuary painting.

The preceding audit compared the first real placement of 44 encounters over
38 backgrounds at 1280×720. This pass changes only the flagged cases:

- **Theatre of Torn Threads:** the first hero steps clear of the painted ladder;
  enemy slots at stage right stay clear of the mechanism, in both formations.
- **Firing Square:** archer positions move into the clear area in each
  formation and the right reserve retains its wide flank in wave II.
- **Ossuary Gate:** the low parapet uses an exact UV-mapped
  contour of already painted pixels, above unit feet and below labels and HUD.
  Triangulated with no added art and samples the same texture and material.
  Formation/bounds remain unchanged.
- **Court of the Mute:** the right formation is separated into two depths on
  the lower terrace. Both enemy orders and roles are preserved; full combat
  floor and player bounds are unchanged. Battle and its 54-case harness share
  the same coordinate projection.
- **Convoy in the Ditch (#31):** finer wagon ruts and a calmer road under the
  units. Same combat floor, source painterly scene and existing state/actors.
- **Bone Warden:** entrance and empty-throne transition checked; no replacement
  or resize. Two Uniforms and the previously corrected mill arenas remain untouched.

## Convoy background provenance

Source plate `assets/pixel/battle/arenas/act2_southern_road/convoy_in_ditch.webp`,
from `52510326bcd1dedf3b10d0e829e13a169f18f597`, SHA-256
`2ac257cd8ef66c9fec06b7e8cc0587c2747cafe02720f227e1bbdecd9cdbd0e8`.
Internal source-only OpenAI ImageGen edit, 2026-12-03, receipt
`exec-e8747d06-f55d-4a34-9998-c2ba8b90f1ab.png`, SHA-256
`e8b5d92d09eb5bd1b430a36556ef21323e272642199028fc1d3e7d1162aa2bfb`.
The edit used only the previous project plate as input. Brief: reduce the
oversized diagonal furrows to quiet, human-scale wagon ruts; keep the autumn
city, cart, horizon, camera and floor footprint. Resize to 1280×720, gently
match saturation, feather the generated road between y325 and y672 onto the
original and encode lossless WebP. Upper landscape, cart and front edge are
pixel-identical to the original. The new runtime filename is versioned; the
prior plate remains available for rollback. No card face was replaced.

## Verify

```sh
godot --headless --path . --script res://scripts/dev/arena_scale_pass_smoke.gd
godot --headless --path . --script res://scripts/dev/combat_planning_campaign_smoke.gd
godot --headless --path . --script res://scripts/dev/act2_southern_road_deck_smoke.gd
```

Godot 4.7.2: 71/71 targeted placement, shared foreground, intro and exact
Convoy pixel/geometry checks. Unit balance settings and save fields were not
changed. Native graphical review: F6 → QA Hub → Battle → choose an affected
encounter; try default/alternate positions, both firing-square waves and the
foreground during drag/combat. Static compositions and headless tests are
not graphical acceptance.
