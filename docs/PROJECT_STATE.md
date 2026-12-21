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

**Стол 3D · D · 21 декабря 2026.** [444bbf4](https://github.com/zampolit73/Misdeal/commit/444bbf404e463363fd1136acc8302caceb97fce5) обновил [драпировку, бархат и заднюю стену V0.85](qa/TABLE_3D_PROTOTYPE.md). Край накидки провисает под собственным весом и быстрее успокаивается. Холодный свет из окна и тёплый отсвет свечей выявляют рельеф камня за резным креслом. Сохранён [интерфейс D](https://github.com/zampolit73/Misdeal/commit/9101fd7b22b899a8c84b98dd7492ab6989014f4f) с путём к XIII слева и ресурсами 3–3–1–4 справа. Реплика поднимается над кнопками при подъёме карты. [Godot 4.7.2](https://github.com/zampolit73/Misdeal/actions/runs/50734332164) проверил F5, переход 3D → 2D → 3D и изолированный маршрут до входа в бой при 1280×720 и 960×540. Оба кадра 2D совпали с 0ab3c77 побайтно. [GUT](https://github.com/zampolit73/Misdeal/actions/runs/50734332148) прошёл 614/614. Продолжение после боевой награды и замер на целевой видеокарте остаются в очереди.

[Проверка импорта](https://github.com/zampolit73/Misdeal/actions/runs/50681976789) зарегистрировала четыре значка. Общую сверку блокирует расхождение SHA-256 `shaders/burning_hay_living.gdshader`, которое уже было на b010f80. До выпуска требуется отдельная проверка происхождения этой версии шейдера.

[Арены](qa/arena_scale_pass/README.md) · [Travel I и II](qa/TRAVEL_I_II_NATIVE_REVIEW.md) · [художественный аудит](qa/anti_slop_art_consistency/README.md). Публикация требует отдельного разрешения и [проверки прав](LICENSE_POLICY.md).

## Developer tools and CI

[DARK FORGE 3.0](forge/README.md) сохраняет FAST, STANDARD и FULL. Для серии используйте batch и проверенный образец. [Память](../tools/dark_forge/memory.json) связывает решения и ошибки с обязательными проверками. Smart QA сравнивает снимки с техническим эталоном 8787af94. Проверяйте предупреждения визуально. Команда context показывает связи файлов и историю проверок. next с ID и владельцем возвращает оставшиеся критерии. В [Smart QA](../.github/workflows/godot-pr-smoke.yml) одновременно идут GUT с Travel и игровые сценарии. Итоговый статус требует обе проверки для изменений игры. Режим release всегда импортирует проект с нуля. [Проверка стола на 3d9da17](https://github.com/zampolit73/Misdeal/actions/runs/50683265232) разделяет игровой маршрут и съёмку. F5 и этапы кампании F6 при 1280×720 и 960×540 прошли.

[Очередь](forge/board.json) · [Godot CI](CI_AUTOMATION.md) · [изолированный запуск F6](QA_HUB.md). Состояние очереди не влияет на игру.

[История до внедрения DARK FORGE 2.0](PROJECT_STATE_pre_DF2.md) · [снимок d6b9b9e](https://github.com/zampolit73/Misdeal/blob/d6b9b9efa7ecdcd90a3d80dda33e8b987b68d04f/docs/PROJECT_STATE.md)
