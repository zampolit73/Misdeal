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
