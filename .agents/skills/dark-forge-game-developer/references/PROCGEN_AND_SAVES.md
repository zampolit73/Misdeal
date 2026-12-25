# Procedural generation, RNG, saves

## Слои генерации

1. **Run plan:** граф узлов, акты, обязательные встречи, ветвления и pacing.
2. **Room selection:** тип комнаты, pool enemies, награды, сложность; ограничения соседства/редкости.
3. **Geometry:** тайлы, коллизии, cover, nav reachability, spawn safety, выходы.
4. **Decoration:** только визуал; не влияет на боевой RNG.
5. **Validation:** связность маршрута; обязательные ключи/выходы/арены; безопасные спавны; reachable navigation.

Генератор должен возвращать структуру `rooms + seed + warnings` и иметь ограниченное количество retry. При ошибке генерации — fallback валидная комната или понятная ошибка, не бесконечный цикл.

## RNG правило

- Один `run_seed` + раздельные потоки (map, enemy, loot, combat, cosmetic) или воспроизводимое разбиение seed.
- Не использовать global random неконтролируемо.
- Один и тот же seed+версия генератора+данные => один и тот же **проверяемый** результат в целевой среде; не обещай кроссплатформенную идентичность floating point без теста.
- Логи багов: engine_version, build_id, content_schema_version, seed, room_index, event sequence/trace.

## Save contract

Пример JSON (структура, не требование конкретного формата):

```json
{
  "schema_version": 1,
  "build_version": "prototype",
  "run_seed": 12345,
  "room_index": 3,
  "player": {"hp": 38, "energy": 2},
  "inventory_item_ids": ["blade_01"],
  "rng_states": {"loot": "opaque-engine-value"}
}
```

- `schema_version` и `content_version` должны быть независимыми по необходимости.
- Атомарная запись: temp file → fsync/rename где возможно; backup для критичных сейвов.
- Load: validate data shape, bounds, unknown IDs; fallback / clear recoverable error.
- Не сериализуй указатели на объекты сцен, `NodePath` как вечную идентичность или display text вместо ID.
- Если нужен deterministic replay — seed **недостаточен**, записывай ещё решения/inputs и версии кода/данных.

## Property tests

- Все достижимые комнаты имеют exit и в них можно дойти из spawn.
- N seed-прохождений не приводят к exception или endless loop; N явно укажи.
- Save→Load→Save сохраняет семантические поля.
- Новый run после смерти не наследует buffs/listeners предыдущего.
- Генератор завершает работу за заданный limit по времени/итерациям или возвращает controlled failure.
