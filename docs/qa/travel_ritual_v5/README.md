# Travel V5: toll, moon seal and echo crypt (2026-11-28)

**Approved and live in production (2026-11-28).** [Production QA](live.md). Pull main; open `scenes/dev/travel_ritual_v5_preview.tscn`
and F6. Z/X changes scene, arrows outcome, 1/2/3 size, Q/E composition, J
Jack, P pause, R replay, H HUD, M audio.

- Bone Tax: actual toll post at the gate, guard stands beside it at the
  party's scale. Registered receiving and defeated poses, small coins/blood
  and dish, guarded road, four original outcome IDs.
- Moon Seal: moonlit ruin, palm-sized seal on a fixed low altar, a separate
  brazier for burning; pickup, sale, burn or pass, without inserts.
- Echo Crypt: sealed architecture, physically registered midpoint/open
  door cels, offering and outcome props. Exact nine kept/forced/plain/leave
  outcomes from Batch03; no reroll or gameplay effects inside the preview.

Three 1280×720 continuous bases. 6.6s, shared HD actor/standing gestures and
adult Jack, calibrated ground routes, local light and wet floor contacts.
All three of these scenes are approved and live: 16/24 live; previous rescue
batch remains staged (3), 5 unstaged.

## Evidence

Godot 4.7.2 isolated import/preview launch; 51 contexts / 3,967 checks /
zero failures ([log](smoke.log)). Includes all 17 resolved action IDs,
party/Jack variants, sampled actor and prop scale, scene bounds and local
patch/action logic. [Sampled compositions](samples.jpg) use actual Godot
texture, transform, pivot, modulate and z-order samples; live shader output
and audio are not reproduced. Player approved the F6 preview; integrated F5 visual/audio review pending.

## Project-only art provenance

Pinned project source: c9fdbeff5c0c88b597333b930d03e5f5ee438a12,
original Batch03 scene_07_bone_tax, scene_09_moon_seal and
scene_10_echo_crypt master/outcome art, approved relic continuous plate
and prop references. Generated wide compositions retain the location
identity with human-scale scenery, free clear paths and no party/UI.
Guard and door edits use the corresponding new registered crop; only the
localized worksite motion changes. Props are independently repainted from
the project outcome/atlas references, not imported from other games.
Lanczos resized plates to 1280×720 WebP q90. Guard local patches 201×327,
crypt door patches 220×281; edge feather 5px, receiving arm masked locally.
Prop alpha cleaned (40–248), fit within 184px used size of each 192px cell,
768×384 WebP q93. Existing HD sprites, scene shaders and audio reused.
No external reference/assets or dependency introduced. Project-origin
development review is not a release clearance; historical rights audit open.

Generated source SHA256 receipts:
- Toll plate: `ac9e5c988f8201595ccbc19b173fd1e0b02c30c2af3d28979c3a6adc103314fc`
- Moon plate: `31eef8103b60e550072ffc543d458664c838ae3f6d34a6e28226d577d167ed57`
- Crypt plate: `cd9eb4c421f3f1ca4b5fbe600a7d2e709b61a7aab62de4a67f2f644b78b9de60`
- Guard receiving: `600f7628c6b1c20e2feee40a6174bb6c1381c95a6675bf4ff8e878908b836ea6`
- Guard defeated: `6ceb0c1abdf8a5e0c7b92ca06562470820d7831203213e9c8bf2dbda309d697b`
- Crypt open: `110f58c246b4e4a7862ef362da62a5c9b161bb8f4d4e52a75e78e9e0da663c25`
- Crypt midpoint: `65d070c3fbcf3b2380179d8dfc807ada3d22fc281f30ee6a7be80e4626c0d020`
- Props atlas: `c68353b2d79d3f9af47e019cd900c0e36a64aa50286554ca7e406dd9aefe6d77`
