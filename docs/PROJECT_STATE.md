# Misdeal — project state

Обновлено 21 декабря 2026 года. Здесь хранится проверенное состояние игры. [Следующие действия](forge/board.json) и [правила продолжения](HANDOFF.md) ведутся отдельно. При расхождении проверьте изменения main после указанной ревизии.

## Campaign and persistence

- **Act I:** 45 ordinary registered cards plus Bone Warden XIII. The run resolves 12 cards before XIII. The ordinary pool has context gates, including Ranger for Jack. Cinematic Travel V5 covers 24 Act I event locations with approved sources and configured fallback.
- **Act II:** Southern Road has 45 ordinary cards plus Gart XIII, 22 battle encounters including XIII, and 24 Travel locations with 63 outcomes. It uses the common campaign UI with act-specific content and rules. The player provisionally accepted the overall Travel presentation. Jack carries through state, comic and battle, with II Travel representation still open. [Act II catalog and design](ACT2_SOUTHERN_ROAD.md) · [Travel review](qa/TRAVEL_I_II_NATIVE_REVIEW.md).
- **F5 I → II and Continue are live.** A legitimate completed I retains the v3 slot until confirmed landing. v4 uses one run UID, the exact source checkpoint and current road RNG/route. Party, absolute HP, gold, build and run-wide one-use flags carry over. The same Last Deal limit applies across both acts. [Save contract](RUN_SAVE_SYSTEM.md) · [Production smoke and natural route](qa/act2_gateway_handoff/CAMPAIGN_SAVE_V4.md).

## Combat and builds

**Act I difficulty · 2026-12-20** [Campaign recheck](qa/act1_difficulty_285/README.md). 19/36 clears, Warden 19/31. Review two-scar trios and plan changes on paid retries. No gameplay changes.

**Southern Road 2.84 · 2026-12-20** [Normal difficulty](qa/travel_road_v5/normal.md). Middle and late patrols strengthened, Gart now 390 HP / 24 damage. Default-plan wins 31 → 29 of 32.

[Проверка Гарта и Джека](qa/travel_road_v5/gart_opening.md) · [Ставка на смерть](qa/DEATH_WAGER_MOTION.md) · [прочие бои и звук](qa/anti_slop_combat_audio/README.md).

## Presentation and readiness

F5 открывает трёхмерный зал. Переключатель F4 доступен в покое, предпочтение хранится в `user://table_view.cfg` отдельно от забега. В headless остаётся 2D. [Решения](DECISIONS.md) · [проверка F5](https://github.com/zampolit73/Misdeal/actions/runs/50661407444).

[Волшебник V0.83](qa/TABLE_3D_PROTOTYPE.md) на 62b8543 получил новый силуэт капюшона поверх динамики V0.82. На кадре F5 в 1280×720 верх капюшона всё ещё закрывает панель показателей. Измерение на целевой видеокарте остаётся открытым. [Общая проверка](https://github.com/zampolit73/Misdeal/actions/runs/50673243078) прошла после исправления импорта CSV в 6a5c677.

В [dbec37a](https://github.com/zampolit73/Misdeal/commit/dbec37a1cb281eadc4b0fd049796c3bfed9cfe1f) кнопки удержания и расклада выровнены, клавиша R выделена отдельно. В 3D подписи колоды и сброса отделены от чисел. Границы верхней панели и размеры карт сохранены. [F5, Godot 4.7.2](https://github.com/zampolit73/Misdeal/actions/runs/50676756861) · Переключение 3D → 2D → 3D прошло в 1280×720. [Общая проверка](https://github.com/zampolit73/Misdeal/actions/runs/50677244523) прошла на e76dbcd, GUT 613/613. [Геометрия кнопок](https://github.com/zampolit73/Misdeal/actions/runs/50677244503) проверена с зазорами 12 px. Отдельный прогон 3D-кампании дважды исчерпал 330 секунд после съёмки 96 кадров. Полный маршрут в 960×540 на этой ревизии не подтверждён.

[Арены](qa/arena_scale_pass/README.md) · [Travel I и II](qa/TRAVEL_I_II_NATIVE_REVIEW.md) · [художественный аудит](qa/anti_slop_art_consistency/README.md). Публикация требует отдельного разрешения и [проверки прав](LICENSE_POLICY.md).

## Developer tools and CI

[Очередь и проверки DARK FORGE](forge/README.md) · [Godot CI](CI_AUTOMATION.md) · [изолированный запуск F6](QA_HUB.md). Состояние очереди не влияет на игру.

[История до внедрения DARK FORGE 2.0](PROJECT_STATE_pre_DF2.md) · [снимок d6b9b9e](https://github.com/zampolit73/Misdeal/blob/d6b9b9efa7ecdcd90a3d80dda33e8b987b68d04f/docs/PROJECT_STATE.md)
