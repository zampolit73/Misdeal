## Точка продолжения · Travel II — Batch 7, 1 декабря 2026

Самостоятельный F6 `scenes/dev/act2_travel_batch7.tscn` готов: №40 «Два места в телеге» (carters/witnesses), №41 «Последняя ночлежка» (rest/help/pass), №42 «Канат под мостом» (repair/crew/path), №45 «Последнее предложение Гарта» (evacuate/stay), 10 реальных исходов. 4 новых оригинальных 1280×720 plate, 24 прозрачных cels (два лишних варианта ночлежки не используются), 8 lossless источников от точных утверждённых лиц. Настоящий #25 tools — prerequisite для мастеров; реальные платы, capped +24 HP, только living kneel/rise, выбранная пара на телеге, отдельный cart для эвакуации; stay удерживает отряд рядом с возчиками. Godot 4.7.2 **17485/17485** (70 сочетаний с 17 срезами, 0 ошибок); Batch 6 deck **804/804**; license 558/558, 0 ошибок (8 старых release warnings). 50 статических CPU-композиций по runtime, 20 в обзоре; native движение и контакт ещё не приняты. [QA / источники / композиции](qa/act2_travel_batch7/README.md).

Следующая команда «продолжай» — подключить точные десять исходов в полную F6 `scenes/dev/act2_southern_road_deck.tscn` через существующий общий presentation-only player после одного успешного resolve (сейчас там 18 локаций / 48 исходов; станет 22/58). Сохранить standalone F6 и исходные карты. Затем ранние №5/6 (wager/refuse и take_ration/pay_for_family/leave). Не менять кампанию, Act I, боевые правила, сейвы и баланс; не трактовать команду продолжения как native acceptance. Визуальная приёмка: посадка, контакт рук/кошеля, семья у дверей, позы отдыха, рабочая зона моста (не полная реконструкция), подготовленная статичная тележка Гарта и stay.

## Точка продолжения · Travel II — Batch 6 подключён, 1 декабря 2026

