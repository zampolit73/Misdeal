# QA Hub 2.0 — ручная проверка Misdeal

**Combat 2.5 / 2026-12-15** Для проверки «Костяного ритуала» выберите `combat25` и одного Рыцаря. Сравните замах на подходе и возврат в стойку после второго удара с `combat24`. В кампании действует версия 2.5. F9 повторяет бой, F10 возвращает в каталог.

**Combat 2.4 / 2026-12-15** «Костяной ритуал» в кампании совпадает с `combat24`. Сравните первый жест Мага и второй выстрел Следопыта с `combat23`, выбрав тот же состав и план. F9 повторяет бой, F10 открывает каталог.

**Костяной ритуал · Бой 2.3 · 15.12.2026** — Найдите `combat23` в разделе «БОЙ». Сравните реакцию налётчика и Часового на удар Рыцаря с вариантом `combat22` (2.2.1). F9 повторяет бой, F10 возвращает в каталог. В кампании для «Костяного ритуала» включена версия 2.3. Обычная карта этого боя в F6 сохраняет исходный вариант.

**Костяной ритуал · Бой 2.2 · 15.12.2026** — В разделе «Бой» первого акта найди `combat22`. Поиск `bone_ritual` покажет и обычную карту для сравнения. Оставь тот же состав и приказ. F9 повторяет бой, F10 возвращает в каталог. [Моменты для сравнения и результаты проверки](qa/BONE_RITUAL_COMBAT_22.md).

**Combat Diversity 5.10 — independent Guard Kennels registration (2026-12-07):** [implementation, evidence and next gate](COMBAT_DIVERSITY_5_10.md). Exact selected B card/arena, distinct card/encounter and two archive roles; both hounds 93 base HP (+50% only), handler 74, original timing/visuals. F6 `diversity510` real two-card III/IV and Continue with isolated save files; direct lookup/rejection, actual victory/reward/defeat/paid Last Deal/restart local 12 phases/353 checks. Original 5.5 228/228, 508 F6 routes, HP replay 54/54; natural 5.9 strict CI 47863077115 green and local 27/27 replay same target losses 28.459/13.680/19.797%. Old 5.5 native green, headless CSV import abort before tests; exclude evidence-only CSV folder from Godot import. New independent headless/native CI pending; known shutdown warnings, commercial/other release gates open. Ordinary F5 deck remains 46, eligibility III+, no alias/schema/stat/art change or mandatory slot. Next owner review and new green real-flow CI, then separate 5.11 live draw policy.

**Combat Diversity 5.9 — natural campaign diagnostic:** [evidence](COMBAT_DIVERSITY_5_9.md). F6 manual routes unchanged: `diversity58` +50% recommended for review, `diversity52` original B, `diversity55` original actual isolated campaign III/IV. Local F6 54/54 and manual 228/228; 27/27 headless natural campaign routes with isolated 50% resolver. Branch remote strict replay red on one unexpected engine error; no F5 insertion or new player-facing route.

**Combat Diversity 5.8 — Kennels pressure QA (2026-12-07):** [details](COMBAT_DIVERSITY_5_8.md). F6 → Act I/БОЙ → `diversity58`: separate +25% and +50% hound HP stages, two formations each, same selected living B and actual editable planner; F9 replay/F10 hub. Original unchanged `diversity52`, real campaign trial unchanged `diversity55`. 503 F6 routes and 54 same-session route checks local. +50% is recommended for paired campaign QA only, no F5 insertion.

**Combat Diversity 5.2 — selected Kennels courtyard living QA variant (2026-12-07):** [implementation and evidence](COMBAT_DIVERSITY_5_2.md). F6 `diversity52` both layouts, exact approved B unchanged under `diversity50`. New original plate-local 12s shader: anchored interior burgundy cloth motion and painted lantern light only; no change below y300, no new sprites, particles, combat RNG or F5. Prior 5.0 retry 47835204974 on `d7dc14f` green: 956/956 headless (24 fights/16 exact pairs), 720/720 native (12/8), 114/114 contacts, zero caption collisions/ownership errors. 5.2 local isolated shader import OK; local native X socket blocked; full project native/headless CI pending (16/8 fights, locality, lifecycle, seamless cycle). Next validate 1× moving arena and actual slot pressure/card/save gates.

