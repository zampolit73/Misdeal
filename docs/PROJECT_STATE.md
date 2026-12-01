## Акт II · Travel II — торговый пакет в полной F6

По команде «продолжай» исправленные №23/25/26 (8 исходов) подключены к `scenes/dev/act2_southern_road_deck.tscn` после единственного успешного resolve. Сохранены точные исходные plate/cels, измеренный масштаб, передний план, реальный состав и независимый F6. 12 кинематографических локаций / 30 исходов. Godot 4.7.2: **504/504** (24 сочетания и gates), Batch 2 434/434, Batch 3 349/349, полный маршрут **3157/3157**, XIII — прежние 20.125 HP следопыта. Нативный визуальный отзыв о скорректированном масштабе остаётся открытым; команда разрешает подключение, но не подтверждает плейтест. Act I, кампания, механика, арты, баланс и сейвы неизменны. [QA](qa/act2_travel_batch4/README.md).

## Акт II · Travel II — торговый пакет Batch 4

Отдельный F6 `scenes/dev/act2_travel_batch4.tscn`: №23 «Долговая доска», №25 «Подрядчик с клеймом», №26 «Соль за муку», восемь действительных исходов, три новых plate 1280×720 и 16 прозрачных NPC/props по точным принятым лицам. Прежние кошель и кузнечное железо переиспользованы, supplies разрешается только после настоящего выбора #9; gear выдаёт реальный shieldbond. После отзыва игрока о карликовом масштабе: высота взрослых пересчитана относительно стола, колеса телеги и прилавка с учётом глубины; передние слои телеги/прилавка берут точные пиксели исходных plate, торговец за прилавком, переставлены опоры, пути, дистанции и предметы. Godot 4.7.2: **16597/16597** (56 сочетаний, 18 срезов, scale/depth и gates), Batch 2 7588/7588, Batch 3 8206/8206. 40 актуальных статических CPU-композиций по runtime; [обзор](qa/act2_travel_batch4/scale_review.jpg). Нативная повторная визуальная проверка открыта. На этапе коррекции полная F6-колода не менялась (подключение — выше); Act I, кампания, механика и сейвы неизменны. [QA](qa/act2_travel_batch4/README.md).

## Акт II · Travel II — лесной пакет в полной F6

После «продолжай. все ок» точные №16/20/21 (7 исходов) подключены к полной F6 `scenes/dev/act2_southern_road_deck.tscn`. Общий presentation-only плеер получает уже разрешённый outcome, настоящий состав и сообщение, не изменяет состояние, завершает ровно один раз по кнопке или времени. Godot 4.7.2: 349/349 сквозных проверок (21 сочетание и gate), Batch 2 434/434, полный маршрут 3157/3157, XIII — прежние 20.125 HP следопыта. Девять кинематографических локаций и 22 исхода; принятый лесной арт и независимый F6 не изменены. Команда — согласие на подключение, не независимо подтверждённый нативный тест. Act I, механика, кампания и сейвы не изменены. [QA](qa/act2_travel_batch3/README.md).

## Акт II · Travel II — лесной пакет Batch 3

Лесные №16 «Лесная доля», №20 «Охотничий навес», №21 «Костёр без знамён»: три оригинальных 1280×720 фона по точным принятым картам и 18 прозрачных NPC/props целых силуэтов, отдельные семь исходов. Реальная раздача мешка/выкуп, платный отдых с ранее утверждёнными living kneel/rise (не death), семья под навесом, передача припасов/найм/отказ. Godot 4.7.2 headless **8206/8206** (49 сочетаний исхода и состава, 14 срезов), Batch 2 регрессия 7588/7588, 42 статические runtime-композиции, лицензии 433/433, 0 ошибок, 8 старых release warnings. F6 `scenes/dev/act2_travel_batch3.tscn`; Z/X, ←/→, 1/2/3, Q/E, P/R/H. Подключение к полной колоде ещё не выполнено; Act I, кампании, бои, сейвы, баланс и принятые карты не изменены. Native визуальный отзыв открыт. [QA и исходники](qa/act2_travel_batch3/README.md).

## Акт II · Travel II — второй пакет подключён к полной F6-колоде

По команде игрока «продолжай» точные №10/11/14 (9 исходов) подключены в `scenes/dev/act2_southern_road_deck.tscn` только после успешного resolve; независимый F6 motion сохранён. Адаптер получает реальный outcome, текущий состав и текст результата, автоматически завершает 9.6-секундную сцену либо позволяет нажать «ДАЛЬШЕ»; при недоступных слоях не блокирует продолжение. Godot 4.7.2 headless: 434/434 (27 сквозных сочетаний, оба способа выхода, реальные HP/золото/флаги и предыдущий выбор железа), полный маршрут 3157/3157, Гарт побеждён с прежними 20.125 HP следопыта. Нативный визуальный отзыв открыт. Шесть кинематографических локаций и 15 исходов (Batch 1+2) в полной F6-колоде. Не изменены арты, баланс, составы, Act I, кампания и сейвы. [QA](qa/act2_travel_batch2/MOTION.md).

## Акт II · Travel II — второй графический пакет готов к F6

№10 «Чужая койка», №11 «Жернов в тишине», №14 «Рыбачья коптильня»: три оригинальные 1280×720 подложки по точным принятым картам, прозрачные NPC/props, отдельные лодка/передний борт и два кадра гребца. Девять реальных исходов и семь составов, стопы и разворот по направлению, действие не закрывается отрядом. Godot 4.7.2 headless **7588/7588**, 63 сочетания, 14 срезов; 72 статические композиции собраны по runtime-геометрии, исправлена привязка гребца. Native GPU/плавность/контакт остаются на приёмку; окно не удалось открыть в среде. F6 `scenes/dev/act2_travel_batch2_motion.tscn`: Z/X, ←/→, 1/2/3, Q/E, P/R/H. Полная F6-колода, Act I, кампании, исходы и сейвы не изменены. [Источник, проверки и композиции](qa/act2_travel_batch2/MOTION.md).

## Акт II · Travel II — раскадровка второго пакета

Подготовлена изолированная раскадровка №10/11/14 (9 настоящих исходов, 27 плановых кадров), точный утверждённый арт, camera-only F6 `scenes/dev/act2_travel_batch2.tscn`. Реальный resolve в памяти; условная ветка restore_iron использует предыдущий выбор кузнеца. Это не финальная анимация: чистые plate, NPC/props, контакт и нативная проверка ещё не выполнены. Godot в текущей среде отсутствует; smoke добавлен, не запущен. Полная колода и первый пакет неизменны. [План и QA](qa/act2_travel_batch2/README.md).

## Акт II · Cinematic Travel II — исправление направления и композиции

По нативному отзыву игрока от 1 декабря: исходные HD Knight/Ranger/Mage idle/walk смотрят вправо (проверены точные атласы), ошибка была в принудительном flip_h при движении вправо и остановке всего отряда поверх действия. Пакет №1/7/9 теперь подходит по открытой стороне локации, ждёт вне зоны NPC/props с раздельными силуэтами, смотрит на NPC и разворачивается на выходе. Колесо, кошель, мешок, пряжка и железо корректно отделены от перекрывающих слоёв; арты и авторские размеры не изменены. 5960/5960 headless: 42 сочетания, 13 срезов по времени, фактические alpha-bounds, направление и шесть сквозных выходов. Проверены композиции на 30 статических срезах по runtime-координатам (не нативный рендер). F6 `scenes/dev/act2_travel_batch1.tscn`; повторная нативная приёмка открыта. [QA](qa/act2_travel_batch1/README.md).

## Акт II · Cinematic Travel II — первый пакет (кандидат)

Три картины №1 «Колеи на юг», №7 «Посевной мешок», №9 «Подкова на двери», шесть настоящих исходов: отдельные чистые сцены и оригинальные NPC/предметы, HD герои ранее утверждённые, перспективный масштаб, привязка стоп, локальный свет и движение предметов. F6 `scenes/dev/act2_travel_batch1.tscn` (Z/X, стрелки, 1/2/3, Q/E, P, R, H); подключено только в изолированную полную F6-колоду после единственного resolve. 1544/1544 headless, 42 комбинации и шесть реальных выходов из карты. Нативная приёмка открыта. Арты 46 карт, 22 арены, 11 типов врагов, Гарт, экономика, Act I/F5 и сохранения не изменены. [QA и исходники](qa/act2_travel_batch1/README.md).

## Акт II · 11 боевых типов, 14/21 обычных боёв со специальными ролями

Игрок «давай расширим и разнообразим»: копейщик p (длинный ближний удар, держит дистанцию) и головорез d (целится в Ranger/Mage, перехватывается рыцарем в 100 px, соло — штатная цель) добавлены с двумя оригинальными 25-кадровыми атласами. Семь точных составов №4 cp, №8 ds, №15 p/c, №31 ks, №33 sm, №38 cb, №43 cd; перед боем подсказки, у №33 текст отражает лекаря. Не менять цели и время №8/31, обе расстановки №38, волну №15, 46 лиц, 22 арены, Гарта, другие составы, награды, Act I, кампанию и сейвы. F6 `scenes/dev/act2_enemy_diversity.tscn` — 7 боёв, обе расстановки и 50 кадров; обычная F6-колода использует те же данные. Godot 4.7.2: **258/258**, 11 побед (8 трио, 2 соло, 1 дуо), предыдущие роли 196/196 + 320/320, полный маршрут 3157/3157 с прежним результатом XIII (20.125 HP у Ranger), inventory 338/338/0 ошибок, 8 прежних предупреждений. Нативный плейтест и баланс открыты. Далее Travel II (не расширять противников дальше без отзыва о фактической сложности). [QA и происхождение](qa/act2_enemy_diversity/README.md).

## Акт II · 4 новые живые роли подключены в полную F6-колоду

Команда игрока «продолжай» — согласие на перенос готового точного пакета, не подтверждение нативного плейтеста. №3 — рубака (k), №18 — ловчий (t), №35 II — поджигатель (f), №44 I индекс 1 — знаменосец (b). Все четыре прежних UnitData и атласа; силок/усиление и подсказки перенесены в `scripts/dev/act2_deck_battle.gd`, отдельный F6 review наследует тот же адаптер. В каталоге изменены только четыре токена, №31, 46 принятых лиц, 22 арены, Гарт, волны, награды, цели, Act I, кампания и сохранения неизменны. Godot 4.7.2 headless: 320/320 (4 победы, контролируемый вход в силок/группировка для splash, естественная аура), 196/196 (дозорный и лекарь), 3156/3156 (полный маршрут 713, Гарт побеждён, следопыт 20.125 HP). Нативная визуальная оценка и баланс открыты. Следующий этап — Travel II: инвентаризация существующих речных сцен, затем отдельный F6-пакет переходов с точными принятыми артами как референсом, реальным составом группы и исходами. [QA](qa/act2_enemy_roles_batch2/README.md).

## Акт II · дозорный и полевой лекарь подключены в полную F6-колоду

Команда игрока «продолжай с последней точки» применена как согласие на перенос прежнего точного пакета. №17 и №39: дозорный вместо целевого арбалетчика, исходный 8-секундный перехват; №24: полевой лекарь вместо второго щитоносца, 18 HP раненым союзникам в радиусе 205 px каждые 3 с, приоритет «Охота». Каталог `resources/act2/southern_road_deck.json` использует токены a (scout) и m (medic), обе F6-сцены используют один адаптер и прежние UnitData/атласы; отдельные правила пилота удалены. Без изменений остальных составов, флагов, волн, наград, артов, геометрии, кампании и Гарта. Godot 4.7.2 headless: 196/196 (4 победы, обе ветки резерва №39, естественное лечение 18 HP) + полный маршрут 3140/3140 (Гарт побеждён, у следопыта 20.125 HP). Native window / player playtest остаются неподтверждёнными. Историческая точка; второй пакет описан выше. [QA](qa/act2_enemy_roles_pilot/README.md).

