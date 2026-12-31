# Misdeal — next session

**WIZARD 2.2 · VI · пробная ветка · 31 декабря 2026.** Игровая правка `9b115012` в `study/wizard-2-2-anatomy` продолжает этап V. [Подъём колодца и алтаря](qa/WIZARD_22_CARRY.md) связывает хват с плечами и корпусом. При одобрении перенести шесть игровых файлов вместе, включая передачу высоты стопки из `tarot_deal.gd` и нагрузки через `table_ritual.gd`. До решения владельца оставить отдельно от main.

**WIZARD 2.2 · V · пробная ветка · 31 декабря 2026.** Рабочая версия `0c6355b9` продолжает [этап IV](qa/WIZARD_22_GRIPS.md) в `study/wizard-2-2-anatomy`. [Проверка возврата рук](qa/WIZARD_22_RETURNS.md) использует дубли обеих версий. При переносе сохранить совместимые `tarot_deal.gd` и `ritual_grasp.gd`, а также время исчезновения предметов в `boots_rite.gd`. До решения владельца оставить в пробной ветке.

**WIZARD 2.2 · IV · пробная ветка · 31 декабря 2026.** Последняя игровая правка — `5fa7f3d3` в `study/wizard-2-2-anatomy`. [Три жеста и способ проверки](qa/WIZARD_22_GRIPS.md). Ветка включает предыдущие этапы работы с руками. Перед переносом сверить `cabinet_stage.gd` с вызывающими его `cabinet_forge.gd` и `cabinet_traders.gd`. Дополнительный аргумент `compact` нужен только для открытых рукоятей. При переносе сапог сохранить поправку локтя в `ritual_anatomy.gd` вместе с `boots_rite.gd`. Оставить работу в ветке до решения владельца.

**WIZARD 2.2 · III · пробная ветка · 31 декабря 2026.** [Кости должника](qa/WIZARD_22_DICE.md) продолжают WIZARD 2.2 в `study/wizard-2-2-anatomy`. Игровой код этапа III — `f815d488`. До решения владельца оставить в ветке вместе с этапами 2.1 и 2.2. При переносе использовать совместимые версии `cabinet_debts.gd` и `ritual_grasp.gd`, в main пока другой код хвата.

**WIZARD 2.2 · II · пробная ветка · 31 декабря 2026.** [Проверка движения Хранителя](qa/WIZARD_22_WEIGHT.md) продолжает первый этап в `study/wizard-2-2-anatomy`. Версия до правки — `d051ff1f`, контрольная сборка — `2adad9a0`. Оставить в пробной ветке до решения владельца. Ветка наследует оба этапа 2.1. Если вариант одобрен, перенести игровые изменения с учётом свежего main, повторно проверить раздачу, выбор с клавиатуры и возврат к столу. Тестовые сценарии и съёмка остаются отделены от игровой логики.

**WIZARD 2.2 · I · пробная ветка · 31 декабря 2026.** [Проверка рук в 24 событиях](qa/WIZARD_22_ANATOMY.md) ведётся от `20223f93` в `study/wizard-2-2-anatomy`. Ветка наследует оба этапа WIZARD 2.1. До решения по роликам держать отдельно. При одобрении сверить игровые изменения всех выбранных этапов со свежим main, повторить раздачи и маршруты событий. Сценарии записи нужны только для проверки.

**WIZARD 2.1 · II · пробная ветка · 30 декабря 2026.** [Второй этап](qa/WIZARD_21_HOOD.md) ответвлён от `57d804f3` с руками. Для капюшона нужны только изменения `dealer_body.gd` и `keeper_tailor.gd` в `scripts/qa/`. При отдельном одобрении сверить эти файлы со свежим main и повторить проверки. Для переноса одного капюшона нельзя сливать всю исследовательскую ветку, она наследует первый этап.

**WIZARD 2.1 · I · пробная ветка · 30 декабря 2026.** [Движение кистей в акте I](qa/WIZARD_21_HANDS.md) находится в `study/wizard-2-1-event-hands`. Сравнение снято от `feca0817`. После решения о переносе сверить шесть игровых файлов со свежим main и повторить проверки на объединённом состоянии. Сценарии записи и документы ветки переносить целиком не нужно.

