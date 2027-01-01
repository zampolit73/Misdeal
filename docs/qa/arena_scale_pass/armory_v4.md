# Cursed Armory V4 · 2027-01-02

The candidate uses the [approved V3 painting](production.md) without editing its pixels. SHA-256 of `assets/pixel/battle/arenas/scale_v3/armory.webp` is `61612fce068803ec257a46ccc239fa741a86b3598822a1b6d7737313a29580c4`. The procedural sword rack, pennant response, moonlit dust and visor light are original Misdeal shader code. No new textures, audio or dependencies.

## Review

Open the registered Act I encounter in the campaign or the registered QA route. The historical forge B remains unchanged. The V3 grate offset is 25 pixels. The lower field from y=320 is outside the V4 effects. Motion off returns the original V3 texture with no material. The campaign script reads the existing suit controller after its tick. The swords cross during the warning, then separate on recovery. Only a resolved sweep kicks the cloth. Interrupting the suit relaxes the blades without a kick. The floor sector is still authoritative.

Compare with `3593afeef95deb6dfcf1454a5ec406f668ef3918`. The later package report at `6d222484` has the same game files. The paired movie `Misdeal_Armory_V4_Gallows_V2_AB.mp4` starts with the full combat view. The synchronized close-up begins at 11.6 s, cancellation at 18.4 s and Gallows Volley at 21.8 s. Check edge contrast against the floor warning and the unobstructed speed control before adopting the candidate.

## Reproduce

Use the same copy of `scripts/dev/armory_v4_review.gd` with both imported checkouts. For the second formation replace 0 with 1 and use 960x540 without Movie Maker for the native size check. Movie Maker can retain the project resolution. Without Movie Maker the driver checks the actual captured image size. Replace trio with solo for the Knight. Use a fresh output folder for every run.

```sh
dest=$(mktemp -d)
mkdir -p "$dest/profile"
XDG_DATA_HOME="$dest/profile" godot --path . --audio-driver Dummy --windowed \
  --resolution 1280x720 --rendering-method gl_compatibility --fixed-fps 60 \
  --write-movie "$dest/armory.avi" --script res://scripts/dev/armory_v4_review.gd \
  -- "$dest" 0 trio
```

Godot 4.7.2, fixed 60 Hz, seed 713, Assault. Compare the two `combat.jsonl` files using `cmp`. These traces include health, position, life state, animation, cooldown, target, hazard phase, sweep origin, direction and damage.

| Formation | Party | Ticks | Warnings / resolutions / cancellations | Evidence |
| --- | --- | ---: | --- | --- |
| 0 | Knight | 970 | 2 / 2 / 0 | Headless |
| 0 | Trio | 770 | 2 / 1 / 1 | Headless and 1280×720 |
| 1 | Knight | 980 | 2 / 1 / 1 | Headless |
| 1 | Trio | 725 | 2 / 1 / 1 | Headless and 960×540 |

Each before/after pair matched byte for byte. In formation 0 with three heroes the first warning starts at tick 327 and resolves at 429. The second starts at 576 and stops at 641. The alternate trio has the same sequence at 345, 447, 595 and 642. Both native views used GL Compatibility on Mesa software rendering. Target GPU performance and player acceptance remain open.

The arena smoke test passed 312 checks including pause, cancellation, static mode and recovery. The living arena suite passed 11 tests. The campaign planning probe passed 22 encounters plus wave handoff. The original B audit matched all four historical fights. Review the Windows package again on the integrated revision before any distribution.