## Акт II · XIII — усиленный Гарт подключён в оба F6 маршрута

Игрок протестировал Гарта и отметил, что бой слишком лёгкий. В штатной колоде и отдельном F6 теперь один ресурс `resources/units/gart.tres` и точный прежний 25-кадровый атлас; арена, масштаб, коллизии, состав и обе ветки волн неизменны. Трио: 175→340 HP, 15→22 урона, 1.15→1.0 с между ударами, скорость 65→78, дальность 54→60. Удар по основной цели и 45% соседям в радиусе 72 px вокруг цели; при 50% HP однократно ярость (×1.25 урон, интервал ×0.82, скорость ×1.15). Флаг `has_enrage_phase` не увеличивает человека и не вызывает подкрепление Костяного надзирателя. Предупреждение на карте и между волнами. Обычные множители соло/дуо сохранены. Контрольный трио F6 с подмогой: прежде 196 HP у всех трёх, теперь 35.25 HP у выжившего отряда; полный seeded маршрут 713 (XIII 1×, перестроение) выигран с одним следопытом ~20 HP. Godot 4.7.2: семь реальных XIII боёв и 459/459 проверок, полный F6 3137/3137, 13/13 GUT (63 asserts). Это баланс-гипотеза, нужен отзыв игрока; после него продолжить разнообразие живых врагов и Travel. [QA](qa/act2_gart_animation_pilot/README.md).

## Акт II · все 22 арены подключены; Гарт — уникальный боевой образ на приёмке

После «продолжай» точная XIII `gart_xiii.webp` подключена в обычной F6-колоде; 22/22 боёв имеют собственные арены (3 исходные нативные + 19 индивидуальных профилей), без перерисовки принятого фона. Новый Гарт — живой бородатый командир с коротким топором, бордовым шарфом, латаным плащом по принятому XIIIB и образу с мельницы. Полный новый атлас: 4 idle / 6 walk / 6 attack / 3 hit / 6 death, 25 уникальных кадров 96×96, один масштаб, стопы на y93, взрослый рост ~99–104 px на экране. `scenes/dev/act2_arena_gart_pilot.tscn` F6: кнопка «Анимации Гарта · 25 кадров» (боевой и увеличенный вид), обе исходные версии финальной битвы. Только слот g во второй волне пилота использует `gart.tres`; штатная колода до подтверждения сохраняет щитоносца-прокси. 175 HP / 15 урона в трио, скорость, радиус, дистанция/интервал удара и правила прежние. Godot 4.7.2: пилоты 2329/2329 (64 конфигурации, 22 победы), обычная колода 3137/3137, inventory 282/282/0 ошибок, 8 прежних предупреждений. Нативное окно не проверено. [Исходники, воспроизводимая упаковка и QA](qa/act2_gart_animation_pilot/README.md). После принятия полного пакета подключить Гарта в обычную колоду; далее новые живые роли и Travel II акта.

## Акт II · все 21 обычные арены подключены; XIII Гарт на приёмке

После «продолжай» точные №39/43/44 подключены к штатному F6 deck. 21/22 индивидуальных арен (3 нативные + 18 принятых); последняя XIII по выбранному XIIIB, вечерние ворота и два зерновых обоза, отдельный F6 `scenes/dev/act2_arena_gart_pilot.tscn`. Два исходных варианта: волна I щитоносец + арбалетчик; волна II Гарт + арбалетчик, либо только Гарт при `deserters_left`. Прежние параметры Гарта (175 HP, 15 урона в трио), масштаб, ходовая полоса; уникальный боевой образ ещё не готов, сейчас временный атлас щитоносца. Godot 4.7.2 headless: пилоты 2220/2220 (64 реальных конфигурации, 22 победы, одна контрольная просрочка №39), штатный F6 deck 3127/3127, отдельный запуск обеих кнопок XIII и статические композиции фактических спрайтов двух волн. Native F6 окна не проверялось, ждём приёмки XIII. Inventory 275/275, 0 ошибок, 8 прежних предупреждений. После подтверждения подключить финальный профиль (22/22), затем отдельный арт/оружие и анимации Гарта, Travel и новые роли противников. [QA и происхождение](qa/act2_arena_gart_pilot/README.md).

## Акт II · ярмарочные арены подключены; №39/43/44 на приёмке

После команды игрока продолжать подключены точные №33/35/38, 18/22 индивидуальных арен (3 нативные + 15 принятых). Последние обычные кандидаты 39A/43A/44B «Городские ворота»: F6 `scenes/dev/act2_arena_city_pilot.tscn` (дозорный пост, пропускной двор, рынок). Прежние пропорции, экранная полоса стоп Rect2(130,442,1060,132). №39 перехват за 8 с даёт резерв 1 вместо 2; оба исхода проверены (успешный естественно, просрочка — контрольная фикстура часов); №44 две волны 2→2. Godot 4.7.2 headless: 1987/1987 пилотных проверок, 58 конфигураций, 20 боёв завершились победой (один с контрольной просрочкой); обычная колода 3099/3099. Статические композиции реальных спрайтов проверены, визуальная приёмка нативного F6 новых трёх впереди. Inventory 274/274, 0 ошибок, 8 прежних предупреждений. После утверждения останется XIII — Гарт. [QA и источники](qa/act2_arena_city_pilot/README.md).

## Акт II · каменная дорога подключена; №33/35/38 на приёмке

Игрок подтвердил №22/24/31; точные фоны и профили подключены в штатном F6 deck, теперь 15/22 индивидуальных арен (3 нативные + 12 принятых). Новый пакет 33B/35A/38B «Вольная ярмарка»: F6 `scenes/dev/act2_arena_free_fair_pilot.tscn`. Амбар, сено с пожаром на заднем плане, караульный двор; прежние пропорции и экранная полоса стоп Rect2(130,442,1060,132), №35 настоящая вторая волна, №38 две отдельные кнопки расстановок. Godot 4.7.2 headless: пилоты 1626/1626, 48 реальных конфигураций, 16 побед; полная колода 3073/3073. Проверены статические композиции с точными спрайтами; native F6 новых фонов ждёт пользователя. Inventory 271/271, 0 ошибок, 8 прежних предупреждений. Следующее: после принятия 33/35/38 подготовить 39/43/44, затем XIII. [QA и происхождение](qa/act2_arena_free_fair_pilot/README.md).

## Акт II · лесные арены подключены; №22/24/31 на приёмке

После команды игрока продолжать подключены точные лесные №17/18/19; 12/22 индивидуальных арен (3 нативные + 9 предыдущих). Новый пакет 22A/24B/31A: `scenes/dev/act2_arena_stone_road_pilot.tscn` F6, белая известняковая пыль, каменоломня, дорога у обоза. Нативная полоса стоп y442–574, размеры спрайтов неизменны, №24 настоящая вторая волна, №31 перехват 9 с. Headless 4.7.2: пилоты 1176/1176, 36 конфигураций, 12 побед; обычная колода 3046/3046. Статические композиции реальных спрайтов проверены, ждём native F6 новых трёх. [QA и источники](qa/act2_arena_stone_road_pilot/README.md).

## Акт II · арены 3/4/8 приняты и подключены

Пользователь утвердил арены №3 / №4 / №8 после native F6. Точные прежние WebP и безопасная геометрия подключены по ID карты в обычном F6 deck Battle; остальные сцены и правила без изменений. Три нативных + три принятых площадки = 6/22. Godot 4.7.2: полный F6 smoke 2992/2992, включая три прямых прохода через штатный start_battle, все позиции и цель 11 с. [QA](qa/act2_arena_pilot/README.md).

## Акт II · три пилотные арены 3/4/8 (ожидается приёмка)

`scenes/dev/act2_arena_pilot.tscn` (F6): «Мешок под брезентом», «Сломанный указатель», «Сборщики по ночам», три оригинальных 1280×720 земли по принятым карточным источникам B/A/B и камере «Два мундира». Настоящий Battle, 1–3 героя, прежние составы и цель 11 с; отдельная узкая безопасная ходовая зона. Godot 4.7.2 headless: 163/163, все 9 составов, три естественные победы (цель №8 выполнена). Нативное окно не проверялось; карточки, полный F6-забег и F5 не тронуты. После визуальной приёмки подключить эти арены к полной колоде, продолжить следующие боевые локации. [Пилот и QA](qa/act2_arena_pilot/README.md)

## Акт II · весь комплект карточек принят — 45 обычных + XIII

Игрок утвердил 43A / 44B / 45B / XIIIB. Точные lossless половины подключены к раздаче, чтению и экрану действия. Обычные лица: «Золотая жатва» 15/15, «Красные паруса» 15/15, «Вольная ярмарка» 15/15; отдельная XIII с Гартом принята. Godot 4.7.2 headless: 2963/2963; inventory 0 ошибок (8 прежних предупреждений о релизе); нативное окно не проверялось. Сохранены исходники II акта и все решения I. Следующая задача — арены: из 21 обычного боя и XIII три нативных боя уже имеют собственные площадки; остальные 18 + XIII используют временные фоновые/геометрические решения. Начать с №3, №4 и №8, по точным карточным источникам, с отдельной F6-проверкой постановки пола и бойцов до переноса в колоду. [Заключительный выбор](qa/act2_southern_road_deck/free_fair_batch_4/README.md).

## Акт II · «Вольная ярмарка», утверждённые 39–42 и заключительные варианты

Игрок выбрал 39A / 40B / 41B / 42B. Точные lossless половины подключены к раздаче, чтению и экрану действия. Godot 4.7.2 headless: 2885/2885; inventory 0 ошибок (8 прежних предупреждений о релизе); нативное окно не проверялось. Готово 42/45 обычных лиц II (12/15 «Вольной ярмарки»). Последние три обычные карты 43–45 и отдельная XIII подготовлены для выбора: [единый подписанный лист](qa/act2_southern_road_deck/free_fair_batch_4/README.md). Для 45/XIII сохранена внешность Гарта из принятого кадра у мельницы; исходник не изменён. Затем закрыть лица карт и перейти к аренам, Travel и новым противникам. [Выбор 39–42 и QA](qa/act2_southern_road_deck/free_fair_batch_3/README.md).

## Акт II · «Вольная ярмарка», утверждённые 35–38 и варианты 39–42

Игрок выбрал 35A / 36B / 37A / 38B. Точные lossless половины подключены в раздачу, чтение и экран действия. Godot 4.7.2 headless: 2865/2865; inventory 0 ошибок (8 прежних предупреждений о релизе); нативное окно не проверялось. Готово 38/45 обычных лиц II (8/15 «Вольной ярмарки»). Следующий пакет 39–42 подготовлен и зарегистрирован: [единый лист выбора](qa/act2_southern_road_deck/free_fair_batch_3/README.md). После выбора — 43–45 и XIII. [Выбор 35–38 и источники](qa/act2_southern_road_deck/free_fair_batch_2/README.md).

## Акт II · «Вольная ярмарка», утверждённые карты 31–34

Игрок выбрал 31A / 32A / 33B / 34B. Точные lossless половины используются в раздаче, чтении и экране действия полной колоды. Godot 4.7.2 headless: 2845/2845; inventory 0 ошибок, нативное окно не проверялось. «Вольная ярмарка»: 4/15, всего 34/45 обычных лиц II. [Выбор, источники и QA](qa/act2_southern_road_deck/free_fair_batch_1/README.md). Следующий пакет — варианты 35–38, потом 39–45 и XIII.

