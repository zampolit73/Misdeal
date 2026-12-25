# Межролевой handoff и ownership

Применяй полный handoff для нового контракта, смены контекста или связанных задач. Для локальной правки передай только изменившиеся данные, пути/ревизию и проверку в существующей записи. Роли обозначают ответственность; это не обязательные отдельные вызовы, документы или повторное согласование.

## Единственное общее рабочее состояние

В идеале хранить в репозитории:

```
/docs/PROJECT_BRIEF.md       # видение, платформа, scope
/docs/GDD.md                 # игровые правила — owner: Game Designer
/docs/ART_BIBLE.md           # стиль — owner: Art Director
/docs/TECH_SPEC.md           # архитектура — owner: Game Developer
/docs/ASSET_MANIFEST.md      # файлы + размеры + статусы
/docs/TASKS.md               # IDs, owner, зависимости, acceptance
/docs/DECISIONS/             # ADR и авторские решения
```

Если файлы из чужих навыков не доступны — **не притворяйся**, что ты их прочитал. Используй поставленный пользователем текст, создай handoff request и работай на подтверждённых предположениях.

## Владение решениями

| Решение | Owner | Кого консультировать |
|---|---|---|
| Core gameplay, карточные эффекты, баланс | Game Designer | Engineer, QA |
| Engine, structure, save, performance, tooling | Game Developer | Designer, Technical Artist |
| Mood, персонажи, палитра, визуальный язык | Art Director | Designer, Engineer |
| Export rig, clips, hit frames, shaders | Technical Artist / Animator | Art Director, Engineer |
| UX flows/UI states | UI/UX (`dark-forge-game-ui-ux-designer`) | Designer, Artist, Engineer |
| Звуковые ассеты, микс, event/loop/voice policy | Audio Designer (`dark-forge-audio-designer`) | Designer, UI/UX, Technical Artist, Engineer |
| Тест-план, regression, reproduce | QA | Engineer, Designer |
| Scope и приоритеты | Studio Producer (`dark-forge-studio-producer`) / владелец проекта | Все по необходимости |

## Полный цикл фичи

1. **Designer → Developer:** feature ID, user action, rules, edge cases, GDD link, acceptance, balance hypothesis.
2. **Designer → UI/UX:** game rules, player decisions, state transitions, authoritative data and UX acceptance.
3. **UI/UX → Artist:** approved screen structure, component variants, icon/panel briefs, size/padding/alpha requirements.
4. **UI/UX → Developer:** screen spec, focus graph, data bindings, UI events, localization and accessibility constraints.
5. **Developer → Artist:** asset request ID, gameplay role, camera, frame sizes, pivot, animation clips, triggers, target engine import constraints.
6. **Artist → Developer/UI/UX:** files + manifest + revision + license; UI/UX checks presentation, Developer checks import.
7. **Developer → UI/UX:** concrete runtime screen, test status, deviations, usability risks and focus issues.
8. **Developer → QA:** build/source revision, test steps, seed, expected results, actual verification status.
9. **QA → Designer/UI/UX/Developer:** defects, severity, repro, playfeel observations; gameplay decisions remain with Designer.
10. **Studio Producer/Owner:** accepts or returns a vertical slice with explicit acceptance criteria.

## Шаблон ответа для реальной передачи между навыками

```
TASK-ID: DF-023
TO: dark-fantasy-game-artist
FROM: dark-forge-game-developer
CONTEXT: 2D top-down, pixel art, Godot 4.x, PC
REQUEST: 1 enemy, idle/attack/hit/death; separate shadow
TECHNICAL CONTRACT: frame 96x96, RGBA, pivot normalized (0.5,0.9),
                    nearest, manifest mapping frames/clip timing
DESIGN OWNER: dark-fantasy-roguelike-designer
ACCEPTANCE: legible attack windup at gameplay zoom, correct alpha,
            consistent pivot, identical frame canvas, import preview
DEPENDENCIES: approved concept design / style bible
STATUS: READY FOR ART (not yet created)
```

Данные выше — **пример**; реальные параметры нужно согласовать. Навыки не посылают друг другу сообщения магически, если нет общей среды/оркестратора.

## Audio handoff

Developer передаёт engine/platform profile, authoritative event/occurrence IDs, lifecycle и budgets. Audio Designer возвращает существующие файлы, asset revisions, routing, voice/loop policy и измерения. Technical Artist согласует timebase и animation markers. Для runtime проверь один источник запуска, отмены, pause, mute, повторный вход и сохранение настроек. Audio-файл с успешным анализом ещё не является проверенным звуком в сборке.

## Конфликты

- Художник предлагает анимацию без нужного телеграфа → запрашиваем animation adjustment, не скрыто удлиняем игровой cooldown.
- Геймдизайнер задаёт эффект с рекурсивным loop → инженер возвращает конкретный exploit + 2 варианта ограничения; решение за designer.
- Нет ассета → используем placeholder с ключом исходного asset ID; арту отдаём отдельную задачу.
- Проект не запускается → честно `BLOCKED` с причиной и проверенным workaround, не маскируем картинкой.

## UI-implementation handoff

Use `references/UI_INTEGRATION.md` for precise runtime constraints. `SCREEN_SPEC.md` originates from `dark-forge-game-ui-ux-designer`; UI art is supplied by `dark-fantasy-game-artist`. A PNG preview is not an interactive UI, and writing code is not proof of a successful engine launch.
