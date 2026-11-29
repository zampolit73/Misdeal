# Gateway 1.4 — Fate Spread: Southern Road background

**Status:** player accepted the muted table palette ("щас лучше"). The Fate Spread environment change is staged for native review only.

Open `scenes/dev/act2_fate_roadside_preview.tscn` in Godot 4.7.x, F6. C toggles exact Act I / Act II; R closes/reopens the actual overlay; H hides review legend. The scene instantiates the **original production** `scenes/table/fate_spread_overlay.tscn`. It does not change the production scene, its script, D381 geometry, labels, card assets, interaction or RunState. The review displays existing Act I cards/state (fresh F6 normally starts a fresh session); no implemented Act II card pool or Gart boss reveal is implied. No save write or route logic is added by the preview.

![Static reference-layer diagnostic after replacing the window](diagnostic_composite.webp)

Image above is a software inspection of the painted reference layer with its original illustrative sample cards, not the live UI. In F6 the unchanged original overlay already cleans up painted examples and draws the genuine run data/labels.

## Source-first contract
- Direct original `assets/pixel/table/fate_spread/fate_spread_exact.webp` (1280×720, SHA-256 `e7cffa1b6b99cf7cda454881214023d08554f32b5eebb19556b97f70f75ddef4`). File bytes untouched, source loaded by the existing RuntimeWebP script.
- Direct player-approved `assets/pixel/table/act2_roadside/roadside_background.webp` (1280×720, SHA-256 `20c323a3ac2d6396576ed15c0a3f7f881282cc55b9a814b42da2894627fee8c8`). No ImageGen or new paintings. Shader samples actual plate crop (850,115) + (p-(950,0))*(1.20,1.35) with the accepted muted grade (chroma 0.70, RGB 0.86/0.91/0.96).
- Authored source-registered SVG coverage mask touches the former castle window only (~3.16% nonzero coverage); gradual edge to title shadow. Rim, candle flames, wax, jug, hand, original cloth, paper, card slots and existing seal remain unchanged. In the unencoded software comparison, zero RGB pixels differed outside the mask.
- One new project-authored shader applied to ApprovedBackdrop only. C bypasses it completely; no global shader or overlay over real controls. No new external code/assets/dependencies. The original source rights review remains open. Diagnostic is a project-origin software composite, not an additional runtime painting.

## QA (Godot 4.7.2)
Imported and instantiated the actual unmodified production overlay, geometry, D381 cleanup/seal and card skin/catalog scripts and original textures in an isolated compatibility fixture with **read-only-for-preview synthetic RunState autoload**. Three existing Act I fixture counts 0/4/8; **57 checks each, 171 total / 0 failures**. Exact SHA, 12 positions and rotations + XIII, mask/edge samples, real backdrop identity, A/B preserving UI nodes/strings and state, close/reopen preserving mode. Offline diagnostic inspected; full production autoload/GPU/native F6 not run here.
`godot --headless --path . --script res://scripts/dev/act2_fate_roadside_smoke.gd` checks the same invariants in the real project against its initial RunState. Player native F6 review remains needed. Keep F5 unchanged; after acceptance, complete Gateway panels 3–5 and actual Act II card pool/boss/transition contracts separately.
