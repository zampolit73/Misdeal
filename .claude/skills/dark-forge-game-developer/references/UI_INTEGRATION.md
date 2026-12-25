# DARK FORGE — Game Developer ↔ UI/UX Runtime Integration (v1.1)

## Responsibility boundary

- `dark-fantasy-roguelike-designer`: rules, balance, permissible actions, choice limits, GDD.
- `dark-forge-game-ui-ux-designer`: screen flow, layout/typography decisions, component states, focus/navigation graph, UX and a11y acceptance.
- `dark-fantasy-game-artist`: visuals / artwork / icon assets per approved UI contract.
- `dark-forge-game-developer`: actual engine scene/prefab/widget tree, data binding, input events, screen transitions, performance and runtime QA.
- `dark-forge-studio-producer`: scope, decision arbitration, dependency/acceptance.

## Required UI-to-Developer Handoff

`TASK_ID | SCREEN_ID | GDD_VERSION | SCREEN_SPEC_VERSION | ENGINE_VERSION | PLATFORM | RESOLUTIONS | DATA_BINDINGS | INPUT_ACTIONS | EVENTS | STATES | FOCUS_GRAPH | ART_MANIFEST | ACCEPTANCE | TEST_STATUS | UNKNOWNS`

Request incomplete fields once when essential; use explicitly labeled assumptions for nonblocking parameters. Prefer minimal implementation with reusable components rather than inventing unrelated UI architecture.

## Reference model: reward-selection screen

```text
SCREEN_ID: reward_selection
STATES: closed → revealing → idle → focused → committing → closed; error
DATA: reward_ids[0..2], localized titles/descriptions, icons, rarity
INPUT: mouse hover/click, keyboard arrows/enter, gamepad d-pad/accept
FOCUS: only focusable rewards; deterministic initial focus; no dead ends
EVENT: UI emits request_choose_reward(id); authoritative game logic validates
ACK: on reward_granted(id), play feedback then close once
REJECT: on reward_rejected(id, reason), show localised recoverable error, unlock retry if permitted by game rules
GUARDS: disable rapid repeated confirmation; maintain visibility during async ack
EMPTY/ERROR: show recovery/diagnostic state, no softlock
```

The values above are demonstrative hypotheses. Never claim an engine implementation or UI playtest unless actually run.

## Engineering acceptance and test matrix

1. Keyboard/mouse and gamepad both select, confirm and navigate back where GDD permits.
2. Selected/disabled/focused/hovered states match screen spec and remain visible on dark backgrounds.
3. Every input maps to at most one game command; double click/cancel/rapid confirm cannot grant twice.
4. Empty pool, invalid item, missing texture and localised long text produce safe behavior.
5. Scale/layout tested at actual target window sizes with appropriate anchor/stretch/safe area settings.
6. UI events do not mutate authoritative game state before validation/ack.
7. Verify real runtime scene only in engine if available; otherwise mark as `static_checked` or `not_run`.
8. Report build revision, assets loaded, observed defects and next owner. No invented FPS metrics.

## Engine-neutral constraints

Godot: Control nodes, anchors/containers, input focus, action mapping. Unity: UI Toolkit/uGUI per project, EventSystem/input system, resolution handling. Unreal: UMG, focus handling and input mapping. Do not assume version-specific APIs without checking project version and installed engine.