## Акт II · «Красные паруса», все 15 лиц утверждены

Игрок выбрал 24B «Три удара по камню», 25B «Подрядчик с клеймом», 26A «Соль за муку». Точные lossless половины используются в раздаче, чтении и экране действия полного F6-забега. Godot 4.7.2 headless: 2825/2825; inventory 0 ошибок, нативное окно не проверялось. Готовы 30/45 лиц обычных карт II: «Золотая жатва» и «Красные паруса» по 15/15. Следующий этап — лица 31–45 (IX–XII), затем XIII. Не менять бои, Travel и принятые арты до завершения карт. [Листы, ресурсы и QA](qa/act2_southern_road_deck/red_sails_batch_4/README.md).

## Акт II · «Красные паруса», утверждённые карты 20–23

Игрок выбрал 20A / 21B / 22A / 23B. Точные lossless половины подключены к раздаче, чтению и экрану действия. Godot 4.7.2 headless: 2810/2810, inventory 0 ошибок (8 прежних предупреждений о релизе); нативное окно не проверялось. «Красные паруса»: 12/15 карт утверждены, остаются 24–26; всего 27/45 лиц обычных карт II. [Варианты 20–23](qa/act2_southern_road_deck/red_sails_batch_3/README.md).

## Акт II · «Красные паруса», утверждённые карты 16–19

Игрок выбрал 16A / 17B / 18A / 19B. Точные lossless половины подключены к раздаче, чтению и экрану действия. Godot 4.7.2 headless: 2790/2790; inventory 0 ошибок. Нативное окно не проверялось. «Красные паруса»: 8/15 карт утверждены, остаются 20–26. Карты 27–30 и 15 карт I–IV остаются без изменений. [Варианты 16–19](qa/act2_southern_road_deck/red_sails_batch_2/README.md).

## Акт II · «Красные паруса», утверждённые карты 27–30

Игрок выбрал 27A / 28B / 29B / 30A. Точные квадранты подключены к раздаче, чтению и экрану действия полной колоды и к отдельному F6-отрезку Red Sails. Арены, враги, Travel и правила не менялись. Godot 4.7.2 headless: Red Sails 62/62, полная колода 2770/2770; inventory 0 ошибок. Визуальная проверка в нативном окне остаётся открытой. Дальше — оставшиеся 11 лиц «Красных парусов» (16–26). [Исходники и маршрут](qa/act2_red_sails/README.md).

## Акт II · «Золотая жатва» принята