По команде «продолжай» восстановлен точный подготовленный Batch 6 и девять исходов №34 «Белый флажок», №36 «Двор задержанных», №37 «Плата за защиту» подключены к полной тестовой F6 `scenes/dev/act2_southern_road_deck.tscn` через общий presentation-only player. 18 кинематографических локаций / 48 исходов. Godot 4.7.2: 804/804 (27 сквозных сочетаний, действительные #1 guide и #23 list, #29 recovered/lost через контролируемые сигналы смерти в настоящей сцене боя на границе 9 с, не естественный бой), отдельный Batch 6 18466/18466, Batch 5 765/765, полный маршрут 3157/3157, XIII — прежние 20.125 HP следопыта. Арты и калибровка сохранены; native визуальная приёмка открыта. [QA](qa/act2_travel_batch6/README.md).

Следующая команда «продолжай» — новый самостоятельный графический пакет №40 «Два места в телеге» (carters/witnesses), №41 «Последняя ночлежка» (rest/help/pass), №42 «Канат под мостом» (repair/crew/path), №45 «Последнее предложение Гарта» (evacuate/stay). Проверить actual resolver и родственные прежние арт-источники; калибровка от предметов, целые взрослые силуэты, стопы, маршрут, foreground и свободная зона действия. Для Гарта сохранять идентичность точного утверждённого источника. Не забыть ранние №5/6 (wager/refuse и take_ration/pay_for_family/leave). Сначала отдельный F6, подключение по следующей команде. Не менять Act I, кампанию, карты, правила, баланс и сейвы.

## Точка продолжения · Travel II — Batch 6 отдельный кандидат, 1 декабря 2026

№34/36/37 готовы к самостоятельному F6 `scenes/dev/act2_travel_batch6.tscn`. Девять исходов, 18466/18466 (63 сочетания), Batch 5 deck 765/765, 36 CPU-композиций. Масштаб по колесу/воротам/столу; moving civilian depth, точные foreground masks, реальные #1 guide, #23 list, #29 book_recovered через изолированный battle-result resolver fixture. Нативная приёмка открыта. [QA](qa/act2_travel_batch6/README.md).

Следующая команда «продолжай» — подключить именно девять outcome ID escort/rent, ransom/back_way/pass, book/list/pay/pass к полной F6 через общий presentation-only player после единственного успешного resolve. Не повторять resolver. Проверить реальные предшествующие #1 guide, #23 list, #29 win objective recovered/lost, gold gates и полный маршрут. В отдельном F6 battle-result fixture не утверждает живую победу. Дальше №40/41/42/45 и ранние №5/6. Не менять Act I, кампанию, правила, баланс, карты или сейвы.

## Точка продолжения · Travel II — Batch 5 подключён, 1 декабря 2026

После «продолжай» точные №27/28/32 (9 исходов) подключены к полной тестовой F6 `scenes/dev/act2_southern_road_deck.tscn` через существующий presentation-only player; old RED_TRAVEL остаётся fallback для речных карт. 15 локаций, 39 исходов; Godot 4.7.2 **765/765** (30 реальных комбинаций, в т.ч. история #6, колесо #1), Batch 4 **504/504**; полный маршрут **3157/3157**, XIII — прежние 20.125 HP следопыта. Прежний масштаб и графика сохранены, нативная приёмка открыта. [QA](qa/act2_travel_batch5/README.md).

Следующий графический пакет: №34 «Белый флажок», №36 «Двор задержанных», №37 «Плата за защиту» по точным утверждённым лицам; девять исходов escort/rent, ransom/back_way/pass, book/list/pay/pass. Проверить именно настоящий resolver и условия book/list, затем выполнить отдельный F6 с измеримым масштабом и свободной зоной действия, не интегрировать до следующей команды продолжать. После этого остаются №40/41/42/45 и ранние №5/6. Не забывать ранние карты; не менять Act I, кампанию, механику, принятый арт, баланс или сейвы.

## Точка продолжения · Travel II — Batch 5 отдельный кандидат, 1 декабря 2026

№27/28/32 готов к самостоятельному F6 `scenes/dev/act2_travel_batch5.tscn`. 9 фактических исходов, 18617/18617 (63 сочетания, 7 witness cases), 36 runtime CPU-композиций; нативный визуальный тест открыт. Масштаб и глубина от измеренных предметов, foreground писаря, прежнее колесо #1 и реальная скидка #6. C toggles actual prior #6 pay_for_family within the isolated preview. [QA](qa/act2_travel_batch5/README.md).

Следующая команда «продолжай» после данного кандидата — подключить только точные 9 исходов в полный F6 через единый presentation-only player после единственного успешного resolve. #27/#28 объезжают старый RED_TRAVEL только при совпавшем действительном outcome: grain_provenance_documented/wagons_hired/leave, treat/infirmary_supplied/leave; #32 fix/hire/pass. Проверить фактическое предыдущее #6 для скидки, #1 для ремонта, полный маршрут и gates; нативную приёмку не объявлять автоматически. Затем следующая группа непокрытых сцен. Не менять Act I, кампанию, правила, арты карт или сейвы.

## Точка продолжения · Travel II — Batch 4 подключён, 1 декабря 2026

После «продолжай» исправленные №23/25/26, все восемь веток, подключены в полную тестовую F6 `scenes/dev/act2_southern_road_deck.tscn` через прежний presentation-only player. Scale/depth/foreground и оригинальные ресурсы не изменены. 504/504 (24 реальные комбинации и gates), Batch 2 434/434, Batch 3 349/349, полный маршрут 3157/3157; XIII прежние 20.125 HP Ranger. 12 локаций, 30 кинематографических исходов. Нативную приёмку не считать пройденной автоматически. [QA](qa/act2_travel_batch4/README.md).

Следующий графический пакет: №27 «Хлебная ведомость», №28 «Приём у лекаря», №32 «Возчики у канавы» по точным утверждённым лицам, девять фактических исходов. В #27/#28 реальные outcome ID отличаются от choice: `grain_provenance_documented`, `wagons_hired`, `leave` / `treat`, `infirmary_supplied`, `leave`; стоимость check зависит от действительного прошлого выбора #6. #32 fix/hire/pass. Начать с измеримых референсов масштаба подложек и контакта/опоры для всех трёх, разделять передний план; герои не закрывают действие. Отдельный F6 с реальным resolver; при команде продолжать подключить только точные принятые ветки. Ранние #5/6 также остаются вне нового layered Travel II и требуют собственного пакета; не забывать их. Не менять карты, кампанию, Act I, баланс и сейвы.

## История · Travel II — Batch 4, исправлен масштаб, 1 декабря 2026

После нативного отклонения игроком масштаба NPC и героев в №23/25/26 (вид «карликов» относительно стола, телеги, прилавка) исправлена постановка отдельного F6 `scenes/dev/act2_travel_batch4.tscn`. Вместо произвольной высоты NPC — измеримые референсы предметов и поправка на глубину; взрослые NPC/герои пропорциональны окружению. Торговец за прилавком, инструменты за бортом телеги, точные передние слои исходных plate; переразмещены опоры, отряд и предметы. Исходные 3 plate, 16 cels, герои, восемь реальных исходов и resolver неизменны. Godot 4.7.2: **16597/16597**, 56 сочетаний, Batch 2 7588/7588, Batch 3 8206/8206; 40 CPU-композиций, шесть на [обзорном листе](qa/act2_travel_batch4/scale_review.jpg). [QA](qa/act2_travel_batch4/README.md). Нативный повторный отзыв игрока открыт (в данной среде GPU-окно недоступно).

Следующий шаг: после `git pull` открыть отдельный F6, Z/X все три сцены, 1/2/3 состав, ←/→ исход, P/R/H. Проверить масштаб по мебели и колёсам, опоры и передний план, контакт предметов. Только после явного согласия игрока/команды продолжать подключить точные восемь веток в полную F6 `scenes/dev/act2_southern_road_deck.tscn` через существующий presentation-only player (единственный resolve до фильма, реальные исход/состав/сообщение, однократный выход, fallback и gates). Проверить supplies с реальным предыдущим железом, gear с фактическим shieldbond и его duplicate/gold gate, затем полный маршрут с прежним результатом XIII. После — следующий непокрытый Travel-пакет. Act I, карты, кампанию, механики, баланс и сейвы не менять.

## Точка продолжения · Travel II — Batch 3 подключён, 1 декабря 2026

После «продолжай. все ок» точные №16/20/21 (7 исходов) подключены к полной F6 `scenes/dev/act2_southern_road_deck.tscn`. Общий presentation-only плеер получает уже разрешённый outcome, настоящий состав и сообщение, не изменяет состояние, завершает ровно один раз по кнопке или времени. Godot 4.7.2: 349/349 сквозных проверок (21 сочетание и gate), Batch 2 434/434, полный маршрут 3157/3157, XIII — прежние 20.125 HP следопыта. Девять кинематографических локаций и 22 исхода; принятый лесной арт и независимый F6 не изменены. Команда — согласие на подключение, не независимо подтверждённый нативный тест. Act I, механика, кампания и сейвы не изменены. [QA](qa/act2_travel_batch3/README.md).

Следующий пакет: №23 «Долговая доска», №25 «Подрядчик с клеймом», №26 «Соль за муку». Восемь реальных исходов, точные утверждённые лица. Учитывать реальный предыдущий выбор железа для supplies и выдачу shieldbond для gear.

## Точка продолжения · Travel II — Batch 3, 1 декабря 2026

Лесные №16 «Лесная доля», №20 «Охотничий навес», №21 «Костёр без знамён»: три оригинальных 1280×720 фона по точным принятым картам и 18 прозрачных NPC/props целых силуэтов, отдельные семь исходов. Реальная раздача мешка/выкуп, платный отдых с ранее утверждёнными living kneel/rise (не death), семья под навесом, передача припасов/найм/отказ. Godot 4.7.2 headless **8206/8206** (49 сочетаний исхода и состава, 14 срезов), Batch 2 регрессия 7588/7588, 42 статические runtime-композиции, лицензии 433/433, 0 ошибок, 8 старых release warnings. F6 `scenes/dev/act2_travel_batch3.tscn`; Z/X, ←/→, 1/2/3, Q/E, P/R/H. Подключение к полной колоде ещё не выполнено; Act I, кампании, бои, сейвы, баланс и принятые карты не изменены. Native визуальный отзыв открыт. [QA и исходники](qa/act2_travel_batch3/README.md).

Следующий шаг: нативно проверить №16/20/21 (контакт рук с мешком и кошелем, реальные kneel/rise, семейный силуэт, костёр в кольце, укладку припасов); при команде продолжать перенести точные семь анимаций в полную тестовую F6 через presentation-only адаптер. Не считать продолжение подтверждением нативного плейтеста. Затем следующий пакет (№23 «Долговая доска», №25 «Подрядчик с клеймом», №26 «Соль за муку») по точным принятым лицам и фактическому каталогу.

## Точка продолжения · Travel II — Batch 2 подключён, 1 декабря 2026

По команде игрока «продолжай» точные №10/11/14 (9 исходов) подключены в `scenes/dev/act2_southern_road_deck.tscn` только после успешного resolve; независимый F6 motion сохранён. Адаптер получает реальный outcome, текущий состав и текст результата, автоматически завершает 9.6-секундную сцену либо позволяет нажать «ДАЛЬШЕ»; при недоступных слоях не блокирует продолжение. Godot 4.7.2 headless: 434/434 (27 сквозных сочетаний, оба способа выхода, реальные HP/золото/флаги и предыдущий выбор железа), полный маршрут 3157/3157, Гарт побеждён с прежними 20.125 HP следопыта. Нативный визуальный отзыв открыт. Шесть кинематографических локаций и 15 исходов (Batch 1+2) в полной F6-колоде. Не изменены арты, баланс, составы, Act I, кампания и сейвы. [QA](qa/act2_travel_batch2/MOTION.md).

Проверить F6 полной колоды / отдельное `scenes/dev/act2_travel_batch2_motion.tscn`; следующий изолированный графический пакет — лесные №16 «Лесная доля» (share/reserve), №20 «Охотничий навес» (rest/shelter), №21 «Костёр без знамён» (escort/hire/pass). Начать с точных утверждённых лиц и фактических веток каталога. Сохранить реальные пропорции, свободную зону действия, исходы и текущих героев; никаких новых правил по картинке.

## Точка продолжения · Travel II — Batch 2, 1 декабря 2026

№10 «Чужая койка», №11 «Жернов в тишине», №14 «Рыбачья коптильня»: три оригинальные 1280×720 подложки по точным принятым картам, прозрачные NPC/props, отдельные лодка/передний борт и два кадра гребца. Девять реальных исходов и семь составов, стопы и разворот по направлению, действие не закрывается отрядом. Godot 4.7.2 headless **7588/7588**, 63 сочетания, 14 срезов; 72 статические композиции собраны по runtime-геометрии, исправлена привязка гребца. Native GPU/плавность/контакт остаются на приёмку; окно не удалось открыть в среде. F6 `scenes/dev/act2_travel_batch2_motion.tscn`: Z/X, ←/→, 1/2/3, Q/E, P/R/H. Полная F6-колода, Act I, кампании, исходы и сейвы не изменены. [Источник, проверки и композиции](qa/act2_travel_batch2/MOTION.md).

Следующий шаг: нативный отзыв о F6 №10/11/14 (руки/предметы, позы, верхний жернов, посадка и гребец), затем перенести принятые фильмы в полную тестовую колоду. Не считать «продолжай» доказательством нативного плейтеста; сохранить исходы, реальный состав, исправленные направления и свободную зону действия.

## Точка продолжения · Travel II — batch 2, 1 декабря 2026

Подготовлена изолированная раскадровка №10/11/14 (9 настоящих исходов, 27 плановых кадров), точный утверждённый арт, camera-only F6 `scenes/dev/act2_travel_batch2.tscn`. Реальный resolve в памяти; условная ветка restore_iron использует предыдущий выбор кузнеца. Это не финальная анимация: чистые plate, NPC/props, контакт и нативная проверка ещё не выполнены. Godot в текущей среде отсутствует; smoke добавлен, не запущен. Полная колода и первый пакет неизменны. [План и QA](qa/act2_travel_batch2/README.md).
Следующий шаг: создать оригинальные слои из точных референсов (SHA в JSON), выполнить все девять анимаций и тесты, затем подключить к полной F6-колоде. Не считать раскадровку приёмкой, сохранить исправленное направление и свободную зону действия.

## Точка продолжения · Акт II · Travel II (1 декабря 2026)

После нативного отзыва «юниты ходят задом наперёд и перекрывают обзор анимации» исправлены №1/7/9: реальные оригинальные side-кадры смотрят вправо, flip_h по вектору движения. Новые позиции/дистанции, раздельный подход по открытой стороне и уход после разворота, защищённая зона действия. 5960/5960 целевых checks (42 сочетания, 13 срезов, alpha-bounds, 6 сквозных выходов), 30 собранных статических кадров из runtime-позиций без нативного рендера. Pull main → F6 `scenes/dev/act2_travel_batch1.tscn` (Z/X, ←/→, 1/2/3, Q/E, P, R, H). Перепроверить направление и видимость всех шести исходов; после приёмки №10/11/14. Не менять арты, исходы, Act I, сейвы. [QA](qa/act2_travel_batch1/README.md).

## Точка продолжения · Акт II · Cinematic Travel II (30 ноября 2026)

Первый пакет №1/7/9, 3 сцены и 6 реальных исходов. Pull main → F6 `scenes/dev/act2_travel_batch1.tscn`: Z/X сцена, ←/→ исход, 1/2/3 размер, Q/E состав, P пауза, R повтор, H скрыть. Полная F6 `scenes/dev/act2_southern_road_deck.tscn` воспроизводит их после истинного resolve. 1544/1544 (42 комбинации, 6 сквозных выходов), нативная визуальная приёмка открыта: стопы и контакты, колесо, мешки, молот/железо. [QA, профили и исходники](qa/act2_travel_batch1/README.md). Не пересчитывать outcome и не менять 46 карт, 22 арены, 11 ролей, Гарта, Act I/F5 и сейвы. Далее после отзыва — сцены №10/11/14 с исходами, продолжать на основе точных утверждённых карт.

## Точка продолжения · Акт II, 30 ноября 2026

**Следующая точка — Travel II.** Последним пакетом по «давай расширим и разнообразим» расширен состав до 11 типов; 14/21 обычных боёв используют специальные роли. Копейщик p (96/55 дальность/минимальная дистанция) и головорез d (скорость 112, дальние герои/перехват Knight 100 px), по 25 кадров с исходниками. №4 cp, №8 ds, №15 p/c, №31 ks, №33 sm, №38 cb, №43 cd. F6 `scenes/dev/act2_enemy_diversity.tscn` — 7 конфигураций + обе расстановки №38 + 50 кадров; полная `scenes/dev/act2_southern_road_deck.tscn`. Godot 4.7.2 headless 258/258 (11 побед, включая соло/дуо), прежние 196/196 и 320/320, full deck 3157/3157, inventory 338/338/0 ошибок. Нативная визуальная/балансная проверка пользователя открыта. Не менять 46 лиц, 22 арены, размеры и цели/волны, Гарта и Act I/сейвы. Далее изучить `act2_southern_road_deck.gd::_continue_after`, RIVER_PLATES/Red Sails и Travel V5 акта I; подготовить первый пакет сюжетных кинематографических переходов с реальным составом и исходами, правильным масштабом/контактами, принятыми артами как референсами. [QA и происхождение](qa/act2_enemy_diversity/README.md).

**Дозорный и полевой лекарь подключены в полную F6-колоду.** По команде «продолжай с последней точки» перенесены точные прежние роли: №17/39 — дозорный (a), №24 — лекарь во второй волне (m). Pull main → F6 `scenes/dev/act2_enemy_roles_pilot.tscn` — 2 полных атласа и 3 боя, либо `scenes/dev/act2_southern_road_deck.tscn` — полный маршрут. Godot 4.7.2: 196/196 (4 реальные победы, фактическое лечение 18 HP, резерв №39 1/2) и 3140/3140 полный маршрут; XIII с перестроением выигран, 20.125 HP у следопыта. Native окно и баланс не подтверждены игроком отдельно. Никаких изменений артов, арен, Гарта, Act I, кампании и сохранений. [QA](qa/act2_enemy_roles_pilot/README.md).

**Вторая партия подключена к полной F6-колоде; следующая точка — Travel II.** По «продолжай» точные четыре роли перенесены из `44f832f`: №3 ks (рубака), №18 ts (ловчий), №35 s/f (поджигатель II), №44 sb/cc (знаменосец I). `act2_deck_battle.gd` — один адаптер для полной колоды и всех F6 обзоров; сигнатуры механик прежние, №31 не затронут. Godot 4.7.2 headless: 320/320 (4 победы, силок и splash — управляемая расстановка), 196/196 (лекарь 18 HP), 3156/3156 (полный маршрут 713, победа над Гартом, у следопыта 20.125 HP). Нативный отзыв о новых ролях/Гарте открыт. Pull main → F6 `scenes/dev/act2_southern_road_deck.tscn` или отдельная `scenes/dev/act2_enemy_roles_batch2.tscn`. Далее подготовить Travel II: изучить `act2_southern_road_deck.gd::_continue_after`, существующие RIVER_PLATES/Red Sails и технологии Travel V5 акта I; спланировать первый пакет сюжетных переходов на основе принятых лиц, с реальными исходами/отрядом и корректными пропорциями. 46 лиц/22 арены, Гарт, Act I, сейвы и кампания неизменны. [QA](qa/act2_enemy_roles_batch2/README.md).

Пользователь принял оформление 15 карт «Золотой жатвы» (I–IV) после коммита [`bbd05ec`](https://github.com/zampolit73/Misdeal/commit/bbd05ec21d59ca9adc2390e1661ba0ec5115ae0b). Последняя четвёрка: №12 «Мельничный рукав» B, №13 «Мука на сапогах» A, №14 «Рыбачья коптильня» B, №15 «Под воротами воды» B. Для приёмки и последующих исправлений ориентироваться на точные принятые исходники. [Все пакеты и схема раздачи](qa/act2_southern_road_deck/README.md).

**Красные паруса (V–VIII): карты 27–30 утверждены и подключены.** Выбор игрока: 27A «Хлебная ведомость», 28B «Приём у лекаря», 29B «Поддельная расписка», 30A «Рынок закрывается». Точные квадранты используются в раздаче, чтении и экране действия полной колоды и в отдельном F6 Red Sails. [Листы, координаты и исходники](qa/act2_red_sails/README.md).

**Карты 16–19 утверждены и подключены:** 16A «Лесная доля», 17B «Свист с вышки», 18A «Капкан у тропы», 19B «Метки на соснах». [Листы, SHA и точные ресурсы](qa/act2_southern_road_deck/red_sails_batch_2/README.md).

**Карты 20–23 утверждены и подключены:** 20A «Охотничий навес», 21B «Костёр без знамён», 22A «Белая пыль», 23B «Долговая доска». [Точные листы, координаты, SHA и брифы](qa/act2_southern_road_deck/red_sails_batch_3/README.md).

**Карты 24–26 утверждены и подключены:** 24B «Три удара по камню», 25B «Подрядчик с клеймом», 26A «Соль за муку». [Точные листы, ресурсы и QA](qa/act2_southern_road_deck/red_sails_batch_4/README.md). В «Красных парусах» 15/15 лиц утверждено, всего 30/45 обычных карт II. Godot 4.7.2 headless 2825/2825, inventory 0 ошибок; нативное окно не проверялось.

**Вольная ярмарка: 31–34 утверждены и подключены.** 31A «Обоз под откосом», 32A «Возчики у канавы», 33B «Запечатанный амбар», 34B «Белый флажок». [Точные листы, выбор и QA](qa/act2_southern_road_deck/free_fair_batch_1/README.md). Godot 4.7.2 headless 2845/2845, inventory 0 ошибок; нативное окно не проверялось. Всего 34/45 обычных лиц II.

**Вольная ярмарка: 35–38 утверждены и подключены.** 35A «Подожжённое сено», 36B «Двор задержанных», 37A «Плата за защиту», 38B «Караул меняется». [Точные листы, выбор и QA](qa/act2_southern_road_deck/free_fair_batch_2/README.md). Godot 4.7.2 headless: 2865/2865; inventory 0 ошибок (8 прежних предупреждений о релизе); нативное окно не проверялось. Всего 38/45 обычных лиц II.

**Вольная ярмарка: 39–42 утверждены и подключены.** 39A «Сигнальный рог», 40B «Два места в телеге», 41B «Последняя ночлежка», 42B «Канат под мостом». [Точные листы, выбор и QA](qa/act2_southern_road_deck/free_fair_batch_3/README.md). Godot 4.7.2 headless: 2885/2885; inventory 0 ошибок (8 прежних предупреждений о релизе); нативное окно не проверялось. Всего 42/45 обычных лиц II.

**Карточки II акта ПОЛНОСТЬЮ утверждены и подключены.** 43A «Ложный пропуск», 44B «Двор двух капитанов», 45B «Последнее предложение Гарта», XIIIB «Гарт, хозяин Южной дороги». [Точные листы, выбор и QA](qa/act2_southern_road_deck/free_fair_batch_4/README.md). Godot 4.7.2 headless: 2963/2963; inventory 0 ошибок (8 прежних предупреждений о релизе); нативное окно не проверялось. 45/45 обычных лиц плюс отдельная XIII. Никакой повторной генерации принятых лиц.

**Арены 3/4/8 приняты и подключены.** Пользователь утвердил арены №3 / №4 / №8 после native F6. Точные прежние WebP и безопасная геометрия подключены по ID карты в обычном F6 deck Battle; остальные сцены и правила без изменений. Три нативных + три принятых площадки = 6/22. Godot 4.7.2: полный F6 smoke 2992/2992, включая три прямых прохода через штатный start_battle, все позиции и цель 11 с. [QA](qa/act2_arena_pilot/README.md). Проверять полный F6 `scenes/dev/act2_southern_road_deck.tscn`. Следующий пакет — мельничные арены, готов к приёмке ниже.

**Все 22 арены и уникальный Гарт подключены. XIII усилен по отзыву «очень лёгкий».** Pull main → F6 `scenes/dev/act2_arena_gart_pilot.tscn` (оба варианта резерва) или `scenes/dev/act2_southern_road_deck.tscn`. Один `gart.tres` в обоих маршрутах: 340 HP/22 урона в трио, широкий удар по соседям цели (72 px/45%), ярость на половине HP (+25% урона, ×0.82 интервал, +15% скорость), обычный человеческий масштаб. Прошлый арт и анимации не тронуты. В контрольном полном маршруте 713 с перестроением выжил следопыт ~20 HP; проверка 459/459, 3137/3137, GUT 13/13. [QA](qa/act2_gart_animation_pilot/README.md). Следующее: отзыв о сложности, затем новые живые роли (согласовывать именно правила, не микрокадры) и Travel II.

**Контракт дальнейшей работы с аренами.** В каталоге 21 обычный бой + XIII. Нативные №2 «Два мундира», №29 «Поддельная расписка», №30 «Рынок закрывается» сохраняют отдельные подложки и рутины. №3/4/8/12/13/15/17/18/19/22/24/31/33/35/38/39/43/44/XIII подключены в `APPROVED_ARENAS`. Сохранить точные зарегистрированные 1280×720 ресурсы, экранную полосу стоп y442–574, пропорции взрослых бойцов, чистую ходовую область; не менять игровые правила под картинку и не перерисовывать принятые фоны без запроса.

**Контракт отрезка.** Godot 4.7.x, GDScript и Black & Gold. 45 обычных карт по 15 в каждом отрезке, два предложения на ход, 12 решений и отдельная XIII с Гартом. Отряд, HP, золото и последствия идут сквозь забег. Во втором акте противники живые — дезертиры обеих сторон и разбойники. Переход из I сохраняет короткий комикс по итогам решений, новую атмосферную сцену и приглушённый речной фон Расклада. Переход и новый стол уже подготовлены в Gateway F6, их приёмка отдельная. Пакеты Act II проверяются в F6 до отдельного решения о включении в кампанию и сохранения. [Сюжет и три отрезка](ACT2_SOUTHERN_ROAD.md) · [Комикс и стол](qa/act2_gateway_comic/README.md).

## Акт II · играбельная колода «Южная дорога»

F6 `scenes/dev/act2_southern_road_deck.tscn` → состав → выбирайте из двух карт до XII → Гарт XIII → судьба груза. Проверить конкретные ветки (колесо → подвода, Гарт → ведомость) и ритм боёв. После игрового прохода — визуал карточек и собственные сцены локаций. [Инструкция и ограничения](qa/act2_southern_road_deck/README.md).

## Акт II · Red Sails 1.0 — проверка утверждённых карт

F6 `scenes/dev/act2_red_sails_slice.tscn` → «Два мундира» → Гарт → «К итогу» → ведомость → лекарь → настил → рынок. Выбранные 27A / 28B / 29B / 30A из [единого листа приёмки](qa/act2_red_sails/README.md#d168--все-четыре-карты-в-одном-пакете) подключены. Проверить экран действия в обоих F6-забегах, перенос состояния, постановку Travel и обе линии рынка. Продакшен и сохранения остаются отдельным этапом.

## Акт II · Golden Harvest 1.3 — играем связанный отрезок

Pull main → F6 `scenes/dev/act2_golden_harvest_slice.tscn`. Принятый стол и карта → 1–3 героя / 2 расстановки → боевой план → победа / «Дальше» → Гарт / «Ответить» → любая ветка / «Дальше» → «К итогу» на столе. Проверить сохранение HP/золота после боя и два разных итога; поражение не открывает Гарта. Повтор создаёт новый тест, никакой записи профилей/слота I. Headless 82/82 + старые 69/69 и 184/184. [Контракт и QA](qa/act2_golden_harvest/README.md#linked-f6-route-13). Далее подготовить river slice V–VIII «Хлебная ведомость» (использовать `three_yards_miller_witness` как зацепку, не доказательство) + «Поддельная расписка» (настилы и красный парус, только новые роли/локация), продолжить связку через существующий отрезок; полный пул/active checkpoint и live routing пока не менять. D168: для новых финальных карт показать варианты, сохранить все принятые источники.

## Акт II · Golden Harvest 1.2 — карта и продолжение

Вариант 3 «Два мундира» выбран игроком и установлен без перерисовки. Pull main → F6 `scenes/dev/act2_two_uniforms_preview.tscn`: реальная Black & Gold карта, 1–3 героя, 2 расстановки, старт по карте/кнопке, результат → обзор. 184/184 headless; native вид карты ещё не принят. [Точный источник и SHA](qa/act2_golden_harvest/CARD_OPTIONS.md). Затем F6 `scenes/dev/act2_gart_bread_preview.tscn` (Гарт, обе ветки). После — сквозной I–IV и V–VIII, не добавлять в live I и не менять утверждённые исходники.

## Акт II · Golden Harvest 1.1 — выбор арта и событие Гарта

Бой 1.0 принят игроком. Три отдельные D168 опции «Два мундира» показаны; [номер/источник/SHA](qa/act2_golden_harvest/CARD_OPTIONS.md), выбор и установка завершены в 1.2; не подменять старые арты. Pull main → F6 `scenes/dev/act2_gart_bread_preview.tscn`, пройти «Ответить», оба варианта, результат и «Дальше» → ветка последствий/повтор. Точный прежний кадр Гарта, настоящие HP/золото и outcome, 69/69 QA. [Контракт](qa/act2_gart_bread/README.md). Не менять live I или сейвы. Далее собрать сквозной участок I–IV и речную арену/сцену V–VIII, где «Хлебная ведомость» может использовать `three_yards_miller_witness` как зацепку, не готовое доказательство. Новая карта самого события также требует D168 при назначении финальной illustration.

## Акт II · Golden Harvest 1.0 — проверка «Два мундира»

Pull main → F6 `scenes/dev/act2_two_uniforms_preview.tscn`, выбрать 1–3 героев и два варианта расстановки. Начать пробный бой, пользоваться прежним боевым планом и перемещением героев, проверить целостность кадров, масштаб/пол, попадания, смерть, результат → «К обзору». Никакого сохранения I, наград и Last Deal. [QA, исходники и provisional tuning](qa/act2_golden_harvest/README.md). Native приёмка открыта. Далее D168 варианты новой карты «Два мундира», событие Гарта с последствиями, затем сборка участка I–IV; карту и run fields не подключать к I. Сохранить оригинальные арты и утверждённый gateway.

## Акт II · Gateway 1.6 — реальный checkpoint и следующие карты

Pull main → F6 `scenes/dev/act2_gateway_completed_run.tscn` **после победы XIII** (читает только текущий завершённый слот), Esc к столу, R повтор, P пауза, ←/→. Если нет победы, явное сообщение; старый `act2_gateway_comic.tscn` — отдельные fixtures. Реальный снимок целиком, доказанные последствия и Джек (точный старый HD), финальная сводка; disk untouched. [193/193 + 206/206 QA](qa/act2_gateway_handoff/README.md). Не переделывать Act I арты, не сбрасывать в live III/II и не заменять новыми картами до появления контента. Следующий этап — сквозной I–IV «Два мундира»/Гарт, V–VIII настилы/парус, IX–XII ярмарка/две фазы XIII с новыми живыми врагами. С этим срезом определить перенос/разделение act/run полей, новый активный checkpoint/resume и включение маршрута после native приёмки. Не менять фундаментальный баланс без согласования.

## Акт II · Gateway 1.5 — следующая проверка комикса

Pull main → F6 `scenes/dev/act2_gateway_comic.tscn`, 22 с, 1–4 исходы, ←/→/Space/клик кадр, P пауза, R заново, H скрыть, Esc финал. Проверить нативный переворот XIII, оригинальные портреты и HD-героев (только состав выбранного исхода), читаемость и цвет двух новых сцен, переход на принятый стол с приглушённым фоном. [206/206 isolated smoke и происхождение](qa/act2_gateway_comic/README.md). Не переписывать/перерисовывать старые исходники. После визуальной приёмки комикса и отдельного Fate-кандидата согласовать реальный контракт завершения I/начала II, включая сохранения и настоящий пул; затем сквозной пример поля/реки/ярмарки. Без самовольного изменения live правил.

## Акт II · Gateway 1.4 — приёмка Расклада

Последняя приглушённая палитра стола принята пользователем. Pull main → F6 `scenes/dev/act2_fate_roadside_preview.tscn`, C A/B окна, R закрыть/открыть, H скрыть. Данные карт I акта — только проверка прежнего UI, настоящая колода/Гарт II не внедрены. [QA 171/171, диагностический слой](qa/act2_roadside_fate/README.md). После native приёмки переходить к полноэкранным кадрам Южной дороги и встречи Гарта (Gateway 3–5), затем согласованное внедрение перехода. Не менять F5/сохранения/геометрию 12+XIII.

## Акт II · Gateway 1.3 — приёмка нового стола

На native скриншоте игрока яркость и насыщенность показались избыточными. Теперь по умолчанию приглушённый фон; C — A/B цвета, 72/72 isolated smoke. Новые и прежние арты не изменены. Цвет принят игроком, теперь приёмка Расклада II (Gateway 1.4).

Игрок подтвердил последний гибрид 1+3. Pull main → F6 `scenes/dev/act2_roadside_table.tscn` (1 композиция, 2 точный D281, 3 фон, 4 маска; M, P, R, H). [Снимок диагностики, источники и 61/61](qa/act2_roadside/README.md). Приёмка native F6: границы капюшона, рук, рукавов и реквизита, ткань/поле/мельница. После подтверждения обновить только подложку Расклада II, сохраняя 12+XIII и геометрию Black & Gold; затем кадры 3–5 Gateway. Первый акт, live routing, RunEnd и save contract не тронуты.

## Акт II · Gateway 1.2 — объединённый вариант 1+3

Игрок выбрал пейзаж/заставу варианта 1 с верхом бордового шатра варианта 3. [Полноэкранный эскиз и происхождение](act2_southern_road/TABLE_VARIANTS.md#выбранное-направление-13--29-ноября-2026). Следующий шаг — визуальная приёмка картинки, затем отдельный preview с точными оригинальными слоями переднего плана и новой подложкой, фон Расклада II. Старый F5 и сохранения не менять.

## Акт II · Gateway 1.1 — выбор новой заставы

Три визуальных направления окружения стола готовы: [обзорный лист и происхождение](act2_southern_road/TABLE_VARIANTS.md). Сверху вниз — открытый деревянный навес (рекомендация), каменная застава, походный шатёр. Пользователь ещё не выбрал вариант; ни один не активирован. Сразу после выбора подготовить отдельную полноэкранную сцену с новым окружением и точными оригинальными слоями Волшебника/стола, обновить фон Расклада только для II акта. Сохранить F5 первого акта.

## Акт II · Gateway 1.0 · следующий шаг — визуальные варианты

Pull main, F6 `scenes/dev/act2_gateway_storyboard.tscn`: 1/2/3 тестовые исходы, стрелки кадры, P пауза, R повтор, F стол/Расклад. 5 кадров на 22 с, исходники I акта не заменены; 91/91 изолированных проверок. Это раскадровка, не финальный ролик. Начать с полноэкранных визуальных кандидатов для полей/Гарта и вариантов новой заставы, строго source-first: [точные ресурсы и кадры](ACT2_SOUTHERN_ROAD.md#8-gateway-10--раскадровка-в-godot-29112026). Не менять существующий F5, RunEnd и save contract до согласования. Новые изображения не утверждены; текущие задачи I акта остаются ниже.

## Акт II «Южная дорога» · откуда продолжать дизайн

Если пользователь просит продолжить **второй акт**, открой [утверждённое направление, концепт и полный пул](ACT2_SOUTHERN_ROAD.md). Первый пакет в разделе 7 — раскадровка «За южные ворота», варианты последствий реального забега и визуальный концепт нового стола с фоном Расклада. Начни с этого пакета. Пример боёв и порядок дальнейшей работы там же. Текущие проверки первого акта и его задачи перечислены ниже.

## Current visual review · Living Arenas V5 pilot

F6 `scenes/dev/qa_hub.tscn` → ЖИВЫЕ АРЕНЫ → Расстрельная площадь / Чёрная переправа / Ветхий театр. Toggle «V5 · движение» at same time to compare. Default on for these three QA entries only; campaign V4.1 remains. After native player approval, opt in these exact three and prepare next small batch. [Evidence, limits and source](qa/living_arenas_v5/README.md).

## Current visual review · Squad dossier Codex integrated

Player approved the exact open-book reference after further Chronicle variants. The production dossier now uses the new blank book, preserved original portraits and live controls in the accepted layout. See [reference and evidence](qa/squad_dossier_codex/README.md). Next player F5 check: open Отряд, inspect all three selections, actual recruited heroes and relic/development details; visual approval of native layout still pending. Godot 4.7.2 isolated fixture only, no full project checkout/graphical render in this session. Full license inventory needs the pinned Git history. Resume the pending Act I diagnosis after the visual review.

## Current next task · Act I recruitment inversion diagnosis

Current main includes corrected HP preview and two isolated QA drivers. Recruitment-first actual routes: Knight/Ranger/Mage all reached XIII with trio/duo/trio but lost both attempts. 27 real production boss fixtures (18 Assault bare/equipped and 9 Staged equipped): 1 win, equipped solo Ranger; bare solo 3/3 entered phase II vs 0/3 each duo/trio. Stage improvements alone did not remove disparity. See [evidence and exact commands](qa/act1_recruitment_boss_2026_11_29/README.md). No gameplay change authorized. Next smallest comparison: deployment/backline spread and phase-II targets, then an isolated experimental duo/trio compensation alternative, validate representative ordinary tier-II fight too. Keep viable solo; propose smallest data change only after evidence, preserve art and approved mechanics. Native human F5, save/resume, 12+ additional independent routes for tuning decision remain open.

## Current next task · Act I integrated native F5 and matched comparisons

The initial automated control runs found misleading Well gift copy. Corrected deterministic fixed-party HP prices across the affected events, including Glass Heart (Mage 176 → 66, −110 max HP), floor/scars/multipliers and final-five siege-story projections. Use the unchanged actual selection paths, with per-hero HP before → after, explicit pre-random-relic projection and no mechanical changes. 21/21 targeted GUT tests (3,269 assertions), including 24 production event screens and solo/duo/trio. Pull main and play native F5: select Mage, inspect the non-recruit Well gift, then verify its HP and damage outcome. Continue real Act I runs and matched recruitment/boss comparisons; no automatic balance change. Initial control evidence and reproducible routes: [QA](qa/act1_control_2026_11_29/README.md). Chance outcomes and recruitment are separate from the fixed-party projection.

## Current milestone · Travel V5 complete; Act I integrated control run next

Player explicitly accepted the final Whispering Well revision. All 24/24 accepted V5 locations are live on main, including exact white-haired Mage in both Well rescues and loss and all Black Altar trapped branches. Pull main; normal F5 play uses the final versions. 112 / 2,207 road production checks + 9 missing-atlas fallback checks PASS; catalog/allowlist coverage exact 24/24. No other scene, rules or save modifications. All prior Travel preview gates are historical and superseded. Next: actual first-act session from new game through I–XII and Bone Warden XIII; use [existing playtest audit](ACT1_GAMEPLAY_AUDIT_2026-11-19.md), record reproducible visual/audio/UX/balance issues and fix only confirmed problems. Native integrated F5 control run still pending; headless smoke is not a full player playthrough.

## Current next player check · canonical Mage in every Well outcome

Black Altar identity correction explicitly accepted. Pull main; F6 `scenes/dev/travel_road_v5_preview.tscn`, X once to Whispering Well. Arrows select rescue_blood/rescue_gold with Mage in the resolved party; choose a party without Mage for leave_lost. R replays. Same white-haired Mage, original lip/stone/water, six climbing poses on rescue, descending behind rim on loss; no duplicate or lost hero in party. 109 / 9,846 checks PASS, sampled layer composites reviewed; native F6 review pending. All 24 live; revised Well preview only. Once accepted, activate precisely the three affected Well branches in production and run short production smoke, then return to integrated Act I control run.

## Current next player check · Black Altar identity consistency

Pull main; F6 `scenes/dev/travel_rescue_v5_preview.tscn`. At Black Altar, select rescue_blood/rescue_gold with Mage in the resolved party, then choose a party without Mage (Q/E or 1/2) and abandon_loot; arrows change action, R replay. Same white-haired reclining Mage before choice and after the loss outcome, original pouch, no party joining on loss. Ordinary rituals/leave never duplicate Mage. 128 / 21,490 preview checks, 86 / 1,360 production checks and 9 missing-atlas fallback checks PASS; native motion review pending. All 24 live; the separate Well Mage revision remains staged until approved.

## Current next player check · all Travel V5 live; Well Mage candidate

Player accepted the last three rescue films and asked to use the same Mage in the magical well. Pull main; F6 `scenes/dev/travel_road_v5_preview.tscn`, X once to Whispering Well, arrows rescue_blood/rescue_gold, R replay. Check wet white-haired Mage, hands on original lip, knee, seated edge, descent to real walkway, waiting party unobstructed, natural following and staff. Existing approved Well in normal F5 remains unchanged until this revision is accepted; then enable preview flag in production. F5 normal events now use 24/24 approved V5 including Altar/Prisoner/Jack; preserve committed outcomes, V4 fallback and saves. 86 / 1,331 live checks + 15 fallback PASS, Road 109 / 9,721 PASS; native motion/audio still pending. [Well QA](qa/travel_road_v5/well_mage.md).

## Current next player check · Black Altar corrected Mage

Pull main; F6 `scenes/dev/travel_rescue_v5_preview.tscn` at Black Altar, arrows select rescue blood/gold; R replay. Canonical white-haired Mage now starts reclining and goes through six local cels at exact altar/step anchors, then joins the exit. Review identity, seated edge, supported descent and grounded standing in motion. Chained Prisoner and Jack unchanged; X switches location. 128 / 21,419 checks PASS, offline samples inspected, native F6 approval pending. Still 21/24 live; do not activate any unaccepted IDs. [QA](qa/travel_rescue_v5/altar_recovery.md).

## Current next player check · last three Travel V5 previews

Pull main and run F6 `scenes/dev/travel_rescue_v5_preview.tscn`. Z/X switches Black Altar / Chained Prisoner / Jack; arrows change legal outcomes; R replay, P pause, H hide HUD, 1/2/3 and Q/E party, J existing companion, M mute. Check Mage joining the left exit, prison grille swinging on its right hinge only in open outcomes, Knight rising before crossing threshold and normal-sized Jack after treatment. Original art, live actor cels and outcome states retained. 128 contexts / 21,189 checks PASS; offline frame samples reviewed, native F6 playback/audio awaiting player acceptance. 21/24 production V5 live; these three remain staged and V4 in F5 until explicitly accepted. Then opt in these IDs with committed Batch03 outcomes and V4 fallback; verify actual Catalog→Router→Transition. No save reset. [QA](qa/travel_rescue_v5/polish.md).

## Next player check · original-art final five revision

Pull main; F6 `scenes/dev/travel_final_v5_preview.tscn`. Z/X switches scenes, arrows choose outcome, R replay, J Jack. All five rejected regenerated plates have been replaced by exact original source art and existing registered outcomes. Review the original granary scarecrows and opening/ spilled grain; seamstress cloth/scissors; posthouse bone pigeon; closer watchman at his original parapet, especially salvage; original Faceless Card faces/payments. Check proportions and routes in native motion. 79 / 6,539 checks PASS, ritual and relic live regression PASS. No automatic production opt-in, no save/rule changes. 16 live, eight staged; earlier rescue batch still requires acceptance. [QA](qa/travel_final_v5/source_revision.md).

## Next player check · final five Travel V5 previews

Pull main, F6 `scenes/dev/travel_final_v5_preview.tscn`. Z/X Posthouse / Seamstress / Granary / Signal / Faceless Card; arrows outcome; 1/2/3 and Q/E party, J Jack, R replay, P pause, H hide HUD, M audio. Check pigeon carries one letter, cut vs intact standard, warehouse actually opens with sacks and spilled grain, signal bowl disappears only on salvage, and card faces/rewards (including rare variants). 79 contexts / 6,825 checks PASS; native F6 motion/audio and proportions awaiting user acceptance. **16/24 live, eight staged, zero unstaged.** Earlier Black Altar, Chained Prisoner and Jack still await separate acceptance. Only opt in explicitly accepted scenes; never alter actual rules or saves. [QA and provenance](qa/travel_final_v5/README.md).

## Next step · approved ritual/crypt live; finish remaining five Travel scenes

Player accepted the new three previews. Pull main; normal F5 Bone Tax, Moon Seal and Echo Crypt now use the approved V5 films after their actual choices. Check cues, skip and return to Table; F6 `scenes/dev/travel_ritual_v5_preview.tscn` remains the review reference. 16/24 live, three previously staged rescue candidates (Black Altar, Chained Prisoner, Jack) still awaiting explicit acceptance, five unstaged. Continue with remaining unstaged locations; keep rescue V4 until accepted. Isolated production router checks PASS, integrated F5 visual/audio check pending. [QA](qa/travel_ritual_v5/live.md).

## Next player check · toll, moon seal and echo crypt

Pull main, F6 `scenes/dev/travel_ritual_v5_preview.tscn`. Z/X scene, arrows outcome, J Jack, P pause, R replay, Q/E party. Check guard by gate/post, hand-level seal and burning at brazier, door motion and offering/reward in the crypt; cinematic-only staging and shared HD units. Three approved relics are already live. 13/24 live, six staged (earlier rescue three plus these three), five unstaged. Keep both staged batches V4 in production until explicit player approval. Native F5/F6 sound and motion pending; automated isolated checks pass. [QA](qa/travel_ritual_v5/README.md).

## Next player check · debtor alcove and smaller crown

Pull main, F6 `scenes/dev/travel_relic_v5_preview.tscn`. Debtor Bones: now at right-hand wall with a free central passage, seated bone-hand gesture and all four dice actions registered to the new table. X twice to Broken Crown: 43px crown, check relative to helmet, all outcomes and pickup. Wizard Tithe unchanged. 132 contexts / 26,589 checks passed in isolated Godot 4.7.2; native visual/audio check pending. Still staged; do not activate any unaccepted IDs.

## Next player check · corrected relic movies, no inserts

Player rejected the initial insert-style animation as an unfinished clip from another game. Pull main, F6 `scenes/dev/travel_relic_v5_preview.tscn` (same controls). All three scenes now retain one human-scale painting throughout 6.6s; check standing reach, actual prop reactions, NPC hands, matched tone/shadows/reflections, adult Jack, natural exit and scene-local sounds across 12 outcomes. 132 contexts / 26,215 targeted checks passed; offline sampled frames reviewed, native visual and audio review pending. Keep them staged (10/24 live, six staged, eight unstaged), do not activate until accepted. [Polish QA](qa/travel_relic_v5/polish.md).

## Next player check · three relic transactions

Pull main and open `scenes/dev/travel_relic_v5_preview.tscn` with F6. Z/X: Debtor Bones, Wizard Tithe, Broken Crown; arrows outcomes; 1/2/3, Q/E, J, P/R/H/M. Check the same human-scale composition as approved Boots, actual HD party and adult dog, natural route to the relic, separate original full-detail transaction insert and matching small outcome, passage without interaction. 132 contexts / 26,531 checks PASS; offline visual sampled composites, native F6 review pending. 10/24 live, six staged (earlier rescue three still unaccepted), eight unstaged. Only explicitly approved V5 IDs may be added to the production allowlist. No save reset. [QA](qa/travel_relic_v5/README.md).

## Next player check · approved Borrowed Boots live

Player approved the human-scale animated Squire on 2026-11-28. Pull main, F5 normally resolve Borrowed Boots (repair/hobnails/pass); the exact 6.6s approved cinematic now runs after the choice, including actual party/Jack, outcome and caption, skip and single return to Table. F6 `scenes/dev/travel_camp_v5_preview.tscn`, X twice remains the visual reference. Godot 4.7.2 isolated 91 live camp contexts / 2,107 checks, 9 missing-plate and 9 missing-profile checks, zero failures. Native integrated F5 visual check pending. 10/24 live, three rescue candidates still staged, eleven unstaged. Resume only remaining approved-direction independent candidates; do not silently activate unaccepted rescue. No save reset. [QA](qa/travel_camp_v5/README.md).

## Next player check · human-scale Borrowed Boots wide scene

Player rejected the giant Squire. Pull main; F6 `scenes/dev/travel_camp_v5_preview.tscn`, X twice to Костёр без хозяина, R replay, arrows repair/hobnails/pass. New pulled-back castle courtyard and original seated cobbler/gear at the same local scale as the heroes: seated ~131px, standing customer ~150–155px; boots, bench and fire share the scale. All four work cels, glance and original outcome at 3.22 s retained. Verify proportions, pose registration, hero paths, Jack and gate exit at native F6. Isolated 122 / 20,151 checks, 58 live / 1,284, 12 missing-cel fallback; zero failures. Prior nine live V5 IDs unchanged; approve Boots before enabling. [QA](qa/travel_camp_v5/README.md).

## Next player check · animated cobbler in Borrowed Boots

Pull main, F6 `scenes/dev/travel_camp_v5_preview.tscn`, X twice to Костёр без хозяина, R replay. Squire pulls the strap, threads the buckle, glances toward travellers and presses the leather; compare repair, hobnails and passed with arrows. Check original detailed anatomy, no edge/duplicate image, stable boot/seat/background, original equipment result, accepted midground hero proportions and Jack. Headless tests: 122 / 19,975, live camp 58 / 1,284, missing-cel fallback 12 checks, no failures. Approve Boots before separately opting it into production; do not assume rescue or Boots acceptance. 9/24 live, 4 staged, 11 unstaged. No profile reset. [QA/provenance](qa/travel_camp_v5/README.md).

## Next player check · corrected Boots perspective, two accepted camps live

Player accepted Last Camp and Ash Rest (now normal Event→Travel→Table V5) but reported oversized/blurred Borrowed Boots at 2.5 s. Pull main; F6 `scenes/dev/travel_camp_v5_preview.tscn`, X twice from Last Camp to Костёр без хозяина. Test repair and hobnails with trio, J existing Ranger companion, then passing; ensure heroes stay on middle road plane, no excessive camera close-up, natural gestures, proportional equipment/background, adult dog, gate exit. Original paintings/cels retained; offline sampled Godot frames inspected, native Boots acceptance pending. New guard: at action beat projected stature ≤200px, soles ≤570y, camera zoom ≤1.05. F5 resolve Last Camp/Ash Rest, verify committed actual party/outcome, caption, Esc/Space skip and return once. Godot 4.7.2 isolated 122 preview contexts / 19,138 checks, 58 live / 1,284, missing-profile fallback 6, previous live 200 / 3,902, zero failures. 9/24 live, four staged including earlier three rescue IDs, eleven unstaged. Only activate approved IDs; no save reset. [QA](qa/travel_camp_v5/README.md).

## Next player check · source-detail Travel actors

Pull main then F6 `scenes/dev/travel_rescue_v5_preview.tscn` (Z/X location, arrows outcome, R replay); additionally check existing Forge/Merchant/Road F6 and QA Hub Travel locations or normal F5 resolved events. Compare armour, faces, cloth, both rear walk directions, Mage cast and Jack's consistent adult proportions in motion. All 24 event renderers now use the recovered 288px presentation cels at the existing logical geometry. No combat atlas, route, gameplay or save changes; native visual review still needed. Prior rescue V5 candidate remains staged until explicit approval, 7/24 V5 live. If artwork needs correction, change only named source-detail cels; `TravelActorVisuals.HD_ENABLED` (script `scripts/travel/travel_actor_visuals.gd`) or missing HD files falls back to originals. [QA and provenance](qa/travel_actor_hd/README.md).

## Next player check · revised ritual/prisoner/companion V5

Pull main, F6 `scenes/dev/travel_rescue_v5_preview.tscn`. Z/X Altar, Prisoner, Jack; arrows actual outcome; 1/2/3 party size; Q/E composition; R/Space repeat; P pause; H hide; M mute; J existing companion on Altar/Prisoner (Jack card uses outcome instead). Player rejected death-animation crouches and tiny Jack; both corrected. Inspect natural one-knee gestures, supported Mage rise, freed Knight rise, Ranger hand reach and dog rest→sit→stand→run; Jack should remain a normal adult dog relative to Ranger and painted shelter state, receding only by scene depth. Godot 4.7.2 isolated: 128 contexts / 20,861 checks / zero failures; offline frame review, no native framebuffer acceptance. License inventory 28/28, zero errors, 8 legacy warnings. Only after player accepts, production opt-in these three IDs with existing V5/V4 fallback, preserving prior seven. [QA and provenance](qa/travel_rescue_v5/README.md).

## Next player check · approved Road and Danger V5 live

Player accepted the three F6 scenes on 2026-11-27; all are now live (7/24 V5, 17 V4). Pull main; F5 resolve Bridge, Well or Purse and inspect the actual committed action/party/Jack, 6.6 s movie, Esc/Space skip and single return to Table; verify bridge footing, Mage rise/rim exit and purse wide→detail→departure. F6 `scenes/dev/travel_road_v5_preview.tscn` remains the approved visual reference. Isolated Godot 4.7.2: 112 road contexts / 2,077 checks and 9 missing-profile fallback checks, Forge 19 / 229 and Merchant 69 / 1,596, zero assertion failures. Native integrated F5 playback is still pending, and the prior Forge exit cleanup warnings remain. No profile reset. Next independent candidate batch: Black Altar, Chained Prisoner and Jack (ritual/recruit/companion staging), reuse exact original outcomes and approved visual language; scene-owned proportions, meaningful actions, no duplicated actor, preview before production opt-in. Preserve the seven already accepted scenes. [QA](qa/travel_road_v5/README.md).

## Next player check · approved Merchant V5 scenes live

Player approved the polished Candle Seller, Blood Ledger and Gravedigger Shop on 2026-11-27. Pull main; F5 in normal play, resolve each corresponding card (purchase/payment/refusal) and check the approved 6.6 s scene, actual buyer/party/Jack, changed or untouched props, Esc/Space skip and one return to Table. No profile reset. F6 `scenes/dev/travel_merchant_v5_preview.tscn` remains the approved reference; Z/X location, arrows outcome, 1/2/3 and Q/E party, R repeat, P pause, J companion. Isolated production routing 69 / 1,596 and Forge regression 19 / 229, fallback 9 + 2 checks PASS; native F5 review pending. Next choose coherent batches among remaining 20 V4 scenes; approve before enabling. [QA](qa/travel_merchant_v5/README.md).

## Cross-cutting License Compliance 1.0

For all future Misdeal imports follow [License Policy](LICENSE_POLICY.md). Run `python scripts/dev/check_licenses.py --inventory` after changed assets/addons/shaders/media and before committing. Registry is initialized from existing evidence; `--release` intentionally fails while the legacy rights audit and actual engine/export evidence are incomplete. Do not publish a player build until release preflight passes. No gameplay/visual changes; resume the previously active Travel V5 local review below.

## Cinematic Travel V5 · approved forge live, next batch

Player approved the HD Curse Forge scene. Pull main, play F5 and resolve «Проклятая кузня»: purchase/refuse, existing narration, intact 6.6 s movie, skip Esc/Space, return to Table once. The dedicated F6 `scenes/dev/travel_forge_v5_preview.tscn` remains the accepted reference; the old Travel Batch02 QA entry still shows V4 rollback. Production routing tests PASS (19 valid contexts / 229 checks, missing-atlas fallback 2/2); native integrated F5 playback not captured here. At Forge activation other 23 retained V4; after the approved merchant batch, 20 retain V4. Next step: choose coherent batches, stage logical routes and scale, use native painted NPC detail and existing hero identity, retain real outcomes and fallback. No save reset. [Contract/QA](qa/travel_forge_v5/README.md).

## Travel Staging V4 · next local check

Player accepted the full V3 rollout and asked to improve unit routes and relative scale. V4 is implemented across all 24 event locations. Pull main, F6 `scenes/dev/qa_hub.tscn` → TRAVEL → `banner_seamstress`, `rattling_bridge`, `curse_forge`, `debtor_bones`, `black_altar`, `chained_prisoner`. Check party sizes 1/2/3, outcome arrows and R replay: feet inside the actual road, proportional near/far stature, clean rescue exit and no floating ground dust. Check real Ranger + Jack and normal Event→Travel→Table / skip in F5. No profile reset. Offline staging review and 39 targeted tests PASS; native shader/occlusion/stride feel still need player review. If necessary refine the affected scene's values in `resources/travel/staging_v4.json` or the two legacy curve resources. [QA and measured examples](qa/travel_staging_v4/README.md).

## Cinematic Travel V3 (superseded by V4 staging)

Player accepted the full 24-location rollout on 2026-11-27. See V4 above for current QA; V3 motion and effects remain the baseline. [Rollout](CINEMATIC_TRAVEL_V3_PILOT.md).

## Archive — Achievements UI V3 · next native acceptance

Pull main and F5 → Archive → Challenges. Overview: original four preview seals between three styles and five oaths, live clickable “Все достижения x/24”, overview x/32. Open collection: twelve niches per page, 1/2 and 2/2, 16 px labels (two lines), full title/condition and real unlock state; use arrows or PageUp/PageDown. Esc/“К испытаниям” returns to overview with former selection, second Esc returns to caller. Switch tabs and re-enter; verify Archive from both Main Menu and Table, preserving the active deal. No profile reset needed. Targeted Godot tests cover every ID, deferred label sizing, actual conditions, read-only profile, focus and navigation. Native Windows screenshot still needed; [QA](qa/achievement_system_v2/README.md#achievements-ui-v3). Do not reopen accepted archive art or achievement rules.

## Achievement System V2 · next native acceptance

Pull main, F5. Existing Archive profiles migrate by proven facts without old-achievement toasts; no reset needed. The achievement cabinet now uses the V3 overview + dedicated 12-seal collection described above; separate achievement and aggregate totals. New achievements from ordinary confirmed choices, collection or combat should show a short non-interactive bronze notice only once. At RunEnd inspect the top-left scrollable list of achievements first earned in that run (not earlier ones). Godot 4.7.2: 24/24 targeted tests, 518 assertions, including schema 1 migration, failed write/retry, all 24 predicates and pagination, RunEnd and old save contract. Native rendering/player acceptance not yet verified. [QA](qa/achievement_system_v2/README.md). Do not reset the player's profile just to test notices.

## Wizard Archive Visual V3 · next native acceptance

All four archive tabs use the player-approved V3 presentation. Pull main, F5 and open «АРХИВ ВОЛШЕБНИКА»; switch through Relics, Bestiary, Chronicle and Challenges. Check the subdued cabinet, dark detail plaque, legible actual copy, focused/selected states and Esc; from Table, Archive must return to the same deal. No new run or reset needed. Godot 4.7.2 headless: 8/8 targeted tests, 153 assertions. Native framebuffer not captured locally; visual acceptance remains open. [Concept and QA](qa/wizard_archive_v3/README.md).

## HUD Visual V2 · next native acceptance

Both localized header concepts were player-approved and are implemented. Pull main and F5: inspect Table's five live counters, Wizard dialogue and old baked contours; choose a fight and inspect encounter/guidance, progress, real modifier rows and their full hover tooltip. Check a conditional state or second wave if encountered naturally; no special run is required. The approved cards, artwork, D300 banner/medallion, arena and bottom V4 planner are unchanged. Godot 4.7.2: 13/13 targeted tests, 344 assertions; D289/D291 headless smoke PASS. Native framebuffer not captured locally; player acceptance remains open. [QA and references](qa/hud_visual_v2/README.md). Then continue any remaining concrete visual gates and Act I control run.

## Combat Intro Visual V1 · next native acceptance

Battle Result V2 is player-accepted on 2026-11-27. The next local check is the newly restyled short «СХВАТКА» / «ВОЛНА II» banner: start a fight and, if available, a second wave. It should share the menu/result's bronze frame, show the actual encounter and disappear before live orders. The original delay, scrim, Warden intro and combat are unchanged. Godot 4.7.2: 9/9 targeted tests (244 assertions); native capture is wired into existing planning CI, not run locally. [QA](qa/combat_hud_v1/README.md#combat-intro-visual-v1). After visual acceptance, avoid repainting approved systems; move to remaining concrete visual gates and the continuous Act I control run.

## Battle Result Visual V2 · accepted in production

The player confirmed the integrated result is OK and implemented on 2026-11-27. Preserve it. Optional regression route, not an outstanding acceptance task: F5: win a planned battle, open/close «РАЗБОР ПРИКАЗОВ», claim the reward; on a disposable run lose, inspect the actual Last Deal price, accept or refuse; a second defeat must present the final result and route to the separately approved RunEnd. Classic must omit the report. Keep real encounter/payout/cost text and all original rules. Targeted Godot 4.7.2: 25/25 tests, 469 assertions. Native screenshots are now wired into the existing gameplay-core release CI, not yet captured locally (headless stalls on renderer-dependent scene swaps). [QA and reference](qa/battle_result_v2/README.md). Continue outstanding native acceptance gates below and the Act I control run.

## System Dialog V1 · native acceptance

User approved the Main Menu V2 visual family for system dialogs. Both production confirmations are implemented. Player screenshot exposed escaped text due to zero-width automatic wrapping; fixed and verified with deferred-layout checks (17/17, 349 assertions). Player's subsequent native New Game screenshot confirms the text-layout repair. The remaining visible rectangular button corner matte and duplicate focus rim were addressed by dialog-only alpha derivatives and the matching bevel focus highlight. An isolated Godot 4.7.2 component test passed 49 checks with actual production script and textures; full project GUT and native framebuffer were not rerun for this cosmetic change. Recheck the clean corners and focus in both real dialogs; player visual acceptance remains pending. F5 with an existing save or Memory Glass → New Game → cancel; in-run Esc → «В главное меню» → cancel/Esc → pause → Esc → gameplay. Check both distinct new-run choices using a disposable profile only. Do not change the Archive, backups or restart rules. [QA and reference](qa/system_dialog_v1/README.md). Continue the outstanding native acceptance gates below and the Act I control run; no need to redesign approved screens without feedback.

## Camp Rest Black & Gold · native acceptance

Both rest stops (IV and XII) now use Cursed Deck V3; the old environment and illustrations remain unchanged, training selector and restrictions remain live. Godot 4.7.2: 29/29 targeted tests (572 assertions), including real panel selection, checkpoint save and duplicate guard. Native capture of both stops is included in card CI. Player check: F5 resolve IV/XII, switch trainee, inspect unavailable rite, choose once and return to Table. The separate merchant cabinet is unchanged. [QA](qa/camp_rest_v2/README.md#black--gold-v3).

## Cursed Deck V3 · Black & Gold — current visual acceptance gate

The player approved the dark-face colorway after reporting low contrast in V2 runtime. V3 is implemented in the unified card skin: dark matte face, pale gold titles/actions, ivory descriptions, brighter semantic colors, fitted Table text, revealed Fate titles. V2 backs/unknowns, actual art and all gameplay remain unchanged. Godot 4.7.2 headless: 26/26 tests (2605 assertions) and D315/D316/D274 smoke PASS; local native capture blocked by X11 socket permissions. [QA and concept](qa/cursed_deck_v3/README.md).

Next: F5 Table, R spread (including revealed/held/discard), RMB/F inspection, one 2–4-option event with unavailable state, development and reward. Confirm legibility; then resume the outstanding Combat Report visual check and Act I control run. Do not reopen previously accepted artwork or cinematic surfaces without concrete feedback.

## Cursed Deck V2 · historical baseline, front superseded by V3

The player rejected the gold-edged V1 runtime appearance as visually mediocre and approved the replacement [Cursed Deck V2 board](../assets/source_archive/cursed_deck_v2/approved_reference.webp) on 2026-11-26. The shared native skin now renders weathered gray-beige physical paper with thin printed ink borders; original illustrations and localized live text remain separate. The matching dark moon-seal back and unmarked unknown texture replace the old live backs. Cards use quiet ink-action rules and subdued hover/keyboard-focus/selected outlines instead of heavy buttons. Table, inspection, known/unknown live Fate cards, 24 event routes, normal/bonus development, elite trophies and death wager use the same family. The original printed generic future slots and sealed XIII remain in the established Fate background; empty discard uses the neutral back to cover the painted example in the live layer, hidden art wells are no longer visible, and small titles can use two lines. Merchant cabinet and Wizard Wager retain approved non-card surfaces. Existing hit areas, artwork, data, gameplay and confirmation semantics are unchanged. Godot 4.7.2: 25/25 targeted tests, 2061 assertions; D315/D316/D274 headless PASS. Native framebuffer/player acceptance pending. [QA](qa/cursed_deck_v2/README.md). Combat Report V1 visual acceptance remains separate.

V2 runtime readability was subsequently rejected by the player; the V3 acceptance gate above supersedes this historical gate.

## Combat Report Visual V1 · player visual acceptance pending

Concept approved on 2026-11-26 and implemented in the production campaign. Godot 4.7.2 targeted tests 19/19 (208 assertions). Open F5 → planned battle → result → «РАЗБОР ПРИКАЗОВ»; inspect actual hero rows, scroll down for later events, close by button/Esc, return to the unchanged outcome. Test a victory and defeat if convenient; no need to repeat previously accepted UI. Native frame capture is integrated into the existing CI planning runner (`campaign_combat_report_v1.png` and `_scrolled.png`); local workspace could not establish an X11 display, so do not label visual rendering or human acceptance passed until verified. Next concept after acceptance: Fate Spread, then auxiliary dialogs. [Reference and QA](qa/combat_report_v1/README.md).

## Interface Polish 2.0 · three packages accepted in production

Merged Pause Menu Visual V1 [#159](https://github.com/zampolit73/Misdeal/pull/159), Card Inspection Visual V1 [#160](https://github.com/zampolit73/Misdeal/pull/160) and Combat HUD Visual V1 [#161](https://github.com/zampolit73/Misdeal/pull/161) into main. Combined Godot 4.7.2 headless regression: 32/32 tests, 483 assertions, plus D274/D316 smoke. The reader layout test accepts insignificant subpixel anchor precision; runtime code unchanged by the integration follow-up.

On 2026-11-26 the player explicitly confirmed all three packages were integrated and accepted in local Godot. Release CI for #161 completed successfully (run 45836358193). Preserve the approved surfaces. The regression route remains:
1. F5 → Table → Escape: pause, resume, safe checkpoint save/load and disabled save in live combat. [QA](qa/pause_menu_v1/README.md).
2. Right-click both Table card and development upgrade: full parchment copy, notes when real, scrolling, close/return focus. [QA](qa/card_inspection_v1/README.md).
3. Start a planned fight, inspect the compact active-order HUD, countdown, stage transition and dead-row removal; verify wave break, Classic and result. [QA](qa/combat_hud_v1/README.md).

Combat Report Visual V1 concept was subsequently approved and implemented; see the current handoff above. Preserve all previously accepted art and mechanics.

## Wizard Wager Visual V1 · approved in main

PR #158 is merged, and the player confirmed acceptance on 2026-11-26. Preserve the approved optional contract and original mechanics; no further redesign is pending. In the full Act I control run, exercise the wager after II/III or VII when eligible. This is not the post-battle Death Wager reward. [Reference and validation](../assets/source_archive/wizard_wager_v1/README.md).

## Final Visual Audit 1.0 · следующий шаг

Аудит завершён на `d4b94d2b`; пакет четырёх P1 и P2-06/07 слит через PR #157. Следующий шаг: нативная приёмка остальных исправлений, решение по P2-05 (Last Camp) и непрерывный контрольный F5-забег до XIII перед передачей издательской сборки. [Передача в новый чат и критерии приёмки](FINAL_VISUAL_AUDIT_1_0_HANDOFF.md).

## Camp Rest Visual V2

Resolve card IV or XII and return to Table. Tab and Enter navigate and choose, and the training selector changes only the hero and preview. Hover a choice for its full effect. The action still saves through CampStop before returning to the same Table. [Native captures and checks](qa/camp_rest_v2/README.md)

## Intro Visual V2

Use F5 → «Новая игра» to watch the six frames. Click, Space and Enter advance. Skip or Esc opens the existing hero selection. [Native QA](qa/intro_v2/README.md)

## Hero Selection Visual V2

Start through F5 → New Game, or use QA Hub → «Игра» → «Выбор героя». Check a clean Archive and an unlocked profile with the combined style and oath copy. [Native QA](qa/hero_selection_v2/README.md)

## Main Menu Visual V2

Press F5 to inspect Main Menu Visual V2. Compare Continue with an empty and valid slot, and use the existing New Game dialog to verify reset choices. [Native QA](qa/main_menu_v2/README.md)

## Merchant Visual V2

To review the merchant, reach the stop after VIII. Use Enter on a price tag, then use the return button to continue the deal. [Native QA and source art](qa/merchant_v2/README.md)

## Event Choice Visual V3.2 · complete

PR #146 is merged into main and the player accepted the production rollout on 2026-11-25. Preserve the approved muted palette, layout, illustration and choice semantics across all 24 events. For future regression checks use QA Hub under «События». «Знамя на бинты» has three choices, «Лавка могильщика» has four and shows locked offers at zero gold, and «Шепчущий колодец» verifies the dedicated scene. All use the approved V3.1 palette through the shared presentation.

## Table Interface V5.1 · complete

PR #144 is merged and the player accepted the production result. Preserve the approved table, restrained palette, navigation, and same-deal Archive return. [Native evidence](qa/table_interface_v51/README.md)

## Run End Visual V2 · complete

PR #147 is merged into main and the player approved the production result on 2026-11-25. Preserve both result plates and existing run/save flow. For regression checks: In QA Hub, open «Интерфейс» and select «Конец забега — победа» or «Конец забега — поражение». Verify the actual scroll areas, relic tooltips and «Новый забег». [Native frames and QA](qa/run_end_visual_v2/README.md)

## Reward Cinematics 1.0 · Normal Loot complete

PR #148 is merged into main and the player approved the production result. Preserve the supplied plate, live gold amount, debt state, single claim and existing route. For regression checks, open «Награда — настоящая обычная добыча» under «Интерфейс» in QA Hub. [Native evidence](qa/reward_loot_v1/README.md)

## Reward Cinematics 1.0 · Elite Artifact complete

PR #149 is merged into main and the player approved the result. Preserve the supplied plate, actual relic art and confirm/claim behavior. For regression checks, review the production Reward scene after a Crypt Guard victory, including any due major upgrade. Use the original option order and economics. [Native evidence](qa/reward_elite_v1/README.md)

## Reward Cinematics 1.0 · Hero Development complete

PR #150 is merged into main and the player approved the result. Preserve live offers, signed modifiers and direct claim. For regression checks, review the real development reward in QA Hub under «Интерфейс». [Native evidence](qa/reward_development_v1/README.md)

## Reward Cinematics 1.0 · Death Wager V1.2

Win the Death Wager encounter and continue to rewards. Check the pending relic, the 60 gold choice and the transition to bonus development. Use ← / → and Enter to choose, or F / right click for the full description. The active debt survives the choice. [Native QA](qa/reward_death_wager_v12/README.md)

## Ossuary Gate · visual audit

Current Godot 4.7.2 frames on `d4b94d2b` show low haze around the rear portal during preparation and at combat start. The start frame also records an overlapping bellkeeper label. [Audit evidence and follow-up](FINAL_VISUAL_AUDIT_1_0_HANDOFF.md).

## Living Arenas V4.1

Use **ЖИВЫЕ АРЕНЫ** in the F6 QA Hub and watch the preparation field for several seconds. Check the altar, furnace and rear portal first, then start a fight and watch Iron Wall wave II or the Court victory. [Native sequences](LIVING_ARENAS_V4_1.md)

## Living Arenas V4 Lite

Open **ЖИВЫЕ АРЕНЫ** in the F6 QA Hub and start the listed battles. Watch Iron Wall when wave II starts and the Court when victory opens. [Reaction cues and native frames](LIVING_ARENAS_V4_LITE.md)

## Event Choice Visual V2

Run `scenes/dev/qa_hub.tscn` with F6. Under **СОБЫТИЯ**, open «Кости должника», then compare «Шепчущий колодец» with 24 and 25 gold. Check arrow-key focus, Enter, the choice result and the return through Travel. [Approved reference and native captures](qa/event_choice_visual_v2/README.md)

## Bone Warden XIII · throne intro

Use F5 and open card XIII after resolving XII and the last preparation stop. For a quick repeat, run `scenes/dev/living_warden.tscn` with F6. The restored Last Deal goes directly to the defeat screen. Accepting the deal starts a fresh attempt and replays the intro. [Verification and assets](WARDEN_INTRO.md)

## Gameplay 2.0 · Package C

`wizard_archive.gd` stores collections and terminal results independently of the run slot and stained glass. `run_charter.gd` defines difficulty and style rules. `gameplay_meta_capture.gd` checks real Phase II, win and loss, profile restore and a new run with unlocked settings. Next balance work should compare human routes with different builds and party sizes, especially Last Bell and XIII. [Gameplay 2.0](GAMEPLAY_2_0.md)

## Gameplay 2.0 · Package B

Nine additional ArtifactData resources bring the catalog to 13. `BattleUnit` applies bounded combat reactions, and Battle handles intermission healing and Wizard payout. `run_build_feedback.gd` reads the same effective stats as Battle. `scripts/dev/gameplay_builds_capture.gd` exercises purchase feedback, the dossier and a marked victory. [Rules and captures](GAMEPLAY_2_0.md#package-b--builds--rewards)

## Gameplay 2.0 · Package A

RunState holds persistent HP and a single pending stop. Victory heals each hero by 25% of maximum HP before the reward checkpoint. `run_camp_stops.gd` owns camp healing, eligible offers and purchases. Battle and the dossier share effective hero stats. Continue restores the paid Last Deal or the victory reward when present. Use `scripts/dev/gameplay_core_smoke.gd` with Godot 4.7.2 to cover the native route. [Rules, save migration and balance questions](GAMEPLAY_2_0.md)

## Combat Audio V2

In QA Hub compare the open graveyard, a crypt and an enclosed arena. The Warden has separate cues for combat start, attacks, phase two and defeat. [Sources](audio/THIRD_PARTY_AUDIO_LICENSES.md#combat-audio-v2)

## Act I sound cues

F5 checks use Table → Event → Travel and a regular fight. The original Oak deal and D368 attack palette still anchor the mix. [New sample sources](audio/THIRD_PARTY_AUDIO_LICENSES.md)

## Event Choice UI VNext

Use the existing event handlers for consequences and pass live prices and restrictions to the shared presentation. In QA Hub, check Whispering Well at 24 and 25 gold. In F5, play from the event through Cinematic Travel back to Table. [Implementation and native gallery](EVENT_CHOICE_UI_VNEXT.md)

## D420 V2

From `main`, launch with F5 and enter an ordinary combat encounter to see the new animations. For side-by-side review, open `scenes/dev/enemy_visual_review.tscn` with F6 or choose the enemy review under АНИМАЦИИ in QA Hub. The two Battle buttons compare the same encounter with the same seed. [Review and evidence](ENEMY_VISUAL_POLISH_V2_REVIEW.md)

## Living Arenas V3

Use F6 on `scenes/dev/qa_hub.tscn`, then **ЖИВЫЕ АРЕНЫ**. The tab exposes all 17 profiles with party selection, original/live comparison, pause and repeat. Use F5 and choose a combat card to review the same renderer in the campaign. The Iron Wall wave-II reaction and Warden enrage require their actual battle events. [Coverage, native evidence and reproduction](LIVING_ARENAS_V3.md)

## Living Arenas V2

From `main` after PR #124, use the ЖИВЫЕ АРЕНЫ tab in QA Hub or open the three direct F6 scenes. Compare the animated background in preparation and combat. Warden has a presentation-only phase switch during preparation and uses the real enrage trigger in combat. [Preview, evidence and reproduction](LIVING_ARENAS_V2.md)

## Act 1 gameplay audit — planned, not played (2026-11-19)

Live `main` and prior game-balance diagnostics were reviewed. Start the gameplay milestone using [`ACT1_GAMEPLAY_AUDIT_2026-11-19.md`](ACT1_GAMEPLAY_AUDIT_2026-11-19.md): three authentic F5 routes by protagonist, F6 matched tactical comparisons (Last Bell, Ossuary, waves, Court, boss), event interest, pacing, conditional XIII phase and Last Deal. **No manual campaign playtest or post-V4 rebalancing has been performed; do not state otherwise.** Preserve all 24 player-approved Travel scenes and the campaign V4 planner. Follow priority P0→P1→P2, ground fixes in evidence and secure user authorization before altering balance/art.

## Next-chat handoff — user-approved Act 1 Travel (2026-11-19)

The player finished reviewing the full Cinematic Travel set and explicitly confirmed: "там все ок. меня устроило". All **24/24 unique Act 1 event Travel scenes** (7 earlier + 7 Batch 02 + 10 Batch 03) are artistically accepted. Do not reopen approved art/scale or commission the same locations again without new concrete feedback. This is user feedback on visuals, not a claim of a complete manual campaign playthrough.

Combat Planning 1.0 and approved gothic Visual V4 are live in `main` via PR #117; the 10-scene Batch 03 package is live via PR #119. **Next recommended task**: full Act 1 gameplay playtest and balance/UX audit (12 Fate resolutions + Bone Warden XIII), not more Travel illustration. Read [complete next-chat handoff](NEXT_CHAT_HANDOFF_2026-11-19.md), [project state](PROJECT_STATE.md), [Travel review](TRAVEL_BATCH03_REVIEW.md) and [combat rollout](COMBAT_PLANNING_ROLLOUT.md). No new gameplay code was requested or changed in this handoff.


## Cinematic Travel Batch 03 on main

[PR #119](https://github.com/zampolit73/Misdeal/pull/119) shipped all ten locations and 72 resolved event outcomes at `084c09a`. From `main`, start the campaign with F5 or open `scenes/dev/qa_hub.tscn` with F6 and select **Travel → Batch 03 — 72 исхода**. [Runtime contract, visual evidence and QA controls](TRAVEL_BATCH03_REVIEW.md)

## Combat Planning 1.0 on main

PR #117 shipped the approved V4 planner in the shared campaign Battle. `battle_plan_campaign.gd` attaches it by default. The isolated F6 pilot explicitly opts out and remains available for comparison. [Rollout contract and release evidence](COMBAT_PLANNING_ROLLOUT.md)

From `main`, pull with `git pull --ff-only origin main` and start Godot with F5. Use «Новая игра» or «Продолжить», then choose a combat card. Move a hero, edit an order and start the fight. «Классика» restores the original orders before combat, and «Боевой план» reopens V4. In low deployment areas like Court of the Mute, «Открыть боевой план» opens the board and «Поле боя» returns to the floor. [Native captures](qa/combat-planning-release/README.md)

# Misdeal — current handoff

## Released and approved

The user approved the final crown route and authorized production. PR #114 and #115 are merged into `main`; runtime commit `c1bba4007198e1bac14fb9e4ae20f9d65ef1181c`, [green full RELEASE CI](https://github.com/zampolit73/Misdeal/actions/runs/44058109794). The seven Batch02 locations /31 outcomes, final crown artwork/staging and QA Hub are production. Old pending-art/approval/no-auto-merge notes for this delivery are superseded and archived.

## Local review

Primary project: `C:/Users/irlix/GodotProjects/Misdeal`. Stop an old running preview before starting again.

- F5 starts the real game.
- Open `scenes/dev/qa_hub.tscn`, F6 for the unified navigator. Search by title/Card ID; select party/gold and launch. F9 replay, F10 hub, F11 clean capture.
- Travel → «Пустое место последнего властителя»: ←/→ cycles wear/break/melt/leave; approved small props and up-right garden route apply to every outcome.
- General Batch02 F6: `scenes/dev/travel_batch02_playtest.tscn`,31 actions,1/2/3 party,P pause,R replay. Real choices continue through Event→Travel→Table.

## Safeguards

QA run and Memory Glass services are isolated under `user://qa_hub/`; normal player progress is preserved. Existing D412 frames, old Travel, Wizard/table, combat, balance and saves stay locked. Local `project.godot`, imports and player-authored files must not be reset/cleaned. Protected files were backed up and hash-checked before the production checkout update; the local worktree intentionally retains player settings.

## Validation and next task

Godot4.7.2 local GUT301/301 (77,821 assertions), selector18/18, original279 asset hashes and revised crown hashes. Full RELEASE verifies native QA hub startup/return, actual31 new /11 Pilot routes, party subsets, effects once, skip/pause/finish, save/load, UI/memory/combat/animations and Living Arenas. Native crown solo/trio route checks verify increasing X/decreasing Y, perspective and soles. Existing shutdown/type warnings are documented, not suppressed.

No unfulfilled task remains in this approved delivery. Continue with concrete user feedback; do not reopen accepted art, scales or routes without a new request. Old session notes remain in [the release archive](archive/2026-11-17-production-release/HANDOFF.md); [QA instructions](QA_HUB.md), [Travel contract](TRAVEL_BATCH02_V2.md), [evidence](qa/crown_small_props/README.md).
