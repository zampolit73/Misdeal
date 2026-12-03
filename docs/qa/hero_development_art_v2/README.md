# Hero Development Art V2 — native visual QA
2026-12-03 · Godot 4.7.2 · GL Compatibility · 1280×720.

Actual engine framebuffer captures (not concepts or simulated UI). All four requested states captured successfully and inspected: the three development options for knight, ranger and mage, plus the mixed major development reward. Nine unique neutral-background illustrations are visible in the existing card frames. The room backdrop, texts, card proportions, interaction and mechanics are unchanged. The artwork itself is independent of the current room/act.

![Native matrix: Knight, Ranger, Mage and mixed reward](native_matrix.webp)

[Full-resolution mixed reward screenshot](reward_major_upgrade.webp).

The matrix uses reduced copies of the four native captures; the individual screenshot is a WebP export of the original framebuffer.

Reproduction, on a machine with a display:

```sh
godot --path . --windowed --resolution 1280x720 --rendering-method gl_compatibility --script res://scripts/dev/visual_polish_matrix.gd -- /tmp/misdeal-upgrade-v2 local-upgrade-v2 upgrade_knight,upgrade_ranger,upgrade_mage,reward_major_upgrade
```

Targeted GUT: 34/34 tests, 3314 assertions; D315/D379/D380 PASS. Local native capture 4/4. Player review and CI pending. F6: open development of each hero and mixed rewards; check all nine illustrations and readability. See [art provenance](../../../assets/source_archive/hero_development_art_v2/README.md).