30 ноября пользователь принял оформление 15 карт I–IV после коммита [`bbd05ec`](https://github.com/zampolit73/Misdeal/commit/bbd05ec21d59ca9adc2390e1661ba0ec5115ae0b). Для карт 12–15 подключены 12B / 13A / 14B / 15B. Точные варианты используются в раздаче, чтении и на экране действия. 2746 headless-проверок без ошибок на Godot 4.7.2. Дальше — [карты «Красных парусов»](HANDOFF.md#точка-продолжения--акт-ii-30-ноября-2026). [Листы и источники](qa/act2_southern_road_deck/golden_harvest_batch_4/README.md).

## Акт II · «Золотая жатва», третий набор иллюстраций

Подключены B/B/B для карт 9–11: «Подкова на двери», «Чужая койка» и «Жернов в тишине». Один источник используется в раздаче, просмотре и на экране действия. [Листы и источники](qa/act2_southern_road_deck/golden_harvest_batch_3/README.md).

## Акт II · выбранная карта и второй набор иллюстраций

Экран действия оформлен в Black & Gold: исходное изображение карты и полный текст слева, состояние отряда, цена и действия справа. Для «Ставки на колесо», «Посевного мешка» и «Сборщиков по ночам» подключены утверждённые B/B/B. [Варианты A/B](qa/act2_southern_road_deck/golden_harvest_batch_2/README.md).

## Акт II · оформление раздачи и первые три иллюстрации

В пробном F6-забеге стол показывает позиции I–XIII, выделяет текущую и открывает полный текст карты через ПКМ или I. Лица карт используют действующий Black & Gold. Утверждённый арт «Два мундира» и оригинальные сценовые подложки переиспользованы. Выбранные A/B/A для «Колей на юг», «Мешка под брезентом» и «Сломанного указателя» подключены к раздаче и просмотру. [Рабочая сцена](qa/act2_southern_road_deck/README.md) · [Иллюстрации](qa/act2_southern_road_deck/first_cards/README.md).

## Акт II · полный пробный забег Южной дороги

`scenes/dev/act2_southern_road_deck.tscn` включает функциональный пул 45 карт (21 бой и 24 события), две карты на обычной раздаче, 12 решений и XIII с Гартом. Настоящие HP, золото и сюжетные исходы ведутся одним отрядом. Сцены Red Sails переиспользованы. Лица I–IV приняты. За пределами готовых сцен арены и Travel требуют доводки. [Маршрут F6 и проверка](qa/act2_southern_road_deck/README.md).

## Акт II · Red Sails 1.0 — связанный F6 пакет

`scenes/dev/act2_red_sails_slice.tscn`: Golden Harvest 1.3 → ведомость → лекарь → два настоящих боя на настиле и рынке. Встреча с Гартом даёт зацепку, оплаченная сверка даёт документ. Реальные HP и золото сохраняются внутри маршрута. Две новые арены, четыре Travel с исходными HD-актёрами, оба готовых человеческих атласа используются без правок. Основная кампания и сохранения не затронуты. Два варианта каждой карточки собраны для D168. [Приёмка и проверка](qa/act2_red_sails/README.md).

## Акт II · Golden Harvest 1.3 — связанный отрезок «Золотая жатва»

F6 `scenes/dev/act2_golden_harvest_slice.tscn`: принятый приглушённый стол и точная карта «Два мундира» → настоящий Battle с боевым планом → победа открывает Гарта на прежнем кадре мельницы → штатные карты «Хлеб с короной» → последствие → сводка на столе. Одна in-memory партия: 1–3 героя, тестовые 35 золота и −26 HP на героя только при старте. После победы штатный record_battle_health + heal_party_after_victory, без сброса HP/золота при входе в событие; поражение завершает отрезок. Помощь семье даёт зацепку `three_yards_miller_witness`, паёк — фактическое лечение. Повтор запускает новый тест. 82/82 linked, 69/69 Gart, 184/184 standalone Battle на Godot 4.7.2. Никаких новых bitmap, наград, активной карты/разрешения I, записи save/memory/archive, фактического перехода II или полного I–IV пула. Нативная визуальная приёмка открыта; дальше речной узел «Хлебная ведомость» и «Поддельная расписка», затем полный участок. [QA](qa/act2_golden_harvest/README.md#linked-f6-route-13).

## Акт II · Golden Harvest 1.2 — утверждённая карта «Два мундира»

Игрок выбрал вариант 3 (точный исходник подтверждён pixel-to-pixel). Установлен только его WebP 448×274 в CardUnificationV1; F6 `scenes/dev/act2_two_uniforms_preview.tscn` показывает реальную Black & Gold карту рядом с параметрами боя. 184/184 Godot 4.7.2. Старые арты, акт I, бои и сохранения не изменены; live II ещё не включён. [Исходник и SHA](qa/act2_golden_harvest/CARD_OPTIONS.md). Следующие native проверки: карточка и отдельное событие Гарта; затем сквозной I–IV и речной участок.

## Акт II · Golden Harvest 1.1 — Хлеб с короной

Игрок принял F6 бой, арену и двух живых противников 1.0. Три отрисованные D168 опции «Два мундира» ([номера/точные исходники](qa/act2_golden_harvest/CARD_OPTIONS.md)); выбор и установка завершены в 1.2. `scenes/dev/act2_gart_bread_preview.tscn`: первая встреча с Гартом после комикса, точный существующий gart_mill.webp и нативные Black & Gold карты выбора; паёк +до 18 текущих HP каждому или −15 золота за хлеб семье → реальный event outcome и зацепка к будущей «Хлебной ведомости». 69/69 Godot 4.7.2 с настоящим RunState, UI и четырьмя тестовыми входами. Нативная визуальная приёмка события впереди; последующая речная карточка, live II, карта восстановления и сохранение не реализованы. [QA](qa/act2_gart_bread/README.md).

## Акт II · Golden Harvest 1.0 — первый реальный бой (F6)

`scenes/dev/act2_two_uniforms_preview.tscn`: новая приглушённая арена Южной дороги и два живых противника (щитоносец, арбалетчик), два оригинальных 25-cel атласа; существующие D412 герои, Battle, индивидуальный план/обычные приказы, два варианта расстановки, 1–3 героя. Карта и EncounterData отдельно от колоды I; результат возвращает к обзору без Last Deal, наград и записи профилей. Баланс, карточная иллюстрация (D168), native приёмка, Гарт, live маршрут и новое сохранение II ещё впереди. [QA и происхождение](qa/act2_golden_harvest/README.md).

## Акт II · Gateway 1.6 — мост из завершённого настоящего забега

F6 `scenes/dev/act2_gateway_completed_run.tscn` читает реальный победный checkpoint I (12+XIII) стандартным reader в режиме read-only: полный снимок, подтверждённый состав/ветка колодца и Джек, точный прежний арт и финальный стол, вывод золотых/HP/реликвий. Утрата, поражение, недопройденный и повреждённый файл не фабрикуют победу. Синтетическая сцена Gateway 1.5 сохранена. 193/193 real RunState/save isolated + 206/206 прежнего комикса. [QA/контракт](qa/act2_gateway_handoff/README.md). F5, RunEnd, schema 3, archive и сохранение не изменены; реальная новая колода и транзакция начала II акта ещё не внедрены.

## Акт II · Gateway 1.5 — комикс «За южные ворота»

Отдельная F6 `scenes/dev/act2_gateway_comic.tscn`: 5 кадров / 22 с, 4 synthetic исхода (соло/дуэт спасение/соло потеря/тройка), точные исходники XIII, портретов, колодца, замка, задних HD-cel героев и D281; только два новых полноэкранных изображения Южной дороги и Гарта у мельницы. Финал — принятого цвета живой дорожный стол. 206/206 isolated Godot 4.7.2, оригинальные файлы побайтно сверены. [QA/происхождение](qa/act2_gateway_comic/README.md). Native визуальная приёмка открыта (как и отдельная Fate); map match-cut, дополнительные сюжетные биты, настоящие предложения II, перенос исходов и live routing не реализованы. F5, RunState, сейвы, бой не менялись.

## Акт II · Gateway 1.4 — Расклад Южной дороги

Игрок принял приглушённую палитру стола. Отдельная F6 `scenes/dev/act2_fate_roadside_preview.tscn` использует настоящий production Расклад и его карты; C переключает точный оригинал / локальное окно Южной дороги с тем же muted grade. 12+XIII, исходники, нативные маски и логика сохранены; UI показывает прежние данные I акта для проверки фона. Три изолированных состояния 0/4/8, 171/171 проверок (synthetic RunState, не полный F5); статический слой просмотрен. Native F6 приёмка впереди, не включено в кампанию. [QA](qa/act2_roadside_fate/README.md). Следующие кадры Gateway 3–5 и контракт реального перехода.

## Акт II · Gateway 1.3 — source-first дорожный стол F6

По native скриншоту игрока фон слишком яркий. Добавлен обратимый приглушённый grade только нового окружения, C переключает на прежнюю палитру; default muted. Исходные текстуры и передний план неизменны. 72/72 isolated smoke; [сравнение](qa/act2_roadside/README.md#palette-review). Игрок подтвердил цвет в следующем сообщении (см. Gateway 1.4).

Последний гибрид 1+3 принят игроком. F6 `scenes/dev/act2_roadside_table.tscn`: точный оригинал D281 напрямую через SVG-маску, отдельный новый фон с бордовым шатром/полями/мельницей; локальное движение ткани, пшеницы и небольшой ход парусов мельницы. 1 композиция / 2 оригинал / 3 фон / 4 маска, M движение, P пауза, R заново, H скрыть подсказку. Godot 4.7.2 изолированно 61/61, статический диагностический композит просмотрен, native F6 приёмка ещё впереди. Геометрия оригинального переднего плана сохранена, F5 и сохранения не изменены. Следом — отдельный фон Расклада II и остальные кадры перехода. [QA и происхождение](qa/act2_roadside/README.md).

## Акт II · Gateway 1.2 — гибрид заставы 1+3

Пользователь выбрал открытый пейзаж первого варианта и верх бордового шатра третьего. [Объединённый полноэкранный эскиз](act2_southern_road/TABLE_VARIANTS.md#выбранное-направление-13--29-ноября-2026) сохранён для визуальной приёмки; не игровой ресурс. Source-first foreground и native F6 впереди.

## Акт II · Gateway 1.1 — эскизы обстановки стола

Три рендер-концепта окружения (навес, каменная застава, шатёр) готовы к выбору. [Лист и исходники](act2_southern_road/TABLE_VARIANTS.md). Статус: документационный концепт; точный оригинальный передний план для runtime ещё не собран; нет изменений первого акта и сохранений.

## Акт II · Gateway 1.0 — QA-раскадровка

Source-first по прямому требованию игрока: не перерисовывать утверждённые арты I акта. F6 `scenes/dev/act2_gateway_storyboard.tscn` — 5 кадров / 22 с, 3 синтетических сценария (соло, дуэт с Магом, соло после потери Мага), точные исходные текстуры и зарегистрированный слой пустого трона, концепт полей/Гарта лишь как черновая раскадровка. F переключает оригинальный стол/Расклад. Godot 4.7.2 изолированная проверка 91/91, 10 исходников сверены по blob SHA. Без новых артов, production routing, изменения боя/сохранений. Native F6 и новые полноценные кадры/варианты стола ещё впереди. [Контракт, источники и управление](ACT2_SOUTHERN_ROAD.md#8-gateway-10--раскадровка-в-godot-29112026).

## Акт II «Южная дорога» · утверждённое направление

Согласованы 45 карт в пуле, 12 позиций за забег и отдельная XIII с Гартом. Маршрут ведёт из замка через поля, речную переправу и ярмарку к городским воротам. Зафиксированы концепт-лист, история, боевой пул, карта восстановления и переход-комикс на новый стол Волшебника. Статус второго акта в этой записи — дизайн. [Документ второго акта](ACT2_SOUTHERN_ROAD.md).

## Living Arenas V5 · queued visual review

Player requested improved arena animation. Three QA-only profiles: firing_square (anchored flag folds, brazier tips), black_crossing (localized sea crests and distant rain), threadbare_theatre (heavy curtain folds). F6 Living Arenas has reversible V5 motion toggle, V4.1 continues in campaign. Original paintings/masks, combat and timing unchanged. Actual backdrop fixture 49/49 checks and 72 software-render A/B pairs (zero new protected floor pixels; disabled shader equals original). Native F6 motion approval remains pending. [Motion evidence and review](qa/living_arenas_v5/README.md).

## Squad dossier · selected open-book codex integrated

Player selected the gilded, dark open-book layout. Production dossier now has a text-free painted book with real horizontal hero tabs, original D413 portraits, effective/base stats and health, right-page progression and relics (including legacy and modern icons), real modifiers/footer and existing shortcuts. No gameplay, acquisition, combat or save changes; prior dossier if book unavailable. Isolated Godot 4.7.2 scene fixture: 580 checks, zero failures; missing-book fallback PASS; full native F5 visual review and complete license inventory pending (partial connector checkout). [Selected reference and evidence](qa/squad_dossier_codex/README.md).

## Act I · recruitment and XIII matched comparisons

Three further natural recruitment-first production routes reached XII/XIII: Ranger duo, Knight trio, Mage trio. All three lost both boss attempts; 15 battles/9 wins, all actual RunEnd, no injected party/HP/outcome. Separately 27 real boss fixture battles with equal starting conditions within profile, healthy party, fixed seed/default reckoning, default deployment. Assault: bare solo reaches phase II 3/3 vs duo 0/3 and trio 0/3; equipped only solo Ranger wins. Staged plan improves phase attainment for Mage+Knight but no wins. P1 recruitment inversion signal, not a win-rate estimate or justification for automatic tuning. QA-only drivers/logs; no production rules/art/save changes. Next isolate deployment/targeting and test compensation alternatives in fixtures, then review with player; native F5 and larger independent routes remain open. [Evidence](qa/act1_recruitment_boss_2026_11_29/README.md).

## Act I · effective maximum HP preview corrected

Confirmed Well gift now displays the actual fixed-party result: Mage 176 → 66 max HP, net −110, including Glass Heart's damage ×1.65, before commitment. Fixed-party blood choices in Black Altar, Bone Tax, Blood Ledger, Chained Prisoner, Wizard Tithe, Lost Purse, Debtor Bones, Rattling Bridge, Moon Seal, Echo Crypt, Broken Crown and siege-story HP changes use the same combat HP formula (scars, party-size multiplier and 20 HP floor). Random relic costs are explicitly labelled before the relic; recruitment scar prices, chance branches and rules stay unchanged. Known HP-bearing development included in blood prices; no artwork, travel, combat, save or balance changes. Godot 4.7.2 GUT: 21/21 tests, 3,269 assertions, including all 24 event screens' text fit and real choice commits. Native player F5 still pending. Next: integrated human routes and controlled recruitment/balance comparisons.

## Act I · initial automated integrated control runs complete

After Travel V5 acceptance, exercised three production-scene headless runs with actual UI buttons/default plans and separate real save files, baseline 1fe7abaab. Knight 12/12 reached XIII and lost; Ranger 12/12 defeated XIII; Mage 8/12 lost on IX. 13 battles/9 wins, 32 travel visits including 24 V5 event visits across 16 unique events, actual victory/defeat RunEnd and Last Deal. No injected outcomes and no gameplay change. Shutdown leak warnings remain; native player F5, save/reload, duo/trio and balance comparisons still pending. First actionable finding: effective HP price of non-recruit Well gift is not obvious (Mage 176→66; raw -15 plus Glass Heart -35, solo ×2.2). Effective fixed-party price presentation corrected in the follow-up above, not balance. [Evidence and runner](qa/act1_control_2026_11_29/README.md).

## Cinematic Travel V5 · complete, all 24 accepted and live

Player accepted the final Well Mage climb/loss on 2026-11-29. Production Road V5 now opts in to the exact canonical three-branch Well presentation (rescue_blood/rescue_gold/leave_lost); all 24 catalog locations have their accepted V5 renderer, with no duplicate/missing ID. Other road outcomes, other 23 movies, actual committed party, event rules, save data, sound, pause/skip and V4 missing-asset fallback are unchanged. Godot 4.7.2: 112 live road contexts / 2,207 checks and 9 missing Well atlas fallback checks, zero failures. **Travel V5 visual rollout complete.** Native integrated F5 full Act I control runs remain the next milestone, not completed by isolated headless tests. [QA](qa/travel_road_v5/well_mage.md).

## Cinematic Travel V5 · Altar accepted, all trapped Well Mage branches staged

Player accepted the Black Altar identity follow-up on 2026-11-29. Extend the separately staged Whispering Well candidate to the loss outcome too: the same canonical rim-grip cel is present before handoff and lowers behind the existing stone-front occlusion, then disappears without joining the party. Both rescue outcomes retain the six approved-identity climbing poses; non-recruitment rites use actual party only. The staged waiting lane stays clear for the loss as well. 109 road preview contexts / 9,846 checks PASS in Godot 4.7.2, sampled layer composites reviewed. All 24 V5 locations remain live; prior approved Well in F5 unchanged until explicit acceptance of this revised three-branch presentation.

## Cinematic Travel V5 · consistent Black Altar Mage across every outcome

Player requested the approved canonical white-haired Mage in every Black Altar outcome. Both rescue choices retain the six-pose recovery; abandoning the Mage now uses the exact same reclining cel from the opening through the settled outcome. Preserve the original empty loot pouch by isolating the source outcome-only pixels; no old body remains. Ordinary role rituals/leave use the actual party only (no duplicate or resurrection of lost Mage). All 24 V5 locations remain live. Well Mage revision remains staged pending separate acceptance. Godot 4.7.2: 128 preview contexts / 21,490 checks, 86 live contexts / 1,360 checks, 9 missing-atlas fallback checks; zero failures. Sampled layer composites checked; native motion review pending. [QA](qa/travel_rescue_v5/altar_recovery.md).

## Cinematic Travel V5 · all 24 live, Well Mage revision staged

Player approved final rescue batch on 2026-11-29. Black Altar, Chained Prisoner and Jack now use approved V5 in production: actual committed Batch03 outcome and party, 6.6s, original F6 cues, pause/skip and V4 fallback. **24/24 V5 locations live.** 86 live contexts / 1,331 checks; missing profile 9 and missing Altar atlas 6 checks; zero failures. Player requested same accepted Mage in Whispering Well; six localized identity-matched climb poses and cleared waiting lane staged for both actual recruitment outcomes in Road F6, original live Well until accepted. Road preview 109 contexts / 9,721 checks PASS. Native F5/F6 motion/audio review pending, no rules/saves changes. [Live QA](qa/travel_rescue_v5/live.md), [Well QA](qa/travel_road_v5/well_mage.md).

## Cinematic Travel V5 · Black Altar Mage recovery correction

Player rejected the Mage at the altar. Rescue gold/blood now use six scene-specific cels of the canonical white-haired playable Mage from the opening shot: rest, wake, sit on edge, supported slide, crouch on dais, then rise/step down and join party. Original master/bowl/outcomes, non-recruit actions and other two scenes unchanged. Godot 4.7.2 isolated 128 contexts / 21,419 checks / zero failures; sampled layer composites reviewed, native F6 approval pending. **21/24 live, three staged.** [QA](qa/travel_rescue_v5/altar_recovery.md).

## Cinematic Travel V5 · last three rescue scenes polished for review

The remaining three staged previews (Black Altar, Chained Prisoner, Jack) retain original art and dedicated living cels. The rescued Mage now catches up on the left exit route; the prison grille swings toward the right hinge using UV-registered original ironwork, for recruit/mentor/chains_relic/chains_empty only. Exact open/closed outcome paintings and previous adult Jack scale retained. Godot 4.7.2: 128 contexts / 21,189 checks / zero failures; offline sampled layer composites reviewed, native F6 motion/audio approval pending. **21/24 live, 3 staged**, no rules/save/routing changes. [QA](qa/travel_rescue_v5/polish.md).

## Cinematic Travel V5 · approved final five live

Player explicitly accepted the final-five visuals after the granary door revision on 2026-11-28. Unsent Letters, Banner Seamstress, False Weights, Last Signal and Faceless Card now play in production using their approved continuous scenes, actual committed outcomes and party, exact F6 action cues, 6.6s timing, pause/skip and V4 fallback. **21/24 live; three earlier rescue candidates (Black Altar, Chained Prisoner, Jack) remain staged, pending separate acceptance; zero unstaged.** Godot 4.7.2 isolated production smoke: 84 contexts / 2,196 checks; 15 missing-profile + 9 missing-storage-gate fallback checks; prior ritual regression 54 / 1,410; zero failures. Native integrated F5 visual/audio playback pending. No gameplay, saves or new media changes. [QA](qa/travel_final_v5/live.md).

## Cinematic Travel V5 · Granary hinged storage
Player accepted grain motion and requested door/aperture integration. False Weights uses an actual hinged source-material grille and a local registered interior repaint confined behind the unchanged original frame, lantern, shelf and balance. Grain emission origin follows the new sack; previous grain timing retained. Other films unchanged. 79 / 6,938 checks, zero failures. Native F6 review pending; 16/24 live and eight staged.

## Cinematic Travel V5 · Granary grain motion
Player requested the grain pour polish after the five reframed previews. Only False Weights/fair now uses deterministic local falling grains, low rolling/bounce, and progressive reveal of the source trail, with a settled end state. Other four films and non-fair outcomes unchanged. Headless 79 / 6,650 checks / 0 failures; native F6 visual review pending. Still 16/24 live and eight staged.

## Cinematic Travel V5 · final five continuous visual polish

Player rejected direct close-source projection too; match previously accepted V5 continuous environments instead. Five cleaner reframed location plates with registered original scarecrow pixels, quartermaster head, station states, close watchman and local salvage poses, original 20-cel bone pigeon, all 15 exact Faceless Card state art textures. Recalibrated human-scale walking space and contact points; no cutaways, gameplay/save/routing changes. Godot 4.7.2 final preview 79 / 6,530 checks; live ritual 54 / 1,410 and relic 39 / 1,020; zero failures. 16 live / eight staged. Native F6 acceptance pending. [QA](qa/travel_final_v5/polish_revision.md).

## Cinematic Travel V5 · final five source-art revision

The player rejected generated noise and replacement scarecrows and requested a closer Watchman. The five previews now directly use approved location masters plus registered original outcome layers. Granary keeps the precise quartermaster and straw queue; Posthouse the corrected heraldry/perch and 20-cel bone pigeon; Seamstress the original three station states; Signal the original close watchman and three original salvage poses; Faceless Card the exact 15 existing result paintings. No newly generated runtime media. Recalibrated approach/departure and human depth to the originals, shared 6.6s clock and adult Jack retained. 79 contexts / 6,539 checks, zero failures; live ritual 54 / 1,410 and relic 39 / 1,020 regression PASS. **16 live / eight staged**; native F6 review pending. [QA](qa/travel_final_v5/source_revision.md).

## Cinematic Travel V5 · final five staged

Recovered and completed the previous five-location work: Unsent Letters, Banner Seamstress, False Weights, Last Signal and Faceless Card. Continuous 6.6s human-scale movies, original bone pigeon, sewing/warehouse/signal state cels and all 15 exact faceless card outcomes (27 total). Shared HD party, adult Jack, scene-local audio, pass-through behavior. **16/24 live, eight staged, zero unstaged.** Godot 4.7.2 isolated 79 contexts / 6,825 checks, zero failures; player native F6 visual/audio review pending. Preserve earlier three rescue candidates and all production V4 fallbacks. No gameplay, saves or card art changes. [QA](qa/travel_final_v5/README.md).

## Cinematic Travel V5 · approved toll, moon seal and echo crypt live

Player explicitly accepted the three ritual/crypt previews on 2026-11-28. Enabled Bone Tax, Moon Seal and Echo Crypt through the production router, preserving all 17 committed outcomes, real party/Jack, 6.6s timeline, matching scene-specific cues, skip/pause and V4 fallback. **16/24 live, three earlier rescue candidates staged, five unstaged.** Godot 4.7.2 isolated production smoke 54 contexts / 1,410 checks, 9 missing-profile checks, prior relic regression 39 / 1,020; no failures. Native integrated F5 visual/audio check pending. No gameplay, saves or asset changes. [QA](qa/travel_ritual_v5/live.md).

## Cinematic Travel V5 · relics live, ritual and crypt staged

Player accepted corrected Debtor Bones, Wizard Tithe and Broken Crown; enabled precisely those IDs in production (12 committed outcomes, actual party/Jack, matching accepted cues, V4 fallback). **13/24 live, six staged (three rescue and three new ritual/crypt), five unstaged.** New continuous Bone Tax, Moon Seal and Echo Crypt preview: three human-scale plates, two guard poses, two door poses and eight prop cels, 17 exact action IDs, shared HD actors and adult Jack, scene-local sound and grounding. Godot 4.7.2 isolated 39 live contexts / 1,020 checks + 9 fallback checks; 51 new preview contexts / 3,967 checks; zero failures. Native F6 review of new three pending. No changes to rules, saves or card art. [Live QA](qa/travel_relic_v5/live.md), [new preview QA](qa/travel_ritual_v5/README.md).

## Cinematic Travel V5 · relic wall-side staging correction

Player requested the Debtor Bones worksite against a wall and a smaller Broken Crown. Repainted the integrated debtor plate with a right-wall alcove, re-registered the local hand gesture, tabletop props, lights and hero routes. Crown width 67→43 px (−36%), all derived states and cloth trace reduced. Wizard Tithe unchanged. Godot 4.7.2 isolated 132 contexts / 26,589 checks / zero failures. Native F6 acceptance pending; 10/24 live, six staged, eight unstaged. [Correction QA](qa/travel_relic_v5/alcove_revision.md).

## Cinematic Travel V5 · relic transactions continuous-scene polish

After the player rejected insert-style animation, rebuilt all three staged candidates as a single cohesive human-scale scene: integrated scenery/NPCs, 20 local animated prop cels, 9 standing hero gestures, 2 registered NPC gestures, scene-matched contact shadows/reflections/lighting and continuous camera, distinct committed outcomes and synced existing sounds. F6 uses the same scene path. Godot 4.7.2 isolated 132 contexts / 26,215 checks / zero failures; sampled frames reviewed, native visual/audio acceptance pending. **10/24 live, six staged, eight unstaged**. No campaign selection, gameplay, saves or original card art changed. [Polish QA](qa/travel_relic_v5/polish.md).

## Cinematic Travel V5 · relic transactions staged

Three Batch02 candidates: Debtor Bones, Wizard Tithe, Broken Crown. New human-scale wide compositions and exact original action inserts; shared HD heroes/Jack, scene-specific routes, local worksite motion, 12 distinct resolved outcomes. 132 isolated Godot 4.7.2 contexts / 26,531 checks / zero failures. F6 native acceptance pending. **10/24 live, six staged, eight unstaged**. No campaign routing, rules, saves or original art changed. [QA](qa/travel_relic_v5/README.md).

## Cinematic Travel V5 · Borrowed Boots approved and live

Player approved the human-scale wide Borrowed Boots movie on 2026-11-28. Production explicitly adds only borrowed_boots to the Camp allowlist, yielding **10/24 V5 live**, three staged rescue previews, eleven unstaged. TravelCatalog passes the committed Final Five outcome (repair/hobnails/passed) unchanged, actual party and actual Ranger/Jack flag; exact F6 6.6s staging, action cues, caption, pause/skip and single Table navigation. Missing wide plate/profile returns to V4, direct legacy QA stays V4. Isolated Godot 4.7.2: 91 production contexts / 2,107 checks plus 9 missing-plate and 9 missing-profile checks, zero failures. Player accepted F6; integrated F5 visual playback pending. No rules, save or artwork changes. [QA](qa/travel_camp_v5/README.md).

## Cinematic Travel V5 · Borrowed Boots human-scale wide composition

Player rejected the giant foreground Squire relative to the party. New character-free wide establishing plate from the same project art, source-cutout worksite (same Squire/bench/shoes/shield/fire and all three exact footwear states), and all four existing authored work poses registered to one 0.21 source projection at (157,350). Seated height ~131px; standing customer ~150–155px at the same ground depth (soles y~513/518). Relocated customer and waiting slots, onward paths through the new gate, appropriate local lamp/cloth/ember motion. HD heroes, Jack, 6.6s timing, exact committed outcome and sounds retained. No card art, V4 sources, production router, rules or save changes. Isolated Godot 4.7.2: 122 contexts / 20,151 checks, 58 live / 1,284 and 12 missing-cel fallback checks, zero failures; offline composite reviewed, native F6 approval pending. 9/24 V5 live; four staged, eleven unstaged. [QA](qa/travel_camp_v5/README.md).

## Cinematic Travel V5 · animated Borrowed Boots Squire

At player request, animate the cobbler like the accepted smith, directly in the existing detailed foreground painting: four authored work cels plus original pose (pull strap, thread buckle, inspect travellers, press leather). Native 470×515 lossless WebP alpha patches registered to the original 1672×941 source, with the original twin-bone forearm, fixed legs/seat/heraldry and source-detail face. Deterministic local phases vary for repair, hobnails and passing; existing outcome switch, midground heroes, adult Jack, camera, props and sounds unchanged. Missing animation falls back to the original seated painting. Isolated Godot 4.7.2: 122 contexts / 19,975 checks, 58 live contexts / 1,284 checks and 12 missing-cel fallback checks; zero failures. Native F6 acceptance pending. Production remains 9/24 live, four staged (Boots and three rescue), eleven unstaged. [QA/provenance](qa/travel_camp_v5/README.md).

## Cinematic Travel V5 · camp accepted in part, Boots scale corrected

Player accepted Last Camp and Ash Rest; native screenshot of Borrowed Boots showed oversized, visibly magnified heroes in front of the high-detail painted environment. Boots-only ground projection reduced from 0.56 to 0.34 px/m per depth-pixel, moved the interaction and waiting slots onto the midground road, reduced peak camera zoom from 1.122 to 1.047. At the reported 2.5 s beat (trio) nominal projected body heights are now ~152/173/181px instead of ~313/400/409px; no changed cels, combat art, props or rule data. Jack retains shared adult stature. Offline sampled Godot composites inspected; native Boots acceptance remains pending. Last Camp/Ash Rest explicitly enabled in production using the committed batch03 action/party/Jack, accepted F6 cues and V4 fallback. Godot 4.7.2 isolated: 122 preview contexts / 19,138 checks, 58 production contexts / 1,284 checks, six missing-profile fallback checks, previous seven V5 regression 200 contexts / 3,902 checks; zero failures. Production **9/24 V5**, four staged (Boots and three rescue), eleven unstaged. [QA](qa/travel_camp_v5/README.md).

## Cinematic Travel V5 · camp and equipment review ready

Three additional 6.6 s F6 candidates: Last Camp, Ash Rest and Borrowed Boots (Костёр без хозяина). Existing exact outcome paintings and source-detail heroes/Jack, actual trainee gestures and single living recruit handoffs; scene-owned ground routes, adult dog scale, distinct equipment states and coherent gate exit. Reuses existing campfire projection, animated strap, canopy/lamp and audio. Godot 4.7.2 isolated: 122 contexts / 18,418 checks / zero failures; offline frame review, native visual acceptance pending. No gameplay/save/asset or live-routing changes. Production 7/24 V5, six staged including rescue, eleven not yet staged. [QA](qa/travel_camp_v5/README.md).

## Travel actor detail · all 24 locations upgraded

Player requested improved main-unit quality throughout Travel. Recovered painted source detail before the original 96px downsample for Knight/Ranger/Mage/Jack: 98 current Travel cels at 288px native resolution (logical 96px), side and both rear directions, Mage cast and the newer recovery/kneel cels. All 24 V4 renderers, seven live V5 films and three rescue F6 candidates consume the same presentation library; exact hero logical geometry, poses/timing, paths, paintings, outcomes and combat resources retained. Jack uses the same adult standing-size reference across all Travel scenes, with route spacing independent of scale. Missing HD assets fall back to existing sprites. Godot 4.7.2 isolated: 24 locations / 1,887 checks, fallback 17/17, four V5 preview suites (322 contexts / 46,727 checks) and three production-router suites (200 contexts / 3,902 checks), zero failures. Native player visual review pending. License inventory 35/35 registered, zero errors, legacy release audit pending. No change to 7/24 V5 live allowlist or saves. [QA, source hashes and rollback](qa/travel_actor_hd/README.md).

## Cinematic Travel V5 · ritual/prisoner/companion living-pose correction ready for F6

Player rejected reused death poses and miniature Jack. Three review-only films (Black Altar, Chained Prisoner, Jack) now use newly generated, individually authored living kneel/recovery cels on original character references: Knight on one knee, Ranger reaches gently, Mage supported rise, Jack alert rest→sit→stand. Original Mage staff-cast, paintings, outcomes, gait and actual routes preserved. Jack’s projected stature uses standing 56 px reference and 0.95 m head-to-ground height, matching the painted shelter animal (~115 vs 114 px), constant through walking and perspective. Godot 4.7.2 isolated: 128 contexts / 20,861 checks / zero failures; offline sampled frames reviewed, native visual acceptance pending. Registered new 384×384 atlas; license inventory 28/28 registered, zero errors, legacy release review open. Production remains 7/24 V5, 3 staged; no live rules or save changes. [QA and provenance](qa/travel_rescue_v5/README.md).

## Cinematic Travel V5 · approved road and danger batch live

Three independently staged 6.6 s films: Rattling Bridge, Whispering Well and Lost Purse. Preserve accepted bridge/well art and local motion, use single-file grounded paths, real rescue handoff, continuous careful crossing and explicit slip on failure. New wide purse plate normalizes corpse/prop proportions; intentional close-up uses the original four outcomes and authored glove grip; departure shot excludes the pre-pickup purse. Existing D412/Jack identity, explicit action keys and all gameplay/save rules retained. Isolated Godot 4.7.2 preview: 109 contexts / 9,525 checks / zero failures; F6 fixture launch and offline frame review complete. Player accepted the batch on 2026-11-27; production now opts in all three approved IDs, bringing V5 to 7/24 (17 remain V4). Exact committed action/party/Jack and accepted F6 cue timing, existing travel UI/skip/pause and one-shot navigation preserved; missing V5 profile or configuration failure falls back to V4. Isolated Godot 4.7.2: 112 road contexts / 2,077 checks and 9 missing-profile fallback checks, Forge 19 / 229 and Merchant 69 / 1,596, zero assertion failures. Native integrated F5 review pending; no asset, save or rule changes. [Preview, QA, provenance](qa/travel_road_v5/README.md).

## Cinematic Travel V5 · approved merchant batch live

Player accepted proportions/routes in the three 6.6 s Candle Seller, Blood Ledger and Gravedigger Shop previews; flagged old hands on ledger and inconsistent candle styling. All 17 props now independently repainted in the current environment light, clean alpha and same registered aspect/scale; grounded tabletop contacts, restrained shadows and candle-local light. Existing actor poses, camera, routes, outcomes, hero/Jack and approved Forge V5 unchanged. Godot 4.7.2 isolated: 66 contexts / 11,870 checks / zero failures. Player approved polished visuals on 2026-11-27. Production now selects these three approved 6.6 s cinematics after event resolution, bringing V5 coverage to 4/24 (including Forge); other 20 retain V4. Explicit ID allowlist, actual committed action/buyer/party/Jack context, existing travel UI, cue mixer, pause/skip and one-shot navigation retained; V4 fallback on missing assets. Isolated Godot 4.7.2 production routing: 69 merchant contexts / 1,596 checks, Forge regression 19 / 229, missing-prop/atlas fallback 9 + 2 checks, zero assertion failures. Native integrated F5 playback remains pending; no new art or gameplay/save changes. [F6 and provenance](qa/travel_merchant_v5/README.md).

## License Compliance 1.0 · cross-cutting release gate

Repository policy, registry, notices and local preflight now exist. 50 existing recorded external audio outputs indexed; GUT/fonts/Godot documented separately. Seven isolated Git/Python fixture tests passed; strict publication gate intentionally fails until historical source rights, font/dependency and package/engine credits review is resolved. No changes to runtime, approved art or gameplay; the current Travel V5/V4 review stays the next development task. [Policy](LICENSE_POLICY.md).

## Cinematic Travel V5 · Curse Forge approved and live

On 2026-11-27 player authorized one mini-cinematic pilot with realistic scene-relative hero/NPC/object proportion. New pulled-back forge plate, six original smith hammer poses, real D412 heroes, centered ground-plane metre projection, bounded camera, anvil foreground/depth, distinct four outcomes (actual buyer only), local cues and no gameplay state access. Originally a 6.6 s isolated preview, retaining all card art and V4 rollback. Godot 4.7.2 isolated headless: 19 contexts / 3,008 checks / zero failures. Player then requested the original non-pixelated smith: all six authored source poses now use lossless 576×576 cels, linear filtering and identical physical scale/sole anchors; heroes remain unchanged. Follow-up isolated Godot 4.7.2: 19 contexts / 4,471 checks / zero failures. Player approved the HD forge on 2026-11-27. Production Event→Travel→Table now selects the exact approved 6.6 s forge movie for its four committed outcomes, keeping the existing caption, skip, pause, audio mixer and navigation; unavailable V5 falls back to V4. At that activation the remaining 23 event locations retained their four-second V4 presentation (now 20 after merchant activation above). Isolated headless production routing: 19 contexts / 229 checks plus 2 missing-atlas fallback checks, zero failures. Native integrated F5 playback still to be checked; bespoke grasp remains optional. [QA and preview](qa/travel_forge_v5/README.md).

## Travel Staging V4 · calibrated routes and perspective

On 2026-11-27 the player accepted V3 and requested believable routes and scene-relative unit scale. Audited all 24 locations using actual Godot actor poses/contacts and offline plate composites; added 22 location-owned ground-plane profiles and calibrated the other two existing curves. Coherent size across outcomes, narrower formations in constrained space, existing directional frames on appropriate routes, corrected altar/well elevated stature and prisoner exit. Preserve V3 effects, approved plates, companion state, 126 outcomes, four-second clock, gameplay and saves. Godot 4.7.2 headless: 39/39 targeted tests, 20,660 assertions. Native visual review of V4 pending. [Staging contract and QA](qa/travel_staging_v4/README.md).

## Cinematic Travel V3 · all 24 Act I event locations implemented

On 2026-11-27 the player confirmed the three-location pilot was OK and authorized continuation. V3 now covers all 24 existing event scenes and all 126 catalog/presentation outcomes. Batch 02 (7) and Batch 03 (10) share distance-driven gait, grounded poses, coherent local overscan, authored action beats and location-specific subtle light/cloth masks where appropriate. Preserve pilot effects and the exact existing aftermaths, NPC handoffs and Jack scale. The seven earlier scenes retain their approved parallax, masks, moving props, bird/scissors/grain/recruit-free choreography and rear/side poses; gait and footstep timing now use their actual projected routes. Jack follows the real Ranger companion state in all 24, never occupies a hero slot. Generic combat travel, 4-second event clock, choice logic, progression, save schema, skip and pause remain unchanged. Godot 4.7.2 headless: 40/40 targeted tests, 15,603 assertions. Player accepted full rollout on 2026-11-27; requested V4 staging refinement. [Pilot and rollout contract](CINEMATIC_TRAVEL_V3_PILOT.md).

## Archive — Achievements UI V3 · approved and implemented

The player approved the two-mode layout on 2026-11-27 after inspecting native Achievement V2 pages with tiny clipped labels. Challenges retains three hero styles, the original four seals as an unlabelled preview, and five oaths. The live “Все достижения x/24” button opens a dedicated 4×3 cabinet reusing the current Bestiary plate and geometry, with two pages and the same Challenge detail controls aligned to the right. Stable titles are presented at 16 px with up to two complete lines (three short display aliases); the full title is 24 px, condition 19 px. Separate totals, original four motifs, locked/earned art, keyboard navigation and Esc back to overview; tab switching and leaving Archive preserve prior gameplay and save data. No new runtime art or mechanics. Godot 4.7.2: 13/13 targeted archive and achievement tests, 542 assertions; native player visual acceptance pending. [QA](qa/achievement_system_v2/README.md#achievements-ui-v3).

## Achievement System V2 · implemented

On 2026-11-27 the player authorized expanding the original four endgame achievements to 24 permanent achievements, in-run unlock feedback and a RunEnd summary. Catalog-driven stable IDs preserve the four original win predicates. Twenty additions cover card milestones, victory/defeat, relic and enemy collections, companions, gold, development, Wizard Wager, Fate Hold and accepting Last Deal. Archive schema 2 stores first earned date/run ID; schema 1 silently backfills only facts supported by saved history and collections (no fabricated gold/upgrades/actions). Unlocks occur after successful archive writes at real run checkpoints or enemy observations; failed writes retry without false or duplicate feedback. Achievement collection UI superseded by the dedicated two-page V3 view below; separate x/24 and aggregate x/32 counters; existing three styles/five oaths and their effects unchanged. Non-interactive toast queue and scrollable current-run summary use shared dark bronze UI, without gameplay rewards. Godot 4.7.2: 24/24 targeted tests, 518 assertions. Native visual acceptance pending. [Contract and QA](qa/achievement_system_v2/README.md).

## Wizard Archive Visual V3 · approved and implemented

On 2026-11-27 the player reported that the archive's vivid orange gilding, red velvet and bright parchment no longer fit the updated Main Menu and Cursed Deck. Player approved the V3 Reliquary concept and expansion to all four tabs. The actual four V2 cabinet plates remain the source; an archive-local canvas material grades the bronze/wood/velvet and covers the old header chrome. Native Menu V2 stone/bronze plaques replace the parchment detail surfaces and tab/header controls; bone/gold copy, selected burgundy, readable defeat color and subdued focus states. Preserve 13 relics/26 enemies, records, seals, original live art, hit areas, pages and profile semantics. Godot 4.7.2: 8/8 targeted tests, 153 assertions. Native framebuffer/player acceptance pending. [Reference and QA](qa/wizard_archive_v3/README.md).

## HUD Visual V2 · approved and implemented

On 2026-11-27 the player approved both archived Table and Battle header concepts. The shared native Menu V2 stone/bronze material now presents five live Table counters, a dedicated Wizard plaque, actual encounter/guidance, battle progress and real run modifiers. Existing baked Table contours are covered; conditional Table statistics extend upward, not into the Wizard dialogue. Long copy fits within the approved bounds with full tooltips; extra battle conditions remain accessible and modifier visibility follows the existing fight lifecycle. Preserve the D300 banner/medallion, card artwork, arena, V4 planner, input, progression, saves and gameplay. Godot 4.7.2: 13/13 targeted tests, 344 assertions; D289 and D291 headless smoke PASS. Native player visual acceptance pending. [Approved references](../assets/source_archive/hud_visual_v2/README.md) · [QA](qa/hud_visual_v2/README.md).

## Combat Intro Visual V1 · implemented

The existing battle-start / second-wave caption now shares the Main Menu V2 bronze/stone material and warm serif type with Battle Result V2. A non-interactive 520×130 title plate, actual encounter and a quiet divider replace unframed text; original arena scrim, entrance/hold/exit timing, combat signals and the Bone Warden throne intro remain unchanged. Godot 4.7.2: 9/9 targeted HUD/result tests, 244 assertions (live first fight, second-wave caption lifecycle and no stale overlay). Existing native campaign capture now includes the intro; native visual acceptance pending. [QA](qa/combat_hud_v1/README.md#combat-intro-visual-v1).

## Battle Result Visual V2 · approved in production

Player approved all three states on 2026-11-27: victory, Last Deal offer and final defeat. The same native Main Menu V2 bronze/stone and burgundy plates now frame the live result, actual encounter, payout, exact price and existing actions. The planned-mode report is inside the result; Classic has no invented report. Existing rules, save/rollback, journal, reward routing and RunEnd remain unchanged. Godot 4.7.2: 25/25 targeted tests, 469 assertions. The headless gameplay-core attempt stopped at the existing renderer-dependent scene transition; native CI capture now includes three actual result states, not yet executed. On 2026-11-27 the player confirmed the integrated production result is OK and implemented; the player acceptance gate is closed, without claiming a separate native CI result. [QA](qa/battle_result_v2/README.md) and [approved direction](../assets/source_archive/battle_result_v2/README.md).

## System Dialog V1 · approved Main Menu V2 family

The player approved the main-menu-based confirmation concept on 2026-11-26. Both production confirmations (New Game and Return to Main Menu from pause) now use the same native dark stone and aged bronze menu plates, muted burgundy decisive action and live serif text. The two new-run options, backup, Archive, Memory Glass and checkpoint semantics are unchanged. Cancel is initially focused, Esc closes only the current modal, focus returns to the opener and duplicate actions are guarded. Godot 4.7.2: 16/16 targeted tests, 321 assertions. Native capture is wired into existing release run-save CI; visual acceptance pending. [QA](qa/system_dialog_v1/README.md).

Native player screenshot exposed a zero-width automatic-wrap sizing defect in every dialog Label. Reproduced in Godot 4.7.2 and corrected using explicit line breaks within the approved text regions. Added deferred-layout geometry and visible-line regression for both dialogs: 17/17 targeted tests, 349 assertions. Player's next native screenshot confirms the New Game title, both descriptions and backup note now fit. A localized follow-up removes the opaque corner matte from dialog-only texture derivatives and highlights the existing bevel for focus; original Main Menu assets are unchanged. Isolated Godot 4.7.2 component test: 49 checks across both real dialog layouts (PASS), including preserved source pixels, safe focus, cancel and single dispatch. Final native visual recheck remains pending.

## Cursed Deck V3 · Camp Rest cards

Player requested the same Black & Gold appearance on «Первый привал» (IV) and «Последняя подготовка» (XII) after seeing the old ornate V2 cards. Both stops now use the shared native card front, title/copy/action colors, focus states and disabled restrictions. The three original illustrations are extracted at runtime with AtlasTexture from the unchanged V2 plate; an opaque mask covers the old baked frames. Training retains the live per-hero selector, and only overflow copy requires a tooltip. Existing rules, save and confirmation semantics remain unchanged. Godot 4.7.2: 29/29 targeted tests, 572 assertions (including real CampStop panel and disk save); native IV/XII capture added to CI, player acceptance pending. [QA](qa/camp_rest_v2/README.md#black--gold-v3).

## Cursed Deck V3 · Black & Gold — concept approved, implemented

Player reported poor readability on actual V2 Table/Fate screenshots and approved Black & Gold on 2026-11-26. The shared front is now a dark matte #211C19 surface with thin bronze rules, #E8CB95 headings/actions and #E5DBC4 descriptions. Larger fitted Table copy, gold revealed Fate titles, light event costs/restrictions and reward modifiers share the palette. Keep the original illustrations, hit areas, V2 backs/unknowns and approved non-card cinematic plates. Godot 4.7.2: 26/26 targeted tests (2605 assertions), D315/D316/D274 smoke PASS. Native framebuffer blocked locally; player visual acceptance pending. [QA](qa/cursed_deck_v3/README.md).

## Cursed Deck V2 · historical baseline, front superseded by V3

The player rejected the gold-edged V1 runtime appearance as visually mediocre and approved the replacement [Cursed Deck V2 board](../assets/source_archive/cursed_deck_v2/approved_reference.webp) on 2026-11-26. The shared native skin now renders weathered gray-beige physical paper with thin printed ink borders; original illustrations and localized live text remain separate. The matching dark moon-seal back and unmarked unknown texture replace the old live backs. Cards use quiet ink-action rules and subdued hover/keyboard-focus/selected outlines instead of heavy buttons. Table, inspection, known/unknown live Fate cards, 24 event routes, normal/bonus development, elite trophies and death wager use the same family. The original printed generic future slots and sealed XIII remain in the established Fate background; empty discard uses the neutral back to cover the painted example in the live layer, hidden art wells are no longer visible, and small titles can use two lines. Merchant cabinet and Wizard Wager retain approved non-card surfaces. Existing hit areas, artwork, data, gameplay and confirmation semantics are unchanged. Godot 4.7.2: 25/25 targeted tests, 2061 assertions; D315/D316/D274 headless PASS. Native framebuffer/player acceptance pending. [QA](qa/cursed_deck_v2/README.md). Combat Report V1 visual acceptance remains separate.

## Combat Report Visual V1 · production implementation

The player approved the exact archived concept on 2026-11-26. The campaign «РАЗБОР ПРИКАЗОВ» now mounts a centered, text-free leather/bronze/vellum journal over the actual battle result, with live class emblems, encounter title and per-hero wave/time events. Mouse/keyboard scrolling, single dismissal and focus return retain existing victory/reward and defeat/Last Deal routes; Classic remains unchanged. Executor journals are finalized once at combat end rather than on inspection. Godot 4.7.2 targeted validation: 19/19 tests, 208 assertions; native render in CI/user acceptance remain to be verified. [QA](qa/combat_report_v1/README.md).

## Interface Polish 2.0 · accepted in main

All three player-approved concepts (Pause Menu #159, Card Inspection #160 and Combat HUD #161) are merged into main. Combined Godot 4.7.2 tests: 32/32, 483 assertions; D274/D316 smoke PASS. The implementation-only integration follow-up also removes subpixel rounding fragility in the reader geometry test. No mechanics changed. CI #161 passed; on 2026-11-26 the player expressly accepted all three integrated interfaces in local Godot. [Regression route and next visual approval gate: Combat Report Visual V1](HANDOFF.md).

## Pause Menu Visual V1 · Interface Polish 2.0

The user approved the V1 concept and the production RunMenu now uses its isolated pause plate over the current scene. Five live actions, checkpoint restrictions, save/load behavior and confirmation remain intact. Godot 4.7.2: 14/14 targeted and save regression tests. [Reference and QA](qa/pause_menu_v1/README.md). Player accepted the integrated result on 2026-11-26.

## Wizard Wager Visual V1 · approved in main

The optional «Ставка Волшебника» offer now has its own approved isolated two-sided contract plate over the existing Table. Live text explains +25% enemy damage while debt is active, double normal loot and the «Жертва» order. Accept/refuse retain original RunState handlers; the modal owns keyboard focus. [Reference, layout and QA](../assets/source_archive/wizard_wager_v1/README.md). Merged [PR #158](https://github.com/zampolit73/Misdeal/pull/158) at `e9129d26`; player explicitly accepted the result on 2026-11-26. Preserve this presentation. The separate full Act I control run remains outstanding.

## Card Inspection Visual V1 · Interface Polish 2.0

The player approved the two-column reader concept. The shared Table/Reward modal now uses the isolated leather/bronze and vellum plate, enlarged original DS3 front, live title/type/copy and optional scrollable notes. Escape, close, outside click, keyboard/mouse scroll and focus return remain intact; no changes to mechanics or hidden outcomes. Godot 4.7.2: 3/3 targeted tests (44 assertions), D274/D316 smoke pass. [Reference and QA](qa/card_inspection_v1/README.md). Player accepted the integrated result on 2026-11-26.

## Final Visual Audit 1.0 · пакет исправлений P1

Четыре P1 реализованы и слиты в main через PR #157; P2-06/07 исправлены, P2-05 оставлен на нативную приёмку. 26/26 целевых и регрессионных тестов Godot 4.7.2. Сохраняются утверждённый арт, правила, цены, сохранения и текущий UI. Нативные кадры после правок, контрольный F5 и финальная оценка ещё не подтверждены. [Реализация, доказательства и остаток](FINAL_VISUAL_AUDIT_1_0_FIXES.md).

## Combat HUD Visual V1 · Interface Polish 2.0

The player-approved live active-orders panel is implemented with the existing V4 role emblems and DS3 materials, compact living-hero rows, real stage/tactic/timer and a separate real transition strip. Preparation, arena, units, objectives, combat logic and Classic mode remain unchanged. Godot 4.7.2: 15/15 targeted and planning regression tests, 166 assertions. [Concept and QA](qa/combat_hud_v1/README.md). Player accepted the integrated result on 2026-11-26.

## Final Visual Audit 1.0

Визуальная оценка первого акта на `d4b94d2b` — 8,1/10. Готов к управляемой демонстрации. Зафиксированы 4 P1 и 3 P2, подтверждённых P0 в проверенных сценариях нет. В Godot сняты все 24 стартовых экрана событий и актуальные кадры Врат оссуария и XIII. [Результаты и план исправлений](FINAL_VISUAL_AUDIT_1_0_HANDOFF.md).

## Reward Cinematics 1.0 · Death Wager Visual V1.2

The real Death Wager reward uses the approved V1.2 composition and the live relic catalog. It shows the active debt warning, the current extra-development progress and the existing gold alternatives when relics run out or development is capped. [Native QA](qa/reward_death_wager_v12/README.md)

## Camp Rest Visual V2

The stops after IV and XII use the approved camp plate and three live action cards. The view reads party HP, the oath-adjusted treatment, the chosen hero’s actual training offer and the stocked rite. [Native QA](qa/camp_rest_v2/README.md)

## Intro Visual V2

Intro V2 uses six untouched plates and live dialogue. The sixth frame moves the scene from the old hero’s home into the existing selection hall. [Native QA](qa/intro_v2/README.md)

## Hero Selection Visual V2

Hero selection uses the approved retouched plate and original D413 portraits. Focus and preselection stay separate from the existing protagonist confirmation. The charter uses the existing Archive unlocks. [Native QA](qa/hero_selection_v2/README.md)

## Main Menu Visual V2

The main menu uses the approved retouched background, original logo and four native buttons. The same save, new-game and Archive handlers remain in use. [Native QA](qa/main_menu_v2/README.md)

## Merchant Visual V2

The merchant after VIII uses the approved retouched scene. Its five offer positions are driven by the saved stock, with current prices and status. Card-event merchants retain their current presentation. [Native QA](qa/merchant_v2/README.md)

## Reward Cinematics 1.0 · Hero Development approved in main

The player accepted both development modes after PR #150 merged into main. Major and bonus upgrades use the approved Hero Development plate, actual role art and data, and one to three selectable offers. The empty bonus still pays 60 gold. [Native QA](qa/reward_development_v1/README.md)

## Reward Cinematics 1.0 · Elite Artifact approved in main

The player accepted the production Guardian Trophy screen after PR #149 merged into main. Crypt Guard rewards use the approved Guardian Trophy plate. The scene shows up to three actual eligible relics or the existing empty-cache payout. [Native QA](qa/reward_elite_v1/README.md)

## Reward Cinematics 1.0 · Normal Loot approved in main

The player accepted the production Normal Loot screen after PR #148 merged into main. Normal Loot uses the approved 1280×720 plate. The live gold amount follows the existing multiplier, and the wallet refreshes after a single claim. [Native QA](qa/reward_loot_v1/README.md)

## Run End Visual V2 · approved in main

The player tested and accepted the production victory and defeat screens on 2026-11-25 after PR #147 merged into main. Victory and defeat now use the approved 1280×720 plates. The live screen displays the run results, companion fates, relics, upgrades and Last Deal. [Godot QA](qa/run_end_visual_v2/README.md)

## Event Choice Visual V3.2 · approved in main

The player accepted the production rollout on 2026-11-25 after PR #146 merged into main. All 24 Act I event choice screens are approved. The approved V3.1 palette is the default for all 24 Act I events in V3.2: 23 through ActChoice and one through WhisperingWell. Godot 4.7.2 booted all 24 production routes and verified that every visible decision used the shared finish. The 1280×720 visual review covered three and four decisions and locked choices.

## Table Interface V5.1 · approved in main

The player accepted the production result after PR #144 merged into main. This closes the Table Interface V5/V5.1 visual milestone. The live table styling pairs matte wood and muted bronze with the existing journal, Memory window and grimoire. Status and Wizard text wrap, and the compact Fate Spread and Hold controls share the palette. Archive browsing preserves the active deal. [Approved reference and native review](qa/table_interface_v51/README.md)

## Wizard Archive Visual V2 · fully approved in main

The player tested and approved Challenges Visual V2 after PR #142 merged into main. All four archive tabs are now visually approved and released: Reliquary V2.1, Bestiary V2, Run Chronicle V2 and Challenges V2. Challenges displays three hero styles, four achievements and five oaths on the supplied cabinet plate. Seals and counts use existing archive data. Available oaths and victories on those oaths are shown separately. [Reference and native screenshots](qa/challenges_visual_v2/README.md)

## Run Chronicle Visual V2 · approved in main

The player approved Run Chronicle Visual V2 after PR #141 merged into main. The Chronicle places five live run records per page on the supplied plate. Details show the reached card, party, owned relics, style, oath and Last Deal from the existing profile. Godot 1280×720 captures cover empty history, XIII victory, defeat and page two. [Art packet and native review](qa/run_chronicle_visual_v2/README.md)

## Bestiary Visual V2 · approved in main

The player approved Bestiary Visual V2 on 2026-11-24 after PR #140 merged into main. The Bestiary uses the supplied 4×3 cabinet variant. It shows the 26 existing entries over three pages with live profiles, UnitData text and approved combat portraits. The Reliquary V2.1 art is approved in main. [Reference, Godot captures and QA](qa/bestiary_visual_v2/README.md)

## Ossuary Gate · visual audit

Current Godot 4.7.2 frames on `d4b94d2b` show low haze around the rear portal during preparation and at combat start. The start frame also records an overlapping bellkeeper label. [Audit evidence and follow-up](FINAL_VISUAL_AUDIT_1_0_HANDOFF.md).

## Living Arenas V4.1

Six arenas add readable flame, ember, smoke and stained-glass motion during preparation and combat through the existing shader. [Native sequences](LIVING_ARENAS_V4_1.md)

## Living Arenas V4 Lite

Six arenas reuse the existing backdrop masks for local reactions to combat start, wave II or victory. [Coverage and native frames](LIVING_ARENAS_V4_LITE.md)

## Bone Warden XIII · throne intro

XIII opens with a 1.95-second rise from the throne, then hands off to Combat Planning in front of the empty throne. Click, Enter, Space or Esc skips to preparation. The original combat Warden takes over from his normal deployment position. [Godot verification](WARDEN_INTRO.md)

## Gameplay 2.0 · Wizard Archive

The main menu opens four archival sections. Each hero unlocks a distinct starting style by winning XIII, and five Wizard oaths form an opt-in difficulty ladder. Run save schema 3 keeps active settings and the independent archive retains long-term progress. [Rules, migration and native QA](GAMEPLAY_2_0.md#package-c--wizard-archive-and-new-runs)

## Gameplay 2.0 · Builds & Rewards

Act I has 13 relics. Conditional combat effects and the existing upgrades support blood, defense, Mage splash and Wizard economy builds. Dossier, Reward, the merchant and event results expose live effects and stat changes. [Catalog and QA](GAMEPLAY_2_0.md#package-b--builds--rewards)

## Gameplay 2.0 · Core

Heroes carry their wounds between fights and recover 25% of maximum HP after each victory. Rest stops after IV and XII and the merchant after VIII run outside the Fate Spread. The victory and paid Last Deal checkpoints retain health and handle old save slots. [Rules and QA](GAMEPLAY_2_0.md)

## Combat Audio V2

Act I battles use processed CC0 foley and quiet location beds from combat start through the result fade. The approved footsteps and the UI and Travel palette keep their original cues. [Sources](audio/THIRD_PARTY_AUDIO_LICENSES.md#combat-audio-v2)

## Act I sound cues

Live scenes use additional UI, Combat and Ambience cues. Arena openings use short faded excerpts by location family. The old D374 audition loops remain opt-in. [CC0 sources](audio/THIRD_PARTY_AUDIO_LICENSES.md)

## Event Choice Visual V2

All 24 Act I events use the approved bronze and burgundy decision frame, with separate parchment for the action and its effects. ActChoice and WhisperingWell share the skin and allocate more parchment to long descriptions. Live prices, restrictions, outcomes and mouse/keyboard controls still come from the original events. [Coverage and native gallery](EVENT_CHOICE_UI_VNEXT.md)

## D420 V2 — released in campaign

The player approved D420 V2, and PR #126 shipped in `d841d089`. All 24 new enemy animation packs are active by default in all 22 Act I encounters. The F6 gallery keeps both versions for comparison. [Review and native evidence](ENEMY_VISUAL_POLISH_V2_REVIEW.md) · [Production CI](https://github.com/zampolit73/Misdeal/actions/runs/44714818399)

## Living Arenas V3 — Act I coverage

The shared BattleBackdrop resolves all 22 encounters across 16 original paintings. The Ossuary and Death Wager atmospheres use distinct masks on a shared painting. QA Hub can compare, pause and replay all 17 profiles in the real Battle. [Implementation, coverage and checks](LIVING_ARENAS_V3.md)

## Living Arenas V2 — campaign rollout

PR #124 delivers local haze, dust and source lights for Last Bell, Ossuary Gate and Bone Warden XIII. The Warden's original phase transition ramps the backdrop effect. The shared Ossuary painting keeps its original presentation in Death Wager. QA Hub has a dedicated ЖИВЫЕ АРЕНЫ tab. [Implementation and native checks](LIVING_ARENAS_V2.md)

## Act 1 gameplay audit — static risk review and F5 playtest plan (2026-11-19)

Inspected live `main` at `28050652` and current encounter/progression/planning resources. A detailed [Act 1 gameplay audit and playtest plan](ACT1_GAMEPLAY_AUDIT_2026-11-19.md) now defines three real protagonist F5 runs, targeted F6 matched comparisons, event-choice/Travel pacing review, and Bone Warden XIII variants. Historic v25 Knight solo/duo/trio and Hunt imbalance are explicitly **unconfirmed on current Combat Planning main**. **No new human full run, balance measurement, gameplay change or art revision was performed.** Next step is evidence collection, not an automatic rebalance.

## Cinematic Travel Act 1 — final player acceptance (2026-11-19)

The player explicitly confirmed that all Travel scenes are satisfactory after the final 24-event coverage audit. **24/24 unique Act 1 event scenes are accepted and complete**: earlier seven + Batch 02 seven + Batch 03 ten (72 coded Batch 03 outcomes). Do not reopen their visual production unless a new concrete problem is reported. This is distinct from completion of a full human random campaign playtest. The already-released Combat Planning 1.0/Visual V4 across 22 combat encounters is also accepted. The next proposed focus is a full Act 1 gameplay playtest and balance/UX assessment; it is **not yet completed**. [New-chat context](NEXT_CHAT_HANDOFF_2026-11-19.md)


## Cinematic Travel Batch 03 — released (2026-11-19)

The user approved production rollout. Ten Act 1 locations and 72 resolved event outcomes now use Travel V2 in `main`, with character, companion, NPC and prop scale calibrated against the environment. Open the QA Hub to preview the batch or follow the normal event route in the campaign. [Merged PR #119](https://github.com/zampolit73/Misdeal/pull/119) · [Runtime and QA contract](TRAVEL_BATCH03_REVIEW.md)

## Combat Planning 1.0 — production (2026-11-18)

The shared campaign Battle uses the approved Visual V4 dock by default, with one to three independent orders per hero. All 22 authored combat encounters use it, including Iron Wall and Bone Warden XIII. The F6 comparison pilot opts out of the campaign controller. [Merged PR #117](https://github.com/zampolit73/Misdeal/pull/117)

«Классика» restores the original orders, including one-use Sacrifice and Defiance. Between fights, the running session can retain encounter-independent drafts. Enemy assignments are local to their encounter and wave. Existing slots load with a safe single Assault order.

Godot 4.7.2 passed 313 GUT tests and the 22-encounter campaign smoke. Live engine route checks covered victory through reward and table, both Last Deal choices and Continue from a prior-version save. [Release contract and CI](COMBAT_PLANNING_ROLLOUT.md) · [Native captures](qa/combat-planning-release/README.md)

# Misdeal — current project state

## Production release: 2026-11-17

The user approved the final result and explicitly authorized production merge. [PR #114](https://github.com/zampolit73/Misdeal/pull/114) and [PR #115](https://github.com/zampolit73/Misdeal/pull/115) are merged into `main` at runtime release commit `c1bba4007198e1bac14fb9e4ae20f9d65ef1181c`. All earlier review-only/pending notes for this delivery are superseded.

- **Batch02 V2:** seven new locations and31 real outcomes through existing Travel V2. Actual event choices/RNG/purchases select the presentation without repeated effects or new save fields.
- **Broken Crown:** exact approved smaller crown, armour, sword and candles in all four outcomes. Party near-height330 and the approved up-right route into the garden opening are locked. Original V2 masters remain unchanged for rollback.
- **QA Hub:** searchable cards, events, Travel, combat, animations and interface tools; separate historical archive. Solo/duo/trio, gold/recruitment/upgrade setup; F9 replay, F10 return, F11 hide toolbar. Initial F6 startup and isolated run/memory profiles are covered.
- Existing Pilot11 outcomes, earlier unique Travel scenes, D412 atlases, Wizard/table, approved card art, gameplay, balance and saves remain preserved.

## Verified release

[Final-head full RELEASE CI passed](https://github.com/zampolit73/Misdeal/actions/runs/44058109794) on `f70f2a3b`; merged runtime tree is identical. Local Godot4.7.2: **301/301 GUT,77,821 assertions**, selector18/18, original279 asset hashes plus approved crown provenance. Native31/31 Event→Travel→Table routes, Pilot11/11, crown solo/trio movement/soles, QA launch/return/profile isolation, battle/animation/UI/save/memory and Living Arenas checks passed. Native PNGs and logs are retained by Actions; [crown outcomes](qa/crown_small_props/README.md), [route](qa/crown_road/midway.jpg), [hub](qa/qa_hub/travel.jpg).

Known existing GUT type warnings and production-route shutdown ObjectDB diagnostics are not hidden or labelled as a leak-free certification. No claim of a complete manual random campaign.

## Core constraints and next work

Godot4.7.x/GDScript; 12 Fate resolutions plus Bone Warden XIII; solo/duo/trio tactical autobattler. Keep the accepted design, 24-fragment Memory Glass and save/load behavior, approved artwork/animation and timing. No new fundamental architecture or speculative redesign is authorized by this release.

Address concrete new player feedback. Further content/visual changes require a new task and the applicable approval rules. Start with [handoff](HANDOFF.md), [QA Hub](QA_HUB.md), [Travel contract](TRAVEL_BATCH02_V2.md), [design system](DESIGN_SYSTEM.md). Detailed superseded implementation notes are preserved in [the release archive](archive/2026-11-17-production-release/PROJECT_STATE.md).
