# Relic Art V2 — QA / 3 December 2026

![Thirteen actual runtime textures alpha-composited on a neutral swatch](cutout_catalog.webp)

This is a technical contact sheet of the actual 384×384 WebPs, **not a native Godot framebuffer**. The original three C compositions were prepared by a generated transparent-background edit; ten more items match their existing canonical identities. All display paths use the same new catalog, old atlases preserved as fallback.

Godot 4.7.2: editor import completed; full GUT **434/434, 101017 assertions** (19 warnings), targeted GUT **33/33, 857 assertions** (one unfreed-child warning), covering all 13 unique imported textures, transparent margins and common lookup, all 13 discovered relic niches, archived discovery state, reward offers, merchant, combat effects and persistent relic ownership.

Native visual capture attempted twice, but X11/Wayland server initialization was denied in the execution environment. Native framebuffer **BLOCKED** (not PASS). Player visual review and CI are pending. For reproducible visual inspection on a system with a display:

```sh
godot --path . --windowed --resolution 1280x720 --rendering-method gl_compatibility --script res://scripts/dev/visual_polish_matrix.gd -- /tmp/misdeal-relic-native local-relic-v2 archive_reliquary_full,camp_merchant_relics,reward_elite_artifact,reward_death_wager,dossier_knight,end_full
```

The two opt-in archive/merchant fixtures do not change the default matrix count or actual gameplay. Review via F6: archive/reliquary (all-found collection), merchant (VIII), elite trophy, death wager, squad dossier, run-end. Check no background rectangles, no clipped contours, old discovery locks still hidden, and unchanged selection/purchase. [Provenance](../../../assets/source_archive/relic_art_v2/README.md).
