# Performance & compatibility QA

## Метрики и единицы
FPS = 1000 / frame_time_ms, но averages скрывают статтеры. В отчёте укажи target hardware, graphics preset, screen resolution, scene, VSync/frame cap, build type, profiler. Измеряй **frame time (median, p95/p99)**, peak memory/VRAM, load duration, gc spikes, shader compilation stutter and crash count, если инструменты доступны.

## Сценарии
Startup/cold load, boss with maximum attacks and VFX, 100 projectiles, all UI panels, pause/resume, long runs with repeated scene transitions, mass pickups, many enemies, return to menu and restart. Не выводи FPS из числа полигонов или скриншота.

## Ошибки измерений
Editor FPS и packaged release FPS могут различаться; headless smoke не подтверждает graphics performance. Сравнивай одинаковую сцену и hardware, warm/cold cache отдельно, фиксируй версию драйверов при баге. Если профилировщика нет — предложи instrumentation, не называй непроверенное число фактическим.

## Platform & controls
Gamepad, keyboard, keyboard layout, mouse, DPI scaling, alt-tab, window resize, locale, file permissions, offline startup, save path; отдельные supported OS/versions. Если релиз на Steam Deck/handheld — тестировать устройство или честно указать `NOT RUN`.