**Сборка Windows и права · 29 декабря.** [Проверка комплекта](provenance/windows-package-review.md) и [реестр источников](provenance/december-rights.md). Сверьте SHA двух запусков Actions. Незакрытые права проверяйте по отчёту Distribution rights preflight. Публикация Q08 остаётся на паузе.

**[С телефона и с ПК](forge/MOBILE.md)** · Сверь main и ID задачи. Если Studio недоступна или отстаёт, продолжай через GitHub на этом SHA. Показ локальной доски без связи не подтверждает актуальность резервов.

**Реликвии Хранителя · 26 декабря 2026.** Материалы и скругления в scripts/event/relic_craft.gd. Первая пятёрка в ritual_props.gd, остальные постановки в act_one_props.gd. Ритм кистей в ritual_grasp.gd и изгиб листа в tarot_deal.gd. Ветка checkpoint/relic-93e31074, пробная запись 51993238699. Для сверки брать 51974554702 и 51974554910.

**События первого акта · 26 декабря 2026.** В scripts/event/act_one_props.gd размещены 19 новых постановок. Подключение в table_ritual.gd. Контрольная запись прежнего интерфейса [№51971900448](https://github.com/zampolit73/Misdeal/actions/runs/51971900448). Для проверки повторить Act I table playback и Table ritual native playback. Сравнить OPTION, RESULT, RECEIPT, TRAVEL, RETURN и движение при выборе. Четыре этапа [в отдельной ветке](https://github.com/zampolit73/Misdeal/tree/checkpoint/act1-keeper-9245280a).

**Подхват Таро · 26 декабря 2026.** Контрольная запись до изменения [№51961328350](https://github.com/zampolit73/Misdeal/actions/runs/51961328350). В Table ritual native playback строка PRESS содержит маску карт с касанием до ухода лицевой стороны и максимальное отклонение пальца от верхнего края в пикселях. Сверить с RETURNED и проверить правую руку при повторном захвате в «Кошеле мертвеца».

**Переворот Таро · 26 декабря 2026.** Траектории и геометрия листа находятся в scripts/event/tarot_deal.gd. В ritual_grasp.gd дополнительный изгиб включается только при работе с картой. Контрольная запись [№51952010520](https://github.com/zampolit73/Misdeal/actions/runs/51952010520). Для сравнения повторить Table ritual native playback и сверить CONTACT, KEPT, RESULT и RETURN. Проверить подхват средней карты и повторный проход за четвёртой картой.

**Раздача Таро · 26 декабря 2026.** В scripts/event/tarot_deal.gd находятся траектории рук, печать, переворот и возврат. В table_ritual.gd остаются фокус, итог и связь с живым залом. Контрольная запись до изменения [№51950722624](https://github.com/zampolit73/Misdeal/actions/runs/51950722624). Для сравнения повторить Table ritual native playback при 24 кадрах/с. Проверять обычную раздачу, раннюю навигацию, выбор с обоих краёв и из середины. Кнопка продолжения не ждёт конца сбора.

**Руки Хранителя и Таро · 26 декабря 2026.** Вход через обычное предложение в 3D. В scripts/event/table_ritual.gd остаются оформление и связь с выбором, в ritual_grasp.gd расчёт позы, в ritual_props.gd реакции предметов. Контрольная запись до правок [№51946977941](https://github.com/zampolit73/Misdeal/actions/runs/51946977941). Повторить через Table ritual native playback. Сравнивать с тем же кадром при 24 кадрах/с. Во время выбора следить за местом касания, доступностью карт и читаемостью цены. Первый кадр открытия завершает штатный наклон предложения. С первого обновления зала до итога проверяются исходная трансформация камеры и FOV.

**DARK FORGE 7.4 · 28 декабря 2026.** Для темы используй одну команду, например `python3 tools/dark_forge/design.py combat --role designer,qa`. Для одного издания без темы — `python3 tools/dark_forge/design.py --role developer,qa --book NT`. Для пар боёв сохрани `python3 tools/dark_forge/balance.py`. [Маршруты и замеры](forge/DESIGN.md). Запущенной локальной Studio нужен перезапуск для загрузки нового кода. Сохраняй проверки, контрольные точки и сравнения до и после.

**Пять событий на столе · 26 декабря 2026.** В первом акте 3D-стол сохраняет зал и Хранителя при выборе «Шепчущего колодца», «Кошеля мертвеца», «Чёрного алтаря», «Закованного пленника» и «Последнего привала». Игрок видит прежние цены, условия, прогноз HP и итог на карточках. Подробности открываются через F или ПКМ. После решения работает обычный переход в Travel. В 2D остаётся исходная постановка. Правила, геометрия, риг, камера и формат сохранения прежние. Другие события и второй акт пока не переведены. Нативный прогон Table ritual native playback записывает кадры выбора, итога, пути и возврата. Для продолжения сверить результат с художественными эталонами, отдельно проверить длительные описания с увеличенным текстом.

**Настройки · 26 декабря 2026.** Главное меню и пауза используют общую панель в стиле стола. Четыре шкалы звука, полный экран и три варианта размера текста сохраняются в прежнем профиле. Кадры `Misdeal_Options_Menu.png` и `Misdeal_Options_Pause.png` входят в `table-f5`.

**UX 3.0 · 26 декабря 2026.** На боевых картах первого акта выделена строка риска и награды. Подсказка при наведении выбирает место с учётом бойцов. Проверка F5 с отдельным профилем снимает меню, паузу, оба стола, Могильный звон и наём Мага. Кадры доступны в `table-f5`.

**UX 3.0 · 25 декабря 2026.** Проверить на живой игре риск и награду в двух видах стола, ПКМ, наведение до боя и приказы, выбор у колодца, Tab и Esc в настройках. В gameplay_core_smoke добавлены кадры ux30_*.png. Проверьте при 960×540 и после перезапуска. Баланс и камера прежние.

**DARK FORGE 6.0 · 25 декабря 2026.** [Первый запуск Claude Code](forge/CLAUDE_START.md). Для нового сеанса сверить main и выполнить `python3 tools/dark_forge/shared.py check` и `brief`. Резервировать пути в board.json при совместной работе. Следующая игровая задача определяется владельцем.

**Материалы города · 25 декабря 2026.** Сравнить gallery_west/east, watch_0–2 и castle_0–4 с [51759995869](https://github.com/zampolit73/Misdeal/actions/runs/51759995869). В table_3d_vigil.gd теги 24–26 используют общую проекцию и свет стен. Проверять блики на скатах при затмении и видимость стражника на фоне домов.

**Масштаб города · 25 декабря 2026.** Сравнить gallery_west/east и castle_0–4 с [51756590900](https://github.com/zampolit73/Misdeal/actions/runs/51756590900). В table_3d_vigil.gd сохранить рисунок D416, видимость колокола, зазор под луной и малую яркость подвесных огней. Локальная геометрия двора 36 851 треугольник.

**Небо и туман · 25 декабря 2026.** Сравнивать gallery_west/east и reel в 1280×720, castle_0–4 в 960×540 с [51753621144](https://github.com/zampolit73/Misdeal/actions/runs/51753621144). В table_3d_vigil.gd billows фильтрует мелкие облака в зависимости от размера пикселя, ward_light интегрирует туман за мостом. Проверять видимость серпа, короны и флага при переходах IV/V и IX/X.

**Башни и караул · 25 декабря 2026.** Сравнивать gallery_west/east и watch_0–2 в 1280×720, castle_0–4 в 960×540 с [51750959557](https://github.com/zampolit73/Misdeal/actions/runs/51750959557). Материал 21 в table_3d_vigil.gd получает UV в единицах пролётов и этажей. Проверять просвет под луной, крепление огня к чаше и силуэт колокольни.

**Город в окнах зала · 25 декабря 2026.** Сверять gallery_west/east, watch_0–2 в 1280×720 и castle_0–4 в 960×540 с [51745988049](https://github.com/zampolit73/Misdeal/actions/runs/51745988049). Изменения ограничены table_3d_vigil.gd. Проверять границы IV/V и IX/X, читаемость фигур на мосту и свет затмения.

**Знамёна первого акта · 25 декабря 2026.** Сравнивать castle_0/2/4 в 960×540 и banner_west/east, banner_stitch в 1280×720 с [51670061231](https://github.com/zampolit73/Misdeal/actions/runs/51670061231). Проверять LIVE_STANDARD_PASS D416. Стол, камера и Хранитель без изменений.

**Фонари на подоконниках · 25 декабря 2026.** Сравнивать castle_0/2/3 и masonry_west/east с [51658537066](https://github.com/zampolit73/Misdeal/actions/runs/51658537066). Новые дубли lantern_0/1 в 1280×720, 24 кадра при 12 Гц. Контроль LIVE_LANTERN_PASS. Геометрия _sill_lamp и расчёт теней согласованы на восьми прутьях радиуса 0.154.

**Каменные проёмы · 25 декабря 2026.** Сверять castle_0/2/3 в 960×540 с [51655711965](https://github.com/zampolit73/Misdeal/actions/runs/51655711965). _arch_flowers и _bay_return в table_3d_scriptorium.gd. В table_3d_stage.gd параметр city_light получает то же значение, что и district_id.

**Свет верхнего города · 24 декабря 2026.** Сравнивать castle_0/2/3 в 960×540 с [51649349559](https://github.com/zampolit73/Misdeal/actions/runs/51649349559). Проверять знамя на фоне крыш слева и читаемость моста справа. ward_light использует посадочную точку камеры и четыре пробы за мостом.

**Верхний город · 24 декабря 2026.** Сверять castle_0/2/3 в 960×540 с [кадрами до правки](https://github.com/zampolit73/Misdeal/actions/runs/51644931515). _high_ward и _ridge_house формируют силуэт в проекции с места игрока. Материалы 21–23 зарезервированы для дальних домов. Сохранять просвет под затмением.

**Городские ворота и звонница · 24 декабря 2026.** Сравнивать castle_0, castle_2, castle_3 в 960×540 с [51642139053](https://github.com/zampolit73/Misdeal/actions/runs/51642139053). В table_3d_vigil.gd материалы 19/20 отвечают за колокол и подсветку. При переносе башни синхронизировать точку подвеса в vertex().

**Пластика караула · 24 декабря 2026.** Контрольные дубли до правок суставов [51634106310](https://github.com/zampolit73/Misdeal/actions/runs/51634106310). Сверять watch_0/1 на 1280 и castle_0/2 на 960, особенно стопы, хват и сумку.

**Караул · 24 декабря 2026.** Сравнивать watch_0–2 и castle_3 в 1280×720 с [предыдущими кадрами](https://github.com/zampolit73/Misdeal/actions/runs/51598223696). Геометрия двора и персонажей использует одну поверхность.

**Город за окнами · CITYARC24 · 24 декабря 2026.** [Сравнение до и после](https://github.com/zampolit73/Misdeal/actions/runs/51594922978) после IV, IX и на XIII. В F5 смотреть оба окна при возврате, а также продолжение без повторной смены фона. Для контроля в F6 искать LIVE_DISTRICTS_PASS и LIVE_WATCH_PASS. Три варианта города используют один меш двора, слой помечен старшими разрядами UV2.x. Не менять разметку вспомогательных материалов отдельно от шейдера.

**Раздача карт · CARDBC24 · 24 декабря 2026.** [Сравнение до и после](https://github.com/zampolit73/Misdeal/actions/runs/51583252455) для «Склепа отзвуков» и «Проклятой оружейной». В F5 смотреть возврат после выбора, на IV/VIII/XII также открыть расклад. Для сравнения использовать одинаковый ракурс и кадр. Дубли oldB и oldC сняты на исходных файлах, newB и newC на внедрённых. Ветка qa/fate-card-bc-24 содержит только для проверки отдельный ракурс и сценарий.

**Хранитель печати · KEEPER56 · 24 декабря 2026.** [Парная съёмка](https://github.com/zampolit73/Misdeal/actions/runs/51574066675) на двух ширинах. Для полного сравнения взять 08fa0b30 (Table 51566869635, Dealer hands 51566870237) и ревизию KEEPER56 из очереди. Сравнить study_032…095, mouth_00…61 и deal при одинаковой частоте. На F5 смотреть на складки у плеч и блики бороды. Не смешивать полную и пробную съёмки.

**DARK FORGE 5.5 · 24 декабря 2026.** Проверять [студию](forge/README.md) в Actions по ревизии. При правках рук использовать черновые ракурсы для раннего просмотра, а для сравнения два полных dealer-hands. Сверить эталон 254bd9a7. Новые коллекции и автоматический LOD остаются в студии.

**DARK FORGE 5.0 · 24 декабря 2026.** Используйте [команды студии](forge/README.md) по необходимости и [эталоны](forge/ART_BIBLE.md) перед изменением рук. Для следующей правки сравнить два архива Dealer hands через review. Чекпоинты сохранять. Для замера всего цикла включить timer до работы.

**DARK FORGE 4.0 · 24 декабря 2026.** В [руководстве](forge/README.md) описаны art, сравнение с --before и принудительная новая версия --refresh. Сохранить обычные проверки Godot. Для ткани проверен только манекен. Ходьба пока даёт FOOT_SLIDE. В contacts.json обнаружены пересечения ткани с телом, в игру не переносить.

**Перстень XIII · 24 декабря 2026.** По решению владельца перстень Sculta подключён через keeper_xiii.tres. Проверять в Dealer hands, планы stone и candle. [Команды экспорта](forge/README.md#sculta--перстень-xiii).

**Ногтевые ложа · 24 декабря 2026.** В Dealer hands сравнить drum_020, stone_028, medium_020, grip_013 и table_032 с f0a2e5c0. В tools/table_3d/keeper_sculpt.py таблица beds хранит отдельные параметры обеих рук в порядке указательный, средний, безымянный, мизинец, большой. При изменениях пересобрать keeper_cast.tres и проверить посадку, кромку карты и кисти в покое.

**Новые кисти из Blender · 24 декабря 2026.** В Dealer hands сравнить drum_020, stone_028, medium_020, grip_013 и table_035 с 6f2703e4 (на основе 57ad8568). Геометрию менять в tools/table_3d/keeper_sculpt.py и пересобирать keeper_cast.tres. При изменении кончиков пальцев заново проверить SUPPORT, захват карты и посадку обоих колец.

**Кисти Хранителя · 24 декабря 2026.** Сравнивать с 9752d6a5 в Dealer hands по drum_020, grip_013, stone_028 и table_035. Сверить промежутки между пальцами, износ ногтей и читаемость печатки. До следующего изменения геометрии проверить удержание карты и просвет над столом.

**Хранитель печати · 24 декабря 2026.** В Dealer hands сравнивать с be8a6413. Кадр stone показывает надпись XIII, drum — рубец и серебряное кольцо, grip — зазор при отпускании карты. Проверить table на обычном расстоянии. Индексы креплений в run_smoke.gd учитывают разные руки.

**Фаланги пальцев · 23 декабря 2026.** В Dealer hands сравнить drum_020, lift_023 и grip_012 с ac051c56. При отпускании карты следить за основанием указательного пальца. На обычной камере проверить силуэт внешних пальцев.

**Кисти и расклад · 23 декабря 2026.** В F5 проверить возврат из события и переход XII → XIII. В Dealer hands сравнить grip и deal, затем fury и smirk. Сверять [посадку карты](qa/FATE_TABLE.md#кисти-волшебника) на короткой кромке. Положение камеры и геометрию стола сохранять.

**Жест сброса · 23 декабря 2026.** Для сравнения с a313a9ca смотреть stone, lift и candle в Dealer hands. Проверять переход от сгиба к опоре после сброса, край ногтя и профиль большого пальца.

**Руки волшебника · 23 декабря 2026.** [Проверки рук](qa/FATE_TABLE.md#кисти-волшебника). В F5 дать закончить реплику, отвести мышь от карт и наблюдать за руками. Сравнить с наведением, сбросом и приближением R. Для воспроизведения использовать Dealer hands.

**Пробуждение стола · 23 декабря 2026.** [Этапы и проверка](qa/FATE_TABLE.md#пробуждение-стола). Сравнить F5, наведение, R, ручное закрытие и повторный вход, переход XII → XIII и F4. В Fate camera проезды survey0 и survey1 показывают воск, ткань и руки.

**Ореховый борт · 23 декабря 2026.** [Съёмка стола](qa/FATE_TABLE.md#ореховый-борт) в Fate camera. Сравнить в F5 общий вид, подсветку у правой руки и возврат после R. На проездах oak0, oak1, oak2 проверить волокна, профиль между розетками и отражение свечей на кромке.

**Колоды и XIII · 23 декабря 2026.** [Проверка колод и печати](qa/FATE_TABLE.md#колоды-и-печать-xiii). В F5 проверить лоток до и после первой карты сброса, при R сравнить число оставшихся цепей с ходом партии. Для крупного плана в Fate camera использовать draw, well, discard, reliquary и zoom12.

**Стол волшебника · 23 декабря 2026.** [Мастерская стола](qa/FATE_TABLE.md#мастерская-стола). Для проверки в F5 сравнить общий план и приближение по R, особенно границы X и IV. Крупные проезды craft0–3 есть только в автоматической съёмке. Материалы и геометрия реквизита находятся в scripts/table/fate_table_props.gd.

**Печать XIII · 23 декабря 2026.** [Пробуждение XIII](qa/FATE_TABLE.md). Для сравнения использовать запись cbcb2e4f и парный сценарий Fate camera в main. Проверять печать на IV, VIII, XI и XII. У Гарта проверить боковые карты у книг. Условия открытия босса не менялись.

**Расклад судьбы · 23 декабря 2026.** [Расклад на столе](qa/FATE_TABLE.md). Для проверки открыть F5, нажать R, пройти по картам стрелками и вернуться через Esc. Для сравнения использовать Fate camera с тем же номером карты и ревизией из source.txt.

**UX 2.2 · 22 декабря.** [Сценарий для Антония, условия парных боёв и проверка сохранений](qa/UX22.md). Следующий шаг — новый игрок до третьего боя без подсказок. Зафиксировать выводы игрока отдельно от событий, записанных игрой. В UX22 зафиксированы 192 боя Мага и пограничное выживание Следопыта на трёх частотах. При ревизии QC-17 сверить эталон firepot_solo с обычной сложностью от 20 декабря.

**UX 2.1 · 22 декабря.** [Контрольные точки, кадры и сценарий плейтеста](qa/UX21.md). Сначала слепой прогон Антония. Сверить понимание Охоты, цену боя, возврат к пройденной карте и повтор знакомой сцены. В контрольном первом акте число действий с кнопками сохранилось на уровне 54.

**UX 2.0 · 22 декабря.** Точка продолжения — [аудит пути, проверки и задание повторного плейтеста](qa/UX20.md). Проверить UX20 на доске и запуск UX20 journey на ревизии интеграции. Парные кадры в артефактах ux-1280x720 и ux-960x540. Продолжать с наблюдения за новым прохождением, отдельно собирать номера сцен с замечаниями к рисунку.

1. Взять тему из последнего поручения и проверить текущий main. Сверить [состояние](PROJECT_STATE.md) и [очередь](forge/board.json) с изменениями после source_revision.
2. Для известной задачи выполнить `python3 tools/dark_forge/forge.py next --id ID`. Для закреплённой сессии использовать `next --owner SESSION`, для одной темы — `next --stream STREAM`. Добавить `--since SHA` для краткого списка изменений с последнего шага. При несовпадении владельца остановить запись. Без контекста использовать `next`. При отсутствии CLI прочитать соответствующую карточку онлайн.
3. Для своей задачи используйте `next --id ID --owner SESSION`. Поле cycle показывает действие и недостающие проверки. Найти зависимости и прошлые результаты можно через `python3 tools/dark_forge/forge.py context --paths PATH`. Взять из карточки следующий шаг, источник и критерии. Для занятой задачи проверить владельца. Чужую работу не перезаписывать. Применять [порядок передачи](forge/README.md). Историческая запись или рекомендация не дают разрешения менять правила или выпускать игру.

Для серии проверьте этап pilot или series, файлы из forge-batch.json и [память](../tools/dark_forge/memory.json). При неудаче образца сначала исправьте причину.

Для нового поручения в знакомом разделе проверить, соответствует ли ему цель карточки. Не заменять просьбу пользователя приоритетом очереди. Следовать [режимам DARK FORGE 3.0](forge/README.md). Для разовой консультации очередь не изменять.

[История до внедрения DARK FORGE 2.0](HANDOFF_pre_DF2.md) · [снимок d6b9b9e](https://github.com/zampolit73/Misdeal/blob/d6b9b9efa7ecdcd90a3d80dda33e8b987b68d04f/docs/HANDOFF.md)

## First route

1. **F5:** play or resume a legitimate I run. Reach Bone Warden XIII, start «На Южную дорогу» from victory, and confirm landing after the comic. Check actual surviving party, HP, gold, build and one-use state at the first deal.
2. Resolve an event and a battle in II. Exit to Main, use Continue, and compare exact offers or active card, HP/gold and rewards. Include a pending Last Deal or terminal ending when naturally reachable. [Expected behavior and QA route](qa/act2_gateway_handoff/CAMPAIGN_SAVE_V4.md).
3. Record visual/text readability at the native size and on a smaller window, input focus, motion and audio, with screenshot/log and steps for each defect. Use the matching F6 fixture for diagnosis. Save any reproduction in the isolated QA profile. Review Knight/Mage routes as well as the already scripted Ranger route. [F6 controls](QA_HUB.md).

## Targeted F6

| Route | Review |
| --- | --- |
| I «Последний звон» / II «Гарт · расстановка» | Compare on 1× with V and F9. Look for aligned preparation/contact, readable caster and archer cues and Gart's second-wave axe motion. Confirm standard ranged cues in live I/II and keep melee alternatives in QA. [Evidence](qa/combat_readability_pilot/README.md) |
| I and II arena staging / II Closing Market | Check Театр, Расстрельная площадь both formations, Суд, Врата оссуария, Ставка на смерть and №31 «Обоз под откосом». Compare the F6 market backdrop with V. [Arena pass](qa/arena_scale_pass/README.md) · [Market pilot](qa/closing_market_motion/README.md) |
| Interface / cards | F6 elite relic reward, Death Wager relic, Archive all 25, and nine hero upgrades. Confirm previews, one receipt, Continue, stable focus/controls and small-window readability. Add F5 card hover/press, plus event cards, rest, Fate Spread and wave-break HUD. [Relic QA](qa/relic_expansion_v1/README.md) · [C 1.7](qa/physical_cards_c17/README.md) · [HUD](DESIGN_SYSTEM.md) |
| Travel I/II | Use the integrated F5 route as the first pass. Reopen only relevant F6 outcomes for concrete issues, preserving the existing Act I acceptance and provisional Act II acceptance. [Unified playback review](qa/TRAVEL_I_II_NATIVE_REVIEW.md) |

### Blood Ledger Visual Pilot

I → «Кровавая книга» → «Подписать кровью». Check price versus effect, the actual relic in the standard Travel title, and the brief Relics counter highlight on the clear table. Esc/Skip must return immediately. For comparison use an outcome without a relic. [Final decision and prior pilot](archive/2026-12-03-documentation-optimization/docs/DECISIONS.md#blood-ledger-visual-pilot--чистый-стол--3-декабря-2026).

## Open findings

- The 2 December audit used P0 as a **gameplay investigation priority** for Hunt in Last Bell, recruitment incentive and ordinary Act II pressure. Scoped follow-ups landed. Human confirmation and broader balance remain open. Reproduce and prioritize current findings before changing rules. [Original triage](qa/combat_gameplay_audit_2026-12-02/README.md) · [Follow-up state](PROJECT_STATE.md#combat-and-builds).
- Travel Batch 03 native re-verification and headless teardown warnings are separate technical follow-ups. Commercial distribution still needs the rights gate. [Travel QA](TRAVEL_BATCH03_REVIEW.md) · [Licensing](LICENSE_POLICY.md).
- Earlier handoffs are available in the [archive](archive/README.md). Check current main and the live queue first.
