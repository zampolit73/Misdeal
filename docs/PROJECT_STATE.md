# Misdeal — project state

**UX 2.0 · 22 декабря 2026** [Аудит и парное сравнение](qa/UX20.md). Общие приказы отряда на поле, расширенный план по желанию. В акте I экран победы объединён с дорогой. Монеты без выбора записываются вместе с картой. Тайник, ставка и улучшение сохраняют выбор. В обоих актах можно выбирать темп перебивок. Итоги проверки ревизии в UX20 на доске.

**Волшебник W19 · 22 декабря 2026** Обновлены поперечные сечения рукавов и нормали вдоль швов. Накидка опускается от застёжек, ворот лежит по косой. [Проверки WIZARD-W19](forge/board.json). Для сравнения с W18 на a51404e0 использовать 09_signet, 08_portrait и velvet_1_00 … 45 из inspection обеих ревизий.

**Волшебник W18 · 22 декабря 2026** Смягчены пересечения складок у локтя. На внутренней стороне манжеты добавлен округлый подгиб с шёлковой подкладкой. [Проверки WIZARD-W18](forge/board.json). Для сравнения версий использовать только velvet_1_00.webp … velvet_1_45.webp из inspection двух полных прогонов. Контрольные velvet_0 отключают инерцию внутри текущей версии. База W17 — d56175b1.

**Волшебник W17 · 22 декабря 2026** Рукава реагируют на движение локтя и запястья. Свободная часть провисает с учётом высоты стола, манжета остаётся на кисти. [Проверки WIZARD-W17-DRAPE](forge/board.json) включают контрольный жест, камера неподвижна. В режиме capture с MISDEAL_DEALER_REEL=1 в inspection смотреть velvet_0_00.webp … velvet_0_45.webp и velvet_1_00.webp … velvet_1_45.webp. Первая серия отключает только новую деформацию правой руки и её световой отклик. Исходная W16 — e3446aa1.

