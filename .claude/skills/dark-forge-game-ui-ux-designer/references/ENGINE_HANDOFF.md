# UI technical handoff — engine-agnostic contract

## Ownership

UI designer owns player-facing structure, behaviour, assets spec and interaction model. Developer owns engine implementation, data binding, input mapping, performance, packaging and runtime verification. Art director owns visual art direction, illustration and icon style. Do not silently override gameplay rules.

## Canonical screen contract

| Field | Meaning |
|---|---|
| screen_id | Stable ID, e.g. `reward_selection` |
| feature/gdd_ref | Source of approved behaviour and version |
| layout_reference | Reference artboard ratio, orientation, safe area, anchors/scaling |
| states | Screen and component states incl. transitions |
| controls | Mouse, keyboard, controller, touch (only needed platforms) |
| input_focus | Initial focus, navigation edges, restore previous focus, cancel/back |
| game_bindings | Names, types, cardinality, valid/invalid values, update trigger |
| ui_events | Event names and payloads, idempotency, lock/await behaviour |
| art_assets | Filenames, frames/states, source vs export, density, scaling, alpha |
| localization | Keys, placeholders, directionality, truncation/wrap policy |
| accessibility | Scaling, non-color cues, focus, reduced motion, text options |
| qa | Test scenario, expected result, target devices, status |

## Input and focus

Provide an `input_map` of logical actions (`ui_accept`, `ui_cancel`, `ui_up`, `ui_down`, `ui_left`, `ui_right`, `ui_inspect`, `ui_next_tab`) and let the developer map to actual key/button codes. Focus graph must never strand a player or unexpectedly navigate to a hidden/disabled element. If UI opens during game, state whether gameplay input is consumed. If drag/drop exists, provide a non-drag alternative where feasible.

## Data and events example

Pseudo-interface, adapt to project's engine:

```text
RewardScreen.open(rewards: RewardOption[], canSkip: bool)
RewardOption { id: string, title_key: string, detail_key: string,
               cost: int | null, icon_id: string, allowed: bool,
               disabled_reason_key: string | null }
UI -> Game: request_choose_reward(reward_id)  # request once, pending guard
Game -> UI: reward_granted(reward_id)             # committed by authoritative game logic
        OR reward_rejected(reward_id, reason)    # no grant; show recoverable feedback
# Optional, only if expressly supported by approved GDD and game contract:
UI local: reward_preview(reward_id)
UI -> Game: request_skip_reward(), request_cancel_reward()
# Optional pending/ready state changes are UI implementation details, not assumed game events.
```

A click event is **not** proof the game accepted the choice. UI waits for game authority and updates via results; prevent double commit while pending.

## Asset handoff

Naming suggestion: `ui/<screen>/<component>_<variant>_<state>_<size>.<ext>`; e.g. `ui/reward/card_frame_rare_selected_512.png` as a **sample**, not mandatory rule. Separate editable `source/` and engine-ready `export/`. Preserve logical size, pivot, pixel density, color space, transparency, border/nine-patch stretch zones, and `content safe bounds`. Export 9-slice for scalable frames when engine and visual style permit. Never imply `.png` contains editable layers. Don't deliver sprite sheet if one flat generated image is all that exists.

## Engine-specific notes (validate version and project)

- **Godot**: game UI generally built with `Control` nodes, containers, anchors/size flags, Themes and focus neighbours; project version and stretch settings matter. Provide node tree + signal/data binding contract if requested.
- **Unity**: clarify UI Toolkit vs uGUI before creating implementational files; document Canvas scaling/navigation or UI Toolkit flex layout, bindings, asset and input system compatibility as applicable. Do not mix project frameworks by assumption.
- **Unreal**: for UMG/Common UI (if chosen) specify widgets, focus/input mode, navigation actions, UI animations, binding and DPI/safe zone strategy; confirm engine version and plugins.

A developer must explicitly check supported syntax/API in their actual engine/version. An HTML mockup is a **prototype**, not a native Godot/Unity/Unreal integration.

## Integration quality gates

1. Assets import without hidden missing dependencies.
2. All interactive states and navigation links exist.
3. Game data is authoritative; no hardcoded balance numbers masquerading as real data.
4. No soft lock on back, error, input-device change or empty state.
5. Layout survives target resolutions/aspect ratios and UI scale.
6. UI behaviour passes agreed smoke checklist **in actual game**, not just static preview.

Mark each as `verified`, `not_tested`, `blocked`, or `not_applicable` with evidence when possible.

## Асинхронный выбор и восстановление

`pending` означает ожидание игрового результата, а не выданную награду. Отключай повторное подтверждение, но предусматривай обработку отказа, timeout/interruption и повторного входа. Timeout сам по себе не доказывает отказ: сначала сверяй авторитетное состояние, не начисляй награду повторно. Защита exactly-once должна находиться в игровом слое по контексту выбора/request ID, если протокол асинхронный. Сопоставляй ответ с актуальным экраном/выбором; игнорируй устаревший UI callback после закрытия сцены, сохраняя уже подтверждённый игровой результат. Имена и типы событий бери из проекта.
