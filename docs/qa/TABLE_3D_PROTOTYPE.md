# Table 3D prototype 0.3 — 2026-12-13

V0.2 exact native run [49146971069](https://github.com/zampolit73/Misdeal/actions/runs/49146971069) SUCCESS: four PNG captures at 1280×720 and 960×540; artifact 16689169413 downloaded, SHA256 a50ec5998b3b544d24405a199f8188a0019811bffdaf4f018117f51c73ff16c4 matches, ZIP CRC clean. Inspected actual 1280 front and orbit. Printed faces are readable and recognizable; wizard is still too small and primitive, cards hide his hands, table reads as a diorama, windows as checkerboard. Not approved for production.

V0.3 candidate [b3462eb](https://github.com/zampolit73/Misdeal/commit/b3462eb85e49b7dc22e48bb51bd32ddaef871b82): closer player-eye camera, lowered/tilted offers, broader and taller wizard, more shadowed face and 41 finer beard strands, leaded diamond glass and rose tracery, existing logo and framed five-counter mock HUD. Demo counters only. Existing production art, font, rules and 2D screens unchanged; isolated QA branch. Native capture still unverified at authoring. Next inspect actual 1280/960 front/orbit; no further promotion before evidence. Quality remains far from concept, especially character sculpt. No new external assets.

# Table 3D prototype 0.2 — 2026-12-13

Owner requested implementation of the illustrated cinematic 3D table direction, not another mockup. Baseline 0.1 native Godot 4.7.2 workflow [49139271743](https://github.com/zampolit73/Misdeal/actions/runs/49139271743) passed at 1280×720 and 960×540, front + orbit screenshots. V0.2 runtime candidate [13fd07d](https://github.com/zampolit73/Misdeal/commit/13fd07d424e748aaffac0e43b70a07a2274d4a5b), [native run 49146971069](https://github.com/zampolit73/Misdeal/actions/runs/49146971069) in progress when recorded.

- Open `scenes/qa/table_3d_prototype.tscn`, F6. Right-drag camera, hover and click either card, R resets.
- Real meshes: folded wizard robe/sleeves/hood, layered beard, modeled hands/rings, chair, draped circular table, occult engraving and crescents, gothic arch geometry, books, layered decks, wax and actual candle lights. Added procedural surface shader and cool rim lighting; no external assets.
- Cards are real spatial meshes using 422×676 SubViewport textures, existing printed stock/aperture/seal, existing Liberation Serif and the production art catalog for lost_purse and rattling_bridge. Titles and copy are static demo presentation based on the owner reference; not live card data or rules. Camera changed to a closer composition, card inclination increased toward player. Existing card selection is a demo, no campaign writes.
- Current wizard remains an original procedural approximation, not an authored high-detail character sculpt. Scene is not yet visually matched to the concept; UI is a partial mock HUD, no complete game integration. Native screenshot results must be inspected before approval. No change to main or original illustration files.
- Next: verify exact candidate native logs and actual-scale captures. Fix parse/render issues, framing, visual hierarchy or mesh quality before considering QA Hub entry or any main integration. Preserve prior typography / compact-card fit, Q08 pause and rights gate.

Baseline notes: V0.1 was a reversible primitive blockout based on main a50a2e8. Capture is opt-in with MISDEAL_TABLE3D_CAPTURE pointing to an existing directory.
