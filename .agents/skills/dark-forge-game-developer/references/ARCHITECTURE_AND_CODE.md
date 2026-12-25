# Architecture, code standards and boundaries

## Предлагаемая карта подсистем (адаптировать, не копировать слепо)

```
Game/
  Bootstrap/          # composition root, initial scene, config
  Core/               # deterministic rules: health, damage, resources, time
  Player/             # input adapter, controller, animation bridge
  Combat/             # action states, effects, hit/hurtbox, damage pipeline
  AI/                 # enemy brain, telegraph, states, nav adapters
  Content/            # static card/enemy/item definitions, IDs
  Roguelike/          # seeded map, rooms, rewards, run lifecycle
  Inventory/          # equipment, stack rules, items
  UI/                 # views and view models, navigation, feedback
  Persistence/        # schema, serialization, migration
  Presentation/       # VFX, animations, audio, camera shake
  Tests/              # unit, integration, smoke
Assets/               # art sources and imported derivatives if appropriate
Docs/                 # GDD contracts, ADR, manifest, acceptance
```

## Зависимости

- `Content → immutable definitions`; `Core → pure rules`; `Presentation/UI → consume state and events`.
- Не делай `Core` зависимым от UI node/object.
- Назначь один owner каждому изменяемому значению и формальный lifecycle: start/run/end/reset/load.
- Данные должны иметь стабильный `id`, семантические версии контрактов и валидацию на загрузке.
- События должны иметь документированный порядок; избегай циклов `event A -> B -> A` и регистрации нескольких listeners при повторном входе в scene.
- Не вставляй `GameManager` как свалку. Сервисы только когда есть явная причина глобальности.
- Расходы на архитектуру соотноси с масштабом. Для одного прототипа три-пять хороших скриптов лучше 30 абстракций.

## Контракты и инварианты

Для каждой подсистемы запиши: входные данные, выходы, побочные эффекты, единственный источник истины, крайние состояния, восстановление после ошибки, способ теста.

Например `ResolveAttack`: `(attackerId, targetId, attackDefId, combatSnapshot, rngState) -> (newCombatState, events, newRngState)`; не рендерит анимации и не читает клавиатуру.

При UI игре: model/view separation позволяет тестировать правила карт без движка и рендеринга.

## Git/patch дисциплина

- До патча определи список затрагиваемых файлов и текущий рабочий статус; не удаляй неизвестные пользовательские изменения.
- Минимальные изменения, объяснимое именование, читаемые diff, без секретов или бинарников в комментариях.
- Вводи commit-sized шаги; миграцию оформляй отдельно; не делай force push.
- Перед добавлением dependency проверь задачу, совместимость, права и поддержку; нативные инструменты предпочтительны для маленького проекта.

## Код и качество

- Логика должна иметь выраженные error states и guard conditions (null target, invalid card id, empty deck, failed save, missing animation).
- Рассчитывай delta строго один раз; физические события в фиксированном тике.
- Для сериализации избегай имплицитной зависимости от очередности словарей, node paths и имен видимых кнопок.
- У каждой опасной ветви исполнения — пример теста и обработка восстановления.
- Комментарии объясняют **почему**, не переписывают код.
