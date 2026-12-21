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
