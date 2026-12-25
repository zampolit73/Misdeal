# Roguelike QA: procedural generation and run lifecycle

## Contract: generator determinism
Зафиксируй `generator_version`, `algorithm`, `config_hash`, `seed`, `platform`, `gameplay_input_trace`, `RNG stream separation`. Для сравнения одного и того же мира должны совпасть все релевантные входы. Внешние таймеры, непоследовательная итерация map/set и shared gameplay/VFX RNG часто ломают воспроизводимость.

## Обязательные инварианты
1. Старт находится в разрешённой области, игрок/враги не появляются в коллизиях.
2. Выход, обязательный ключ и boss room достижимы при предполагаемых способностях игрока.
3. Нет размещения событий на недостижимых узлах, блокировки двери без альтернативного получения ключа и softlock after boss.
4. Loot tables нормализованы по design contract, ID существуют, ограничения редкости/дублей выполнены.
5. Генерация не зависает при невозможных constraints; есть fallback/error signal.
6. Restart/new run не наследует чужие buff/debuff, seed или stage state.
7. Save/resume сохраняет seed, run stage, resources, player abilities; migration видна и тестируема.
8. `gameplay RNG` изолирован от cosmetic randomness; необязательное VFX не влияет на генерацию/урон.

## Тестирование
- Small known fixtures (минимальная комната, нулевая награда, один путь, петля, тупик) => deterministic unit tests.
- Batch seed fuzz N=настраиваемый, с записанным **каждым fail seed**; проверяй reachability BFS/DFS или navigation path на реальной геометрии.
- Long-session soak: 100+ переходов комнат/перезапусков, сбор ресурсов памяти, проверка stack overflow/double events.
- Boundary: max/min map dimensions, extreme branch probability, empty enemy pool, inventory full, boss death during unload.

Представляй coverage как `N seeds x config cases x builds`, отдельно флаг `no known failure in N tested cases` — **никогда не «все карты всегда проходимы»** без доказательства формального инварианта.
