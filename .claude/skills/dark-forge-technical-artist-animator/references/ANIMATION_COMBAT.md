# Animation timing & combat gameplay contract

## Время и власть игровых систем

Используй секунды для игрового дизайна: `startup_seconds`, `active_seconds`, `recovery_seconds`, `cancel_window`, `i_frames` (если есть), `telegraph_start`, `event_time`. Визуальная анимация измеряется кадрами и fps (`clip_fps`). Нельзя объявлять frame N «моментом хита» без оговорки fps.

Пример чисто **иллюстративной** спецификации, НЕ утверждённые числа игрового дизайна:

```yaml
id: attack_heavy
clip_duration_s: 0.90
clip_fps: 12
loop: false
gameplay:
  startup: [0.00, 0.45]
  active: [0.45, 0.60]
  recovery: [0.60, 0.90]
events:
  - { at_s: 0.10, id: audio_windup }
  - { at_s: 0.45, id: swing_trail_start }
  - { at_s: 0.60, id: swing_trail_stop }
```

Проверяй сумму длительностей и политику inclusive/exclusive для границ интервалов. `active` window определяет дизайнер/код, а animation marker может запускать визуальный эффект, если callback гарантированно обрабатывается не более одного раза в нужном состоянии.

## Combat lifecycle

`idle → anticipation → attack_active → recovery → idle`, с отдельными `hit`, `stagger`, `death`, `cast`, `dodge` и корректными interrupt priorities. У каждого клипа: duration, loop, entry/exit, blend/cut policy, facing policy. Если clips не совпадают по конечной позе, нужны transition frames или обоснованный snap.

## Читаемость удара

- `anticipation`: различимый замах до опасного активного окна.
- `active`: конкретная контактная поза; совместимость с hitbox и частотой physics tick.
- `recovery`: окно реакции для игрока.
- `reaction`: не перекрывать gameplay-critical signals фейерверком.

`hitbox` — code-side authoritative; VFX/частицы следуют событию, но не должны стать единственным источником damage; latency между sampling animation и collision нужно учитывать.

## Синхронизация на разных частотах

12 FPS sprite sheet может отображаться в игре с 60 Hz physics. Рендер и physics имеют различные шаги. Нельзя наивно считать «кадр 5 == физический тик 5». Надёжнее задавать gameplay windows в секундах или фиксированных simulation ticks (с явным conversion), а keyframe event привязывать к разрешению визуального состояния. Для pause, speed scaling и hitstop уточняй, какая шкала времени замораживается.

## Проверка

Сравни data table и реально проигранную анимацию. Визуальный телеграф должен начинаться до активного удара, указатели и VFX — в правильных местах, invulnerability — в согласованных интервалах, hitstop — не прерывает обязательные callbacks. Разные скорости воспроизведения/модификаторы требуют повторного QA.
