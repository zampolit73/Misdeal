# Cards 2.0 — physical card redesign

2026-12-11. Owner requested pausing card art and moving to card shape and related presentation. This is the active focus, not a new game-design audit.

## Current baseline
- Production Table offer 272×338 (scripts/table/table_offer_skin.gd, scripts/ui/card_ds3_skin.gd); shared face 520×908 stretched in scripts/ui/unified_card_skin.gd. Existing live title/body, action strip, category and Roman mark are separate nodes. C1.7 projective motion, alpha-derived cut and stable hitbox already exist.
- Preserve approved C1.4 material and C1.7 behavior as rollback; no new art, no gameplay/balance/save changes. Prior Ledger approval is a separate pending gate, not license for more art replacements.

## Proposed studies (not approved)
- A — classic playing-card silhouette, near 2:3, modest rounded corners, narrow single printed bronze line, slightly worn paper. Compact hierarchy and restrained action zone.
- B — tarot-like silhouette, near 5:8, longer vertical shape, slightly chamfered/rounded worn corners, engraved category mark, full landscape art retained without stretching; more breathing room for copy.
- C — broad ritual card, near 3:4, closer to existing layout, subtle corner cuts and single printed border, larger art window, readable title/body.
- Same card IDs, art, text, action behavior and visual scale comparison against existing 272×338. Do not select based on an isolated illustration. Maintain safe full-copy reader, legible preview, explicit risk/choice and visible keyboard focus; unknown/back privacy unchanged. No mandatory drag or hover-only essential information.

## Pilot and gate
First compare on real Act I Table (two offers and one mandatory boss, 1280×720 and 960×540). Avoid assuming taller cards fit: the current offer bottom is y=667 before lift; any larger geometry must protect Fate Spread, Hold buttons, lower HUD, safe top/bottom and stable input. Compare actual raster screenshots at game scale, rest/hover/pressed/held/reveal, front/back consistency, text wrapping and card art aspect ratio. Owner chooses a direction before replacing the shared face. Then apply in order to Act II Table, events, rewards/development, relics, reader and Fate miniatures; check each surface with original assets and semantics. Exclude temporary workflows from main, preserve rollback. No commercial release clearance implied.
