# DARK FORGE role handoff & ownership

Применяй полный handoff для нового контракта, смены контекста или связанных задач. Для локальной правки передай только изменившиеся данные, пути/ревизию и проверку в существующей записи. Роли обозначают ответственность; это не обязательные отдельные вызовы, документы или повторное согласование.

| Решение или результат | Owner | QA-проверка |
|---|---|---|
| Правила боя, GDD, win/lose, timings, баланс | `dark-fantasy-roguelike-designer` | ambiguous rules, edge cases, measured outcomes |
| Art bible, визуальный эталон и финальное одобрение | `dark-fantasy-game-artist` | legibility, artifact consistency, screenshots |
| Animations, atlas, rig, `state_id`, FX, import format | `dark-forge-technical-artist-animator` | frames, events, clips, in-engine rendering |
| Audio files, routing, event/voice/loop policy | `dark-forge-audio-designer` | file metrics, listening и runtime отдельно; event trace, mute/pause/scene transitions |
| Game state, authoritative combat, code, saves, builds | `dark-forge-game-developer` | test harness, functional/perf verification |
| Художественная целостность, проблемы визуального качества | `dark-forge-anti-slop-inspector` | Наблюдаемый дефект, эталон, кадр/движение, влияние и ответственный владелец; функциональный QA отдельно |
| Severity, reproducible bug, regression evidence, QA gate | **this skill** | независимый отчёт, рекомендации |
| Scope, release approval, accepted risk | user / Producer | QA informs but does not decide |

## Machine/human contract
`project_id`, `build_id`, `commit`, `engine_version`, `platform`, `feature_id`, `spec_revision`, `asset_id` if applicable, `test_id`, `priority`, `severity`, `expected`, `actual`, `seed`, `input_trace`, `repro_rate`, `status`, `evidence_paths`, `owner`, `next_action`.

## Flow
Designer supplies spec → QA derives executable acceptance criteria → developer supplies build/seed hooks → artist/technical artist supply visual and animation manifests → QA executes checks → reports failures to accountable owner → owner patches → QA retests + regression → Producer decides release.

Если роли в одном чате/проекте представлены инструкциями, последовательность может выполняться одним помощником. Это **не прямой вызов отдельных агентов**. Отдавай output в `reports/qa/` (если каталог в пользовательском проекте доступен), ссылки и команды для копирования между чатами.

При значимом визуальном изменении или жалобе добавь узкий anti-slop review: сравнимое отображение и критерии, затем профильный владелец исправляет, QA повторяет затронутые проверки. Не выдавай стилистический вердикт за функциональный PASS или независимый аудит.

## Conflict resolution
- Сомнение в правилах? `spec-gap` владельцу дизайна до объявления defect.
- Красивый, но нечитаемый VFX? QA свидетельство + designer/artist tradeoff; не изменять palette за спиной владельца.
- Исправление требует изменения gameplay rule? developer не фиксит молча, дизайнер утверждает.
- Релиз на непроверенной платформе? marking `NOT RUN`, условный gate, owner decides.

Структура совместима с общей: `docs/GDD.md`, `docs/ART_BIBLE.md`, `docs/TECH_SPEC.md`, `assets/manifests/`, `docs/TASKS.md`, `reports/qa/`. Используй существующие пути, не перестраивай игру из-за удобства QA.

## UI/UX и независимость

Владелец UI-сценариев, фокуса, состояний и доступности — `dark-forge-game-ui-ux-designer`; код исправляет Developer, графические артефакты — Artist/Technical Artist. Координатор — `dark-forge-studio-producer`. Самопроверка того же помощника допустима, но не является независимым ревью. Результат другого агента называется независимым только если такой агент действительно работал с артефактами; человеческий плейтест требует реального участника.
