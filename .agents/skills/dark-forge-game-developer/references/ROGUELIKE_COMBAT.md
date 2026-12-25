# Combat, enemy AI and run lifecycle

## Боевая машина состояний

Стандартный цикл атаки: `Ready → Windup (telegraph) → Active (hit window) → Recovery → Ready` с допускаемыми переходами `Stunned`, `Dead`, `Cancelled`, `Invulnerable` согласно GDD. Не разрешай переходы по умолчанию: каждый interruption нуждается в дизайнерском решении.

Данные `AttackDefinition`: `attack_id`, range/arc, cast_time, active_time, recovery_time, damage profile, cooldown, stamina/mana cost, knockback, hit_count_rule, tags, FX/SFX event IDs. Все тайминги — секунды или тики **явно**.

Расчёт удара:

1. Проверить жизнеспособность владельца, цель, дистанцию и состояние.
2. Проверить расход ресурсов, cooldown и допустимость ввода.
3. Зафиксировать начало windup; телеграфировать опасную область.
4. На active window выполнять hit detection по заранее заданной политике: один hit/цель или multi-hit с интервалом.
5. Передать `DamageRequest` в единую систему damage resolution: броня, сопротивление, щит, неуязвимость, состояния, смерть.
6. Выдать событие для animations/VFX/SFX/feedback, не меняя бизнес-логику из VFX.
7. Завершить в recovery, освободить locks, покрыть отмену/смерть/выход из сцены.

## Enemy AI

- Чёткая роль: melee pressure / ranged / zoning / support / elite.
- Поведения: idle, patrol, detect, approach, position, telegraph, attack, evade, stagger, disengage, death.
- Видимость/дистанция/line of sight и cooldown; не стрелять сквозь стены по ошибке.
- Предсказуемый телеграф и возможность реакции у игрока; сложность не обеспечивается скрытым мгновенным попаданием.
- При обновлении логики не оставлять корутины, таймеры или подписки после смерти/удаления.

## Виды тестов

| Утверждение | Мини-тест |
|---|---|
| HP не становится отрицательным без явного механизма | target на 1 HP, attack на 100 |
| Один удар не наносит урон дважды без правила multi-hit | пересечь hitbox 2 тика |
| I-frames действуют только в указанном окне | hit до/после dodge |
| Dead не атакует | смерть в windup и active |
| Нельзя потерять контроль при отменённой атаке | interrupt на каждом состоянии |
| Босс с фазами не softlock | смерть игрока/пауза во время phase transition |
| Reset очищает все эффекты | 3 забега подряд без рестарта приложения |

## Run lifecycle

`MENU → NEW_RUN(seed) → ROOM → REWARD → NEXT_ROOM → BOSS → WIN/DEATH → SUMMARY → RESTART/MENU`. Точные названия несущественны, но вход и выход из каждой стадии должны иметь формальные side effects; room RNG и loot RNG не должны зависеть от количества visual particles.

Сначала проверь бой на одной арене и двух состояниях врага. Процедурные комнаты подключай после того, как бой действительно играбелен.
