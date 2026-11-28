# Living Arenas V5 · motion pilot (three arenas)

**Stage:** playable QA candidate, not enabled in the campaign. Player requested
further refinement of the arena animations. Preserve the approved source
paintings and living V4.1. No new third-party materials, no gameplay changes.

Open `scenes/dev/qa_hub.tscn` with F6 → **ЖИВЫЕ АРЕНЫ**:
- **Расстрельная площадь** (`firing_square`): the intact cloth of existing
  burgundy banners moves in anchored, phased folds; three painted brazier tips
  bend around the fixed bases. Tattered hems, walls and floor are still.
- **Чёрная переправа** (`black_crossing`): larger localized sea crest movement
  (same registered open-water mask and three independent wave packets), restrained
  moving rain tracks in the distant sky/water masks. No pier motion or new hazards.
- **Ветхий театр** (`threadbare_theatre`): heavier, independent left/right/central
  curtain fold motion inside the established fabric masks, no moved attachment
  points or stage warping.

The new **V5 · движение** toggle defaults on only in these three QA previews;
uncheck it for the original V4.1 at the exact same local time.
**Живой фон** restores the static original painting; **Пауза фона** freezes
the local clock. F10 returns to the hub. Replay resets the preview. Continue
with the actual fight if desired. The other 14 profile IDs, real campaign
battles, boss/phase cues, UI and combat rules continue unchanged. No new nodes
per frame, no additional game RNG and no changes to source texture or masks.

## Evidence

- [Square motion A/B](firing_square_motion_compare.webp)
- [Pier motion A/B](black_crossing_motion_compare.webp)
- [Theatre motion A/B](threadbare_theatre_motion_compare.webp)

These are 24 frames at 8 FPS per clip, cropped from actual 1280×720 software
OpenGL renders of the fragment shader using the exact existing production
paintings and masks (left original V4.1, right V5). They are not Godot
gameplay captures, and the short diagnostic loop can cut at its end.
The shaders were compiled and sampled on Mesa llvmpipe using only GLSL
adaptation of Godot built-ins. [Metrics and source/mask hashes](metrics.json):
72 full-frame pairs across the three, no difference in the protected lower
band Y≥360; Black Crossing also Y≥356. Original shader vs updated shader
with V5 disabled were pixel-identical on all 72 samples. Sampled crops visually
reviewed; the first banner iteration sampled the tattered edge, so its
deformation was narrowed/faded before the damaged silhouette and re-rendered.

Godot 4.7.2 isolated actual AuthoredBackdrop + Profile fixture using the real
three plates/masks: 49 checks, zero failures (toggle, allowlist, unchanged
texture identity, local clock, pause, disabled material, finish/reload).
Added one focused GUT regression; full GUT/production F6 rendering and
performance NOT RUN: no complete checkout or native graphical display in
the current session. Native F6 player motion review is the next gate, then
opt-in and another group of arenas; no campaign rollout yet.

## Provenance and license

Project-authored shader changes, no imported external shader, art, tools or
fonts inside the game. All preview frames derive only from original existing
Misdeal source plates and masks (exact hashes in metrics.json). The previews
are diagnostics, not new runtime assets. Historic material rights audit
remains outstanding; full license inventory attempted but the partial
connector checkout lacks immutable Git baseline. New registry entry exact
hashes, origin, uniqueness, and evidence checked locally.
