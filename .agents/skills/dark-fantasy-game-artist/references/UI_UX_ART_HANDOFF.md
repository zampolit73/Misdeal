# DARK FORGE — UI/UX → Artist: UI Asset Production (v1.1)

## Ответственность

`dark-forge-game-ui-ux-designer` принимает структуру экрана, интерактивные состояния, информационную иерархию, input graph; `dark-fantasy-game-artist` создаёт визуальные ассеты по утверждённой арт-библии; `dark-forge-game-developer` задаёт правила импорта, DPI/атласы/память и проверяет runtime; `dark-forge-studio-producer` согласует масштабы.

## UI-art contract

```yaml
TASK_ID: DF-UI-001-ART
FROM: dark-forge-game-ui-ux-designer
TO: dark-fantasy-game-artist
SCREEN: reward_selection
ASSET_ID: ui/reward_panel_frame
FUNCTION: highlight focused/selected reward while retaining contrast
STYLE_REF: ART_BIBLE.md (project-specific)
VARIANTS: [default, focused, selected, disabled]
EXPORT: RGBA PNG (pending engine agreement)
DIMENSIONS: pending screen contract
NINE_SLICE: pending UI scaling decision
PADDING: pending UI scaling decision
LOCALIZATION: space for longer labels; no text baked into art
STATUS: request, not delivered
```

## Минимальная проверка перед передачей

1. Имена и количество вариантов соответствуют `SCREEN_SPEC` и `UI_ASSET_CONTRACT`.
2. Есть исходник (если создан), экспорт, понятный alpha и manifest; непроверенный экспорт помечен.
3. Цвет/контраст читаемы на игровом фоне в целевом масштабе; эффект не маскирует game-critical информацию.
4. Pixel art не растянут дробным масштабом; 9-slice/пивот и dpi оговорены, не угадываются.
5. Нет текстов, жёстко встроенных в фон, если ожидается локализация.
6. Нет заявлений об импорте или анимации, которые не выполнялись реально.

## Отчёт

`TASK_ID | ASSET_ID | SOURCE_FILE | EXPORT_FILE | DIMENSIONS | STATES | ALPHA | LICENSE | CHECKED | RISKS | NEXT_OWNER`

Если отсутствует существующий UX-бриф и задача только художественная, изображение можно создать напрямую, но указать, что это **UI art concept**, а не проверенный UX/интерактивный экран.

## Техническое производство и проверка

`dark-forge-technical-artist-animator` получает утверждённый внешний вид, исходные кадры/слои и asset contract, готовит atlas/rig/motion/export. `dark-forge-qa-engineer` получает ссылки на конкретную ревизию и проверяемые критерии: размер, альфа, читаемость, состояния. Не выдавай передачу брифа за завершённую анимацию или импорт. Для отдельной иллюстрации эти этапы не обязательны.