**Combat Diversity 5.1 — owner-selected Kennels arena B (2026-12-07):** [decision and next gate](COMBAT_DIVERSITY_5_0.md#51--owner-selected-b). Owner chose exact B “Караульный двор” from the 5.0 matched original-role arena review. F6 `diversity50` leads with B marked selected; A/C, both layouts, all exact existing plates, the original actor candidates and sequential B lunge remain unchanged. This approves the background, not new motion, role art, campaign balance or deck insertion. Next: scoped local living profile on B only, compare static/live in both layouts, then actual campaign pressure/card/save gates. 5.0 paired job 146684171222 failed on Godot import double-free before any battle; retry requested. Armory 4.13b normal Table→Battle→Reward→IV checks passed headless/native on `5b180db` ([run 47834516662](https://github.com/zampolit73/Misdeal/actions/runs/47834516662)); its live deck remains enabled.

**Combat Diversity 5.0 — Kennels original-role arena comparison (2026-12-07):** [review and gate](COMBAT_DIVERSITY_5_0.md). F6 `diversity50` A stone stalls / B guard courtyard / C ruined breach; exact existing 1.7 plates, original 3.7 two hounds + keeper, fixed B mechanic and both layouts. No inferred selection, new media or F5/roster/save changes. Reuse matched natural audit and native capture with 24 headless / 12 native cases; CI pending. Next owner D168 arena selection, then scoped living profile/pressure/card/save gates. Armory 4.13b normal-route retry remains independent.

**Combat Diversity 4.13 — live Armory (2026-12-07):** [promotion and evidence](COMBAT_DIVERSITY_4_13.md). Registered III route passed headless/native on `ddb56e29`. New F5 runs now include `cursed_armory` exactly once (tier 0, eligible from III), without removing Bone Swarm or changing prior saved decks. Preserve guaranteed Fate Hold return against immediate Wizard replacement; otherwise existing deal logic unchanged. 288-seed-policy cohort and normal-profile native/headless route workflow added; 4.13 CI pending, no claim of global strict readiness. Old trial headless import failed on 4.12a while native passed; recheck on new revision.

**Combat Diversity 4.12a — registered Armory route (2026-12-07):** [integration and gate](COMBAT_DIVERSITY_4_12.md). Independent `cursed_armory` card/encounter, three distinct unit Resources and archive IDs, exact owner-approved A card, B living forge/110° combat. F6 `diversity412` opens a synthetic III two-card offer or Continue in a dedicated profile. Real canonical battle checkpoint routes to the new scene by matching card + encounter, not QA alias; III is earliest eligible. Normal F5 deck deliberately unchanged until headless/native real-flow tests (including restart, reward, Last Deal) pass. No save-schema bump or forced migration. Existing 4.9–4.11 QA routes preserved.

**Combat Diversity 3.0 native baseline:** [review plan](COMBAT_DIVERSITY_3_0.md). Dedicated workflow `Combat Diversity native visual baseline` saves actual 1280×720 frames and manifest for 19 QA fights. Local native command uses `--script res://scripts/dev/diversity_native_capture.gd -- <absolute-output-directory>` with a real window, `--resolution 1280x720 --fixed-fps 60`. This is visual evidence tooling, not human acceptance.


Открой `scenes/dev/qa_hub.tscn` и нажми **F6**. F5 запускает обычную игру. QA Hub не входит в игровое меню.

## Навигация

- Верх: **Все акты / Акт I / Акт II / Общее**, поиск по названию, ID, пути, описанию и исходу.
- Слева: Игра, Карты, События, Travel, Бой, Живые арены, Анимации, Интерфейс, Архив; исторические кандидаты скрыты из «Всё».
- Центр: список с указанием акта. Клик — выбрать, двойной клик — открыть; справа — описание, путь, параметры и запуск. Ctrl+F фокусирует поиск; Enter из поиска запускает выбранный маршрут.
- Справа: 7 составов solo/duo/trio, золото, наличие спутников, развитие, тестовые сюжетные факты II, seed Южной дороги, точный исход Travel. Старая авторская сцена может иметь собственные параметры.
- **F7/F8** — предыдущий/следующий маршрут в исходном отфильтрованном списке; **F9** — повтор; **F10** — возврат, выбранный акт/категория/запрос/маршрут/исход сохранены; **F11** — скрыть QA-панель для чистого кадра. В настоящем бою (в том числе внутри Акта II) панель скрывается автоматически и не перекрывает кнопки «Открыть боевой план» / «Начать бой»; клавиши F7–F10 остаются доступны. После окончания/выхода из боевой сцены небоевые маршруты снова показывают панель согласно F11. При недоступном соседнем сценарии (Джек без Следопыта) хаб безопасно возвращает пользователя к сообщению вместо продолжения старой сцены с новой фикстурой. Горячие клавиши работают и в паузе/Travel.

## Проклятая оружейная — иллюстрация карты (4.11)

F6 → Акт I / Карты → поиск `diversity411`. A утверждена; B/C и прежний фон сохранены для архивного сравнения в настоящих картах DS3. Клик — крупная карта; F10 — назад. Утверждённая A установлена в отдельном QA-забеге, обычный F5 неизменен. [4.11](COMBAT_DIVERSITY_4_11.md).

## Проклятая оружейная — отдельный QA-забег (4.9)

F6 → Акт I / Бой → поиск `diversity49`. Выберите III или IV · НОВЫЙ QA-ЗАБЕГ, состав, seed и один из четырёх вариантов: центр/нижняя линия × полное здоровье/1 HP. Последний режим — искусственный стресс-тест поражения. На настоящем столе выберите карту «ПРОКЛЯТАЯ ОРУЖЕЙНАЯ» (утверждённая иллюстрация A, ПКМ — просмотр карты) и начните обычный бой. Награда, Последняя сделка и последующий стол настоящие.

ESC → Главное меню → Продолжить; после закрытия Godot — снова F6 и III/IV · ПРОДОЛЖИТЬ QA, затем «Продолжить». Законченный забег не возобновляется. Новый старт/F9 заменяет только сохранение выбранной QA-позиции; III и IV независимы, F10 восстанавливает обычные QA-сервисы. Обычный F5 и файлы игрока не меняются. См. [4.9](COMBAT_DIVERSITY_4_9.md). В [4.10](COMBAT_DIVERSITY_4_10.md) сокращено описание карты и добавлены точные подсказки о замахе/уязвимости; III — предварительная рекомендация, IV остаётся для сравнения.

## Суд Безмолвных — проверка приговора (13.3)

В F6 выбери **Все акты / Всё** (или Акт I / Бой) и введи `court133`.

- **Суд Безмолвных · смена цели · QA** — Маг впереди в обороне, Рыцарь сзади в натиске. Сразу после предупреждения оба живых пристава должны сменить цель с Мага на Рыцаря.
- **Суд Безмолвных · без смены цели · QA** — обратное смещение и охота Рыцаря на Писаря; печать Мага без смены цели приставов.
- Состав, seed 713, золото 200 и отсутствие улучшений фиксированы; легальные стартовые позиции и план уже выставлены. Нажми «Начать бой», не изменяя расстановку/приказы, чтобы повторить сценарий. F9 — тот же контрольный бой, F10 — назад; обычные параметры восстанавливаются. Только исходный действующий эффект; это не включение нового VFX и не изменение обычного боя. Результат и точные кадры подтверждены в [13.2](qa/anti_slop_combat_audio/court_redirect132_47568032529.json), запуск и повторы в [13.3](qa/anti_slop_combat_audio/court_redirect133_47568991587.json). Headless 58/58; при живом 1× возможны различия тайминга.

## Покрытие

На ревизии `c278000` реальный запуск хаба подтвердил **433 маршрута** (включая архив), из них 46 канонических карточек Акта I и отдельно два контрольных повтора Суда. Переиспользующий карточку QA-маршрут не является новой авторской картой. Каталог формируется из реестров, а не из вручную дублируемого списка карточных данных.

- Акт I: все 46 реальных карт, 29 Travel-маршрутов, прямые исходы в локальных браузерах; живые арены, D412 герои, D420 враги, исходная и новая анимация, реальные бои, награды, Расклад, досье, Витраж и итоги.
- Art 8.5: поиск `art85` в боях Акта I → **ПОГРЕБАЛЬНАЯ ПРОЦЕССИЯ · A/B/C (QA)**. B — соборные ворота, C — погребальная аркада, A — общий оригинал с исходной маской. «Оформление арены (QA)» выбирает стартовый вариант; G — смена в том же бою, F9 — повтор, F10 — хаб. B — утверждённый статический production-фон обычного боя с Последним обрядом; C и A доступны для QA-сравнения, A восстанавливает исходную маску.
- Art 8.4: поиск `art84` в боях Акта I → **МОГИЛЬНЫЙ ЗВОН · A/B/C (QA)**. B — утверждённый production-фон обычного боя; «Оформление арены (QA)» выбирает стартовый B/C/A, G переключает варианты на той же реальной расстановке, F9 повторяет выбранный в хабе вариант. B и C статические; A восстанавливает общий оригинал с его маской. На этапе 8.4 другие кладбищенские бои и отдельный «Последний колокол» не менялись; см. 8.5 для «Погребальной процессии».
- Art 8.3: поиск `art83` в событиях Акта I → «ЭХО КРИПТЫ». Выберите «Состояние склепа (QA)»: сохранённая печать / без печати × реликвии есть / исчерпаны. Это настоящий экран события с изолированной историей и инвентарём; при открытии не выдаётся награда, никакие данные игрока не изменяются. F9 повторяет выбранное состояние.
- Art 8.1: «ОСКВЕРНЁННАЯ ЛАБОРАТОРИЯ · A/B (QA)» (поиск `art8`): B — утверждённая подложка, G — A/B в настоящем бою, F9 — повтор. Обычный бой использует B, остальные крипты — A; без изменения игрового слота и боевых правил.
- Акт II: все 46 карт (45+XIII) на столе и как активные карты, 22 прямые боевые расстановки с возможностью начать бой, 24 Travel-локации и 63 исхода. Прямой фильм разрешает выбранное действие через игровой choose_event в изолированной QA-фикстуре; недостающие условия и золото для этого действия подставляются только в фикстуре. Используется фактический ID исхода, а не ID кнопки. Игровой слот не затрагивается. Реальная доступность, стоимость и условия без подстановки — в отдельном событии; сюжетные флаги можно дать тестовой галочкой. Эпилог, все 3 варианта итога, поражение, Расклады 4/12 и 12/12, память, архив, отряд, чтение карты.
- Production-проверки перехода I→II, посадки на Южной дороге с валидным v4, Last Deal II и загрузки через Continue — из искусственно завершённого I в QA-профиле, не из сохранения игрока. Доступна настоящая кнопка перехода/пауза/главное меню. Прямые результаты боя используют управляемый результат, а не завершённый плейтест.
- Общее: главное меню, вступление, выбор героя, досье, Архив (реликвии, бестиарий, хроники, испытания, достижения), материалы DS3. В архиве кандидатов остаются прежние F6-эксперименты; некоторые автоматические сцены могут завершить QA-процесс. Это не подтверждение актуальности/одобрения этих сцен.

## Безопасность

Сессия существует только после F6-хаба. `user://qa_hub/session_<pid>_<ticks>/` содержит отдельные current_run.json, memory_glass.json и wizard_archive.json. Старые изолированные F6-предпросмотры II используют только QA-объекты с пустыми путями, без записи. Прямой сценарий с новой фикстурой сбрасывает только QA-слот; запуск главного меню без фикстуры сохраняет его для Continue. При выходе ссылки на первоначальные сервисы, состояние RunState и его метаданные восстанавливаются. Уведомление о достижениях привязано к QA-архиву. Нет новых autoload или изменений F5 / сохранений / правил. Старые F6-пускатели, читающие реальное победное сохранение, не представлены в хабе напрямую — вместо них QA production gateway.

## Воспроизведение

```text
godot --headless --path . res://scenes/dev/qa_hub.tscn -- --qa-hub-startup-check
godot --headless --path . --fixed-fps 120 --script res://scripts/dev/qa_hub_routes_smoke.gd
godot --headless --path . --script res://scripts/dev/qa_hub_smoke.gd
godot --headless --path . --fixed-fps 60 --script res://scripts/dev/court_redirect133_smoke.gd
godot --headless --path . -s addons/gut/gut_cmdln.gd -gconfig= -gtest=res://tests/unit/test_qa_hub.gd -gexit
```

Smart QA запускает маршрутный smoke и прежний native capture (PNG) в Visual/Release. Headless подтверждает запуск/состояние/переходы, но не визуальное совпадение или звук. Старые снимки хаба: [Travel](qa/qa_hub/travel.jpg), [превью](qa/qa_hub/in_preview.jpg), [поиск](qa/qa_hub/search.jpg); они относятся к предыдущему UI.


## QC-17 — quick review of the two affected arena animations

F6 on `scenes/dev/qa_hub.tscn` → **Акт II / БОЙ** → search `act2_mill_channel` (Мельничный рукав · расстановка) or `act2_burning_hay` (Подожжённое сено · расстановка). Use the battle route, not the card/Travel route. Watch at normal speed in preparation and live battle, without zooming/cropping; animation freezes at battle result. F9 repeats, F10 returns. V2 water and fire/smoke are now active in main; the original painted mill wheel stays static. Review these two arenas at 1x; V4/V5 wheel remains an isolated unapproved experiment. This is a quick isolated review; it does not alter the real campaign save.
