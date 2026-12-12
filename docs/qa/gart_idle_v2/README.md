# Gart idle V2 · QA only

[Existing recording](https://github.com/zampolit73/Misdeal/actions/runs/49017049363) on 9c9270d vs [candidate](https://github.com/zampolit73/Misdeal/actions/runs/49027925486) on ba44558. Original Gart blob c0abd36b8a174b6f531264f042c1579eddd9496f matches main e0bbf4b. No same-revision baseline claimed. [Arrival clip](arrival.mp4) shows synchronized 2x muted crops starting at 7.4 s, original left. Rows in compare.png are cleaver, Gart original, Gart V2.

![Wave banner, idle, first step](arrival.jpg)

All 10 evidence checksums passed. Both runs 40 attacks, 40 damage events, result sample 1294, equal gameplay hash 3d5c2ba8e970f7af87070caed78c38c0d52f81fac309b69ad02cf73e1f9e95b1 and equal mixer WAV 53a5c2c745729136e38b2320ade594771a56c33a50a429006333ef77eec932e9. Only cells 0–3 differ. Same 1.25 scale, exclusive sole 93. New idle widths 58–63 vs 54–56, heights 80–82 vs 79–83. Wave banner obscures the head during part of the initial 49 idle samples. Cape width snaps back on first walk. Do not promote idle alone. Next match six walk poses to scarf and mantle, preserve foot phase and combat timing, compare entrance and movement before extending to attack/hit/death. Review banner independently.

Source OpenAI ImageGen 65f4c354-4d0a-457e-895d-96c93a8c9087 from original Gart atlas. Run python docs/qa/gart_idle_v2/pack.py at repository root. Candidate SHA256 409b3819f8151d4b01b42b93d88162e68c3f9681264f276e84eefdee531f32bf. Rights inventory and owner acceptance pending. Exclude temporary workflow from main.
