# Act II · Sack under Canvas and Sealed Granary · V7

Isolated QA on [2c88ccad](https://github.com/zampolit73/Misdeal/commit/2c88ccad6c15413d56c0ce88d454856d5202d76a). Keep [Broken Signpost and White Dust V6](https://github.com/zampolit73/Misdeal/tree/qa/act2-style-road-v6/docs/qa/arena_scale_pass/v6) separate pending visual review. No production plate or battle code changes.

The test swaps only the backdrop texture of each paused encounter. Check the bag edge against the distant fence, door and ladder against the deployed party, combat labels at 2.3 seconds and final battle outcome. The transparent sprite diagnostics use approximate foot rings. Use the full captures to assess the actual HUD.

## Sources

Misdeal project art in assets/pixel/battle/arenas/act2_southern_road at the above base. Each edit uses its namesake plate and the approved false_receipt_v5.webp style reference. OpenAI ImageGen, 2026-12-16. Technical conversion in Godot 4.7.2, Lanczos resize to 1280 × 720, RGB8 WebP at 0.945. Internal art review only.

### Sack under Canvas

Create ONE wide 16:9 background asset for Misdeal, an original medieval tactical pixel-art RPG. Repaint reference 1 in the EXACT painting technique of reference 2, the approved game plate with the quay. Reference 2 is strictly for rendering and light ONLY. Keep the content and camera of image 1. NO boats, water bodies, quays, docks or sails. Carefully hand-placed hard angular clusters of painterly pixels with lost-and-found edges, layered aerial perspective, rich darks, warm sharp edge lighting on just a few surfaces, weathered materials, grounded, beautiful somber dark fantasy. No soft focus or photo look, no grain filter, no artificial noise, no uniform stippling. Single full bleed game background. No text, splits, UI, frame, figures, people, creatures or magical symbols. Side-on battle screen. Retain broad horizontal FLAT uninterrupted EMPTY playing floor across full width from 43% down to 95% of image height. This ground needs connected broad shapes and lower contrast than the scenery above it so game sprites are legible. Any framing foreground details kept very low in bottom corners only. SACK UNDER CANVAS. An autumn road after rain, suspenseful blue hour. A lonely distant village with a little church and a few pinpricks of amber window light against a tiny concentrated break of pale pink copper light under towering charcoal-blue clouds. Frame scene with the gnarled bare oak on upper left. Follow reference 1: far-off horizon y=21%, weathered fence y=30%, meandering muddy cart tracks with a few wet glints curve back to village. Dark bramble patch at extreme bottom edges. At far right x=79%, y=31%, the story detail is a LOW small heap concealed under frayed, faded oxblood waxed canvas slumped on the ground by the fence. Strong folded shapes, mud along bottom edges. A single SMALL tied grain sack lies horizontally half under the bunched corner. Fix its exaggerated size in original. Its visible end is only 2.6 percent of frame height. It nestles in a contact shadow, canvas drapes with weight over it, warm sky edge on folds. Entire canvas pile only 12% of frame width, 7% height. No tent. Keep the road deep muted umber with faint broken ruts. No large bright line across the battle floor.

### Sealed Granary

Create ONE wide 16:9 background asset for Misdeal, an original medieval tactical pixel-art RPG. Repaint reference 1 in the EXACT painting technique of reference 2, the approved game plate with the quay. Reference 2 is strictly for rendering and light ONLY. Keep the content and camera of image 1. NO boats, water bodies, quays, docks or sails. Carefully hand-placed hard angular clusters of painterly pixels with lost-and-found edges, layered aerial perspective, rich darks, warm sharp edge lighting on just a few surfaces, weathered materials, grounded, beautiful somber dark fantasy. No soft focus or photo look, no grain filter, no artificial noise, no uniform stippling. Single full bleed game background. No text, splits, UI, frame, figures, people, creatures or magical symbols. Side-on battle screen. Retain broad horizontal FLAT uninterrupted EMPTY playing floor across full width from 43% down to 95% of image height. This ground needs connected broad shapes and lower contrast than the scenery above it so game sprites are legible. Any framing foreground details kept very low in bottom corners only. SEALED GRANARY. Autumn afternoon at an occupied countryside granary with distant walled town. Keep composition and local colour of reference 1 but replace flat overcast light with sharply directed late-afternoon light breaking through dark blue gray rain clouds from upper right. A pale shaft grazes stone town wall and parapets in distant upper right, catches the sloping shingle roof and the threshold on left, whilst the whole broad packed-earth yard remains in cool cloud shadow with very sparse worn cobbles and fallen leaves. Luminous burnt amber foliage framing top left. The granary is a robust, believable medieval stone grain store with timber upper loft left of center, deep eave shadows, roof peak y=9%, base at y=41%. Its closed wooden double door with old iron hinges x=25% is 16 percent of the full picture HEIGHT and 8 percent of its width. A short cord bearing a very small red wax seal across the latch catches a narrow glint of light. No signage. Stacked grain sacks, plain small openwork basket below loft, smaller wooden crates, one believable narrow ladder resting against loft with even steps. Sacks individually only 3 percent image height. Group props calmly. Rail fence in front of distant orchard. No giant objects, no distracting light on the combat floor.

## Matched replays

Godot 4.7.2, --headless --fixed-fps 60 --script scripts/dev/act2_style_v7_trace.gd in a temporary XDG_DATA_HOME. Seed 283, full party, formation 0. For Red Sails the control is the earlier chapter plate and the alternative is V5. For both grain scenes the control is main and the alternative is V7. Compared elapsed time, combat and wave flags, actor teams, roles, positions, health and survival every process frame through finish.

| Encounter | Knight | Ranger | Mage |
|---|---:|---:|---:|
| Sack under Canvas | 377 | 383 | 363 |
| Sealed Granary | 600 | 804 | 603 |
| Closing Market | 1058 | 1038 | 860 |
| False Receipt | 495 | 499 | 522 |

24 fights, 12 matching pairs, 7,602 paired samples. Only the three listed party orders were tested.

## Native V7 review

[Run 49717315898](https://github.com/zampolit73/Misdeal/actions/runs/49717315898) at 3ef81bf5 passed. [12 verified PNG hashes](grain_frames.sha256) including four actor layers identical to local output. Artifact 16962008621, ZIP SHA-256 c94982315eb03931959f9ce867a03f0b51f8d5da307849702519fe7b77aca4e6. The DEV inventory covered 927/927 paths, 8 legacy warnings and 0 errors.

At 1280 × 720, opaque Knight pixels (alpha at least 245 on the diagnostic layer) span y=381 to 489 in both formations. The exposed sack end is roughly 39 px tall in the control and 27 px under the V7 folds. Compare this as projected size only, since the bag is far behind the party. The grain door stays slightly taller than the Knight. The latch catches light. The party stands against a quieter area of the yard.

## Visibility probes

[Run 49717584436](https://github.com/zampolit73/Misdeal/actions/runs/49717584436) at 09e59340 passed. [Eight verified PNG hashes](visibility_frames.sha256). Artifact 16962614829, ZIP SHA-256 593786255587fb702d2ddc3d5e2b986b102da55ec8c2bb141e1ee51ac3adb3e5. Same DEV inventory result. scripts/dev/act2_visibility_v7.gd uses the existing V5 quay and the pinned White Dust V6 from 11b5059a. Both tests isolate presentation in paused fights with unchanged actor transforms, textures and HP.

- False Receipt. A is production. B scales the backdrop alone by 1.065 around the lower left corner. Both posts clear the heads of the Ranger and toll leader in the observed deployment. The rope runs near the hood while advancing and part of the skyline is cropped. Assess other formations before adopting. Keep the original V5 source texture.
- White Dust. Both frames use V6. A uses the existing linear fade. B samples a hold at full opacity for 68% of the existing lifetime followed by a linear fade over 32%. At 1.767 s the same -29 changed from 0.479 to 1.0 opacity. At 1.900 s it went from 0.201 to 0.629. The only RGB changes over one channel value occurred inside the number's 30 × 17 px area in each frame. This is a frozen-frame experiment. Check multiple concurrent damage numbers in motion before any gameplay HUD edit.

## Next review

Discuss the two paintings independently of the two visibility probes. Preserve main's current assets and the existing typography until selected. Leave V6 and Theatre V4 independent. No shipping changes on this branch.
