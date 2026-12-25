# DARK FORGE — Senior QA Engineer & Game Tester v1.3.1

Готовый AI skill для независимого контроля качества игр: Godot, Unity, Unreal; roguelike/roguelite, карточные игры, 2D/pixel-art/3D, UI, анимации, игровые сохранения и производительность.

## Содержимое

- `SKILL.md` — основной документ навыка: роль, процесс, компетенции, взаимодействие с DARK FORGE Studio.
- `references/` — 10 практических QA-стандартов: test pyramid, bug triage, engine testing, roguelike, card games, assets/UI, performance, evidence, handoff, release.
- `templates/` — копируемые тест-план, тест-кейс, баг-репорт, QA-отчёт, handoff, release checklist и policy JSON.
- `examples/` — образец vertical-slice test plan + **синтетические** run telemetry logs.
- `scripts/qa_probe.py` — Python stdlib CLI проверки **целостности логов**, без запуска игрового движка.
- `scripts/verify_skill.py` — проверка package layout, ссылок и YAML-like frontmatter имени навыка.
- `tests/test_qa_probe.py` — local unit tests для инструмента.
- `PROJECT_SETUP.md` — подключение к ChatGPT Project.

## Пример использования

Вызов навыка: «Проверь игровую сборку roguelike и дай воспроизводимые баг-репорты с тестами по seed». При отсутствии файлов игры специалист должен сделать тест-план и пометить actual execution `NOT RUN`, **а не выдавать фиктивный PASS**.

### Проверка синтетических логов

Из папки навыка:

```bash
python scripts/qa_probe.py --events examples/sample_runs.jsonl \
  --policy templates/qa_policy.example.json --out report.json
```

Небольшая тестовая выборка выдаст warning `INSUFFICIENT_SAMPLE_RATE_NOT_EVALUATED` для win-rate, но данные останутся синтаксически валидны. Для настоящей игры сначала организуйте instrumentation с соблюдением privacy. Не воспринимайте synthetic events как статистику реальных игроков.

```bash
python -m unittest discover -s tests -v
python scripts/verify_skill.py
```

Утилиты работают на Python 3.10+ и используют только standard library. Godot/Unity/Unreal в архив не входят. Никакого автоматического доступа к игре или другим ChatGPT навыкам архив не создаёт.

## Совместимость

Используются те же имена ролей и контракты, что в навыках:

- `dark-fantasy-roguelike-designer` — механики, GDD, баланс.
- `dark-fantasy-game-artist` — арт-дирекшен, иллюстрации.
- `dark-forge-technical-artist-animator` — риг, анимация, VFX, import pipeline.
- `dark-forge-game-developer` — архитектура, реализация, сборка.

QA рекомендует `GO / CONDITIONAL GO / NO GO`; владелец проекта утверждает релиз.

## QA probe 1.2
Коды CLI: 0 — валидный лог без политики или все запрошенные проверки PASS; 1 — порог нарушен; 2 — повреждённый вход/политика; 3 — данных недостаточно. Читай `policy_status` и `policy_checks`, не приравнивай валидный лог к проверенной игре. `scripts/verify_skill.py` проверяет структуру и контрольные суммы инструкций и утилит пакета (служебные UI-метаданные и иконка исключены, поскольку сервис нормализует их при сохранении); после намеренного изменения поддерживающий навык может обновить их флагом `--refresh-manifest`.
