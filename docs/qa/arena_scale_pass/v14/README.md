# Southern Road · Readability V14 · 2026-12-16

QA only, based on [8d51e6cc](https://github.com/zampolit73/Misdeal/commit/8d51e6cc927af6a5e94ce7361a7e82e4c50cb2cb). Presentation study for three previous lighting proposals. No new art generation or changes to campaign assets, selection, actor scale, movement, targeting, objectives, timers, rewards or saves.

## Art inputs

Both sides of each comparison use the same proposal, with only the cue presentation varying. These are byte-identical copies of existing project WebPs, with SHA-256 values in THIRD_PARTY_ASSETS.json.

| Room | Project provenance | Change |
|---|---|---|
| Snare on Trail | [V13](https://github.com/zampolit73/Misdeal/tree/aa65629cf2162fa62b3b260a258b2085a29a3ff1/docs/qa/arena_scale_pass/v13) | Dark edge behind the floor marker and active slow countdown. Lighter copper on arming completion. |
| White Dust | [V6](https://github.com/zampolit73/Misdeal/tree/11b5059a2b1daafbd185baa7620535e77be016ee/docs/qa/arena_scale_pass/v6) | Hold damage digits at full opacity for the first 45% of the existing rise and strengthen their outline from 3 to 4. Preserve the original anchor fade below the 0.12 layout cutoff. No change to healing or status words. |
| Signal Horn | [V10](https://github.com/zampolit73/Misdeal/tree/faba180172d6dcd1a7a90b56d8c2672a63f5a95f/docs/qa/arena_scale_pass/v10) | Outline just the remaining countdown arc on the selected scout. Keep its endpoint and floor anchor. |

## Checks

Use the branch workflow under Godot 4.7.2 with isolated user data and seed 283. At 60 Hz compare 18 complete pairs, three different trio leaders and three pairs of heroes in each room. Check team, role, positions, health, life, rage, waves, snare and intercept state. Compare all float strings, global positions, measured sizes and anchor alphas at every tick. Separately sample four seconds of the Knight-led trio at 30 fps per room. Pause simulation for every A/B sample, checking poses, HP, live label geometry, original clock and exact arc geometry. The native harness saves four paired PNGs per room and six lossless 1280 × 720 clips, plus SHA-256 records. This is isolated battle coverage.

## Simulation results

Godot 4.7.2 headless matched 10,131 paired ticks over 36 complete isolated battles, including the positions, text, measured sizes and allocation alpha for combat labels. Both Signal Horn outcomes occurred naturally. The Ranger-led trio failed to intercept and two enemies arrived. The other five parties intercepted and one enemy arrived. All six Snare on Trail trials triggered the trap at the same tick as their control.

The control uses act2_deck_battle.gd with each study plate. The variant inherits that scene in act2_readability_v14.gd. Neither the pilot nor the live deck loads this subclass. The Line2D children inherit visibility and geometry. The study changes only the displayed alpha of negative labels while keeping the parent anchor alpha intact. At a regular 0.42 s hit the intended full opacity plateau is approximately 0.19 s, at a strong 0.48 s hit approximately 0.22 s. Both still finish at the original time. No change to the lane release threshold, typeface, words or healing.

Use the separate capture script for the paused comparison. It toggles only the study on a shared simulation. The trace script compares two separately instantiated scenes with no pauses. The two checks serve different purposes.

## Capture timing correction

The initial [V14 run](https://github.com/zampolit73/Misdeal/actions/runs/49787911872) stopped at a snare assertion. Sample 78 was at 0.65 s. The capture resumed after rendering, when that frame's simulation had already run. Returning on process_frame before unpausing and checking the actual battle clock prevents time drift. A 45 s progress watchdog now stops a stalled diagnostic. Discarded the partial capture.

This also affected video playback in the [V13 archive](https://github.com/zampolit73/Misdeal/actions/runs/49778375882/artifacts/16990060515). All four lossless clips have the exact RGB pixels of the 1.2833 s ready PNG at zero-based frame 77. They therefore represent 105 consecutive 60 Hz steps (1.75 s), despite the nominal 30 fps metadata. Use ffmpeg filters `settb=1/60,setpts=N` for real time or `settb=1/30,setpts=N` for half speed. The revised comparison is 630 frames at 60 fps, comprising two pairs of 3.5 s half-speed comparisons followed by 1.75 s real-time candidate views. The V13 timed screenshots, lighting decisions and separate headless simulation results are unaffected.

## Final native results

[Run 49790885838](https://github.com/zampolit73/Misdeal/actions/runs/49790885838) passed at 7a7f5bb0e611bb67f9805f3c23cc228e54d3ca0a. [Artifact 16995164864](https://github.com/zampolit73/Misdeal/actions/runs/49790885838/artifacts/16995164864) SHA-256 5de0305568ca1ab25b709a4fa65487d6b209ea4fc858eb0288249dcd4948a12c. Checked [24 PNGs](frames.sha256), [six MKVs](clips.sha256) and [all six decoded RGB24 streams](motion.sha256). Each stream has 120 synchronized frames from 0 to 3.967 s at 30 fps. Each pose, label and timestamp log matched the local headless counterpart, as did the full simulation log. Inventory covered 930/930 paths, eight legacy warnings and no errors.

| Plate | Native evidence |
|---|---|
| Snare on Trail V13 | At 1.30 s the armed outline at (665, 507) reaches 4.58 compared with 3.51 before. The full capture shows the switch to the moving slow timer. |
| White Dust V6 | At 1.73 s the −29 readout is clearer over the chalk. Within its 37 × 29 label box the 95th to 5th percentile luminance ratio rises from 3.24 to 5.62. All four sampled labels improved. Animation ends on the same tick. |
| Signal Horn V10 | The edge follows the countdown without filling the expired sector. At 3.50 s the target is gone and the two full frames are byte-identical in RGB. |

The snare metric follows the [V13 diagnostic](https://github.com/zampolit73/Misdeal/blob/aa65629cf2162fa62b3b260a258b2085a29a3ff1/docs/qa/arena_scale_pass/v13/README.md). The readout diagnostic samples the actual rendered RGB at x 774–810 and y 285–313 inclusive. Both use relative luminance converted from sRGB with 0.05 added to numerator and denominator. They measure these samples only.

All paired video pixels were compared. The union of differences was confined to x 582–727 / y 478–535 for the trap and slow, x 612–808 / y 274–383 for damage, and x 777–917 / y 470–505 for the scout. The last changed scout frame was index 93. The reduced contrast on the V13 floor is largely recovered. The original campaign rim on different ground measured 4.89, so the V14 value of 4.58 is still slightly lower.

Keep these cues separate from the art approval. On selection transfer only the chosen presentation rules into the existing owners on current main and recheck the pilot, campaign and reduced resolution. Do not merge the capture scripts into production.
