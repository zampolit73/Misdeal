# Game UI accessibility, localization, UX QA

## Accessibility defaults (verify with actual platform guidance)

- Never rely solely on color, hover, animation, or sound to communicate critical meaning. Use shape, icon, label and/or position; include focus indicators.
- Prioritize readable text at real scale; adjustable text/UI scale when feasible. Do not assert a font is licensed/installed if it is not.
- Provide logical keyboard/controller navigation, clear visible focus, back/cancel consistency and alternatives for gestures/drag.
- Respect reduced-motion / disable shake / flashes / camera effects requests where feasible; mark known unimplemented settings.
- Color vision: check distinguishability of rarity/health/status without color. Contrast targets must be chosen for the game's content and verified by measurement, not guessed from mockup.
- When controller is required, design an explicit focus ring, first focus, wrapping policy, screen-reader/text-to-speech considerations if target platform supports it.
- Safe areas: configurable HUD/safe margins where relevant, platform cut-outs/overscan at target devices.
- Localization: use translation keys, parameterized text and pluralization; allow text expansion and line wrapping, including long languages. Validate Cyrillic glyph coverage and font licensing. Check missing localization keys with visible fallback.
- RTL only when language scope requires it, but avoid hardcoded left/right semantics that make future support impossible.
- Confirm/destructive actions show actual consequences; avoid accidental purchase or deletion.

## UX severity rubric

- `P0 blocker`: cannot complete gameplay or locked focus; core information absent; destructive unintended action.
- `P1 major`: common confusion or input incompatibility; inaccessible critical information; substantial impact on combat decisions.
- `P2 moderate`: inefficient flow, edge-case cut-off, inconsistent feedback, readability issue at less common resolution.
- `P3 minor`: cosmetic alignment, low-impact polish, optional motion/audio refinements.

## Test matrix (run what applies, do not claim unrun tests)

| Axis | Cases |
|---|---|
| Screen | target ratio, narrow ratio, ultrawide, different UI scale, safe area |
| Content | none, one, many, very long name, missing icon, negative/huge value |
| Input | mouse, keyboard-only, controller-only, device-switch mid-screen, touch if required |
| Status | default, loading, disabled, selected, error, success, modal, interrupted |
| Flow | first open, repeated open, cancel, confirm twice rapidly, return after pause, resume |
| Localization | default, long translations, Cyrillic, missing translation key |
| Accessibility | no hover, non-color information, focus visible, reduced motion, scaled text |
| Gameplay | active combat, low HP, enemy attack warning, damage feedback, latency if networked |

## Acceptance template

```text
[Test ID]: UI-REWARD-004
Precondition: Reward overlay opened, controller active, three enabled choices.
Action: Navigate right twice; inspect third card; press Back; press Confirm.
Expected: focus visible and stable, inspect closes, Back has no gameplay side effect,
          Confirm commits only focused option exactly once.
Evidence: [screen recording/build/test log] or NOT TESTED.
```

## Reporting format

Issue: screenshot/screen ID + observed behaviour (or assumption clearly labelled), expected behaviour, player impact, severity, fix proposal, tradeoff, how to verify. Do not pretend that simulated reasoning equals empirical human playtesting or verified contrast measurement.
