# Act II · Broken Signpost and White Dust V6 · 2026-12-16

Two proposals for visual review. Campaign base [bd0b83fb](https://github.com/zampolit73/Misdeal/commit/bd0b83fbea51274d6dda5f8ef6666c6d29084256) includes the approved [Red Sails battles](../red_sails_v5.md). Only these two Southern Road backgrounds are considered next. Keep the late light on the fields and the white midday chalk distinct. No campaign or combat edits in this proposal.

## Project artwork

OpenAI ImageGen edits using only the original project plates and the owner-approved False Receipt V5 quay for art direction. Godot 4.7.2 Image.resize Lanczos to 1280×720 and lossless WebP. Results tracked under arena-scale-v6-plates in THIRD_PARTY_ASSETS.json. Existing project rights and release reviews still apply.

All source paths are relative to assets/pixel/battle/arenas/act2_southern_road.

| Input | SHA-256 | Generation |
|---|---|---|
| broken_signpost.webp | dbbfe38222d7e1336a67f5492841d123d528eb8d0693ca01971e51f84beaccd3 | exec-c2996e2b-fb0c-49a7-999d-3beee0631578.png |
| white_dust.webp | 04c66a661df79e0b1c6c9cd9ab9b89fb415f41d017b0a588e031279e48171a8d | exec-09015de7-d4f6-42af-ab42-211f6b25b9cc.png |
| false_receipt_v5.webp | 966c4a107358dd2f48aa53226db1087f6eb525f84cc6b32d95ecf3af03aaa6f3 | Art direction reference |

## Evidence

Use Godot 4.7.2 --fixed-fps 60 --script res://scripts/dev/act2_style_v6_review.gd -- followed by an absolute output directory. Use an isolated user data location. Real deck cards 04 and 22, full party, seed 283. Before and after captured from the same paused battles, with identical transforms, sprite frames and HP. Combat remains within Rect2(110,310,1060,132). Local headless run completed both encounters at 4.47 and 7.68 s respectively. Five actors in the first battle, six in the second. The four local PNG layers omit HUD and transient effects and have simplified floor markers. Native workflow produces an additional eight framebuffer captures. Look at the white road specifically for readability of the health and name overlays. No balance conclusions.

Await review before promotion. Use new battle-only files for approved plates. The original files remain as comparison sources. Avoid merging QA scripts or workflow into main.

## Broken Signpost prompt

Edit image 1, the actual empty MISDEAL Act II game arena. Image 2 is the approved art direction reference ONLY for the brushwork, sculptural values, texture treatment, selective highlights, contrast and dark-fantasy mood. Do not transfer a single object from image 2. Return a single full bleed 16:9 background plate, no UI, characters, text, creatures, fantasy magic, or frames. Maintain image 1's exact camera, perspective, horizon, shape of terrain and layout. High fidelity hand-painted medieval dark fantasy game art with visible controlled pixel clusters and hard broken brush edges, atmospheric depth through layers, varied material wear, no artificial noise or photo look. Restrain tiny detail in the middle. The lower 58 percent of frame must remain a broad continuous open horizontal ground plane EMPTY for the entire width of a side-view tactical auto-battle of tiny 110px characters on a 1280x720 screen. No objects, obstructing shadows, roads dividing the floor, grass clumps, posts or props there. Keep the thin foreground border at the very bottom. The upper 40% contains all the story. Southern road, BROKEN SIGNPOST. A cool wind has just swept a rain squall over the autumn harvest fields. A gap in deep blue-grey cloud throws low golden late-afternoon light sideways across stubble, distant hill roofs and the dry tips of copper leaves. Cool shadowed foreground with warm autumn umber dirt and restrained broken damp glints in very shallow wheel tracks at the edges, low contrast earthy center; rich darks. Keep the two distinct forks curving away around the central wheat field to the distant inhabited hamlet, a wisp of chimney smoke, the great overhanging oak at left framing the corner. Hero prop, sharply cut silhouette of a modest broken wooden sign at the existing center just above the combat area, one plain arrow pointing left, a jagged snapped-off second board fallen by its base, a short frayed faded burgundy scrap tied on the post suggesting tampering. NO letters. Keep the abandoned cart with ripped cover, wheel and small cask in the far left behind the arena. No torches, no lanterns, no human figures. Do not make the whole thing brown or too dark.

## White Dust prompt

Edit image 1, the actual empty MISDEAL Act II game arena. Image 2 is the approved art direction reference ONLY for the brushwork, sculptural values, texture treatment, selective highlights, contrast and dark-fantasy mood. Do not transfer a single object from image 2. Return a single full bleed 16:9 background plate, no UI, characters, text, creatures, fantasy magic, or frames. Maintain image 1's exact camera, perspective, horizon, shape of terrain and layout. High fidelity hand-painted medieval dark fantasy game art with visible controlled pixel clusters and hard broken brush edges, atmospheric depth through layers, varied material wear, no artificial noise or photo look. Restrain tiny detail in the middle. The lower 58 percent of frame must remain a broad continuous open horizontal ground plane EMPTY for the entire width of a side-view tactical auto-battle of tiny 110px characters on a 1280x720 screen. No objects, obstructing shadows, roads dividing the floor, grass clumps, posts or props there. Keep the thin foreground border at the very bottom. The upper 40% contains all the story. WHITE DUST. Dry, windswept, south-facing chalk quarry in bright but ominous mid-day. This needs to be a lighter key than image 2; it is midday, powdery chalky ivory ground in cool soft dove-gray half-shadow, ochre scrub, rust autumn leaves, a dramatic changeable blue-slate sky, a bright streak of sunlight grazing the fractured upper edges of the chalk on the left and the top of the natural stone shelf on the right. Concentrate contrast on the bright jagged stair path leading up and left versus a strongly recessed deep cool dark arch on the right, retain a thin lit opening visible beyond the arch. Make the rock faces read as natural Cretaceous chalk, thick ledges with darker flint seams and hairline fissures, sculptural layered shapes, dry atmosphere. Tiny stream of pale chalk dust being blown horizontally OFF THE HIGH RIDGE, not onto the combat floor. Restrained ground texture: large coherent patches of light gray ochre limestone dust, subtle shallow uneven tracks and embedded flint flecks, a broad soft band of cloud shadow across the front of the arena so game sprites will read. No snow or ice, water, lamps, glowing effects or buildings. Preserve the dry chalk road, original layout and vegetation at the outer edges.

## Deterministic replay

Run scripts/dev/act2_style_v6_trace.gd with --headless --fixed-fps 60 on this QA branch. The two Red Sails encounters use the earlier images from assets/pixel/act2_red_sails as controls, then the new production textures. The two candidate encounters compare the current production art with V6. For each pair choose each hero in turn as leader of a full party. Record simulation time, wave, combat and result flags, per-unit role, team, position, HP and survival on every process frame until completion. The comparison checks the simulation data only. It is independent of camera, HUD and visual fidelity.

| Encounter | Knight | Ranger | Mage |
|---|---:|---:|---:|
| Broken Signpost | 316 | 537 | 360 |
| White Dust | 509 | 748 | 509 |
| Closing Market | 1058 | 1038 | 860 |
| False Receipt | 495 | 499 | 522 |

The 12 pairs matched over 7,451 samples in 24 battles. A second run gave the same counts. The test uses seed 283 and normal planning. It does not cover all party combinations or plans.

## Native Godot 4.7.2 review

Both GitHub captures passed at 1280 × 720. The DEV inventory in each run covered 927 of 927 paths with 8 warnings on legacy material and 0 errors. Both ZIP digests and all 26 frame hashes were checked. The eight transparent actor layers matched local captures byte for byte.

| Run | Source | Artifact | ZIP SHA-256 | SHA-256 manifest |
|---|---|---|---|---|
| [Red Sails V5](https://github.com/zampolit73/Misdeal/actions/runs/49655391648) | 71231836 | 16935595917 | e4c5a9b6ec5a42a4bd1b241ef38a0d7672e31c2f1d7381a9f9472cc3ce6738cc | [14 frames including V4 controls](v5_frames.sha256) |
| [Southern Road V6](https://github.com/zampolit73/Misdeal/actions/runs/49657425696) | 0ac09e09 | 16934234011 | a30e43d7ea71fb4a4b3276f42268131e696ea18dc8a4657abcd083986db254ac | [12 frames](v6_frames.sha256) |

The V5 capture uses the review build. The two textures adopted in bd0b83fb match those inputs. In each case compare the formation and the same frozen pose at 2.3 seconds. The market curtain rests inside the gate. On the quay the left mooring post nearly touches the Ranger's hood during deployment. They separate once the party advances. Keep this edge contact on the list for the next quay pass.

On Broken Signpost the field catches the last sunlight above the combat strip. On White Dust the light ramp and recessed passage are distinct. Character silhouettes remain clear. Floating damage digits have weaker contrast on the chalk floor. Check these in motion before a wider HUD change. V6 remains a visual proposal only.
