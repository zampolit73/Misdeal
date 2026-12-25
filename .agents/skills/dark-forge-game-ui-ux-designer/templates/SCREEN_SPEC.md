# UI SCREEN SPEC — `{{screen_id}}` / version `{{version}}`

> Copy this template for each meaningful UI screen. Keep it small for MVP. All placeholders must be filled or marked `TBD`.

## Context
- Task ID / owner / date: `{{task_id}}` / `UI/UX` / `{{date}}`
- Project / scene / GDD reference + version: `{{project}}` / `{{scene}}` / `{{gdd_ref}}`
- Player goal: `{{goal}}`
- Game state and trigger for opening: `{{trigger}}`
- Platforms / inputs / engine: `{{platforms}}` / `{{inputs}}` / `{{engine}}`
- Design reference ratio, UI scale, safe margins: `{{ratio}}` / `{{scale}}` / `{{safe}}`

## Content zones (priority P0..P3)

| Zone ID | Purpose / player question | Priority | Data source | Responsive behaviour |
|---|---|---|---|---|
| `primary` | `...` | P0 | `...` | `...` |
| `secondary` | `...` | P1 | `...` | `...` |

## Interaction flow

```text
[Open] -> [Initial focus] -> [Inspect/Choose] -> [Commit?] -> [Game acknowledgement] -> [Return]
                       \-> [Back/Cancel] -> [Return]
                       \-> [Error] -> [Recovery]
```

- Default focus: `{{focus}}`
- Navigation graph / wrap policy: `{{focus_graph}}`
- Mouse and keyboard mappings: `{{mk}}`
- Gamepad mappings: `{{controller}}`
- Touch interactions (if required): `{{touch}}`
- Pause / modal behaviour / when gameplay input is consumed: `{{modal_policy}}`

## States and edge cases

| State | Visible difference | Allowed actions | Event / outcome |
|---|---|---|---|
| Default | `...` | `...` | `...` |
| Focus / hover | `...` | `...` | `...` |
| Disabled | `...` | `...` | `...` |
| Loading/pending | `...` | `...` | `...` |
| Empty | `...` | `...` | `...` |
| Error | `...` | `...` | `...` |
| Long text / localization | `...` | `...` | `...` |

## Visual contract
- Art Bible / approved colors & fonts: `{{art_bible_ref}}`
- UI tokens / components: `{{tokens_ref}}`
- Mockup/wireframe or actual file location: `{{asset_or_file_path}}`
- Layer ordering and constraints: `{{constraints}}`
- UI scale and accessibility: `{{accessibility}}`

## Game data + developer handoff

| Binding/event | Type / payload | Authority / source | UI update trigger |
|---|---|---|---|
| `{{example_data}}` | `...` | `GameState` | `...` |
| `{{example_event}}` | `...` | `UI -> Game` | `...` |

- Actual asset files / naming / import notes: `{{asset_contract_ref}}`
- Loading/failed game response, double-submit handling: `{{event_rules}}`
- Unresolved design / art / technical questions: `{{open_questions}}`

## Acceptance and status

- [ ] Core choice is readable at target game scale.
- [ ] Critical data matches approved game rules (no invented balance values).
- [ ] Mouse/keyboard path tested on actual implementation.
- [ ] Controller path tested if supported platform requires it.
- [ ] Cancel/back/error/empty/disabled tested.
- [ ] Localization/layout checked for defined targets.
- [ ] Assets imported into actual engine and verified (if implementation requested).
- Evidence links: `{{links_or_not_tested}}`
- Status: `planned | specified | mockup_created | assets_exported | prototype_created | engine_integrated | runtime_tested | user_playtested`

- Checks: scope, PASS/FAIL/NOT RUN/BLOCKED, evidence, input_revision, environment; статус артефакта выше не заменяет результаты проверок.
