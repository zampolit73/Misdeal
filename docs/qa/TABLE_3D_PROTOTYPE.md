# Table 3D prototype 0.1 — 2026-12-13

Owner asked for a 3D scene based on the supplied current Wizard table screenshot. This is a reversible visual experiment based on main a50a2e8, not an approval to replace the campaign or change game design.

- Open `scenes/qa/table_3d_prototype.tscn`, F6. Right-drag camera, hover and click either card, R resets.
- Real Node3D geometry: circular table and engraved rings, room/pillars/windows, books/decks, candle lights, placeholder Wizard, cards with existing bone patrol / graveyard art and back. No new external assets, no changed original illustrations, no run-state reads/writes or new dependencies.
- Deliberately stylized primitive blockout, not a high-fidelity sculpt or faithful reproduction of the screenshot. Demo labels/choices do not represent live card rules; no battle or save integration.
- Native capture is opt-in through MISDEAL_TABLE3D_CAPTURE pointing to an existing output directory. Front and angled selected-card PNGs expected. Runtime/native review not yet verified at authoring; compare at 1280x720, then 960x540 and inspect input/lighting.
- Main table, main menu, Typography 2.3 and outstanding compact-card fit / release-rights gates stay untouched. Do not merge until actual visual review and owner approval. Next if approved: art quality pass, then design an adapter to the existing card UI without changing gameplay.
