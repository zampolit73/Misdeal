# Gart idle V2 · QA only

[Existing recording](https://github.com/zampolit73/Misdeal/actions/runs/49017049363) on 9c9270d vs [candidate](https://github.com/zampolit73/Misdeal/actions/runs/49027925486) on ba44558. Original Gart blob c0abd36b8a174b6f531264f042c1579eddd9496f matches main e0bbf4b. No same-revision baseline claimed. [Arrival clip](arrival.mp4) shows synchronized 2x muted crops starting at 7.4 s, original left. Rows in compare.png are cleaver, Gart original, Gart V2.

![Wave banner, idle, first step](arrival.jpg)

All 10 evidence checksums passed. Both runs 40 attacks, 40 damage events, result sample 1294, equal gameplay hash 3d5c2ba8e970f7af87070caed78c38c0d52f81fac309b69ad02cf73e1f9e95b1 and equal mixer WAV 53a5c2c745729136e38b2320ade594771a56c33a50a429006333ef77eec932e9. Only cells 0–3 differ. Same 1.25 scale, exclusive sole 93. New idle widths 58–63 vs 54–56, heights 80–82 vs 79–83. Wave banner obscures the head during part of the initial 49 idle samples. Cape width snaps back on first walk. Do not promote idle alone. Next match six walk poses to scarf and mantle, preserve foot phase and combat timing, compare entrance and movement before extending to attack/hit/death. Review banner independently.

Source OpenAI ImageGen 65f4c354-4d0a-457e-895d-96c93a8c9087 from original Gart atlas. Run python docs/qa/gart_idle_v2/pack.py at repository root. Candidate SHA256 409b3819f8151d4b01b42b93d88162e68c3f9681264f276e84eefdee531f32bf. Rights inventory and owner acceptance pending. Exclude temporary workflow from main.

## V2 walk · QA only

[Native run f74bfecc](https://github.com/zampolit73/Misdeal/actions/runs/49029136636) passed. [Muted 1x comparison](walk-ab.mp4) from 8.1 s, idle V2 on left and walk V2 on right. All five checksums verified. Gameplay and PCM hashes identical to idle test above. Same 40 attacks, 40 damage events, result sample 1294. Only cells 6–11 changed vs candidate.webp. 25 distinct poses, exclusive walk bottom 93. Cape now opens on the first step. Check abrupt arm shift on walk 1→2 (zero-based) and narrower original attack silhouette before considering promotion. Next focus on the arm swing and transition into attack. Banner remains separate. No runtime promotion.

![Gart walking comparison](walk-ab.jpg)

OpenAI ImageGen d30f6aeb-44fe-4a95-84a4-b0ca9becb018 from V2 source and original atlas. In this directory run `cat stride.part* > stride.png` (SHA256 99e9daccc4d1a35e62e8e799b02130f40148c0b820568e0810dc2880d91399a7), then python walk.py with Pillow. Rights inventory pending.

## V2 attack · QA only

[Native capture 0a7b972](https://github.com/zampolit73/Misdeal/actions/runs/49030487418) passed all five evidence checksums. [Muted 1x clip](attack-ab.mp4) starts at 9.5s, walk branch left vs attack candidate right. Matched previous gameplay and WAV hashes above, 40 attacks and 40 damage events across all units, result sample 1294. Only cells 12–17 differ from walk.webp, 25 distinct occupied cells, foot baseline exclusive 93. Attack pose indices 1 through 5 occurred 46, 18, 25, 16 and 6 frames respectively. Pose 0 not seen in this fight. First contact reads clearly against the shield, cape spreads, then old narrow hit pose returns. Next match three hit poses to this mantle, review first interruption around engine frame 608 and the later recovery at 895–900, then address death. Earlier walk arm jump and banner still open. No runtime change, rights inventory and owner acceptance pending.

![Windup through interruption](attack-ab.jpg)

OpenAI ImageGen 92d056e7-dea9-4661-b6d7-6ddb3b7ce78c referenced the first three rows of walk.webp at 2x. Run python attack.py in this directory with Pillow. Joined attack.part* SHA256 2bd00ce766952840802c6e914b5054cf1a6339edf7886a42b34161d422a228bd. Output SHA256 840d5241798da9bd228d6ba2869f763d244a5d7f67cbd5b9e1a0d38cee4c0b27.

## V2 complete atlas · QA only

[Godot recording a070435](https://github.com/zampolit73/Misdeal/actions/runs/49031291887) passed. 5/5 evidence checksums verified. [Hit](hit-ab.mp4) and [fall](fall-ab.mp4) are synchronized muted real-time crops, previous attack test left, complete V2 right. [All 25 poses](roster.png). Same gameplay and PCM hashes as above, 40 attacks and 40 damage events, result sample 1294. All nine new poses displayed. First hit engine frames 608/616/621, death 927/933/939/944/951/957. 24/25 displayed over fight, attack index 0 absent. Knight partly hides the last three poses. All nine cells share exclusive bottom 93. Only cells 18–20 and 24–29 changed.

![First interruption](hit-ab.jpg)
![Collapse](fall-ab.jpg)

OpenAI ImageGen 74b14e6e-0b5a-4962-b92b-fb153e4c5883 based on 2x attack.webp. Run python fall.py with Pillow here. Joined source SHA256 d9f0350e67e648811b1ddef058ce66125e9b47bc05ce7835b1a675b239410e41. Complete gart_v2.webp SHA256 38cb7575b7f45aea50dabb989549fedc54fe27661e75278508f45298711678bb. Next compare entire V2 against production at 960×540 and 1280×720 including walk arm shift and alternate encounter without deserters. Check rights inventory and owner acceptance before integrating only final art. Wave banner separate. No runtime edits.

## Final comparison · 13 December 2026

[Clean staged package](https://github.com/zampolit73/Misdeal/commit/5be77302ccbd636b9f6063fe1657ed9b125eec41) · [full history inventory PASS](https://github.com/zampolit73/Misdeal/actions/runs/49032571608). Main 3ec0419 registers the roster only. Do not merge this QA branch. Package contains no workflow. Owner visual acceptance pending. Release audit separate.

[1280×720 original vs V2](compare720.mp4) from original 9c9270d vs a070435, 1x muted crops. [Native PNG run](https://github.com/zampolit73/Misdeal/actions/runs/49032535027): verified 92 PNGs of 960×540, 23 per job. Movie Maker containers still encoded 1280×720, so use direct framebuffer captures for small resolution. Same revision, different atlas per pair, seed 713. All 16 evidence hashes passed. Entire JSONL and PCM WAV byte-identical within each pair. Default 40 attacks / result 1294, deserters_left 31 / 913. [Default](normal.jpg) · [Gart alone in wave two](alone.jpg). Left original, right V2. Mantle and contact read better. Arm still shifts abruptly in walk 1→2. Next test an intermediate forearm angle preserving foot placement, compare on the same fixtures, then present for approval. Banner overlap separate. No runtime promotion.
