# Animation specification

```yaml
asset_id: enemy_ash_warden
spec_revision: r01
engine: Godot 4.x   # confirm exact target project version
units: seconds
sprite_fps: 12
pivot_normalized: [0.50, 0.90]
source_art_status: concept  # approved_art needed for final production
states:
  - id: idle
    loop: true
    length_s: TBD
    transitions: [attack_heavy, hit, death]
  - id: attack_heavy
    loop: false
    length_s: 0.90
    transitions: [idle, hit, death]
    startup_s: [0.00, 0.45]
    active_s: [0.45, 0.60]
    recovery_s: [0.60, 0.90]
    events:
      - {time_s: 0.10, name: windup_vfx}
      - {time_s: 0.45, name: trail_start}
      - {time_s: 0.60, name: trail_stop}
  - id: death
    loop: false
    length_s: TBD
    transitions: []
root_motion: none
notes: Numbers are illustrative and require Game Designer approval.
```

Каждый диапазон — `[start,end)` для понятного включения границ. Расписанные числовые значения **не утверждённые игровые правила**. Согласовывай с конкретной боевой системой, не создавай damage callback внутри визуальной анимации вопреки gameplay authority.
