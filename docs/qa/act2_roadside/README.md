# Act II Gateway 1.3 — roadside table source-first preview

**Status:** approved hybrid visual direction (player confirmed the last image); native preview acceptance pending. Review-only F6, no campaign, transition, Fate Spread, card geometry, mechanics, UI or save integration.

## Review

Pull main; in Godot 4.7.x open `scenes/dev/act2_roadside_table.tscn`, F6. Keys:
1 composite; 2 unchanged original D281 texture (no mask); 3 full background; 4 source matte.
C toggles the muted (default) and original backdrop palettes; M toggles local wind; P pauses the animation clock; R resets it; H hides the diagnostic footer.
Check edges of hood/shoulders, hands, candle flames, cup/skull and rim; original table alignment; road, wheat, cloth and mill motion. The mill has a small bounded painted-sail oscillation, not full blade rotation. Outside the local patches the backdrop is static. No newly generated character, hand, tabletop or prop pixels are used. The matte's antialiased boundary is a blend, not a pixel-identical edge; fully opaque regions directly sample the original texture.

![Offline diagnostic composite, static](diagnostic_composite.webp)

Image above is a **software composite**, not a Godot graphical screenshot: imported Godot alpha from the scene's SVG and original D281 decoded source over the registered plate (offset -40 pixels, static). The new background is shifted up 40 px only in composite mode to recover a view of the road without changing the character/table geometry. The generated distant architecture is a placeholder silhouette, not an authorized replacement for the old castle.

## Provenance and preparation

- Immutable original foreground: `assets/pixel/class_select/d281_clean_table_hd.webp`, Git blob `966c933f0c3100fbaf94a41225fdd6c19f8ca0e9`, SHA-256 `7464edde5990b53a6d1ec8d1646e96080c9944be0a4a79e04bdba6689d5f28e1`, 1280×720. Referenced directly, not edited, re-encoded or replaced.
- Player-confirmed latest hybrid: ChatGPT ImageGen, user supplied original PNG 1672×941 SHA-256 `3a0d440e7cdae3bc3b46194cda5688010702e2bec197abc2df53586caab5242c`. Documentation reference `docs/act2_southern_road/table_hybrid_approved.webp` is a 1280×720 LANCZOS/WebP quality 90 review image. It is not the source of any runtime foreground pixel.
- New background, OpenAI ChatGPT ImageGen, edit using only that confirmed hybrid input, original output 1672×941 PNG SHA-256 `9f618cee05dc41f1fef9f21267333f23c3a264b3bf7019a412e17c6823e73f30`. Prompt: remove entirely wizard, hood, hands, table, skull, cups, candles and props; fill removed region with the same pastoral scene; retain 16:9 framing, ornate dark-crimson/gold tasseled canopy, tied curtains, timber posts, lantern, village, winding lane, windmill/wheat fields and warm sunset; no characters, furniture, UI or text. Output prepared as 1280×720 LANCZOS/WebP quality 93.
- Project-authored SVG coverage matte traces the original D281 silhouette; Godot canvas shaders sample the unmodified foreground and animate small local patches on the independent backdrop. No external code/assets/dependency were imported.
- Offline diagnostic prepared from the source, Godot-imported matte, and shifted background; review compressed WebP. Exact file hashes recorded in THIRD_PARTY_ASSETS.json. Existing original/reference rights and generator terms remain subject to release review; provenance registration is not release clearance.

## QA (Godot 4.7.2)

Isolated fixture: copied the exact D281 source, new assets, new scene, scripts and shaders to a minimal 1280×720 compatibility project. Imported cleanly; ran:
```sh
godot --headless --path . --script res://scripts/dev/act2_roadside_table_smoke.gd
```
**61 checks / 0 failures:** file SHA, direct texture identity, three resolutions, protected regions and removed old background samples, layer visibility/material selection, backdrop offset, motion toggle, pause and reset.
Offline diagnostic composite visually inspected; edge of right sleeve refined. Native GPU display/motion, different aspect ratios, actual F5/full project and Fate Spread have not been tested here. F6 review by player required before actual Act II routing.

Next: once native table is approved, stage the Act II Fate Spread background while preserving exact UI geometry and 12+XIII; then complete other Gateway panels, and wire only the agreed actual transition/outcomes.


## Palette review

Player's native F6 screenshot showed overly bright and saturated scenery. Default is now a reversible shader grade, confined to the **new background**: luminance mix with 70% original chroma, RGB multipliers 0.86/0.91/0.96, so the sunset remains warm but softer. C restores the exact old sample path; original D281 foreground, its material/matte and all textures remain unchanged. No global grade, no changes to wind or layout.

![Offline A/B: previous on left; muted on right](color_ab.webp)

The comparison is a software diagnostic of the same color equation over the existing decoded plate/actual imported alpha at static offset -40, not a native GPU screenshot. The player supplied native evidence for the previous version only. Isolated Godot 4.7.2 smoke **72 checks / 0 failures**, including unchanged backdrop/matte hashes, default + bypass/restoration, unmodified foreground material and independence from layer/motion toggles. Native color acceptance pending. Existing art/license review boundaries unchanged.
