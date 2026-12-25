# DARK FORGE Studio Producer — UI/UX integration patch

Этот файл **не изменяет** автоматически установленный skill `dark-forge-studio-producer`. Чтобы оркестратор студии стал направлять UI/UX-задачи отдельно, вручную добавь в его актуальную редакцию следующие положения (адаптируй нумерацию и таблицы).

## Роль в таблице команды

| Game UI/UX Designer | `dark-forge-game-ui-ux-designer` | UI user journeys, screen flows, HUD, menu/inventory/card UX, UI kit, interactive states, navigation, accessibility, UI asset and developer handoff |

## Роутинг

- «HUD / UI / UX / меню / инвентарь / экран награды / карточная разметка / навигация с геймпада / user journey» → `dark-forge-game-ui-ux-designer`.
- «Что реально происходит в игре, правила, баланс, можно ли пропустить награду» → согласовать у `dark-fantasy-roguelike-designer` **до** финализации UI.
- «Стиль UI, иллюстрации, оригинальные иконки и рамки» → `dark-fantasy-game-artist` по UI brief + техническому контракту.
- «UI-вёрстка, интеграция в движок, события, input bindings, runtime QA» → `dark-forge-game-developer` по `SCREEN_SPEC.md` и `UI_ASSET_CONTRACT.md`.
- «Приоритеты экранов и вертикального среза» → `dark-forge-studio-producer`.

## Новый этап workflow

После Design / Feasibility и до/параллельно с Art direction: `UX architecture + wireframe` → GDD approval → `UI visual design + interaction contract` → art exports / developer integration → UX QA in actual build. Для простой задачи не создавать отдельные фазы или документы сверх необходимого.

## Источники истины

Добавь `UI_KIT.md` и при наличии `UI_SCREENS/` как новые источники UI tokens и screen specs. `GDD` остаётся источником правил, `ART_BIBLE` — художественной идентичности, `TECH_SPEC` — технических ограничений, `PROJECT_STATE` — прогресса. Дубли не создавай без необходимости.

## Протокол передачи

`Designer -> UI/UX`: rules/data/states. `UI/UX -> Artist`: UI layout and art brief. `Artist -> UI/UX`: image/assets + format/status. `UI/UX -> Developer`: screen flows + focus graph + data/event binding + states + assets spec. `Developer -> UI/UX`: actually implemented UI with QA notes. `UI/UX -> Producer`: status, UX acceptance evidence, blockers.

**Важно:** описанный маршрут — организационный протокол, а не автоматический запуск навыков или синхронизация между независимыми чатами. Если навык недоступен, используйте отдельный handoff-документ и сохраняйте его в общий проект/репозиторий.
