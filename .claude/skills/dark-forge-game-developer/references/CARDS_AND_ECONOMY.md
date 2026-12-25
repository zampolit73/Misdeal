# Card roguelike and deterministic effect resolution

## Модель карточной игры

```
CardDefinition   = { id, cost, target_rule, tags, effect_definitions, art_asset_id }
CardInstance     = { instance_id, definition_id, upgrades, runtime_modifiers }
CombatState      = { phase, player, enemies, draw_pile, hand, discard_pile,
                     exhaust_pile, energy, status_effects, rng_state }
EffectRequest    = { source_id, target_ids, type, args }
ResolvedEvent    = { type, source_id, targets, value, order }
```

- `CardDefinition` неизменяема в бою; прокачка или временный эффект живёт в экземпляре.
- Колоды содержат экземпляры/ID, а не прямые ссылки на UI-объекты.
- `EffectResolver` разрешает проверенные заявки; UI только визуализирует.
- Определи `Draw → StartTurn → PlayerActions → EndTurn → EnemyTurn → Cleanup` как **пример**, адаптируй к GDD.
- Отдельно зафиксируй победу/смерть в середине effect queue и что происходит с оставшимися эффектами.

## Порядок эффектов и ограничения

1. Validate action: фаза, наличие карты в руке, энергия, допустимые цели, запреты статусов.
2. Reserve/consume costs **в согласованной точке**, чтобы нельзя было двойным кликом сыграть одну карту дважды.
3. Remove card from hand to pending; produce deterministic queue.
4. Resolve FIFO или с explicit priority rule из GDD; triggers используют idempotency / recursion cap.
5. On complete, send card to discard/exhaust/retain; update view once per domain event.
6. Record choices / seed for replay (если replay действительно реализуется).

Минимальные status-правила: duration, stack policy (add/max/refresh/replace), tick timing, dispel policy, owner, stacking cap, visual hint. Для лора вроде «проклятие» недостаточно имени: нужен механический контракт.

## Edge cases, обязательные в тестах

- Пустая draw pile + непустая discard pile => корректная перетасовка; обе пустые => безопасная обработка.
- Карта исчезла из руки, потому что закончился ход или победа => pending action не исполняется дважды.
- Смерть цели посреди multihit/combo.
- Бесконечная связка gain energy → draw → repeat => защита от бесконечного event loop согласно GDD.
- Нулевая энергия и карта с изменяемой стоимостью.
- `Exhaust` и `Retain` одновременно: явно задать приоритет.
- Пассивный trigger испускает новый trigger: фиксированный порядок и предел шагов.
- Исключить UI-рассинхрон при drag/drop, cancel, double-click, паузе и смене сцены.

## Экономика

Храни все показатели (cost, gold, rarity, drop weights, upgrade deltas) в данных. Баланс в начале — гипотезы, а не «математически доказанное удовольствие». В тестах: средняя и дисперсия длины забега, сила архетипов, доля неиграбельных стартов, частота доступных решений, win rate по seed samples.

Для статистики не выдавай 5 вручную сыгранных забегов за репрезентативный баланс-тест.