**Волшебник W16 · 22 декабря 2026** [Парное сравнение рукавов](https://github.com/zampolit73/Misdeal/actions/runs/50950605905). Овальная посадка манжет, сборки над запястьем, бордовые вставки с вышивкой и отделка наплечной накидки. Общая модель двух актов. Исходная форма до правки — 50c54b65. Проверки в очереди WIZARD-W16.

**Волшебник W01–W15 · 22 декабря 2026** [Модель и контрольные точки](qa/WIZARD_W15.md). Общий риг двух актов получил новую пластику лица, фильтрацию прядей, посадку ткани, материалы кистей, 13 выражений и вход для будущей озвучки. Доступные реакции используют только раскрытые события. Результаты финальных проверок — в [очереди](forge/board.json), WIZARD-W15 и WIZARD-CUES. Оценка на целевой видеокарте открыта.

**Дизайн · 22 декабря 2026 года.** Сохранены [игры Волшебника](WIZARD_GAMES.md) и [правила «Костей мертвеца»](DEAD_MANS_DICE.md). При переходе к прототипу начать с V0.1 — сравнить композиции стола в момент ставки. В игровой сборке мини-игр пока нет.

Обновлено 22 декабря 2026 года. Здесь хранится проверенное состояние игры. [Следующие действия](forge/board.json) и [правила продолжения](HANDOFF.md) ведутся отдельно. При расхождении проверьте изменения main после указанной ревизии.

**Акт I · 21 декабря 2026** В «Завесе» и «Сломанной сцене» Театра оборванных нитей подключены [дубовые подмостки V1](qa/arena_scale_pass/production.md). Позиции бойцов сохранены. При следующей проверке расстановок оценить перекрытие марионеток в «Завесе».

**Акт I · 21 декабря 2026** Обе расстановки и обе волны «Расстрельной площади» используют [мостовую V1](qa/arena_scale_pass/production.md) без красной мишени. Сохранены позиции лучников, знамёна и анимация огней.

**Акт I · 21 декабря 2026** Обе расстановки «Последнего звона» используют [террасу V1](qa/arena_scale_pass/production.md). Сохранены знамёна, туман и свет свечей. В «Двух колоколах» звонари частично перекрываются. Проверить при следующем проходе по позициям.

**Акт I · 21 декабря 2026** В обеих волнах «Железной стены» используется [V1](qa/arena_scale_pass/production.md) без разметки на полу. Сохранены анимация кузницы, знамёна и отдельный фон «Проклятой оружейной».

**Акт I · 21 декабря 2026** Обе расстановки «Врат оссуария» используют [V2](qa/arena_scale_pass/production.md) с мокрыми плитами, анимацией света и передним парапетом. «Ставка на смерть» сохраняет отдельный зал.

**Акт I · 21 декабря 2026** В «Засаде на кладбище» подключён [пол V2](qa/arena_scale_pass/production.md). Часовня, ворота, фонари и реакция освещения на начало боя сохранены.

**Акт I · 21 декабря 2026** «Костяной дозор» использует [галерею V3](qa/arena_scale_pass/production.md) с лесистым обрывом и знаменем D416 под текстом Волшебника. «Страж склепа» сохраняет V4.

**Акт I · 21 декабря 2026** Для «Стража склепа» подключён [фон V4](qa/arena_scale_pass/production.md) со знаменем D416. Остальные встречи склепа сохраняют свои фоны.

## Campaign and persistence

- **Act I:** 45 ordinary registered cards plus Bone Warden XIII. The run resolves 12 cards before XIII. The ordinary pool has context gates, including Ranger for Jack. Cinematic Travel V5 covers 24 Act I event locations with approved sources and configured fallback.
- **Act II:** Southern Road has 45 ordinary cards plus Gart XIII, 22 battle encounters including XIII, and 24 Travel locations with 63 outcomes. It uses the common campaign UI with act-specific content and rules. The player provisionally accepted the overall Travel presentation. Jack carries through state, comic and battle, with II Travel representation still open. [Act II catalog and design](ACT2_SOUTHERN_ROAD.md) · [Travel review](qa/TRAVEL_I_II_NATIVE_REVIEW.md).
- **Акт II · Стол 3D V1.05 · 21 декабря.** [Шатёр и задники](https://github.com/zampolit73/Misdeal/commit/ee01f89c150539ffabfc6ed490208c8192de57e4) получили свет сквозь бархат и персонажей второго акта. I–IV — пешая группа со знаменем вместо повозки, V–VIII — причал, IX–XII — торговец и прохожие, XIII — смена караула. Стол, камера и настил сохранены. [Проверка F5](https://github.com/zampolit73/Misdeal/actions/runs/50806805330/job/156794546223) охватила 13 позиций и F4. [Сравнение с V1.04](qa/TABLE_3D_PROTOTYPE.md) подтвердило совпадение кромки в движении. Владелец утвердил шатёр и анимацию всех четырёх локаций по ролику Misdeal_Road_105.mp4. У торговца одна поза, у ворот кратко перекрываются силуэты.
- **Сценарий · 22 декабря 2026.** Для продолжения истории см. [Волшебник, игрок и герой](CAMPAIGN_STORY_BIBLE.md), [акт III «Великая охота»](ACT3_GREAT_HUNT.md) и [обе фазы XIII](ACT3_FOREST_KING.md). Происхождение подаренных лет открыто. В этой редакции добавлены только сценарные материалы. Игровой переход II → III не добавлен.
- **F5 I → II and Continue are live.** A legitimate completed I retains the v3 slot until confirmed landing. v4 uses one run UID, the exact source checkpoint and current road RNG/route. Party, absolute HP, gold, build and run-wide one-use flags carry over. The same Last Deal limit applies across both acts. [Save contract](RUN_SAVE_SYSTEM.md) · [Production smoke and natural route](qa/act2_gateway_handoff/CAMPAIGN_SAVE_V4.md).

## Combat and builds

**Act I difficulty · 2026-12-20** [Campaign recheck](qa/act1_difficulty_285/README.md). 19/36 clears, Warden 19/31. Review two-scar trios and plan changes on paid retries. No gameplay changes.

**Southern Road 2.84 · 2026-12-20** [Normal difficulty](qa/travel_road_v5/normal.md). Middle and late patrols strengthened, Gart now 390 HP / 24 damage. Default-plan wins 31 → 29 of 32.

[Проверка Гарта и Джека](qa/travel_road_v5/gart_opening.md) · [Ставка на смерть](qa/DEATH_WAGER_MOTION.md) · [прочие бои и звук](qa/anti_slop_combat_audio/README.md).

## Presentation and readiness

F5 открывает трёхмерный зал. Переключатель F4 доступен в покое, предпочтение хранится в `user://table_view.cfg` отдельно от забега. В headless остаётся 2D. [Решения](DECISIONS.md) · [проверка F5](https://github.com/zampolit73/Misdeal/actions/runs/50661407444).

**Акт I · Дозорный и гонец V1.30 · 21 декабря 2026** В [1c2b9979](https://github.com/zampolit73/Misdeal/commit/1c2b99795c41506e05306b08389c070417676e23) переработаны шлем и наплечники дозорного, капюшон гонца, руки и обувь обоих персонажей. При переносе ноги сгибается колено и меняется наклон носка. Локоть остаётся за щитом. Положение фонаря на подоконнике и ракурс V1.29 сохранены. [WATCH-130](qa/TABLE_3D_PROTOTYPE.md) содержит проверенные фазы движения и базу сравнения.

**Акт I · Мост V1.29 · 21 декабря 2026** В [fc9a879d](https://github.com/zampolit73/Misdeal/commit/fc9a879d65bf850429046ddf06a49a6ad70647e5) правый фонарь стал меньше и переместился к краю окна. Дозорный и гонец лучше видны в середине прохода. На мосту появились клиновидные камни и движущиеся тени. Камера, масштаб фигур, траектории, западная галерея и ход партии сохранены. [WATCH-129](qa/TABLE_3D_PROTOTYPE.md) содержит исходную версию и точки сравнения.

**Акт I · Ночной караул V1.28 · 21 декабря 2026** В [версии d4e776a5](https://github.com/zampolit73/Misdeal/commit/d4e776a58d608fcdd2bb69d7411857b85b6f654e) дозорный и гонец различаются силуэтом, источником света и шагом. В галерее за левым окном движется тень с фонарём, у дальних окон свой ритм. [WATCH-128](qa/TABLE_3D_PROTOTYPE.md) содержит ракурсы, время проходов и проверку двух разрешений. Сохранены игровая камера, D416, правила и сохранения. Для художественной оценки сравнить с V1.27 с обычного места игрока. Замер на целевой видеокарте остаётся открытым.

**Стол 3D V1.27 · 21 декабря 2026** [Проверенная версия](https://github.com/zampolit73/Misdeal/commit/b6d8bd3b6e4304a83826335ab7f9be032f83deef) обновляет общую модель Волшебника, руки, ткань и материалы стола. В замке изменились боковые части трона, камень, знамёна и переплёты. Облака влияют на освещение зала, поза меняется по пяти фазам ночи. Реакции на потерю спутника, реликвию, отказ от пари и прошлое поражение не меняют результат партии. Сохранены D416, контур капюшона, камера, интерфейс D и F4. [Godot 4.7.2](https://github.com/zampolit73/Misdeal/actions/runs/50844212098) прошёл 1280×720, 960×540, восстановление, вход в бой и F5 для обоих актов. [GUT](https://github.com/zampolit73/Misdeal/actions/runs/50844212046/job/156925027934) прошёл 614/614. [HALL-127](qa/TABLE_3D_PROTOTYPE.md) содержит сравнение с V1.14, проверки и границы отката. Открыты художественная оценка владельца, производительность на целевой видеокарте и полная проверка возврата из боевой награды в обычном забеге первого акта.

[Повторная проверка происхождения шейдера Burning Hay](provenance/qc17-live-arena-shaders.md) закрыла расхождение реестра с версией из 9ce6a603. Проверка прав перед выпуском остаётся отдельной задачей.

**Акт I · Костяной пастух.** [Мёртвое пастбище V1](qa/arena_scale_pass/production.md) включено для обеих расстановок. Фон статичный. При проверке ближнего боя следить за видимостью Джека между агнцами и Рыцарем. «Засада на кладбище» сохраняет исходную арену.

**Акт I · Ставка на смерть.** [Зал ставок V1](qa/arena_scale_pass/production.md) подключён только для death_wager. «Врата оссуария» сохраняют свой парапет и освещение. Визуальная проверка при повторном входе — край ступеней, Джек и обе линии лучников.

[Арены](qa/arena_scale_pass/README.md) · [Travel I и II](qa/TRAVEL_I_II_NATIVE_REVIEW.md) · [художественный аудит](qa/anti_slop_art_consistency/README.md). Публикация требует отдельного разрешения и [проверки прав](LICENSE_POLICY.md).

## Developer tools and CI

[VISUAL-FAST](forge/README.md#table-visual-checkpoints) · 21 декабря 2026. Для промежуточных визуальных правок 3D-стола план указывает preview для одной из трёх групп. На ветках visual/table/ сравниваются зафиксированная main и кандидат. Тестовые варианты [караула](https://github.com/zampolit73/Misdeal/actions/runs/50872177757), [зала](https://github.com/zampolit73/Misdeal/actions/runs/50871239453) и [ткани](https://github.com/zampolit73/Misdeal/actions/runs/50871237417) остаются вне игры. Для приёмки обязательна новая итоговая ревизия main. На 7674b8ca прошли [F5 и обе ширины](https://github.com/zampolit73/Misdeal/actions/runs/50870968049), [GUT 614/614 и смежные сценарии](https://github.com/zampolit73/Misdeal/actions/runs/50870967911), [координация](https://github.com/zampolit73/Misdeal/actions/runs/50870968169). В полной съёмке 72 кадра watch совпали побайтно с V1.30 до изменения QA. При сбое предварительной съёмки используйте полный маршрут. Не переносите тестовые ветки benchmark в main.

[DARK FORGE 3.0](forge/README.md) сохраняет FAST, STANDARD и FULL. Для серии используйте batch и проверенный образец. [Память](../tools/dark_forge/memory.json) связывает решения и ошибки с обязательными проверками. Smart QA сравнивает снимки с техническим эталоном 8787af94. Проверяйте предупреждения визуально. Команда context показывает связи файлов и историю проверок. next с ID и владельцем возвращает оставшиеся критерии. В [Smart QA](../.github/workflows/godot-pr-smoke.yml) одновременно идут GUT с Travel и игровые сценарии. Итоговый статус требует обе проверки для изменений игры. Режим release всегда импортирует проект с нуля. [Проверка стола на 3d9da17](https://github.com/zampolit73/Misdeal/actions/runs/50683265232) разделяет игровой маршрут и съёмку. F5 и этапы кампании F6 при 1280×720 и 960×540 прошли.

[Очередь](forge/board.json) · [Godot CI](CI_AUTOMATION.md) · [изолированный запуск F6](QA_HUB.md). Состояние очереди не влияет на игру.

[История до внедрения DARK FORGE 2.0](PROJECT_STATE_pre_DF2.md) · [снимок d6b9b9e](https://github.com/zampolit73/Misdeal/blob/d6b9b9efa7ecdcd90a3d80dda33e8b987b68d04f/docs/PROJECT_STATE.md)
