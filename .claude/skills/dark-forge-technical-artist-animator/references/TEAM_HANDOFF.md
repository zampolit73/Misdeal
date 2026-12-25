# Team handoff: DARK FORGE 2.0

Применяй полный handoff для нового контракта, смены контекста или связанных задач. Для локальной правки передай только изменившиеся данные, пути/ревизию и проверку в существующей записи. Роли обозначают ответственность; это не обязательные отдельные вызовы, документы или повторное согласование.

## Ownership: один владелец у каждого решения

| Артефакт или решение | Владелец | Обязательно согласует |
|---|---|---|
| Rules/GDD, hit timing, i-frames, counterplay | `dark-fantasy-roguelike-designer` | Developer, Tech Artist |
| Art bible, approved silhouette, palette, materials | `dark-fantasy-game-artist` | Tech Artist, Designer по читаемости |
| Frames/rig/skin/clips/particles/import-ready content | **этот навык** | Artist по виду, Developer по контракту |
| Engine state machine, authoritative combat, gameplay code | `dark-forge-game-developer` | Designer, Tech Artist |
| Интеграционная сборка и реальные engine tests | `dark-forge-game-developer` | Tech Artist, QA при наличии |
| UI motion, состояния и удобство | `dark-forge-game-ui-ux-designer` | Tech Artist, Developer |
| Звук, voice/loop policy, синхронизация с клипами | `dark-forge-audio-designer` | Tech Artist, Developer, Designer по смыслу события |
| Воспроизведение дефектов и QA evidence | `dark-forge-qa-engineer` | Владельцы затронутых артефактов |
| Визуальная целостность, motion/regression review | `dark-forge-anti-slop-inspector` | Tech Artist, Artist; QA для функциональных регрессий |
| Приоритеты и приёмка | `dark-forge-studio-producer` | Все затронутые роли; пользователь по существенным изменениям |

## Единый язык обмена

- `asset_id`: стабильный ID латиницей, например `enemy_ash_warden`.
- `spec_revision`: версия спецификации, например `r03`, чтобы не смешивать старые кадры и новые тайминги.
- `state_id`: `idle`, `locomotion`, `attack_heavy`, `hit`, `death`. Не менять регистр и имена без миграции.
- `timebase`: указывай **секунды** (gameplay) и FPS (визуал), не смешивай с тиками физики.
- `source_status`: `concept`, `approved_art`, `work_in_progress`, `asset_built`, `asset_validated`, `engine_imported`, `in_build`.
- `qa_status`: `PASS / FAIL / NOT RUN` **по отдельным проверкам**; один green label не заменяет доказательств.

## Hand-off 1: Game Designer → Technical Artist

Нужны: role/enemy ID, camera, action states, базовая частота, **telegraph/window/recovery** в секундах, границы invulnerability, приоритеты состояний, необходимые визуальные сигналы, контригра, hit/hurtbox owner. Ответ: feasibility, предложенные clips, план анимаций, конфликтующие ограничения и duration/implementation risks.

## Hand-off 2: Art Director → Technical Artist

Нужны: approved concept reference, состав слоёв/частей, material cues, palette, scale reference, poses, side/front/back, directional views, trademark/IP provenance. Ответ: технические требования к исходникам, разрезка слоёв, поворотные виды, safe zones, corrections needed. Не отбрасывать утверждённый дизайн без согласования.

## Hand-off 3: Technical Artist → Game Developer

Передавай **архив или дерево файлов** с `asset_manifest.json` (или аналогом), конкретным списком клипов и frames, axes/scale/pivot, import/profile, event mapping, socket naming, dependencies, QA evidence, known caveats. Получай от Developer ответ `integrated`, `blocked` или `needs revision`, со ссылкой на файл/сцену и воспроизводимые шаги.

## Hand-off 4: Developer → Technical Artist (feedback)

- `ISSUE-T01`: pivot jitter at attack frame 3 → вернуть с двумя изображениями/координатами, не «переделай всё»;
- `ISSUE-T02`: clips mismatched state machine → сверить ID/loop settings;
- `ISSUE-T03`: costly 3D transparencies → profiler evidence, budget and scene conditions;
- `ISSUE-T04`: artist updated costume → определить затронутые sprites/UV/materials и назвать revision.

## Исключения и эскалация

1. **Без GDD:** не придумывай game rules — используй provisional timing как гипотезу и передай на согласование.
2. **Без approved art:** можно сделать greybox/prototype ассет, но нельзя называть его финальным художественным результатом.
3. **Нет разработчика/движка:** возможна статическая проверка атласа или экспорт asset kit; честно сообщи, что импорт не проверен.
4. **Конфликт анимации и hit frames:** сначала зафиксируй gameplay invariant, затем предложи animation retime / secondary movement / telegraph variation; зафиксируй утверждение владельца дизайна.
5. **Несколько персонажей:** применяй общие профили/manifest per-character, изменение боёвки не делай глобальным молча.

## Рекомендуемая структура общей папки

Если структура уже создана — **используй её**, не меняй пути без разрешения. Для нового проекта совместимый вариант с существующим `dark-forge-game-developer`:

```text
docs/PROJECT_BRIEF.md       # видение и платформа
docs/GDD.md                 # игровые правила
docs/ART_BIBLE.md           # художественное руководство
docs/TECH_SPEC.md           # техническая архитектура
docs/ASSET_MANIFEST.md      # пути, ID и статусы ассетов
docs/TASKS.md               # единая очередь задач
docs/DECISIONS/             # утверждённые решения
assets/source/              # исходники, если существуют
assets/processed/           # подготовленные ассеты
assets/manifests/           # машинные метаданные
reports/qa/                 # измеримые проверки
```

**Важное ограничение:** наличие Skills и этих ссылок в одном ChatGPT-проекте не означает автоматическую связь процессов. Нужен общий рабочий контекст или оркестратор. Передавай документы, которые можно вручную загрузить в нужный чат/роль.
