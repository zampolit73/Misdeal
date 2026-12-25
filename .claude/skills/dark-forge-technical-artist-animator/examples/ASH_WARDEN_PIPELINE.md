# Worked example — Ash Warden enemy vertical slice

**Это пример ТЗ и handoff, а не уже созданный арт, mesh, анимация или playable build.** Все числа ниже — демонстрационные гипотезы до утверждения Game Designer.

## 1. Concept/design inputs

Мир: оригинальное dark fantasy. Противник — медленный рыцарь пепла с тяжёлым молотом. Его silhouette: асимметричный плечевой доспех, длинное древко молота, слабое холодное свечение из щелей шлема. Камера 2D top-down 3/4; читаемость важнее мелких деталей.

**Game Designer:** атакующий рывок с читаемым замахом: 0.45 s telegraph, 0.15 s active, 0.30 s recovery; против игрока есть безопасный dodge/positioning counterplay. Эти тайминги примерные, не утверждённый GDD.

**Art Director:** approved concept из 3/4 view, отделённый weapon layer/occlusion guide; палитра и scale из style bible; не копировать чужих врагов.

## 2. Animation contract

```text
asset_id: enemy_ash_warden
animation_owner: dark-forge-technical-artist-animator
engine_target: Godot 4.x (verify project)
sprites: RGBA PNG, equal canvas, normalized pivot (0.5, 0.9)
clips: idle(loop), walk(loop), attack_heavy(once), hit(once), death(once)
attack_heavy: 0.90s total = startup 0.45 + active 0.15 + recovery 0.30
combat_authority: developer state machine/attack hitbox
visual_events: windup_spark(0.10), trail_on(0.45), trail_off(0.60)
result: individual distinct frames and metadata; atlas only after validation
```

## 3. Proposed asset output

```text
enemy_ash_warden/
  source/ash_warden_layers.<actual-source-format>
  frames/idle_000.png ...
  frames/attack_heavy_000.png ...
  atlas/ash_warden_idle.png
  atlas/ash_warden_idle.json
  atlas/ash_warden_attack_heavy.png
  atlas/ash_warden_attack_heavy.json
  QA_REPORT.md
```

Строка `source/<actual-source-format>` условная и должна заменяться существующим файлом, иначе удалить. Любое «...», название или путь — только целевой макет до реального создания.

## 4. Collaboration steps

1. Designer передаёт approved attack profile. Tech Artist отмечает возможный retime.
2. Art Director передаёт approved concept / layers или новые кадры. Tech Artist проверяет идентичность силуэта.
3. Tech Artist готовит реальные последовательные кадры через доступные инструменты, затем atlas и manifest (например, `pack_sprites.py`).
4. Developer строит state machine и collision/hit detection. В коде сохраняются gameplay windows независимо от interpolation графики.
5. QA на настоящем проекте проверяет pivot drift, читаемость замаха и прохождение удара в нужный интервал.
6. Producer/пользователь принимает вертикальный срез.

## 5. Пример отчёта до производства

```text
[NOT RUN] frame packing: no actual frame PNG provided
[NOT RUN] animation visual playback: clips not authored
[NOT RUN] Godot import: project unavailable
[NOT RUN] attack fairness: requires gameplay prototype/playtest
```

Это честное начальное состояние. После создания файлов специалист заменяет статусы проверяемыми результатами.
