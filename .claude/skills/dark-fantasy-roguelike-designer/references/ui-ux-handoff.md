# DARK FORGE — Game Designer → UI/UX Handoff (v1.1)

## Source of truth и ownership

GDD (геймдизайнер) — **что игрок может сделать и каковы последствия**. `SCREEN_SPEC.md` (UI/UX Designer) — **как игрок об этом узнаёт и как совершает действие**. `ART_BIBLE.md` (Artist) — **как это выглядит**. `TECH_SPEC.md` (Developer) — **как это исполняется**. `BACKLOG.md` (Producer) — приоритет и принятие задачи. Если документы расходятся, инициируй решение, не переписывай чужую область без согласования.

## Обязательные поля для UI handoff

- `TASK-ID`, `FROM`, `TO`, `GDD_VERSION`, `STATUS`, `DEPENDENCIES`.
- Player goal / decision: что игрок должен понять и выбрать.
- Inputs: desktop keyboard/mouse; gamepad; touch — только требуемые платформы.
- Data source: поля/единицы/допустимые диапазоны/источник истины.
- Game rules: ограничения, цены, триггеры, условия отмены/повтора и ошибка.
- State/event matrix: loaded, empty, loading, selected, disabled, error, confirm, cancel.
- UX acceptance: игрок замечает цену, сравнивает последствия, не подтверждает случайно.
- Unknowns / design questions: нельзя выдумывать правила ради макета.

## Пример: выбор одной награды после боя (данные демонстрационные)

```
TASK-ID: DF-UI-001
FROM: dark-fantasy-roguelike-designer
TO: dark-forge-game-ui-ux-designer
GDD_VERSION: demo-0.1 (not approved production GDD)
GOAL: select exactly one of 3 reward cards after victory
RULES: choose 1 of 3, no reroll, choice commits on explicit confirm
DATA: reward_id, title, type, description, cost, rarity, icon_asset_id
STATES: reveal -> browsing -> focused -> confirmed -> exit; empty pool -> error
ON_CONFIRM: UI emits request_choose_reward(reward_id) once while a request is pending; game logic validates and grants exactly once; success event reward_granted(reward_id), rejection event reward_rejected(reward_id, reason)
ON_CANCEL: may return only if GDD explicitly permits; otherwise cancel/back is unavailable (hypothesis; needs GDD approval)
ACCEPTANCE: player compares cards, sees selection, understands irreversible choice
STATUS: DRAFT FOR UI, not runtime-tested
```

## UX review return

UI/UX → Designer: screenshot/wireframe or `SCREEN_SPEC.md`, contradictions with GDD, action mapping, focus issues, screen edge cases, proposed amendments. Review outcomes: `approved`, `approved_with_changes`, `needs_design_decision`. Never label a playtest or implementation complete without a real test.
