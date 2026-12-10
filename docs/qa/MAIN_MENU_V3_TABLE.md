# Main Menu V3 — Invitation to the Table

Owner selected A (2026-12-11). Concept: evil Wizard across the cursed table, four tactile menu cards in foreground. This approves art direction, not a baked clickable screenshot or final runtime. B (grimoire) and C (throne) not selected. Preserve approved character identity and Misdeal logo; no gameplay changes. Current main 9cfb2c7; prior V2 menu remains untouched until candidate passes review.

## Asset contract
- 1280x720 logical viewport, separate clean backdrop with wizard, desk and clear card placement area; no baked UI labels, logo, highlights or input legend.
- Four separate card faces/icons with Russian live labels; Continue, New Game, Archive, Exit. Card selection/hover/focus/pressed/disabled are runtime states, not painted into backdrop.
- Existing logo, font, save summary and errors remain actual nodes. Retain existing save/Continue validation, archive route, safe new-game confirmation, cancel focus, keyboard navigation and QA isolation.
- No arbitrary extra options, balance or save schema change. Use horizontal focus order, valid Continue primary and focus; New Game primary without valid save. Disabled Continue visibly unavailable.
- Add subtle candle motion and card hover/press, no large glowing UI overlay or noisy effects. First get static layered native layout correct. Existing background/candle shader must not be reused with stale flame coordinates.
- Preview separate QA branch / F6 only before promotion. Check empty, valid, corrupt, New Game confirmation and keyboard focus; compare actual 1x Godot frames, user approves before replacing V2.
- Selected concept image remains conversation-generated source; not yet stored in repository. Need clean production artwork and binary import, no screenshot-as-UI.
