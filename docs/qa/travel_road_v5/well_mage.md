# Whispering Well — canonical Mage recovery candidate (2026-11-29)

Player approved the Altar Mage and requested the same character in the magical well. The new six poses reproduce his white beard, purple cloak and crystal staff. Beginning with both hands on the existing rim, he pulls up, lifts one knee, sits on the rim, lowers himself to the path, and rises supported by the staff before walking. Right-hand waiting positions keep the party clear of the climbing lane. Original well, lantern, committed outcome overlays, ripples, sounds and gameplay unchanged. Only rescue_blood/rescue_gold use new art. Other actions (including the existing leave_lost depiction) remain unchanged. `travel_road_v5_preview.tscn` opts in; the already-approved live Well remains the old V5 presentation pending visual acceptance of this revised climb. All 24 locations have an approved production V5 renderer.

Godot 4.7.2 isolated road smoke: 109 contexts / 9,721 checks / zero failures, including six distinct pose bindings, same character across handoff, clear waiting lane, grounded walk, all original outcome/party/replay checks and default approved Well path. [Log](well_mage_smoke.log); [offline sampled layer composites](well_mage_review.jpg) (not native framebuffer). Native F6 playback/audio pending.

## Provenance

Built-in ChatGPT ImageGen, transparent 3×2 sheet, pinned project-only reference images at main `cd7bfaf0f63aaf71abd963c9b7bf4cf0cee746c8`: well source and entry composited crop, previously accepted six-pose Altar Mage design and canonical HD idle cel. Prompt: retain exact white-haired bearded Mage, wet muted violet robes with gold trim, adult anatomy, crystal staff. Six separate right-facing poses: hands grip lip, push up, raise knee, sit astride, lower boots, grounded crouch/recover. Original stone geometry and cool forest lighting reference only; transparent background, no environment or text. New generated PNG SHA-256 `761f7a66d3b24793ae6ae27d1b75a1eb0bf8c2394897c0c2907064c698186353`; prior approved Altar source PNG SHA-256 `ab6aaa08b1d3280c057c592619782952fce32f9dddf0dff95016f2f94894738f`.

- `assets/pixel/travel/batch_03/scene_04_whispering_well/master/scene.webp` SHA-256 `07656206c6737645c63ce0517d2cd51729ce0830d34d45df0716b4c0104356e0`
- `assets/pixel/travel/batch_03/scene_04_whispering_well/layers/entry.png` SHA-256 `4b4a5ae1b96a8dcb27a1f0ff9571c891343fdf0f7147f3eb41e4d57dee3afbac`
- `assets/pixel/travel/actors_hd/side_mage.webp.b64` SHA-256 `ae8b38ac052b8a19e1a9c6be14a5efb824e66b6d61dad6dd763ba4575ddac1c8`
- `assets/pixel/travel/cinematic_v5/rescue_batch/altar_recovery.webp.b64` SHA-256 `7d17d7eef3dad0edaad515341528209468ecdc5dea305b694c6fac3e89ee7ad4`
- Runtime `assets/pixel/travel/cinematic_v5/road_batch/well_mage_recovery.webp.b64`: 864×576, six isolated 288px cells at 96px logical size, uniform 0.465 scale, sub-8 alpha fringe cleared; aligned frame bases. SHA-256 `2e3e68585ea5826de74f8468754c263cc4a1f3617f78d78b101b8489b9a75376`
- Review image `docs/qa/travel_road_v5/well_mage_review.jpg` SHA-256 `34f37488d8692f5c134f956e91427f01564cd8b52f49e3024658f738d51b3b35`

Project-origin only; original reference rights and generation tool terms remain subject to release review. No third-party inputs or new dependencies.


## All trapped Mage outcomes follow-up (2026-11-29)

The player accepted the Black Altar consistency correction. The Well candidate now also uses the same first rim-grip cel at the identical anchor, projection and lighting for leave_lost. At handoff, the physical body descends behind the original handoff_occlusion.png stone front, entirely disappearing within 0.85s; no old painted sink/entry or Mage party actor. Both companions wait clear on the real right path. No new raster; rescue cels, ordinary outcomes, previous approved live Well and game rules are intact.

Godot 4.7.2: 109 contexts / 9,846 checks / zero failures, including same canonical loss cel, actual party, downward movement/occlusion, disappearance and deterministic replay, legacy live loss unchanged. [Log](well_all_outcomes.log). Sampled layer composites for loss before and through handoff and rescue opening inspected; native F6 review pending.


## Production approval — 2026-11-29

Player accepted the complete Well Mage candidate. Existing production Road V5 route opts in only for whispering_well; internal action predicates select the exact two rescue and one loss visual branches. The actual resolved party, committed actions, timing, cue/pause/skip and single return-to-table remain unchanged. Original layers retained; missing atlas falls back to V4. Godot 4.7.2: **112 live contexts / 2,207 checks + 9 missing-atlas fallback checks, zero failures**; catalog set equals all 24 unique V5 allowlist locations. [Log](well_production.log). Native full Act I F5 control run pending; Travel V5 rollout complete.
