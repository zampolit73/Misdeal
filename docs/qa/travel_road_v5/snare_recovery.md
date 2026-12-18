# Travel 2.69 · Snare on the Trail

The printed preview, reader and battle notice explain that killing the trapper does not disarm the snare. The expiration notice confirms recovery for a living hero. The same elliptical contact test is now independently testable. No change to art, trigger dimensions, duration, damage, rewards or saves.

## Verification

[Linux headless Godot 4.7.2 run 50254117520](https://github.com/zampolit73/Misdeal/actions/runs/50254117520), candidate a596db5 on c388be0. The workflow and diagnostic probe stay on qa/snare-269. Select card 18 in the normal road review with three heroes and seed 713. Repeat at 30, 60 and 120 fixed FPS.

One ordinary fight per rate triggered the snare once. Three additional controlled fights per rate put a hero at the center after 1.35 s and another inside after contact. Test trapper death before arming, immediately after contact and normal survival until combat damage. Only the first hero slowed to 55% of the original multiplier. The original multiplier returned after 1.800–1.817 s, within a frame of the authored duration. Arming was observed at 1.200–1.208 s.

The marker's four cardinal vertices matched the inclusive contact boundary after the floor offset. One pixel beyond each was outside, as was a point near the bounding-box corner. Southern Road 3594/3594, campaign save 484/484 and enemy roles batch 2 338/338. No Windows visual review.
