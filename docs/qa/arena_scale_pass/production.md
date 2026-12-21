# Act I · approved arena scale · 2026-12-16

The owner selected Armory V3 (wall pennant and shelf) and Laboratory V2 for main. [Source and generation notes](https://github.com/zampolit73/Misdeal/blob/2aca99e75d39e272a652f9ffa9d748986c36ad28/docs/qa/arena_scale_pass/v3/README.md) include the project inputs, review history and provenance. The 1280×720 lossless WebPs are byte-identical to that revision. SHA-256 is registered in THIRD_PARTY_ASSETS.json. Internal project use under the existing rights review. No release change.

The campaign scene overrides the inherited Armory B plate and label. Its material applies a 25 px vertical offset to the local forge coordinates. F6 B retains zero offset. Laboratory uses the existing encounter-specific texture lookup. No change to heroes, units, combat bounds, tactical positioning, shared arena IDs or balance.

[Pre-adoption capture](https://github.com/zampolit73/Misdeal/actions/runs/49647050639) used the exact candidate art and the equivalent local shader shift. Twelve native frames, including a closed eight-second loop. On the integration tree, Godot 4.7.2 headless scripts/dev/arena_scale_pass_smoke.gd passed 77/77 including production plate selection, static mode and fire alignment. The campaign planning probe passed its 22 encounters and wave handoff, with an object cleanup warning and retained resources on exit.

F5 check both encounters during planning and the first exchange. Compare the grate to the unchanged B review in F6. Next independent review covers the closing market and threadbare theatre. Keep the next pair off campaign routes pending review.

## Death Wager V1 · 2026-12-21

The owner approved the static betting hall after seeing the actual campaign scene at 1280×720 with Ranger, Knight, Mage, Jack and five enemies. Use the same lossless WebP as the preview. The table, spectators and central card are baked into this image. No changes to combat, orders, rewards or UI. Recheck the balance behind the upper-right orders panel and the archer bars at deployment before any future art revision.

OpenAI ImageGen used the project's arena_redraw_v2/ossuary.webp at c7a98a7982a29b83c859e044bb95b96a711003c3 and the project's Misdeal_Wager_Motion_AB.mp4 comparison frame for scale. Source exec-43ee25dc-50d0-4dfd-a0f3-f99b4f56bc00.png SHA-256 3d732e0ee1222ffc91314d673c9c0f8d5a74df945f5e213d9d38bde6460d0696. Resized to 1280×720 and encoded losslessly. Runtime digest in THIRD_PARTY_ASSETS.json. Existing project rights review applies.

Verify in F6 by switching from Ossuary Gate to Death Wager and back. In F5 check the field, opening orders and melee contact. The old mask and foreground belong only to the original plate, including its fallback path.

Local Linux Godot 4.8 check against 941cc661 game code with this patch. Arena scale 76/76 and campaign planning 22 encounters plus wave handoff passed. Native 1280×720 frames 60, 120 and 160 at fixed 60 Hz, seed 713, match the approved local prototype byte for byte. Living arena tests 8/9 including Gate → Wager → Gate and combat parity. The same eleven V3 mask regeneration comparisons also fail in the unmodified mask test on 4.8. Recheck on project 4.7.x before changing any masks.

## Bone Shepherd V1 · 2026-12-21

The owner accepted the in-engine Dead Pasture preview. Use the original approved lossless 1280×720 WebP for bone_shepherd only. No cemetery mask, new VFX, collision changes, sprite edits or balance changes. Graveyard Ambush now uses V2 with the original shader. The card, Grave Bell and Funeral Procession keep their existing art.

OpenAI ImageGen used Misdeal's assets/pixel/battle/arenas/arena_redraw_v2/graveyard.webp and assets/pixel/card_unification_v1/run/bone_shepherd.webp at 21366e6eb03e9af42a56a17e62d10a146fb138c6. Source exec-d36b21eb-6d62-4231-bff8-ff05864a7f9c.png SHA-256 136f79dfa628aaa0e32c3cab76b2a302b64c0d995c0af7af343c28ac7bba1f64. Resized once and encoded losslessly. See THIRD_PARTY_ASSETS.json for the runtime digest. No external artwork added. Release review remains separate.

Local Linux Godot 4.8 on the 45dc2981 game code with this change. Arena check 84/84 including approved pixels in both formations. Original Shepherd smoke scene completed all 54 combinations with 13 whistles. Verified warning, rush, expiry and cancellation on leader death. The legacy idle animation fallback still substitutes the preceding pose for transparent frame 3 in the smoke test. Watch for crowding at melee contact in the full party with Jack. No changes to combat staging in this pass.

Native comparison against the approved prototype matched all 13 PNGs byte for byte at 1280×720, fixed 60 Hz, seed 713, Ranger, Knight, Mage and Jack. Captures include the field and twelve battle frames from tick 36 through 260.

## Crypt Guard V4 · 2026-12-21

Owner selected the in-engine V4 formation with Ranger, Knight, Mage and Jack facing the guard and two bone thralls. The generated project crypt (exec-7a1a72b1-3ff6-421d-8cc8-d41a0f66febe) retains the chained gate and open nave. The sarcophagus was removed. The red mark uses the right standard from assets/pixel/table/d416_clean_center/table_clean.webp with extra fabric around the D416 crop (1106,62,88,138), scaled to 58×91 and lit for the combat overlay. Approved 1280×720 PNG SHA256 ecc1c5548ea62cb721a473894d298a5ab4051e75cf939434939665631fbe8125. Runtime lossless WebP pinned in THIRD_PARTY_ASSETS.json.

Check crypt_guard during planning and first contact. The original crypt motion mask must stay off this static painting. Select the default crypt without an encounter ID to verify the original art and lighting. No encounter data changes.

## Bone Patrol V3 · 2026-12-21

Owner selected the gallery with a wooded ravine and the D416 standard below the dialogue. The project gallery (exec-67022c1f-e20e-451d-b25a-6c44f2ee8081) received the forest opening from exec-9983aca0-2408-4fdc-b952-56d1633cba67. V3 uses the right standard from assets/pixel/table/d416_clean_center/table_clean.webp (1098,64,104,172), scaled to 62×103 with light falloff at the torn hem. No external art inputs.

Campaign bone_patrol retains its data, three skeletons and crypt audio. The old motion mask follows the braziers and cannot be used on the gallery. The living arena QA capture explicitly selects the original crypt for the mask test. Check the patrol separately via arena_scale_pass_smoke.gd. Compare seed 713, Ranger, Knight, Mage and Jack at planning and ticks 96, 142, 175, 202, 240 at 60 Hz, 1280×720. Approved frame 142 SHA256 efd1400a197c26901be315067b2877d16fd2911ac031bb3e8140ea71a1099004.

## Graveyard Ambush V2 · 2026-12-21

The owner chose the original cemetery with the V1 wet floor. Source: arena_redraw_v2/graveyard.webp (SHA256 80ff09210e99fd50698394c8cba33c83ea814bc356008a5f66154ddf01ac9e39). V1 donor exec-5bfaa650-d312-4bcd-a846-feea099a1295 and transition pass exec-b521c630-8dc1-485c-abd7-2cd874462751 used only inside the paved area. The approved Misdeal_Graveyard_V2_Arena.png (SHA256 bc333719696e2a07e4e1d62beec101e38b9246855189a10c96cb3e8bdcee1b4e) was encoded to lossless WebP. All 1280×720 RGB pixels match. Rows 0–314 match the original.

Use graveyard_ambush only. Preserve the graveyard shader, start reaction and FX toggle. In Godot 4.8 isolated backdrop checks, switching to and from Bone Shepherd, Grave Bell and Funeral Procession restored their own static textures and the default graveyard retained its original pixels. No encounter data changes.

## Ossuary Gate V2 · 2026-12-21

The owner chose a light remaster of the original arena_redraw_v2/ossuary.webp composition (exec-a1cfe382-d74f-4a74-84d9-dc836adbc608) using wet paving from the V1 project candidate (exec-402d5931-6228-4bb3-8b1c-15c25232462b) and the original near parapet. Approved Misdeal_Ossuary_V2_Arena.png SHA256 b8b69894f3a03b99fc16e90947c1e7746ea54556c8896b3a1a02d87c91d3d5d1. Lossless WebP registered in THIRD_PARTY_ASSETS.json.

Check both ossuary_gate formations with Ranger, Knight, Mage and Jack. Seed 713, 1280×720 at 60 Hz, planning and ticks 96, 142, 175, 202, 240. The gate profile animates the plate and foreground together. Switch to death_wager and back to verify that its static hall hides the parapet and V2 restores it. The default ossuary stays available for legacy QA.

## Iron Wall V1 · 2026-12-21

Owner approved the gameplay comparison for both formations. Project source `arena_redraw_v2/iron_wall.webp` (SHA-256 b1ce3b2f46641f06172b84e979d5c2ec7c0bf53da98bbc24c132b670b62a7a88) supplied the gate, forge, heraldry and parapet. OpenAI ImageGen edit `exec-f8605db6-106d-45eb-bd0f-7ea0aa00e12b` supplied only the unmarked paving. The integrated 1280×720 lossless WebP decodes to the same pixels as the approved composite PNG (SHA-256 87a984e6b4ce19940dbefac9937edc66d89557ec20b7241277bf18459c25bc0e). Existing internal-use rights review applies.

Godot 4.8 local Battle capture at 60 Hz, seed 713, Ranger with Knight, Mage and Jack. For both formations compare setup, wave I frames 96 and 175 and wave II frames 75, 110 and 150. All 12 pairs matched outside the animated forge flame (x 94–151, y 263–307). The first capture stopped mid-fight and reported retained resources on exit. Repeating with 120 cleanup frames after freeing each battle finished cleanly. Focused arena profile test passed 110 assertions. Cursed Armory keeps its separate artwork.

## Last Bell V1 · 2026-12-21

Owner approved both formation previews. The original Misdeal artwork `arena_redraw_v2/last_bell.webp` (SHA-256 680fc320874431939884f236b2fe666f603c7a43fb6a80796bb188d7c8eb892f) retains its tower, banners, valley and animation anchors. OpenAI ImageGen edit `exec-095f792b-0c8f-46d9-b790-6ce83f78f49c` provided the replacement paving. The 1280×720 lossless WebP matches the pixels of the approved composite PNG (SHA-256 1f106bababa0342f939dbba82646bc670087951870762bdaef1ca9cbda54e2b6). Internal project use under the existing release review.

Godot 4.8 local Battle scene, 60 Hz, seed 713, Ranger, Knight, Mage and Jack against two raiders and two bellkeepers. Compared setup and frames 96, 145 and 198 per formation. All four alternate frames matched exactly. Differences in the first formation stayed within rows 147–365 of the animated backdrop. The original vertical alignment of the two bellkeepers remains a separate staging review item.

## Firing Square V1 · 2026-12-21

Owner approved both formations and waves. The original Misdeal artwork `approved_d283/firing_square.webp` (SHA-256 ed06c800484f41b249559622a373c7b543573967fd630cd1af913661b7ddbccd) supplied the moon, architecture, cages and banners. OpenAI ImageGen edit `exec-286e800a-de73-42d9-8047-6329c3147b83` supplied the unmarked paving. The 1280×720 lossless WebP matches the decoded pixels of the approved composite PNG (SHA-256 66b3ab1c618fb3ed32f2c9fc39c5a07eba7fcef77fbaa8676b8fe7b1f5aba787). Internal project use under the existing release review.

Godot 4.8 local Battle scene at 60 Hz, seed 713, Ranger, Knight, Mage and Jack. Both formations matched the approved gameplay previews byte for byte at setup, wave I frames 96, 155 and 210 and wave II frames 94 and 155 (12/12). Focused living arena test passed 126 assertions, including the shader source after toggling animation and triggering wave II. The original D283 fallback remains intact.

## Threadbare Theatre · oak stage V1 · 2026-12-21

The owner approved the stage for both formations. Original Misdeal artwork `threadbare_theatre_approved_v1.webp.b64` (decoded WebP SHA-256 6cb6db8138afca085add843833fbf579c00c99f81535a8a2f6266850e102ebe0) supplies the architecture, moon, drapery and stage machinery. OpenAI ImageGen edit `exec-3339584e-9aa9-4403-8877-e7256a36fa28` supplies the oak boards. The lossless 1280×720 WebP matches all decoded pixels of the approved composite PNG (SHA-256 e67c0acf2409110677b16d319b4c9ea1a4e57cd7683ffb79b13ac4045ae7a5ca). Internal use under existing release review.

Godot 4.8 local Battle capture, seed 713 at 60 Hz. Ranger, Knight, Mage and Jack face the Puppeteer and two marionettes. Running the original and campaign stages in preview order matched all 16 reference PNGs byte for byte (both formations at setup and frames 96, 155 and 210). Profile and toggle test passed 135 assertions. The theatre floor exclusion test passed its theatre assertions. Its 11 unrelated V3 mask mismatches were reproduced on the unmodified scripts at aa6df918. The two marionettes still overlap in the first formation.
