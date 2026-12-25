# Engine-specific QA adapters

До выбора команды проверки выяви: `engine + exact version`, installed plugins/packages, OS, binaries, project path, scripts, IDE/editor. Проверяй `--help` либо документацию установленной версии. Ниже — примеры *режимов*, не универсальные готовые команды.

## Godot
- GDScript domain tests откажутся запускаться без сцены только если смешаны с scene tree: отделяй pure logic от Node.
- Smoke: возможно использовать Godot CLI headless (например, `godot --headless --path <project> --quit` для проверки загрузки проекта в поддерживаемых версиях), **но факт запуска и код выхода проверяй**. Это само по себе не доказывает, что игровой цикл проходим.
- GUT — отдельный addon, не входящий в базовый Godot: не писать `gut`-команды, пока не выяснены установка и путь.
- Проверки: debug assertions/logs, node ownership, signals duplicate connections, import warnings, time-scale pause, collisions, save path (`user://`), input maps, performance profiler.

## Unity
- Unity Test Framework (`EditMode`, `PlayMode`), сборки player, smoke в standalone. Без проекта нельзя утверждать наличие Unity packages и работоспособность batchmode/test runner. При сравнении build pipeline сохрани Editor version, installed package versions, target platform, actual log, exit code.
- На практике PlayMode тесты могут зависеть от ассетов, domain reload, scene lifecycle, physics update timing; избегай произвольных `WaitForSeconds` там, где есть контролируемый тик.

## Unreal
- Automation Framework tests, Functional Tests, Gauntlet если развернуты; отдельно validation/cook/package/smoke. Версии движка влияют на тестовый CLI, cooked assets, platform tools и требования к графике.
- Не объявляй unit test движка «пройденным», если был прочитан Blueprint graph либо собран pseudocode.

## Независимые тесты
Pure data invariants, JSON/CSV validation, property simulation, log integrity и asset manifest tests можно выполнять вне движка; маркировать `STATIC/HEADLESS-DATA`, а не `RUNTIME-ENGINE PASS`.

## Проводка в CI
Collect logs, crash dumps (с privacy фильтром), report JSON/JUnit, artifact hashes, deterministic seeds; preserve failure traces. CI success означает только прохождение конкретного набора проверок, не гарантию отсутствия дефектов.
