## Акт II · карточки выбора 1.0

Разрешён автономный подбор иллюстраций для вариантов выбора II. Используем общий `event_choice_presentation.gd` первого акта в существующем контроллере Южной дороги, который открывается из F5 и F6. Явные `choice_art` и `choice_preview` в каталоге связывают иллюстрацию и пояснение с устойчивым ID решения. Название, динамическая цена, доступность, численные последствия и применение эффекта по-прежнему поступают из существующих данных и правил. После подтверждения работает прежний переход в Travel; сохранение проверяется до показа результата. Утверждённая основная иллюстрация события остаётся на активном экране в роли затемнённого фона. Фон пропускает ввод, а карточки и текст рисуются выше. Событие выходит пакетом со всеми своими вариантами. [Реестр](ACT2_EVENT_CHOICE_CARDS_PROGRESS.md).

## Кампания I→II · production checkpoint v4

Один слот: I по прежней schema 3, переход в II только от валидного завершённого I source; до landing source остаётся на диске без смены схемы. В v4 полный source неизменяем, тот же UID и RunState, отдельный актовый route RNG/remaining/offered/active/history/facts/debt/defeat/boss/ending. Контрольные точки строго перед показом последствия: выбор карты, подтверждённая formation до боя, event/победа (следующая раздача уже материализована), Last Deal offer/платёж/defeat, эпилог/финал. Не сериализовать combat/frame/timer: прерванный бой начинает заново с подтверждённой карты; завершённый фильм не повторять при загрузке. Source/предыдущий exact checkpoint guard, SHA256, проверенный temp, .bak, rename; ошибка записи откатывает эффект и оставляет действие доступным. Act I старые версии и F6 остаются отдельными. Last Deal и готовые приказы не сбрасываются, используются штатные цены и эффекты, новых клятв/цен II не введено. В существующий архив записывается вложенный II result под тем же UID; существующие I достижения сохранены. [Контракт и QA](qa/act2_gateway_handoff/CAMPAIGN_SAVE_V4.md).

## Кампания I→II · перенос одного забега

Игрок одобрил точный carryover: герой/отряд/HP, золото, реликвии, улучшения, решения, без бесплатного лечения; новая актовая раздача I–XII + XIII. Первый этап — F6, не live. `ACT_LOCAL` содержит только завершённое локальное состояние акт I; весь source checkpoint отдельно и без алиасов. Used last deal/hold, paid penalty, next battle orders, судьбы/Джек, run-wide эффекты и UID не получают сброс. Готовый карточный mark завершается со старой картой; при незакрытом флаге долга I используем уже существующий ×2 multiplier на первой положительной обычной награде II, затем clear и штатное погашение отдельного numeric road debt. Это техническая интерпретация непрерывности, а не утверждение нового баланса. Не угадывать исторические HP; отклонять недостоверный checkpoint. Живые схемы save/resume, oath/Last Deal в II и агрегированные хроники требуют отдельной реализации, см. [QA](qa/act2_gateway_handoff/CAMPAIGN_ENTRY.md).

## Акт II · Travel II — закрытие технической интеграции

В полную F6 добавлены лишь точные поддерживаемые №5/6 branches Batch 8, строго после реального resolve; общая система плееров и fallback остаются без изменения. 24/63 — полнота событийных фильмов в dev, не разрешение включать их в кампании. Реальные взаимосвязи проверяются через фактически выбранные события и настоящий результат боя, не синтетические флаги; контрольная победа для проверки долга отдельно от естественного маршрута. Нативная визуальная приёмка ведётся по [единому чеклисту](qa/TRAVEL_I_II_NATIVE_REVIEW.md); неизвестное не помечать принятым.

## Акт II · Travel II — ранняя дорога (Batch 8)

Отдельный F6 №5/6, точные исходы wager/refuse, take_ration/pay_for_family/leave. Ставка — ровно +6 золота и долг 9, флаг wheel, не дополнительное списание и не полная реконструкция оси. Сцена с хлебом использует точный gateway-арт и ранее готовый empty-hand Gart; семья получает хлеб только в paid outcome, loose loaf и кошель на реальных ящиках (без летающих предметов и прилипания к щиту). Результат лечения и свидетельство — исключительно resolver, не симулируются presentation; свидетель не документальное доказательство. Калибровка по колесу 130px/1.3м и дверному проёму 190px/2.1м. Ветка ration изображает предложение и размещение пайка, не новую анимацию захвата и поедания. Подключение отдельно по следующей команде, нативная приёмка открыта. [QA](qa/act2_travel_batch8/README.md).

## Акт II · Travel II — подключение седьмого пакета

Команда «продолжай» разрешает подключение десяти точных готовых исходов №40/41/42/45, не означает нативной приёмки. Общий player выбирает только реальный outcome ID после единственного успешного resolve; crew доступен при заработанном road_crew (как #25 tools, так и supplies после #9 iron), HP/золото/факты не дублируются в постановке. Не перерисовывать и не менять исходные профили; отдельный F6 доступен. [QA](qa/act2_travel_batch7/README.md).

## Акт II · Travel II — постановка у городских ворот (Batch 7)

Изолированный display-only кандидат №40/41/42/45. Размеры взрослых получены из измеренных предметов plate; для сидящих в телеге масштаб привязан к уровню колёс, ноги скрываются передней стенкой/ступенью, не уменьшают весь силуэт. У ночлежки изменяется расстановка героев, не их рост; платный отдых использует только живые kneel/rise, help ведёт семью к двери, pass оставляет на месте. Реальный #25 tools даёт road_crew, без него ветка crew недоступна; plank означает работу у моста, а не полностью анимированную реконструкцию. Гарт сохраняет идентичность утверждённого лица; evac готовит статичную тележку с пассажирами, stay фиксирует отряд в сцене и не показывает уход. Без изменения моделей состояния/правил; интеграция отдельно по следующей команде. [QA](qa/act2_travel_batch7/README.md).

## Акт II · Travel II — подключение шестого пакета

Команда «продолжай» разрешает интеграцию уже подготовленных точных девяти исходов в полную тестовую F6 без новой визуальной правки. Единственный resolve остаётся в колоде; книга и список показываются только в соответствующих реальных outcome, неполученные факты не симулируются presentation. Контролируемый тест №29 вызывает реальные death signals с combat_elapsed 8.99/9.0; это проверка границы и интеграции, не естественный плейтест. Нативная приёмка открыта. [QA](qa/act2_travel_batch6/README.md).

## Акт II · Travel II — Batch 6 освобождение и дорожные поборы

Изолированный пакет №34/36/37: физический масштаб по колесу 130px/1.15м, стойке ворот 342px/1.85м, столу 206px/0.95м; движение NPC сохраняет высоту по текущему положению стоп и порядок слоёв. Только точные исходы меняют позу и props. Для book нет предыдущего отдельного спрайта: новый по точному #29 и #37, настоящий результат боя задаёт resolver, не поддельный флаг. Для list переиспользован точный #23 parchment, для rent прежняя телега. Не объявлять нативную визуальную приёмку без F6 игрока. [QA](qa/act2_travel_batch6/README.md).

## Акт II · Travel II — подключение пятого пакета

«Продолжай» разрешает перенос девяти точных исходов №27/28/32 в полную F6, не означает подтверждённую нативную проверку. Общий player получает уже разрешённый outcome ID (не choice ID), реальный состав и текст результата; переключение на новые фильмы происходит перед старым RED_TRAVEL, который сохранён как fallback для речных карт. При пропущенном или неготовом слое результат не переигрывается. Ни цена ведомости, ни выдача факт-флагов, ни лечение, ни условие колеса не дублируются в presentation. [QA](qa/act2_travel_batch5/README.md).

## Акт II · Travel II — речной пакет и физический масштаб

№27/28/32 изолированы до разрешения интеграции. Калибровка взрослых по предметам plate (стол 181px/0.95м, койка 100px/0.70м, колесо 240px/1.50м), глубина и опоры определены отдельно, foreground писаря — точные пиксели plate. Для ведомости различать choice ID и outcome ID; C вызывает настоящий #6 для скидки, а ремонт добирает прежнее колесо через настоящий #1. Вся постановка presentation-only; при отсутствии разрешённых веток или слоёв не мутировать состояние. [QA](qa/act2_travel_batch5/README.md).

## Акт II · Travel II — подключение четвёртого пакета

«Продолжай» после коррекции масштаба №23/25/26 — разрешение на подключение восьми точных исходов в тестовую полную F6, не доказательство нативной визуальной приёмки. Слой представления получает только завершённый resolver outcome, не выдаёт артефакты, не расходует золото или HP. Условные исходы #25/#26 требуют фактических gates resolver. Предыдущие source plate/cels и масштаб сохраняются. [QA](qa/act2_travel_batch4/README.md).

## Акт II · Travel II — человеческий масштаб и передний план

В каждом новом plate сначала измерять узнаваемые предметы (дверь, стол, прилавок, колесо), фиксировать их размеры и линию опоры; затем калибровать взрослых NPC и рост каждого героя на той же глубине. Референсы в Batch 4: стол 150 px / ≈0.95 м, колесо 132 px / ≈1.10 м, дальняя кромка прилавка 145 px / ≈0.90 м; это рабочие оценки художественной перспективы, не физические размеры мира. Не уменьшать отряд ради места — изменить стопы, интервал и глубину маршрута. Визуальный контакт с предметом подтверждать композицией, а не только проверкой относительных размеров NPC/героев. Неподвижные непрозрачные передние части мебели — Polygon2D с UV точных пикселей plate, между слоями актёров/предметов, без дубликата bitmap. [QA](qa/act2_travel_batch4/README.md).

## Акт II · Travel II — постановка Batch 4

№23/25/26 используют точные внутренние лица как визуальные референсы, а новые clean plate и независимые cels — только в отдельном F6. Supplies не создаёт новое железо: переиспользует точный предмет №9, прежний выбор разрешается штатным resolver. Gear отображает защитный талисман, но выдача shieldbond остаётся исключительно в истинном resolve. Смена NPC поз дискретна, transfer cels и состав не подменяют факт события; проход мимо не списывает золото. [QA](qa/act2_travel_batch4/README.md).

## Акт II · Travel II — подключение третьего пакета

Команда игрока «продолжай. все ок» разрешает перенос точного лесного кандидата в полную F6. Переиспользовать presentation-only плеер Batch 2 с выбранным data-source script; титул из авторитетного каталога. Единственное изменение состояния — штатный resolve. Нативная QA не утверждается автоматически. [QA](qa/act2_travel_batch3/README.md).

## Акт II · Travel II — постановка лесного пакета

№16/20/21 использовать точные внутренние карты как визуальные референсы, чистый лесной фон и независимые слои. Общие проверенные data-source hooks Batch 2 переиспользовать без изменения его профилей. Платный отдых — только оригинальные утверждённые living kneel/rise cels, без death; NPC остаются на опорах, смена поз без имитации ходьбы. Огонь в реальном кольце, семья под кровлей, отряд не скрывает действие. Отдельный F6 до подключения. [QA](qa/act2_travel_batch3/README.md).

## Акт II · Travel II — подключение второго пакета

Команда «продолжай» трактуется как согласие на перенос готового точного пакета №10/11/14 в изолированную полную F6-колоду, не как подтверждение native QA. Единственный resolve остаётся у колоды, фильм только отображает факт/состав, выводит итог и завершает один раз по времени либо кнопке. Независимый motion F6 и все исходные арты остаются неизменными. [QA](qa/act2_travel_batch2/MOTION.md).

## Акт II · Travel II — постановка второго графического пакета

Для №10/11/14 использовать самостоятельные широкие подложки по точным принятым лицам, оригинальные NPC/props, существующий правонаправленный HD-отряд. У NPC отдельные опоры стоп, в сложных позах (стул, механизм, весло) — ручные anchors. Телега остаётся на месте при подготовке, не имитировать ходьбу статичного помощника. Лодка, передний борт, гребец и пассажиры смещаются вместе, походка прекращается после посадки. Мельница запускается только после двух настоящих repair-исходов. Отдельный F6 до нативного отзыва; не менять правила и карточки. [QA](qa/act2_travel_batch2/MOTION.md).

## Акт II · Travel II — независимые треки слоёв второго пакета

Кандидат №10/11/14 использует отдельный manifest, конечные исходы каталога и детерминированный seek. При отсутствующих слоях не проигрывать фильм и не резолвить событие в motion F6. При sail движение лодки общее для пассажиров, без шагающих на палубе юнитов. Утверждённые карты не использовать как фон с дублированными NPC. Нативную приёмку не заменять статической сверкой.

## Акт II · Travel II — предварительная постановка второго пакета

Для №10/11/14 подготовить все 9 фактических исходов, включая условный restore_iron, не создавать ложных эффектов при pass. Раскадровка отдельно от игрового маршрута; до готовности оригинальных слоёв и QA не заменяет полноценную Cinematic Travel.

## Акт II · Travel II — направление и свободная зона действия

Точные утверждённые HD side-кадры всех трёх героев смотрят вправо. Отражение определяется знаком горизонтального движения; при ожидании герои смотрят на NPC. Профиль каждой локации определяет сторону подхода, границу защищённой зоны и расстояние в колонне; подход, обмен и выход не перекрывают действие силуэтами отряда. Для №1/9 подход справа, №7 слева, выход по той же свободной дорожке после разворота. QA проверяет непрозрачные границы реальных текстур, а не только координаты стоп. Не изменять общие атласы и постановки Act I.

## Акт II · Travel II — контракт первого пакета

Анимация только после успешного resolve, получает точный ключ результата и реальный текущий состав, не пишет в RunState. Отдельные данные постановки, повторяемый seek, чистая plate и независимые персонажи/предметы. Существующие HD-герои; стопы задаёт активный оригинальный кадр, размеры — профиль локации и рост. F6 полного акта используется как кандидат; при недоступной анимации результат сохраняется и предлагается следующий расклад. Нативная приёмка не заменена headless. Карты, бои, экономика, сейвы и Act I не переделываются. [QA](qa/act2_travel_batch1/README.md).

## Акт II · 11 боевых типов, разнообразие составов

По решению игрока добавить копейщика p и головореза d в общую F6-колоду. Копейщик использует native range 96/min_range 55 и melee; головорез speed 112, переоценка цели 0.35 с, приоритет ближайшего живого Ranger/Mage, перехват Knight в 100 px, затем штатная цель. Не менять фундамент автобоя. 7 дополнительных составов: №4 cp, №8 ds, №15 p/c, №31 ks, №33 sm, №38 cb, №43 cd. Сохранить целевых носильщиков, сроки, награды, волны, арены и арт. У №33 уточнить текст, остальные поля неизменны. Все новые механики используют существующие правила/ресурсы. Нативная визуальная и балансная приёмка отдельно. [QA и происхождение](qa/act2_enemy_diversity/README.md).

## Акт II · вторая партия — общий состав и боевой адаптер

По команде «продолжай» подключить точные существующие роли в изолированный полный F6-забег: №3 ks, №18 ts, №35 s/f, №44 sb/cc. Единственный источник составов — каталог, механик — `act2_deck_battle.gd`; все review сцены наследуют его. Силок, аура, нативный splash и UnitData сохранены. Без изменения других составов и правил, переходов, артов/геометрии, Гарта и кампании. Не считать это подтверждением нативного визуала или финального баланса. [QA](qa/act2_enemy_roles_batch2/README.md).

## Акт II · второй пакет из четырёх живых ролей

Реализовать локальные кандидаты: ловчий №18 (видимый одноразовый силок 1.2 с подготовки, ×0.55 скорости на 1.8 с), рубака №3 (сильный одиночный удар, интервал 1.95), поджигатель №35 II (72 px/55% splash, min_range 80, без DOT), знаменосец №44 (185 px, ×0.8 интервала живых союзников, без самобаффа, приоритет «Охота»). Изолировать правила в F6-сцене до приёмки; не менять стандартные составы и не вводить фундаментально новую систему статусов/проджектайлов. №31 пока прежний; не замещать целевого носильщика. [QA](qa/act2_enemy_roles_batch2/README.md).

## Акт II · дозорный и полевой лекарь — единый состав колоды

После команды «продолжай с последней точки» перенести точные ранее подготовленные UnitData и атласы в штатные №17/39 (a, исходный target 0) и №24 (m во второй волне). Уведомления и контрмеры сохраняются из пилота; 8 с, резерв 1/2, награды, флаги, позиции, остальные бои и Гарт неизменны. Токены в каталоге определяют роли, F6 review наследует тот же адаптер; новых независимых веток правил нет. Это подключение в изолированный пробный забег II, не включение в кампанию, и не подтверждение просмотренного игроком нативного окна или окончательного баланса. Следующие новые механики (ловчий/рубака) обсуждаются отдельно. [QA](qa/act2_enemy_roles_pilot/README.md).

## Акт II · Гарт должен быть полноценным финальным испытанием

После нативного отзыва «Гарт очень лёгкий» локально усилить XIII, не менять фундамент автобоя или визуальный размер человека. Единственный ресурс g, одинаковый в полной колоде и F6: 340 HP, 22 урона, интервал 1.0, ход 78, дальность 60, splash 72/0.45. При половине HP — однократная ярость ×1.25/×0.82/×1.15; существующая логика удара/фазы с явным независимым opt-in `has_enrage_phase`, без Act I summons и без смены волн. Разведение героев и выбор цели — контрмеры; игрок получает предупреждение до боя и между волнами. Не выдавать победу headless за человеческий плейтест. [Данные](qa/act2_gart_animation_pilot/README.md).

## Акт II · XIII фон подключён, боевой Гарт — отдельный комплект

Команда «продолжай» означает приёмку точного существующего фона XIII и геометрии, не доказательство просмотра native F6. Все 22 поля штатной колоды индивидуальны. Боевой образ Гарта берётся из XIIIB и принятого мельничного эпизода: человек, короткий топор, без щита, шлема или скелетных эффектов. Отдельный 25-кадровый атлас и `gart.tres` в изолированном F6 заменяют только слот g, без изменения параметров, веток, размеров коллизий, механик или статуса boss в UnitData; обычная колода меняет g после принятия пакета. [QA](qa/act2_gart_animation_pilot/README.md).

## Акт II · последние обычные арены 39/43/44 подключены

Команда «продолжай» трактуется как согласие на перенос точных фонов и геометрии, без отдельного доказательства просмотра окна. Все 21 обычных боя имеют собственные арены. XIII — отдельный F6 по выбранному XIIIB; сохранить обе ветки резерва, не менять боевой образ/оружие/статы Гарта в пакете фона. [QA](qa/act2_arena_gart_pilot/README.md).

## Акт II · ярмарочные арены 33/35/38 подключены

Команда «продолжай» после пакета трактуется как согласие на перенос точных фонов и геометрии в штатный F6 deck; отдельного подтверждения просмотра нативного окна нет. Последние обычные кандидаты 39A/43A/44B — отдельный F6, без замены исходных карт, параметров боя, цели №39 (8 с), резерва и волны №44. XIII — отдельно; не утверждать автоматически образ/оружие Гарта вместе с ареной. [QA](qa/act2_arena_city_pilot/README.md).

## Акт II · арены 22/24/31 приняты

Игрок подтвердил предыдущий пакет («всё ок, продолжай»). Перенести точные ресурсы и прежнюю геометрию в штатный F6 deck. Следующий пакет 33/35/38 из утверждённых карточных лиц; никаких изменений боя, включая прежнюю вторую волну №35 и обе расстановки №38. Пожар на подложке — визуал, не новая игровая опасность. [QA](qa/act2_arena_free_fair_pilot/README.md).

## Акт II · лесные арены 17/18/19 подключены

Команда игрока продолжать после пакета лесных арен интерпретирована как согласие на перенос точных ресурсов и прежней ходовой полосы в обычную колоду. Отдельного подтверждения нативного визуального теста нет. Правила, спрайты и исходные карточки неизменны. Следующие 22/24/31 — кандидаты с различными материалами пола, без добавления перепадов высот и ловушек в механику. [QA](qa/act2_arena_stone_road_pilot/README.md).

## Акт II · приняты исправленные мельничные арены

Игрок подтвердил 12/13/15 в версии scale-v2. Подключать точные ресурсы и стандартную принятую ходовую полосу в обычной колоде; новую серию строить по тем же нативным пропорциям. Лесные №17/18/19 остаются отдельными кандидатами. [QA](qa/act2_arena_red_sails_pilot/README.md).

## Акт II · мельничные арены 12/13/15 — исправление масштаба

Масштаб архитектуры выводить из реальной высоты видимых спрайтов, не менять принятый масштаб персонажей для компенсации фона. Проектировать ходовую полосу по экранным стопам, учитывая сдвиг UnitsLayer (20,96) + FLOOR_CONTACT_Y=36. Для исправленного пилота: Rect2(110,310,1060,132) → Rect2(130,442,1060,132). Новые фоны — кандидаты, а не утверждённая замена; ждать native F6. [Пропорции и QA](qa/act2_arena_mills_pilot/scale_v2.md).

## Акт II · первые три индивидуальные арены приняты

Приняты точные изображения и ходовая зона пилота №3 / №4 / №8. Подключение по ID карты, единая маршрутизация подложки и пола; при отсутствии ресурса сохранять старую подложку и геометрию. Врагов, таймеры, награды и исходники карт не менять. [QA](qa/act2_arena_pilot/README.md).

## Акт II · все карточные лица утверждены

Игрок утвердил 43A / 44B / 45B / XIIIB. Точные панели используются во всех трёх представлениях; 45/45 обычных + XIII готовы. Принятый внешний вид Гарта и выбранная панорама XIII — исходный визуальный ориентир для будущей арены и боевого образа; не менять механику и не перерисовывать эти карточки. Оружие/боевые особенности и единая геральдика нового города требуют дальнейшей разработки; рисунок не утверждает новые правила. [Выбор и происхождение](qa/act2_southern_road_deck/free_fair_batch_4/README.md).

## Акт II · выбранные карты «Вольной ярмарки» 39–42

Игрок утвердил 39A / 40B / 41B / 42B. Точные lossless панели используются во всех трёх представлениях полной колоды; механика и остальные арты сохранены. [Выбор и происхождение](qa/act2_southern_road_deck/free_fair_batch_3/README.md).

## Акт II · выбранные карты «Вольной ярмарки» 35–38

Игрок утвердил 35A / 36B / 37A / 38B. Точные lossless панели используются во всех трёх представлениях полной колоды, механика и остальные арты сохранены. [Выбор и происхождение](qa/act2_southern_road_deck/free_fair_batch_2/README.md).

## Акт II · выбранные карты «Вольной ярмарки» 31–34

Игрок утвердил 31A / 32A / 33B / 34B. Точные lossless панели используются во всех трёх представлениях полной колоды, механика и остальные арты сохранены. [Выбор и происхождение](qa/act2_southern_road_deck/free_fair_batch_1/README.md).

## Акт II · выбранные карты «Красных парусов» 24–26

Игрок утвердил 24B / 25B / 26A. Один точный lossless WebP на карту в трёх представлениях полной колоды; остальные ресурсы, бои и Travel сохранены. Все 15 лиц V–VIII утверждены, следующий этап — IX–XII и XIII. [Выбор и происхождение](qa/act2_southern_road_deck/red_sails_batch_4/README.md).

## Акт II · выбранные карты «Красных парусов» 20–23

Игрок утвердил 20A / 21B / 22A / 23B. Один точный lossless WebP на карту в трёх представлениях полной колоды; остальные ресурсы, бои и Travel сохранены. [Выбор и происхождение](qa/act2_southern_road_deck/red_sails_batch_3/README.md).

## Акт II · выбранные карты «Красных парусов» 16–19

Игрок утвердил 16A / 17B / 18A / 19B. Один точный lossless WebP на карту в трёх представлениях полной колоды; остальные ресурсы, бои и Travel сохранены. [Выбор и происхождение](qa/act2_southern_road_deck/red_sails_batch_2/README.md).

## Акт II · выбранные карты «Красных парусов» 27–30

Утверждены 27A / 28B / 29B / 30A из неизменных листов D168. Lossless WebP с точными декодированными пикселями используются в обеих изолированных F6-сценах. Подложки событий и Travel оставлены отдельными. [Выбор и происхождение](qa/act2_red_sails/README.md).

## Акт II · завершены лица «Золотой жатвы»

Утверждены варианты 12B / 13A / 14B / 15B для карт 12–15. Три вида карточки используют точную половину одного исходного листа. [Выбор и происхождение](qa/act2_southern_road_deck/golden_harvest_batch_4/README.md).

## Акт II · третья серия утверждённых лиц

Для карт 9–11 игрок выбрал B/B/B. Подключены точные нижние половины листов из архива. [Выбор и происхождение](qa/act2_southern_road_deck/golden_harvest_batch_3/README.md).

## Акт II · иллюстрация выбранной карты

Стол, чтение и экран действия используют один источник изображения. Иллюстрация помещается без обрезки на экран действия, а варианты выбора с ценами находятся рядом. Выбранные ранее ресурсы и готовый оригинал «Хлеба с короной» переиспользуются. Для карт 5, 7 и 8 утверждены нижние половины листов B/B/B.

## Акт II · раздача Black & Gold

Рабочий F6-стол получает шкалу I–XIII и штатное чтение карты ПКМ или клавишей I. Просмотр сохраняет предложение и возвращает фокус. Для временных лиц подставлены существующие сценовые подложки. Для «Колей на юг», «Мешка под брезентом» и «Сломанного указателя» игрок утвердил A/B/A. Для лица и чтения используется один точный файл выбранной половины. [Источники и варианты](qa/act2_southern_road_deck/first_cards/README.md).

## Акт II · колода до чистового арта

В изолированном забеге Южной дороги каждый отрезок начинается с пары событий и пары боёв, остальные пары смешаны. После выбора оба предложения покидают пул. Гарт появляется после XII, а доказательство происхождения груза и транспорт открывают раздел зерна. Числа и временные бои предназначены для проверки механик. Колода и прогресс первого акта остаются отдельными. [Проверка](qa/act2_southern_road_deck/README.md).

## Акт II · Red Sails 1.0 — изолированный маршрут

Речные карты продолжают реальный результат «Хлеба с короной». Зацепка мельника снижает цену проверки и не заменяет документ. Лекарь списывает действительное золото и лечит текущие HP в пределах max HP либо регистрирует припасы будущему лазарету. Перехват книги — отдельная цель победы на настиле. На рынке раскрытие нижнего прострела опирается на штатную вторую волну и перестановку. Действующие человеческие атласы переиспользованы. Все четыре карты существуют отдельно от колоды I акта и общего сохранения. [Рабочие величины, F6 и D168](qa/act2_red_sails/README.md).

## Акт II · Golden Harvest 1.3 — первый связанный F6 отрезок (2026-11-29)

Два уже реализованных эпизода связаны в фиксированном тестовом маршруте, не имитируют 12+XIII раздачу. Состояние отряда создаётся один раз при запуске (35 золота, −26 HP каждому — QA fixture, не решение переноса из I). За победой — существующие формулы фиксации здоровья и восстановления, без выдачи нормальных наград и без live active_card; Гарт принимает эту же партию без reset, применяет прежние эффекты и сохраняет стабильный outcome. При поражении нет доступа к событию и Last Deal. Повтор после итогов порождает новую fixture, не повторную выплату/лечение. Адаптеры по умолчанию остаются прежними отдельными F6 сценами, Battle меняет только текст кнопки в opt-in isolated режиме. Никаких изменений схемы, ACT1_CARD_IDS, утверждённых артов, правил основного боя или формулы восстановления. Реальный активный перенос из checkpoint, весь пул I–IV и привязка к Раскладу остаются отдельными задачами.

## Акт II · Golden Harvest 1.2 — D168 «Два мундира» (2026-11-29)

Утверждён третий вариант: щитоносец на переднем плане, арбалетчик на колене, закат Южной дороги. Присланный пользователем PNG совпадает с оригиналом по всем RGB-пикселям; точный подготовленный 448×274 WebP сохраняется без новой генерации или цветокоррекции, [SHA и provenance](qa/act2_golden_harvest/CARD_OPTIONS.md). Только выбранный вариант в каталоге. Нативная карта DS3 получает текст из RunCardData и использует существующую рамку, отдельный F6 selector; не добавлять в I и не менять старые арты, боевой баланс или сохранения.

## Акт II · Golden Harvest 1.1 — Хлеб с короной (2026-11-29)

Бой «Два мундира» и его два человеческих атласа/подложка приняты игроком. D168 три разных рисунка «Два мундира» подготовлены; точный вариант 3 выбран и установлен позднее (1.2). Событие Гарта продолжает исходный Gateway кадр без перерисовки: игрок принимает хлеб (+до 18 текущих HP каждому) или платит 15 золота семье (зацепка свидетеля; не документ о зерне). Тестовые числа и ветки только F6; стабильный outcome через существующий RunState без изменения схемы и live пула. Дальнейшая «Хлебная ведомость» должна читать этот факт, а не выводить из изменений золота/HP. [Контракт](qa/act2_gart_bread/README.md).

## Акт II · Golden Harvest 1.0 — отдельный боевой срез (2026-11-29)

«Два мундира» — два живых дезертира с разными силуэтами и оружием, новый арт только новых бойцов и места; исходные D412 герои и Act I арен/интерфейса неизменны. Тестовые UnitData, две расстановки из EncounterData, реальное поведение melee/ranged без выдуманной механики щита. Никакого добавления в CARD_PATHS I, замены сейва или новой схемы; F6 опциональный результат без наград/Last Deal, визуально не утверждено. Новая иллюстрация карточки — D168 выбор, Гарт следующим шагом. [Контракт](qa/act2_golden_harvest/README.md).

## Акт II · Gateway 1.6 — граница завершённого I акта (2026-11-29)

Только валидная победа 12+XIII (полностью разрешённый Bone Warden, last_battle_won, не поражение) образует read-only handoff v1 с неизменённым полным checkpoint schema 3; настоящая презентация не позволяет synthetic подмену. Legacy Well не записывает batch_03_action; используем доказанные persistent card completion + fate/membership без выдумывания цены. Джек только при реальном recruited + Ranger, из существующей HD позы. Профиль/сохранение/F5 не переписываются. Решение о переносе одноразовых ресурсов и одобрение активного Act II checkpoint последуют при настоящем срезе. [Контракт](qa/act2_gateway_handoff/README.md).

## Акт II · Gateway 1.5 — полноэкранный source-first кандидат (2026-11-29)

После подтверждения приглушённого стола пользователь попросил продолжить. Комикс 22 с: только новые дорога и Гарт с женщиной; XIII, колодец, замок, портреты, HD задние cels и D281 напрямую из прежних файлов. Состав/ветка согласованы в четырёх тестовых входах; без нового реального перехода. Старый F6-сториборд и Fate overlay сохраняются. Диалоги нативные, финал использует тот же muted shader. Отдельно предстоят native приёмка, карта/предложения/сохранения и live transition. [QA](qa/act2_gateway_comic/README.md).

## Акт II · Gateway 1.4 — палитра и окружение Расклада (2026-11-29)

Игрок принял приглушённое окружение стола. В Раскладе II не перерисовываем старую руку, ритуальный стол, печать, реквизит и карточную геометрию: только бывший замковый проём заменяем маскированным кропом той же утверждённой подложки с тем же grade. F6 обёртка использует оригинальный production overlay; C полностью снимает альтернативный материал. Native приёмка до реального перехода; карточки и Гарт отдельно. [QA](qa/act2_roadside_fate/README.md).

## Акт II · Gateway 1.3 — раздельные слои источника и окружения (2026-11-29)

Игрок принял гибридный дизайн 1+3. Стол II в preview использует напрямую исходный D281 clean table; SVG-маска отделяет передний план, фон с шатром и дорогой генерируется отдельно, локальное движение только на фоне. Сдвиг подложки -40 px открывает дорогу без переноса исходных рук/стола. Не заменять D281 и не переносить сгенерированного Волшебника из эскиза. Native F6 приёмка до production; Расклад II и реальные исходы перехода отдельно. [QA](qa/act2_roadside/README.md).

## Акт II · Gateway 1.2 — направление окружения 1+3 (2026-11-29)

Пользователь выбрал пейзаж открытой дорожной заставы (1) с бордовым тканевым верхом шатра (3). Цвет, дорога и мельница сохраняются; крыша и пологи тканевые. [Полноэкранный кандидат](act2_southern_road/TABLE_VARIANTS.md) — ещё не runtime-арт. При внедрении использовать оригинальный неизменённый передний план, сохранить Black & Gold и старый акт.

## Акт II · Source-first continuity (2026-11-29)

Прямое требование пользователя: при продолжении прошлого сюжета использовать утверждённые исходные арты I акта, не перерисовывать их заново. Сохранить внешность Волшебника, D413/D412/HD героев и Джека, точную геральдику, исходники замка и событий; новые ракурсы/локальные слои привязаны к оригиналу. Новые места и персонажи Южной дороги получают свой арт. Black & Gold и геометрия двух предложений/12+XIII остаются; фон нового акта не меняет прежние ресурсы. QA-раскадровка Gateway использует оригиналы и утверждённый концепт; отдельная visual approval до live. [Контракт](ACT2_SOUTHERN_ROAD.md).

## Акт II · Южная дорога и переход из замка

Акт ведёт к населённому городу через поля «Золотой жатвы», переправу «Красных парусов» и предместье «Вольной ярмарки». 45 карт в пуле, 12 позиций за забег, XIII — живой командир разбойников Гарт. Основные враги — люди, включая дезертиров обеих армий. Сохраняем тактический автобатл и знакомый Расклад Судьбы. Пятикадровый комикс использует подтверждённый исход забега и приводит к столу Волшебника под дорожным навесом. Походная карта — основа восстановления дороги между забегами. Детали карточек, наград и исходов описаны как рабочие варианты. [Документ второго акта](ACT2_SOUTHERN_ROAD.md).

## Living Arenas V5 · physical environmental motion pilot

Refine the existing approved arena art by source-registered cloth folds, local water crests, and motivated flame/rain motion, not overlays or global shake. First opt-in is QA only for firing_square, black_crossing, threadbare_theatre. V5 is explicitly reversible in the existing real battle preview; all source bytes/masks, floor, input, combat/saves and local clocks remain unchanged. Preserve exact old shader when the toggle is off. No campaign rollout before native motion approval. [Evidence](qa/living_arenas_v5/README.md).

## Squad dossier · accepted open-book Codex direction

Player chose the exact dark leather book concept. Implement the composition as native controls over a text-free original painting, retaining the existing D413 role portraits and D414 glyphs/actual relic art. Horizontal hero tabs; left page portrait, specialization and effective/base comparison; right page diamonds and circular relic slots, scrollable descriptions; party summaries and real modifiers in footer. Portraits, state, acquisition, stats/combat/saves and shortcuts remain unchanged. Prior D413/D414 layout retained on missing book; no baked text or screenshot-derived values. The design is approved; native visual execution awaits F5 review. [Reference and origin](qa/squad_dossier_codex/README.md).

## Act I · effective fixed-party maximum HP choice preview

Show the actual before → after maximum HP for each current hero, including deterministic party HP bonus plus the selected development, using the existing combat stat computation with a read-only raw HP delta. Never present an unscaled base penalty or an unclamped forecast as the net cost. Preserve the 20 HP minimum, party-size scaling, protagonist scars, existing gold prices and other consequences. Random relic rewards are explicitly labelled as a pre-relic HP projection; direct recruitment scars and chance outcomes retain their own semantics. No gameplay, save, art or travel change. Apply the same rule to deterministic siege-story HP changes and Broken Crown. Continue with human Act I F5 and matched comparisons rather than balancing from the initial three dissimilar solo runs.

## Cinematic Travel V5 · final Well approval and rollout complete

Player approved the exact three-branch Well candidate. Enable it solely through existing production Road routing for whispering_well; the branch predicates restrict the same six recovery cels or rim-grip loss to rescue_blood/rescue_gold/leave_lost only. F6 preview unchanged; legacy layering remains available and missing atlas uses existing V4 fallback. All 24 V5 locations are accepted and live. Next focus is genuine integrated Act I control runs, not another unsolicited visual revision or balance rewrite.

## Cinematic Travel V5 · one canonical Mage in every trapped Well branch

Following the player's acceptance of Black Altar consistency, extend the separate Well candidate to leave_lost. Use the exact first approved-identity climbing cel and its source anchor/scale/lighting, lower behind the registered original front rim at handoff and hide after 0.85s. Do not show the old painted entry/sink or add a party actor on loss; preserve outcome clock, ripples, sound, actual party and routes. Keep existing production Well until native acceptance, then opt in all three trapped-Mage branches together.

## Cinematic Travel V5 · one Mage identity in all Black Altar branches

Extend the already accepted canonical Mage identity to the loss branch too: reuse the same reclining cel, anchor, scale and lighting and keep him on the altar after abandonment. Subtract shared old-body pixels from the exact registered pouch region of the original loss overlay, retaining its consequence without the old portrait. Ordinary rituals and leaving represent the actual committed party, never a second Mage or a revived lost companion. No rules, new art, or save changes; continue the existing V4 missing-asset fallback. Well revision remains a separate pending approval.

## Cinematic Travel V5 · complete rollout, Well Mage consistency

Explicit player approval enables black_altar, chained_prisoner, jack only, using real Batch03 outcome and party, F6 cue contract, original duration/pause/skip and V4 fallback. All 24 IDs now live. At the player's request reuse the accepted canonical Mage identity in a separate Well climb sequence, not the altar choreography. Preserve the approved live Well until revised F6 visual acceptance. New poses only in the two Mage recruitment outcomes; all other road outcomes and rules remain unchanged.

## Cinematic Travel V5 · Black Altar recovery identity

For the two Mage recruitment outcomes only, remove the discontinuity between dark-haired entry and canonical white-haired playable Mage; use same actor identity throughout, with six source-guided living recovery poses and grounded physical descent before standing. Preserve original scene/other state art, group exit, source-detail walk and 6.6s duration; no change to choices, party effects or live routing.

## Cinematic Travel V5 · rescue preview finishing pass

Retain source paintings and existing living poses for the last three V5 candidates. Extend only rescued Mage's exit path to the actual party lane; animate original prison ironwork as a right-hinged registered leaf between the committed handoff and the end of the rise, retaining the exact existing terminal overlay. Only the four existing open-cell outcomes open the grille. Jack retains the adult-size standing reference, all original outcome metadata remains intact. No opt-in until explicit player approval.

## Cinematic Travel V5 · approved final five production opt-in

After explicit player acceptance of the last granary revision, opt in precisely unsent_letters, banner_seamstress, false_weights, last_signal and faceless_card. Use actual committed outcome metadata for the first four and retain Batch03 action metadata for Faceless Card; preserve actual party, accepted F6 art/timeline/cues, shared footsteps, pause/skip, single navigation and V4 fallback. Earlier rescue candidates stay staged until separately accepted. No rules, saves or media changes. [QA](qa/travel_final_v5/live.md).

## Cinematic Travel V5 · balanced final-five reframing

Player rejected both prior wide noisy generation and literal close-up master projection. Use accepted V5 style/scale as benchmark, simplify surrounding geometry and preserve source identity/action detail through local registered original-art masks. Keep wall-side worksites and closer original watchman; original states only, same continuous scene/party/movie timing. New preview asset/profile root `final_polish`; previous variants retained for rollback. No live opt-in until explicit player acceptance.

## Cinematic Travel V5 · final five reuse approved sources

Player rejected the regenerated wide images, specifically the substitute scarecrows, and requested a closer watchman. Reuse the five exact approved project masters, already-authored source-registered outcome and pose layers, original bone pigeon and canonical heraldry. Recalibrate routes/scale to their foreground depth; keep the original close Watchman shot, no additional generation or sharpening/noise. Preserve generated prior revision as rollback, not active artwork. Source plate override affects only this preview family; other V5 renderers use the default. No rule/save/allowlist changes.

## Cinematic Travel V5 · final five preview scope

Preserve all original Final Five/Batch03 outcomes and original location identities. Single continuous plate, human-scale wall-side workstations, localized state cels, existing bone pigeon with beak registration, original Faceless Card result props. Extend the shared continuous renderer with a default-equivalent pass-through predicate; only the preview family treats 'passed' as a non-interaction. No new production IDs until explicit player acceptance; rules and save data untouched. [QA](qa/travel_final_v5/README.md).

## Cinematic Travel V5 · approved toll, moon seal and echo crypt opt-in

After explicit player approval, add only bone_tax, moon_seal and echo_crypt to the production allowlist. Preserve their exact continuous approved art and timing, use the committed Batch03 action and real party/Jack, match preview cue samples and gain via the existing Ambient bus, retain skip/pause, one navigation and V4 fallback. No gameplay or media change. Other candidate scenes remain opt-in separately. [QA](qa/travel_ritual_v5/live.md).

## Cinematic Travel V5 · approved relic opt-in and next continuous batch

After explicit player approval, add only Debtor Bones, Wizard Tithe and Broken Crown to the live allowlist. New toll/altar/crypt movies reuse the existing continuous-scene projection/layering and registered physical local gestures; use one shared base, no cutaways, scene-specific profiles and props, validate exact Batch03 actions. Preview only until approved. No alteration to rule data; keep V4 fallback. [QA](qa/travel_ritual_v5/README.md).

## Cinematic Travel V5 · logical worksite placement and relic scale

The player explicitly rejected the debtor sitting in the middle of the dungeon and a crown larger than the helmet. Put the entire debtor workstation in an architectural alcove, not just translate a detached sprite; keep the central passage free and re-register every local effect. Use 43px crown width and proportionally derived prop states, matching human-scale gear. No change to campaign or relic rules.

## Cinematic Travel V5 · relic polish supersedes inserts

Player rejected the cut from human-scale wide scene to legacy artwork. Keep a single physically coherent environment and shared camera throughout; static NPC/table painted into the location, registered local gesture cels, independent physical props and outcome-specific motion, standing role gestures rather than unrelated kneeling. One actual party and adult Jack remain on-screen; subtly grade characters to local light, shadows and wet-ground reflection. Reuse project audio. Previous insert assets retained for rollback, no rule/save/live allowlist change. [Polish QA](qa/travel_relic_v5/polish.md).

## Cinematic Travel V5 · relic transaction camera inserts

Keep the original approved artistic identities and all 12 committed Batch02 outcomes. Use new empty establishing plates and one human-scale original worksite per shot, with base and outcome replacements sharing source registration. A separate original-art insert handles dice, chalice and crown action without giant anatomy/props beside the party; preserve the sparse dice-break impact at handoff instead of inventing a pose. Pass remains continuous without transaction. F6-only pending player review; no automatic production opt-in. [QA](qa/travel_relic_v5/README.md).

## Cinematic Travel V5 · approved Borrowed Boots production opt-in

On 2026-11-28 the player approved the wide human-scale animated Squire. Explicitly allowlist borrowed_boots, not the three still-unaccepted rescue IDs. Catalog uses committed Final Five outcome directly (no Batch03 override), accepted F6 repair/cloth and hobnails/metal cues, no transaction cue when passed. Shared 6.6s transition, actual party and Jack, captions, pause/skip and one-shot Table return. Failed configuration falls back to V4; direct V4 QA retained. No rules, costs, rewards, saves or art changes.

## Cinematic Travel V5 · Boots wide composition supersedes foreground close-up

The player rejected the source foreground Squire as giant, even after the heroes were correctly scaled. For the cinematic only, move the camera composition back: a separate empty wide establishing plate and a single local workshop at the same apparent ground depth as the lead hero. Reuse the original three outcome paintings as masked source-registered worksite cels and the four existing animation patches, with one scale for person, bench, boots and other props. New road and gate routes are scene-owned; avoid enlarging heroes to match the original foreground. Keep card art, old V4 renderer, source archives, production allowlist and gameplay unchanged. Native F6 review before opt-in. [QA/provenance](qa/travel_camp_v5/README.md).

## Cinematic Travel V5 · Boots source-registered artisan motion

Player requested a smith-like animation for the seated cobbler. Use original source-space registered alpha work cels instead of an independently scaled sprite or whole-plate animation; no replacement of the environment, character identity, outfit, legs or outcome layer. Keep the original skeletal forearm visible and use original pose between work cycles, with a short glance at approaching travellers and action-specific timing. One visible cel at most; time-only seek, all-or-nothing optional resource pack, no game-state writes or sound changes. Retain existing F6 scale correction; no production activation until approval. [QA](qa/travel_camp_v5/README.md).

## Cinematic Travel V5 · Boots perspective correction and partial camp activation

Player approved Last Camp and Ash Rest, but reported the Borrowed Boots F6 frame at 2.5 seconds. The original Squire and boot rack are intentionally foreground artwork; do not force heroes into that near plane or enlarge 288px cels beyond their useful detail. Move only Boots actors to the correct middle road depth, keep the equipment response and the real gate road, reduce local camera zoom and preserve coherent Jack projection. Explicitly allowlist only the two accepted camp IDs, using the accepted preview and actual committed context. Boots and the earlier rescue batch remain in V4 normal play pending acceptance. No new media, rewards, rules or saves.

## Cinematic Travel V5 · camp and equipment candidate scope

Preserve approved Last Camp, Ash Rest and Borrowed Boots scenery, original exact catalog states, and shared native-detail living hero and Jack library. Use an accessible shelter/stone/table/bench interaction target; actual trainee when selected, single settled-to-rising recruit handoff, abandonment keeps original seated painting, passing does not stop for artificial action. Boot layers use their original registered projection, exactly one camp outcome and the authored local strap motion. No new media or bespoke grasp; no gameplay, save or live-router changes. Separate F6 review and player acceptance before production opt-in. [QA](qa/travel_camp_v5/README.md).

## Travel actor visual language · retain source detail at cinematic scale

At player request, main-unit Travel renderers use original painted source detail instead of nearest-filtered enlarged 96px combat sprites. Shared cinematic-only 288px source-detail textures have 96px logical size, exact low-resolution logical reference for grounding/height and preserved frame order/cadence. Both rear movement directions and custom living recovery poses included; combat resources remain byte-identical. Jack uses 0.95 m adult standing-size projection, fixed 56px reference and separate route spacing throughout Travel. Missing optional source-detail pack falls back to original sprites. No new V5 location activation or visual design change. [Asset evidence](qa/travel_actor_hd/README.md).

## Cinematic Travel V5 · living poses and adult Jack scale

Player rejected eerie death-animation crouches and Jack shrinking in the rescue review. Use separate authored living kneel/rise cels (Knight/Ranger/Mage), and alert rest→sit→stand for Jack; never use combat defeat sprites for these cinematic gestures. Preserve existing Mage staff-cast and original combat atlas. Calibrate Jack to physical standing head-to-ground reference (0.95 m, 56 px source), not maximum airborne walk bounding height; same factor across poses with only scene-depth scale variation. Keep route spacing independent from body scaling. Staged rescue V5 only, no live opt-in yet. [QA/provenance](qa/travel_rescue_v5/README.md).

## Cinematic Travel V5 · ritual/prisoner/companion review scope

Use the existing Batch 03 Black Altar, Chained Prisoner and Jack painted plates/outcomes without changing image or source bytes. Scene-owned scale and meaningful approach/gesture/recovery, the actual altar participant and actual Ranger as action leads, a separate elevated support depth for the Mage; single waiting/live actor handoff, open gate before Knight exit, actual Jack grant only on recruited. Preserve other companion flags, silhouettes and D412 identity. Original candidate used authored combat poses in reverse; superseded by the dedicated living-pose correction above. No combat signals. Original action state patches and subtle local V3 motion retained. Retreat through the existing left archways instead of the right wall; on Jack use the winding road, separate treatment and waiting zones, canine path and grounded scale. Preview only until player approval. Original candidate used no new art/audio; the living-pose correction adds one registered atlas. No rules, save or production route changes.

## Cinematic Travel V5 · approved road and danger batch

Use three existing danger/event locations for the next independent review. Preserve approved environment, actual action states and shared tactical identity. For narrow crossings use longitudinal depth-contracted spacing; for the well use single painted waiting Mage and a rim-clearing exit (no duplicate actor). A close-up is deliberately a separate camera shot, not the scale reference for moving heroes: pull back for the Lost Purse establishing shot, retain exact approved close-up outcomes and V2 grip, then frame the onward road without the stale baked purse. All-in remains non-gory; old narrative discrepancy not changed. The player accepted this batch on 2026-11-27. Explicit road allowlist activates only rattling_bridge, whispering_well and lost_purse in addition to the four approved locations; 7/24 live. Use the committed action (including bridge dice and companion recruitment), actual party and Jack state, existing native 6.6 s travel clock, F6 scene-specific cue timing with no footsteps during purse detail, pause/skip and single navigation. On failed configuration free the partial viewport and render V4; directly opened V4 QA remains unchanged. No artwork or gameplay/save changes.

## Cinematic Travel V5 · approved merchant batch and production opt-in

Use standalone F6 review for Candle Seller, Blood Ledger and Gravedigger Shop before any production opt-in. Native painted cels for NPCs, D412 tactical heroes retained, shared metre projection with merchant and counter depth separately calibrated. Put NPCs at accessible counter edges instead of hiding most of the body behind solid geometry; preserve exact outcome meaning. After player feedback, independently repaint all props in each scene's lighting rather than reusing cuts contaminated with old characters/background; register each state to the same real tabletop contact and preserve actor scale/routes. Four authored pose holds and a synchronized state transition, not bespoke grasp. Keep V4 and approved Forge V5 intact until player approval. Player approved the polished batch on 2026-11-27. The explicit production allowlist is separate from the merchant renderer catalog: only candle_seller, blood_ledger and gravedigger_shop join curse_forge in V5; new preview scenes cannot auto-activate. Pass precisely the committed event context (never re-resolve rewards/costs); use the shared cinematic clock and UI, scene-specific audio cues and one-shot navigation. Configuration failure discards the partial viewport and builds V4; direct V4 QA remains available. 4/24 live; remaining 20 require review. Register generated and source-derived art with exact hashes; historical rights audit remains open.

## License Compliance 1.0 · commercial distribution

Player approved adopting license hygiene for Misdeal on 2026-11-27. All DARK FORGE roles follow `docs/LICENSE_POLICY.md`; new external dependencies/assets require original license evidence, immutable provenance, exact SHA-256 and necessary attribution. Keep closed-source-compatible defaults. Do not import candidate libraries or rewrite existing art as part of policy work. Legacy documents are evidence, not blanket clearance. Run local gate in development and strict `--release` before any public player distribution; nonzero blocks publication. Final package rights and notices still need review.

## Cinematic Travel V5 · scene-first human scale, approved Curse Forge

Player authorized a single pilot on 2026-11-27 before wider rollout. Author a scene ground plane in metres before composing actors/props; equivalent human stature at identical depth, physically plausible work surfaces and furniture, individual NPC pose animation with actual prop contact, purposeful paths and clear occlusion. Existing approved D412 character identity and Travel V4 baseline remain intact. The player approved the 6.6-second forge candidate after its HD smith refinement. Production opts in by resolved card ID only, samples the same deterministic scene clock and committed buyer/party/Jack context, renders the movie into a separate viewport below the existing travel UI, and falls back to V4 if configuration fails. All other locations keep the four-second live presentation; no game rules, saves or other art changes. Acknowledgment and rack transfer are current staged action, not an authored grasp pose. Player requested painterly original source detail for the smith; keep the six native-resolution cels and local linear filtering without changing hero sprite style or world scale. The approved forge becomes the staging reference: detailed painted NPCs in Travel; retain approved tactical pixel sprites and existing hero identity. Wider rollout remains incremental; verify normal F5 and do not declare all scenes converted.

## Travel Staging V4 · scene-owned ground-plane calibration

Player requested logical size and paths after approving Travel V3 on 2026-11-27. Author a ground route, reference stature and horizon for each location rather than scaling all heroes uniformly or basing size on the outcome. Preserve the approved paintings, original action states and directional animation packs; narrow formations around physical obstacles, maintain real companion and recruit handoffs, with support-ground depth for elevated recruits. Keep the two approved existing curved routes and the Broken Crown anchor path. New calibration is data-driven in `resources/travel/staging_v4.json` and the two legacy curve resources, without campaign/progression/save changes. Use native player review for artistic acceptance, not numeric tests alone.

## Cinematic Travel V3 · full Act I rollout

Player accepted the pilot and approved scaling to all 24 event locations on 2026-11-27. Maintain separate scene-owned route staging and legacy layered panorama effects (including the original bird, prop swaps and reactions). Use the same local-time sampled gait / support index for heroes, shadows and short cue timing; no new ambient loop or asset redraw. Apply small location-authored masks and coherent camera push only to the flat Batch 02/03 master plates, leave quiet scenes free of invented flame effects. Respect exact handoff times/actual committed outcomes and the real Jack companion flag across all generations. No changes to campaign, cards, generic combat road, saves or approved 4-second scene duration.

## Cinematic Travel V3 · scoped animation pilot

User approved piloting on Blood Ledger, Whispering Well and Rattling Bridge before scaling. Reuse exact accepted V2/Batch02/Batch03 paintings, existing outcome patches, rear/side walk frames and actual outcomes. Drive gait by projected-stature-normalized travelled distance, keep already present party members off the start clamp and do not cycle an idle recruit. Tie lead footstep and dust to the same phase; existing short paper/coin/creak cues only at the authored outcome beat. A coherent overscan camera push and local deterministic shader masks animate candle/lamp light and bridge fabric without moving architecture; water ripple and rescue/sink presentation use actual committed states. Retain 4 s, all skip/pause/fallback and save semantics, D374 silent-first ambient decision, approved scale baseline and existing portrait/atlas pixels. No new combat animations or gameplay. Other 21 event scenes wait for player review; Jack continuity in the two pilot Batch02 scenes is presentation-only.

## Archive — Achievements UI V3 · separate collection, not a new tab

Player approved the two-mode display on 2026-11-27. Keep the established Challenges cabinet with three styles, four original preview seals (no tiny captions), and five oaths. “Все достижения x/24” opens a full 12-slot (4×3) collection in the existing Bestiary cabinet, not a fifth archive tab. Use two pages, stable catalog order, 16 px two-line short labels and a full 24 px title/19 px condition in the same native right detail controls. Reuse existing seal artwork and V3 materials; locked/earned states remain real. Esc or “К испытаниям” returns to the previous overview selection and focus to the opener; switching tabs returns to overview; the global back button still exits Archive. Overview total x/32 differs from collection x/24. No change to unlock predicates, saves, notifications, RunEnd or gameplay.

## Achievement System V2 · durable cosmetic progression

Player approved 24 achievement milestones and feedback on 2026-11-27. Preserve the four original achievement IDs and exact win predicates; twenty additions are cosmetic only, use actual saved checkpoints and known enemy/relic observations. Persist stable ID, first earned timestamp and run UID in archive schema 2, accept v1 and silently derive only proven historical unlocks; migrate on the next real write, and never retroactively invent unsupported action/gold/development facts. Announce only after a successful archive commit; retry pending writes, no duplicate notifications on reloading/replaying. Keep the current-run summary separate from historical awards, using the existing Memory run UID; include achievements earned earlier in that same run. Preserve the three starting styles, five sequential oaths, deck/battle balance and independent archive/reset semantics. Original V2 cabinet paged four physical seals at once (superseded by Achievements UI V3); preserve original four art motifs and reuse them for other achievements. No Steam/platform integration or stat rewards.

## Wizard Archive Visual V3 · unified systemic material, preserve cabinet

Player approved the V3 visual concept on 2026-11-27 and authorized all four tabs. Retain the established archive's four independent layouts, physical niches, actual relic/portrait/seal artwork, profile and discovery behavior. Grade only the pre-existing archive decorative plate and highlight textures; mask obsolete baked top chrome using the existing library stone and use shared Menu V2 alpha-contoured bronze/stone and burgundy plates, bright bone copy, muted gold headings. Replace parchment surfaces without altering real records, progression or input. Preserve Chronicle/Challenges decorative landscapes as separate source-derived ornaments; apply no grading to live item/enemy/hero/seal artwork. No new game mechanics. Keep previous plates for rollback.

## HUD Visual V2 · same systemic family, localized header scope

On 2026-11-27 the player approved both archived visual concepts. Use one shared native HUD presentation layer over the existing Table/Battle controls, shared SystemDialog/Menu V2 stone and bronze plates, and live localized game data. Cover the baked Table contours; reserve the approved Wizard/arena bounds, extend conditional Table stats upward and keep full text in tooltips when necessary. Battle retains the D300 banner/medallion, actual encounter, progress, status, run modifiers and their existing visibility. Strip only the duplicate exact encounter prefix in preparation guidance. Preserve physical cards, artwork, bottom V4 planner, battle mechanics, progression and saves. Do not treat an offline reference or headless pass as native visual acceptance.

## Combat Intro Visual V1 · same systemic material

Extend the already player-approved Main Menu V2 / Battle Result V2 material to the existing non-interactive battle-start / second-wave caption only. Same actual encounter, existing delay, fade and combat signal; no new art or flow. Preserve approved Combat Planning, Warden throne intro and arena.

## Battle Result Visual V2 · unified result family

On 2026-11-27 the player approved the exact archived victory, Last Deal and final defeat visual direction. Reuse the actual System Dialog/Main Menu plate styles on existing Battle result controls; preserve encounter, real payout/price, acceptance/refusal, rollback, report, routing and the already approved RunEnd. The report is read-only and inside the result in planned mode, safely focused before a decisive Last Deal action. Classic must not invent a report. No new battle rules, art or reward amounts.

## System Dialog V1 · Main Menu V2 is the systemic UI reference

Player approved matching the main menu rather than inventing a separate visual style. Reuse actual Main Menu V2 dark stone/bronze and burgundy texture plates with live bone serif type for both confirmation windows. Preserve all existing save/reset/archive/checkpoint semantics, distinct actions and warnings. Safe Cancel initially owns keyboard focus; Esc dismisses the current confirmation only. Do not extend this material to physical Black & Gold cards or repaint approved cinematic plates.

## Camp Rest cards · extend Cursed Deck V3

On 2026-11-26 the player requested unification of the remaining V2 rest cards after IV and XII. Preserve the camp environment, original illustrations, three choices and their exact rules. Use the shared Black & Gold front rather than the baked ornate frames; give the original three cards independent live title/body/CTA, visible unavailable reason, and an independently focusable hero selector. Full text remains available on hover only when it does not fit. Do not repaint the approved background or alter the merchant cabinet.

## Cursed Deck V3 · Black & Gold

The player rejected V2's low-contrast dark ink on mottled pale paper and approved the [dark-face concept](../assets/source_archive/cursed_deck_v3/approved_reference.webp). V3 supersedes V2 **front material and type palette only**; keep thin printed lines, matte surface, live text, actual artwork, hidden information, and existing choice semantics. Gold for headings/actions, ivory for body, light semantic colors for costs/restrictions/modifiers. V2 back and unknown remain separately identifiable. No new metallic frames or large gilded buttons. Keep approved separate cinematic surfaces unchanged; native player acceptance of V3 remains pending.

## Cursed Deck V2 · approved physical card material

The player rejected the gold-edged V1 runtime appearance as visually mediocre and approved the replacement [Cursed Deck V2 board](../assets/source_archive/cursed_deck_v2/approved_reference.webp) on 2026-11-26. The shared native skin now renders weathered gray-beige physical paper with thin printed ink borders; original illustrations and localized live text remain separate. The matching dark moon-seal back and unmarked unknown texture replace the old live backs. Cards use quiet ink-action rules and subdued hover/keyboard-focus/selected outlines instead of heavy buttons. Table, inspection, known/unknown live Fate cards, 24 event routes, normal/bonus development, elite trophies and death wager use the same family. The original printed generic future slots and sealed XIII remain in the established Fate background; empty discard uses the neutral back to cover the painted example in the live layer, hidden art wells are no longer visible, and small titles can use two lines. Merchant cabinet and Wizard Wager retain approved non-card surfaces. Existing hit areas, artwork, data, gameplay and confirmation semantics are unchanged. Godot 4.7.2: 25/25 targeted tests, 2061 assertions; D315/D316/D274 headless PASS. Native framebuffer/player acceptance pending. [QA](qa/cursed_deck_v2/README.md). Combat Report V1 visual acceptance remains separate.

V2 supersedes V1's bronze/leather and burgundy card button materials, not the unified architecture or approved card illustrations. The action is a printed label on parchment; the native Button still owns interaction. The unmarked charcoal face never reveals future information. Do not introduce shiny metal frames or separate action chrome onto physical cards.

## Unified Card System V1 · approved visual identity

The player approved the archived concept board on 2026-11-26. Production cards now share `scripts/ui/unified_card_skin.gd`: one 704×1008 text-free bronze/leather/parchment face, cached layout variants, coherent serif headings and live burgundy action states. Migrated Table/reader/Fate known and unknown live faces, all 24 Event Choice routes, normal/bonus Hero Development, Elite Trophy and Death Wager; Merchant keeps its approved cabinet with common price/action treatment. Preserve the sealed XIII, printed reference backs and approved two-sided Wizard Wager. Existing art catalogs and gameplay/confirmation rules remain authoritative. Godot 4.7.2 headless: 24/24 targeted tests, 2030 assertions, D315/D316/D274 smoke PASS. Native framebuffer CI and local visual acceptance pending. [QA](qa/unified_card_system_v1/README.md). Combat Report V1 native acceptance remains separate.

The native Button still owns input; skins never consume clicks. Large cards may distribute the face height between art and copy to fit real descriptions, while compact cards show only known art/state. Do not reintroduce independent ornate full-card frames or baked text on new choice screens. The former DS3 sources remain rollback assets.

## Combat Report Visual V1 · accepted concept, read-only campaign

The player approved the archived Combat Report V1 on 2026-11-26. Use the isolated antique journal frame, actual role badges and real wave/time/order, transition reasons, selected targets, kills and deaths. Finalize a current-wave executor once on actual battle completion, never append during review. Maintain all prior-wave histories, existing planned-mode availability and dismiss back to the same result. No QA-only replay/edit/compare/settings buttons, no invented stats, no mechanics or save-schema changes.

## Interface Polish 2.0 · production acceptance and next gate

The player accepted Pause Menu V1 (#159), Card Inspection V1 (#160) and Combat HUD V1 (#161) in local Godot on 2026-11-26 after consolidation in main. Preserve these approved presentations. For the next concept, the campaign report remains a read-only representation of actual per-hero executor history, grouped by hero and chronological wave/time events, with existing dismissal and result flow. Do not import pilot-only replay/edit/compare/settings actions or invent combat statistics. Visual approval precedes implementation. [Handoff](HANDOFF.md).

## Pause Menu Visual V1 · isolated presentation

Keep the existing five RunMenu handlers and safe_scene checkpoint contract. Use a fixed-size centered isolated plaque with live accessible buttons, focus order and messages over the existing scene; no new settings or save fields. The approved concept is archived; native player acceptance remains distinct from the headless route checks.

## Wizard Wager Visual V1 · optional offer

The approved offer is distinct from Death Wager Reward V1.2. The player explicitly accepted the merged PR #158 on 2026-11-26; do not reopen the presentation without concrete feedback. Keep the original Table, debt rules, reward multiplier, sacrifice order, schedule, refusal and save behavior. The new contract is a local modal with live copy; keyboard focus initially selects refusal and returns to Table after either decision.

## Card Inspection Visual V1 · approved shared reader

Read-only inspection uses a centered 900×452 isolated antique two-column plate over the current scene. Preserve the approved DS3 front/art and the existing real card title/type/description and optional mark/hold annotation, without revealing outcomes or creating a choice. Reward uses the same surface. Preserve scrolling, dismissal and focus return. The approved concept and clean master are archived separately from the live controls. [Reference and QA](qa/card_inspection_v1/README.md).

## Final Visual Audit 1.0 · selective corrections

Preserve approved compositions and gameplay. Restrict heraldry edits to six portrait/merchant/reward plate regions; scope Lost Purse grading to distant red pixels and shared UV across layers; leave the approved source card intact. Derive the three choice previews from approved travel outcome art. Separate combat captions independently from gameplay geometry and keep overflow copy scrollable. Defer the optional Last Camp grade until native comparison. [Acceptance and provenance](FINAL_VISUAL_AUDIT_1_0_FIXES.md).

## Combat HUD Visual V1 · live planned combat only

The player approved replacing the generic black active-order block with the compact bronze V4 readout. Derive the frame from accepted art, retain authentic class emblems, use current executor stages/tactics/time and unchanged 2.7-second transition notice. Hide absent/dead heroes and the readout outside live planned combat. The approved DS3 battle header/objective, V4 preparation, arenas and combat data remain locked. [Reference and QA](qa/combat_hud_v1/README.md).

## Death Wager V1.2 · Wizard and banner canon

V1.2 is the approved Death Wager reward composition. Future artwork uses the main-menu Wizard likeness, the shared castle banner heraldry, aged muted bronze and deep burgundy fabrics. Preserve previously approved screens. [Art references](ART_DIRECTION.md#wizard-and-castle-heraldry)

## Event Choice Visual V2 · approved decision frame

Apply the approved «Кости должника» frame through the shared event presentation. Keep the illustration recess and the live text independent from the painted borders. For long effects and restrictions, redistribute the art and parchment height while preserving the card footprint. ActChoice and WhisperingWell own the existing decisions and results. [Approved reference and native evidence](qa/event_choice_visual_v2/README.md)

## XIII · throne rise before battle planning

Use the seated throne painting for the opening and blend the restored throne into the existing backdrop as the figure rises. Gate preparation on the presentation's completion or skip. Keep the real BattleUnit in its original formation throughout and retain the same Living Arenas material and phase clock. A saved defeat opens the outstanding Last Deal immediately. [Runtime and QA](WARDEN_INTRO.md)

## Gameplay 2.0 · Archive and Wizard oaths

The archive uses an independent profile. Preserve it in either New Game mode and retain the stained-glass reset contract. Class-specific XIII victories open corresponding styles. Oaths unlock sequentially and remain fixed for an entire run. [Rules and migration](GAMEPLAY_2_0.md#package-c--wizard-archive-and-new-runs)

## Gameplay 2.0 · Relic builds

Use the existing artifact IDs and resource catalog for acquisitions and saves. BattleUnits activate conditional effects from equipped relics, using real strikes, kills and wave events. Surface their rules in the squad dossier and measure stat changes against shared effective stats. [Catalog](GAMEPLAY_2_0.md#package-b--builds--rewards)

## Gameplay 2.0 · Health and respite

Carry per-hero current HP between battles. Use shared effective maxima. Return downed heroes at 20% HP, then heal each hero by up to 25% of their maximum once per victory. Resolve stops after IV, VIII and XII outside the Fate Spread. Persist stock, payments and stop selection through the existing run checkpoint. [Gameplay contract](GAMEPLAY_2_0.md)

## Combat Audio V2 — wind and stone

Act I battles use a low bed for the duration of the fight, with quiet fades on entry and result. The same six-voice Combat pool handles the new material. Keep the approved footstep sample, gain, cooldown and pitch range. [Source register](audio/THIRD_PARTY_AUDIO_LICENSES.md#combat-audio-v2)

## Act I audio — short arena openings

Arena atmosphere uses a short tapered opening on the existing Ambience bus. The D374 archival loops remain opt-in. Event, reward and travel cues follow the committed game actions. [Sample sources](audio/THIRD_PARTY_AUDIO_LICENSES.md)

## Event Choice UI VNext — common presentation

Use one composition for ActChoice and WhisperingWell. The event scenes own availability, costs, resolution and persistence. The presentation uses their live data and existing controls, and displays the committed result. Use the event illustration for an existing fourth action and keep it in the main choice row. [Implementation and coverage](EVENT_CHOICE_UI_VNEXT.md)

## D420 V2 — isolate enemy presentation and rollback

The player approved the D420 V2 animations for production in PR #126. Battle defaults to the new art and passes its variant to units before they enter the tree. Legacy and D420 SpriteFrames are cached separately. Actual resource identity enables D420 presentation. The legacy fallback retains its original scale, facing and motion. QA stores its comparison setting on Battle, outside campaign state and saves. [Review contract](ENEMY_VISUAL_POLISH_V2_REVIEW.md)

## Living Arenas V3 — all Act I combat paintings

Keep one backdrop shader and the shared Image mask cache. V3 profiles reserve the entire lower source band from Y=360 for combat, including an empty mask row before the boundary. Death Wager uses its own mask on the same Ossuary painting as Ossuary Gate. Iron Wall triggers its localized transient from the existing second-wave start. The Court mask is tied to the released D271 painting. [Contract and verification](LIVING_ARENAS_V3.md)

## Living Arenas V2 — local backdrop phase reaction

Resolve shared artwork by encounter where needed. Ossuary Gate uses a living profile while Death Wager retains its legacy ambience on the same painting. The combat enrage handler tells the backdrop the phase. The backdrop owns the visual ramp and observes its existing pause and finish clock. Keep the combat floor and telegraphs outside the mask. [Contract](LIVING_ARENAS_V2.md)

## 2026-11-19 — final acceptance of all Act 1 Travel scenes

The player explicitly confirmed "там все ок. меня устроило" after a complete 24-event Cinematic Travel coverage review. **All 24 unique event Travel scenes are artistically accepted**, including the seven earlier locations, Batch 02 seven and Batch 03 ten. Retain the approved art, Jack scale/placement, character contact and exact event outcome visual states; no unsolicited rerender or second art pass. This approval does not certify a completed manual full-act run, and does not make every combat victory a unique Travel event.

Combat Planning 1.0 with gothic Visual V4 is already production in `main`, with player-approved battle planning; its actual gameplay balance remains suitable for future playtest. Proposed next focus: a grounded full Act 1 playability audit, not a new game design direction. [Session handoff](NEXT_CHAT_HANDOFF_2026-11-19.md)


## Cinematic Travel Batch 03 — production release (2026-11-19)

The event resolver supplies the exact committed variant to Travel V2. The Well keeps its existing choice timing and joins the shared SceneRouter. Jack is a visual companion when present in the resolved Ranger party and occupies no hero slot. Batch 03 stages adult height against each location's ground plane and keeps walking Jack at 34% of adult stature at matching depth. Resized transparent layers keep original source hashes as the rollback reference. The user authorized the production rollout after the scale correction. [Merged PR #119](https://github.com/zampolit73/Misdeal/pull/119) · [Runtime contract](TRAVEL_BATCH03_REVIEW.md)

## Combat Planning — user-approved campaign rollout (2026-11-18)

The player tested the individual tactics and V4 visual dock, accepted the pilot and explicitly requested **all battles**, superseding the earlier QA-only restriction. Integrate the approved planner with the ordinary Battle scene for every authored encounter, solo/duo/trio and Bone Warden XIII. Preserve the same per-hero 1–3 order contract, transient explicit enemy assignments, mandatory event fallback timers, non-looping order flow, DS3/V4 art and real existing BattleUnit combat. Never regenerate another arena or fork the combat simulator.

Sacrifice and Defiance remain one-use orders in «Классика». Wave breaks preserve surviving heroes' HP and allow new orders. Campaign drafts are transient. The existing Battle result and Last Deal screens own their routes, and the optional orders report reads the fight log. The F6 pilot opts out of the campaign controller. [Released in PR #117](COMBAT_PLANNING_ROLLOUT.md)

When V4 would cover the initial formation or nameplates, open preparation with a compact field view. «Открыть боевой план» opens V4 and «Поле боя» returns to deployment with the same drafts. This allows Court of the Mute to keep its authored floor and formations.

## Combat Planning Visual V4 — approved reference

Use the [approved command board](qa/combat-planning-visual-v4/approved_reference.webp) in campaign and pilot. Preserve the V3.1 interaction and arena. Use live Godot text and controls over individual DS3 material surfaces and drawn symbols. See the [native reference comparison](qa/combat-planning-visual-v4/README.md).

## Combat Planning UX V3.1 — pilot polish

The player approved the V3 two-mode structure. V3.1 introduced distinct timed and conditional limit language, a temporary overview hover marker, a last-order remove icon, and clearer row text.

## Combat Planning UX V3 — one bottom panel

Overview and order detail replace each other within the same bottom panel. Target picking temporarily reduces the panel to a single hint and returns to the selected order on confirmation or cancellation. Start is available in the overview. The same layout is used between waves, with rows for survivors. This replaces the V2 screen layout in PR #117.

## Combat Planning UX V2 — overview on the arena

The default view shows the full party plan. Clicking an order opens only that order's controls while placement stays usable. Target picking uses temporary numbered badges. Same-encounter replay resolves weak references from an ordered spawn signature. A different encounter or wave clears the active binding. The first-wave draft is kept for a full retry. The report opens with a factual summary and offers the detailed log on demand. These choices are ready for player review in PR #117.

## Combat Planning 1.0 — original pilot rules

Each hero has up to three independent, non-looping orders with Assault, Defense or Hunt, a target priority and an optional enemy from the current encounter. Transition on time, damage dealt, damage taken, personal kill or HP at or below 50%. Event conditions have a mandatory 2–12 second fallback. The final order persists for the fight. Existing BattleUnit resolves combat, including Jack and rare one-use orders.

## Production authorization — Batch02 / QA Hub

After accepting the final crown walk along the marked garden path, the user explicitly requested production merge. PR #114 and #115 are released to main after green mandatory checks. Prior review-only restrictions for this delivery are satisfied; the accepted art, smaller props, staging and gameplay remain locked for subsequent work.

## Broken Crown — locked small-prop presentation

User approved approved_master.png SHA256 a9128b4a0920ccf0f1aa8f11d56595c614ad1a30aff1118645b20720906f4a09 and requested every outcome use its smaller crown/armour/sword/candles. Keep this exact master as the shared scene base. Consequence changes are limited to the crown patch, preserving all surrounding pixels between actions. Keep original V2 assets unchanged for provenance/rollback.

## Travel Batch02 V2 — explicit transient action context

The seven new locations map to the31 exact approved visual actions. Actual RNG result, purchased candle role/artifact and bridge recruitment mode are captured by the existing successful event handler and used only by presentation. Never reroll or infer them from final stats, persist no new save keys, and retain each corrected V2 actor_stage independently. Existing seven locations and mechanics remain locked. [Contract](TRAVEL_BATCH02_V2.md).

## Cinematic Travel Pilot Batch01 V3

Batch01 visual purchase role is transient only. Saved gravedigger_shop outcome remains bought; missing legacy role never invents a role-specific purchase. Exact prepared V3 assets await one unified native review. Old accepted scenes, mechanics and atlases unchanged.

## Scene05 — final outcome readability ACCEPTED (2026-11-12)

The approved granary scene is finalized with clearly distinguished `fair` (open hidden stock/torn bag/spill), `silence` (closed stock and under-ledger gold) and `passed` (closed stock, no bribe) outcomes. PR #112 is merged and CI green. Do not repaint or restage without a new user request. Scene06 `last_signal` needs separately approved artwork.

## Cinematic Travel Scene05 — The Granary of Dead Rations

Scene05 is an indoor grain-store aftermath, not a toll booth. Exact approved source is immutable; only bounded grain-store restoration and original-source prop animation are allowed. Straw soldiers stay inert. Scene04 and D412 unchanged; user artistic approval remains mandatory before merge.

## Scene04 — exact source, intact camp/gate, NE presentation

User-supplied Campfire PNG is immutable; only separate spare-gear storage patches express existing outcomes. Squire/worn boots stay untouched. Connected camp/gate/near props share source coordinates and displacement; avoid portal/rope cutouts. Use newly drawn NE rear poses, not mirrored Scene03 or changed D412 atlases. Existing V2 optional staging hook suffices. No merge or claim of runtime artistic approval before user native review. [Contract](TRAVEL_CAMPFIRE_WITHOUT_MASTER.md).

## Scene03 — user-directed rear presentation walk

For the explicitly requested away-from-camera route, use a separate short three-quarter rear walk per hero, never rotate/mirror the original side-view D412 poses or modify their combat atlases. Perspective staging/colour haze opts in only through this panorama; existing Travel V2 navigation and other scenes remain unchanged. This supersedes horizontal Scene03 staging, not the approved backdrop or reactions.

## Scene03 — one canonical standard; immutable original

Retain the exact user-approved dressing-station PNG. Source-space cloth-only repairs remove the duplicated lower emblem and depict the three existing aftermaths; do not animate/deform either figure or add another gameplay effect. Reuse Travel V2 and D412, with an optional data-driven solo offset whose default preserves all older scenes. Final animated staging needs user F6 review. [Contract/provenance](TRAVEL_LAST_DRESSING_STATION.md).

## Travel location selection - explicit authored resource per card

CATALOG.LOCATIONS maps resolved card ID to a TravelTransitionData resource; outcomes control local reactions/text, never progression. Existing road remains the default for other supported cards, not a random replacement for an authored location. Scene02 uses the exact approved posthouse PNG, independent bones-only bird animation and point-corrected distant heraldry; no second router/manager or saved travel state. [Scene02 contract](TRAVEL_LAST_DAWN_POSTHOUSE.md).

## Travel V2 - preserve art and transition ownership

Original PR104 background and D412 atlases remain immutable. GPU cutouts and small occlusion reconstructions supply six depth planes; frame/sole adjustments apply only to travel sprites. Existing SceneTransition owns overlay admission and dismissal under its opaque veil; no second manager or saved stage. Every effect uses the presentation clock. Artistic acceptance is pending user F6 review. [V2](CINEMATIC_TRAVEL_V2.md).

## Cinematic travel — presentation, never progression

Travel V1 is a temporary CanvasLayer owned by the existing SceneRouter, not a new router/autoload or saved scene. Capture resolved_card_id/outcome/party/narration/Wizard/duration before complete_active_card clears the ID. Existing completion and save happen first; visual layer emits finish once and existing SceneTransition opens Table. Loading uses the saved Table/Reward directly. First art scene only; exact D412 battle atlases unchanged, reused walk frames are prototype travel presentation. [Contract](CINEMATIC_TRAVEL_V1.md).

## Choice art correction — one image per decision

The player explicitly corrected the shared-picture interpretation with the actual three-choice screen. Deliver 15 distinct, action-specific paintings, three per event, preserving approved identities/style and mechanics. This supersedes the earlier "same event picture across three choices" decision. No new card art, background replacement, NPC subsystem or gameplay branch. [Action matrix](ECHO_SIEGE_CHOICE_ACTION_ART.md).

## Event scene art — autonomous five-image commission

The user's Event Choice Art Pass explicitly delegates creation, final selection and integration of ONE finished scene per event, rather than stopping at an options review. This overrides options-first only for this commissioned five-event pass. Card art/source identities, palette, heraldry and mechanics remain locked. Use a distinct event illustration derived from each exact approved card source, with the same event picture across its three choices (not three invented branches). Full source/prompts/manifest and real Godot QA required. [Contract](ECHO_SIEGE_EVENT_ART.md).

## Echo of the Siege — Narrative V2

User-approved narrative implemented for all five events: undead seamstress tending a skeleton, postal clerk and one skeletal pigeon, young squire in oversized boots, quartermaster cheating straw soldiers, skeletal signal watchman. Short card hooks, compact event scenes with resident dialogue, exact Wizard lines and fifteen literary resolutions now match the approved paintings. All choice keys, numbers, gating, clues, debt and save contracts retained. Art hashes guarded; actual QA uses `scenes/dev/final_five_playtest.tscn` (F6), plus full GUT and native 45-frame capture. Delivery: [PR #100](https://github.com/zampolit73/Misdeal/pull/100); [native QA and F6](qa/echo_narrative_v2/README.md). Final-head CI is authoritative.

## Living Arenas — bounded pilot and immutable paintings

The requested castle courtyard maps to approved `firing_square` (Расстрельная площадь). Extend `authored_backdrop.gd` with one local ShaderMaterial and three cached region masks; retire only the duplicate legacy atmosphere on these pilots. No new parallel scene hierarchy, combat random draws, objects per frame, sound or global TIME shader clock. Effect time follows delta, pause and battle completion; QA/accessibility can restore the exact original texture by disabling the material. No other arena opts in until the user approves the three real Godot pilots. [Technical contract](LIVING_ARENAS_PILOT.md).

## Echo of the Siege — «Погасший сигнал» approved; series complete (2026-11-10)

## Echo of the Siege — Borrowed Boots user art supersedes quartermaster (2026-11-10)

**CURRENT APPROVED `borrowed_boots`:** exact latest user-supplied 1280×853 painting showing a curly-haired young partly skeletal squire putting on giant armored leather boots in the ruined castle encampment, with correct burgundy/gold crosswheel banner, lantern, shield and helmet. **This replaces the previously approved boot-inspecting quartermaster illustration; that older decision is now historical.** Source PNG SHA256 `2ec39769890b2229255b62d46e7585186cf23b31b1c63a1da0c064c39f66d519`; Library `/Misdeal/approved_art/borrowed_boots_echo_siege_squire_v2_2026-11-10.png`. Exact game-sized WebPs and safe binary installation ZIP created; SHA256 and instructions in [ECHO_SIEGE_BOOTS_V2.md](ECHO_SIEGE_BOOTS_V2.md). **New boots v2 assets not yet in GitHub's main.** All other four approved event images and game mechanics stay immutable. Do not confuse this with reapproving any of the other images.


The user selected option **1** of the last presented 3 options for `last_signal` / «Погасший сигнал». Final image has a single armored undead watchman on a crumbling stone battlement, a completely **extinguished iron signal brazier raised on a long pole**, full moon behind torn dark clouds, a frayed burgundy banner with aged-gold ring-and-cross emblem, and barren ruins stretching into the silent valley. **Not** the spyglass/lantern variants. Preserve exact picture, pose, moonlight, architecture and emblem. Original PNG: `a_dramatic_cinematic_dark_fantasy_concept_art_sce.png`, size 1536×1024; SHA256 `2a53828e4fec3105605502fe5a4aa05610c5af46f5f8d61e35fc79cde7854026`. Stored in user's Library as `/Misdeal/approved_art/last_signal_echo_siege_approved_2026-11-10.png` (file `file_00000000fd0c8212a5d8f6cba156e016`, library `libfile_6277be1be5f481919240b3e0a53bd454`). Art-only approval; actual runtime GitHub WebPs not yet replaced.

**Five of five Echo of the Siege artworks are now individually user-approved.** A verified local ZIP package of sources, 448×274 card WebPs and 1280×720 event backdrop WebPs exists in the 2026-11-10 project chat. See [ECHO_SIEGE_ART_ROLLOUT.md](ECHO_SIEGE_ART_ROLLOUT.md). Do not conflate ready-to-integrate assets with a committed runtime change; no native game QA or CI pass has been performed for this replacement batch. Mechanics and existing DS3 are locked unchanged.

## Echo of the Siege — «Неверные гири» approved (2026-11-10)

User **explicitly approved** the last illustration for `false_weights` / «Неверные гири», AFTER supplying the exact heraldry reference. This is the revised gatehouse tableau, NOT the earlier incorrect round-cross flag version. Lock the accepted scene: in a stone gatehouse with a distant burning castle, a ragged, skull-faced undead quartermaster fraudulently adds a gray stone to the **left pan** of old brass scales; **grain occupies the right pan**. His audience is **only helmeted, straw-and-wood scarecrow soldier dummies**, including one close in the right foreground; **no living soldiers**. Keep the warm lantern at left, tally-marked parchment, ink quill, weights and spilled grain on the table. The point is a deceiver compulsively repeating ration fraud when no defenders survive. **All burgundy standards and cloth insignia** use the approved in-game gold ring-and-cross-with-extended-spiked-shaft sigil (not the tower-and-wreath or basic quadrant-circle). Character, mannequins, scale, lighting, angles, scene composition and painted style are approved **as pictured**: future edits require a specific user request.

Exact approved full-resolution source: `a_highly_detailed_cinematic_dark_fantasy_medieval.png` (1536×1024, SHA256 `6d1c166f5587a68f366f68b210e3f6cae748d8a35a77cadc2bab605d399e95d6`). Durable original stored in user's Library: `/Misdeal/approved_art/false_weights_echo_siege_approved_2026-11-10.png` (library ID `libfile_65edaaee10448191860c137b40fa1234`, file ID `file_00000000b77882129cf9ec83b78f1c8e`). **Not yet integrated into the GitHub runtime asset** `assets/pixel/events/final_five/false_weights/{card,backdrop}.webp`; this approval is visual-only. At rollout, use the exact PNG, existing `scripts/dev/pack_final_five_assets.gd` fit rules (card 448×274, backdrop 1280×720), preserve original source/rollback and validate native F6. No changes to event text, outcomes, card logic, DS3, save flow or other scenes.

Status: **4/5** Echo of the Siege new art approvals: `banner_seamstress`, `unsent_letters`, `borrowed_boots`, `false_weights`. Only `last_signal` / «Погасший сигнал» remains unapproved.

## Echo of the Siege — «Чужие сапоги» approved (2026-11-10)

The user approved **the FIRST illustration from the immediately preceding four-illustration reply** for `borrowed_boots` / «Чужие сапоги», NOT the second/third squire variants or the scavenger. This is the user-chosen artwork even though the generation diverged from the intended "young squire" character: it portrays a skeletal undead quartermaster/caretaker in a dusty, ruined gothic castle stores/boot depot, inspecting/cleaning a large old leather boot above a long dark workbench. A black iron lantern warms the bottom left; a precise line of abandoned soldiers' boots recedes along the table to the right; cold daylight through a tall arched window; dusty shelves, an old helmet and frayed burgundy cloth. A hanging *background* banner bears a faded golden tower-and-wreath heraldic emblem; a ring-and-cross emblem is on the table drape. **Preserve the actually approved pixels** rather than silently changing heraldry or reinterpreting the scene. If consistent heraldry needs revision later, obtain a separate art approval.

Exact chosen source PNG: `a_detailed_cinematic_dark_fantasy_highly_detail.png`, size 1535×1024, SHA256 `7cf1d2d0fa0cd813bdc0017b49d920f0fbd5692b0013f6d90cc716cb0120e88b`. Durable source in user's Library: `/Misdeal/approved_art/borrowed_boots_echo_siege_approved_2026-11-10.png`, file ID `file_000000003e2c82129c74f5c57a2f7f63`, library ID `libfile_8eeb8fef6848819189a8f8a6f568ec47`. This approval is **art-only**, not yet integrated in runtime GitHub's `assets/pixel/events/final_five/borrowed_boots/{card,backdrop}.webp`. Future integration should pack exact approved PNG using existing 448×274 card and 1280×720 backdrop sizing, retain rollback sources and verify native F6. Do not change mechanics, save, DS3, other cards, or their approved artwork.

Status: **3 of 5 newly repainted Echo of Siege event illustrations approved** (`banner_seamstress`, `unsent_letters`, `borrowed_boots`); `false_weights` / «Неверные гири» and `last_signal` / «Погасший сигнал» await art selection.

## Echo of the Siege — «Запертая почта» approved (2026-11-10)

The user explicitly approved the *revised third composition* for `unsent_letters`, «Запертая почта». This approval LOCKS the final artwork, not a new game feature, and supersedes only this card's original event illustration in future art rollout. The approved scene depicts a gaunt undead castle postmaster at a crowded mail desk and half-open iron-bound letter chest, pressing a sealed envelope into the chest; worn parchment bundles, a wax press, warm candles and a distant besieged castle. **Exactly ONE pigeon, and it is a skeletal pigeon:** perched at the far right on the open chest lid. All other pigeons were removed. A hanging burgundy flag behind the postmaster carries the castle's approved **gold ring-and-cross sigil** from the in-game reference (not the old castle-tower symbol). Keep the approved composition, character, props, palette and lighting; no extra birds, alternate banner, UI frame or text painted into the image.

The exact accepted PNG is `скелетный_почтмейстер_в_готическом_архиве.png`, 1535×1024, SHA256 `3e84b66a1109af5867126e6a3d87dd480d28f6fe3641fef137ef8becfabb5e0f`. Durable source in user's Library: `/Misdeal/approved_art/unsent_letters_echo_siege_approved_2026-11-10.png` (`libfile_fd1ee82e7c44819192a75051f6d4d69c`). Current GitHub's runtime `assets/pixel/events/final_five/unsent_letters/{card,backdrop}.webp` are **NOT YET replaced** by this source. Next art integration should pack the exact approved PNG for 448×274 card and 1280×720 backdrop using the project's existing art-fitting pipeline, preserve source/rollback, and validate in native F6. Mechanics, choices, event text, DS3 skin and other cards are unchanged. At this point TWO new Echo of Siege scenes approved (`banner_seamstress`, `unsent_letters`); THREE still await review (`borrowed_boots`, `false_weights`, `last_signal`).

## Echo of the Siege — approved art direction (2026-11-10)

The user approved the final illustrated `banner_seamstress` / «Знамя на бинты» scene in this chat. **This approval supersedes only that event's prior illustration, not its gameplay or the other four card arts.** Scene lock: gaunt half-undead seamstress cuts a frayed burgundy banner into bandages in a ruined stone infirmary; skeletal soldier waits on the right; iron shears, folded bandages, candles, cold courtyard, lighting, faces and framing stay unchanged. Heraldry lock: the banner bears the **exact distressed gold circular cruciform sigil** from the user's in-game hanging-banner reference (not a castle emblem). The user specifically rejected redrawing the characters or environment while replacing the sigil.

Source approved in chat: `a_highly_detailed_cinematic_dark_fantasy_illustra.png`, 1536×1024, SHA256 `be70f5375c703fc9ad4c5a1f5cfb57eea5f499ac849526348fa842ee483e39b2`. This hash identifies the actual chosen image, not its previous drafts. Persistent image source is in the user's Library: `/Misdeal/approved_art/banner_seamstress_echo_siege_approved_2026-11-10.png` (`file_000000006ed48212847ce00b8378bfc7`, `libfile_ac4d596493988191a8bbaf833d428fac`). **The runtime image asset has not yet been replaced in this docs-only approval commit.** The next art integration must use *this exact accepted source*, create 448×274 card and 1280×720 event backdrop following `scripts/dev/pack_final_five_assets.gd` fit rules, leave original files backed up, and verify F6 / native captures. Four other new event illustrations remain unapproved for the «Echo of the Siege» repaint series; propose 2–3 rendered variants each before any replacement.

## Final five — autonomous art selection and run-local event outcomes

User explicitly delegates selecting three rendered candidates per new card for this batch. Five independent events use existing outcome/save/fact contracts; footwear movement multiplier is shared by Battle and dossier. No new hero/enemy, permanent stat power or altered 24-fragment requirement. Existing two offers and12+XIII retained. [Details](ACT1_FINAL_FIVE_CARDS.md).

## A1V1 — Memory Stained Glass concept direction (2026-11-10)

## Memory Glass — enlarged inspection

Enlarge button opens fit/native zoom with wheel, LMB drag and bounded pan. Same original art/unlocked masks; ESC returns to the unchanged memory selection before closing Table overlay. [Controls and native QA](MEMORY_VIEWER_CHRONICLE.md). RELEASE required before merge.


## Memory viewer — approved Variant3

«Хроника осколков» integrated in production: original glass left, framed scrolling reader right, group tabs above, four fragment buttons/page below. Reuses dossier frame; all24 unlock/mask/save/reset rules retained. [Layout, native QA and F5/F6](MEMORY_VIEWER_CHRONICLE.md). RELEASE required before merge.


## New Game — clean memory (user correction)

Confirmed main «Новая игра» starts at0/24 with archived prior data. The separate dialog action «Новый забег — сохранить витраж» and RunEnd preserve collection. Cancel/load/startup never clear it. Local245 GUT tests and native confirmation→Intro→Table0/24 pass; RELEASE required before merge. [Reset contract and QA](RUN_SAVE_SYSTEM.md).

## Run save system

New Game/Continue/Exit and ESC Save/Load/Save & Exit/Main Menu; validated versioned slot plus backup,67-field audit, safe Table/Reward checkpoints and permanent-memory rewind protection. [Architecture, field inventory and QA](RUN_SAVE_SYSTEM.md). RELEASE checks required before merge; native screenshots under docs/qa/run_save. Local user settings preserved.


## A1V2 — «Витраж Памяти»

24 persistent narrative fragments, approved immutable art, real completion hooks, cap8/run, protagonist gates, modal viewer and restrained Table apertures implemented. No combat/economy/clue carryover. Local234 GUT tests and native0/7/24/ESC/pixel-preservation/restart checks pass. RELEASE CI required before merge. [Contract, trigger matrix, evidence and F6](A1V2_MEMORY_STAINED_GLASS_QA.md).


User liked and asked to preserve the stained-glass Act I storytelling concept: **24 recoverable shards (12 castle chronicle + 4 memories per Knight/Ranger/Mage), acquired over several runs**, partial discoveries per run and no need to finish in one. Restore the castle's past and conflicting viewpoints rather than merely collect art. The main Act I truth must still be intelligible during the first successful run; no permanent combat-stat power via collection. Keep current 12+XIII Fate Spread, two offers, fixed approved tabletop/wizard/art, class-variable protagonist and existing run-local A1M1/A1M2 facts. Full candidate 24 narratives, non-spoiler constraints, approximate pacing and open questions: [ACT1_MEMORY_STAINED_GLASS_CONCEPT.md](ACT1_MEMORY_STAINED_GLASS_CONCEPT.md).

User floated placing the stained glass **behind the Wizard** as an *idea to consider*, NOT a locked art/layout decision. Actual approved background places Wizard over the center; inspect visual alternatives before changing it. No meta-save, shard gameplay, illustrations, exact unlock rules, or visuals were authorized/implemented by this narrative discussion. Future major design/visual work needs separate approval. Canon: hero consciously sacrificed castle, Chancellor forged promised rescue, Commandant continued deceit and IS Warden XIII; don't spoil boss identity early; undead cause undecided.

## D418 — selected Jack gateway illustration (2026-11-09)

User selected **first, ruined gateway** from three rendered dog-event paintings. Integrate exactly that original scene in existing card/event materials, without baked UI/text or repainting other cards. User request authorizes Ranger-gated event and three outcomes (recruit for a loss, pass, take something for enhancement). Jack is an animal bound to Ranger, not a new fourth hero class or a change to solo/duo/trio compensation. Pricing/stats are documented implementation defaults, subject to feedback.

## D414 — approved dossier integration and reference polish (2026-11-09)

User approved D413 and authorized integration followed by interface refinement. Preserve those exact hero portraits and D412 combat figures; use the supplied reference for the specialization ribbon, stat symbols, selected/filled-state emphasis, actual relic illustrations and full-width party summary. All values and availability still come from existing RunState logic; do not copy mockup numbers or invent clickable upgrades/relic actions.

## D417 — UI feedback may not own game actions (2026-11-09)

User requests restrained UI motion. Use opt-in presentation tweens: modal alpha/10px slide, subtle hover lift and button compression; cancel superseded tweens. Never delay/emit pressed actions, change stats or transition/deal/choice timing. Card controllers retain ownership of selection transforms; button feedback is attached only to explicit action controls. Disabled buttons restore baseline; opening animations cancel on close. Keep artwork/layout/style intact.

## D416 — Table backdrop must not depict playable offers (2026-11-09)

User explicitly requests an empty table behind live cards. Remove two obsolete baked encounter cards and their Hold/+ markers from the background only; keep actual two-offer dealing, hover/choice/discard animations and timings. Preserve the approved surrounding artwork exactly and the original bitmap for rollback. Existing static peripheral HUD/counter masks are outside this bug fix.

## D415 — shared approved hero identity on protagonist choice (2026-11-09)

User explicitly requests reusing the squad-dossier hero paintings on ClassSelect and allows cohesive UI refinement. Use the exact D413 thumbnails and bronze panel border, dark caption wells and serif hierarchy. Preserve existing tabletop Wizard/background, logo, all class copy and source stats,272x338 choice geometry, hover preview and two-step confirmation. No new art direction, companion grants or combat changes. D282's old D278-frame lock is superseded for this screen only by this explicit user request; original materials remain for rollback.

## D413 — dossier art follows current combat identity (2026-11-09)

User requested squad UI matching their Gothic reference and portraits matching actual figures. Preserve closed helmet/steel/burgundy sword-shield Knight, intact olive hood/bow Ranger and silver-haired violet-robed male Mage/staff from D412. UI reference supplies materials/layout, not a blue Knight redesign or new game rules. Keep dynamic stats/upgrades/relics/party state in native Controls.

## D412 full artwork approved for production (2026-11-09)

Following explicit approval of animation, refined quality and larger display, user requested integration. Activate the EXACT polished 75-pose package, preserve original sources and old C3 fallback. No new art direction, pose regeneration or timing changes.

## D412 motion acceptance (2026-11-09)

Player: «по самой анимации все ок». Lock all three 25-pose motion sequences. Requested follow-up is modest visual detail improvement and ~10% larger display; preserve relative stature, poses and timing.

## D412 — player-locked relative hero size (2026-11-09)

Player screenshot feedback: Ranger is the quality reference; Mage and Ranger should have the same body height, Knight only slightly taller. Supersedes D410/D411 relative size targets. Keep wardrobes, body-foot contact, equipment and accepted combat timing. New full animation production is one batch, not per-state micro-approvals.

## D411 — Armor mass over giant height for Knight (2026-11-09)

**New F5 native screenshot overrides the unapproved D410 visual factor.** The user's view of «МОГИЛЬНЫЙ ПЕРЕКРЁСТОК» shows player Knight at `1.38` too large. Reduce to `1.25`, matching Mage's visual factor; Knight should read as heavier through shield/plate/cape silhouette rather than being a giant. Ranger stays `1.00`, Mage `1.25`. Move Knight HP bar down for his reduced height without changing actual HP, hitbox, physical unit root or grounded foot position. Keep all approved C3 source character art and animation pacing. D410 visual height was **rejected**, D411 new look still awaits player F5 acceptance. [QA](D411_KNIGHT_BALANCED_STATURE_QA.md).

## D410 — Player Knight must read as an armored frontline anchor (2026-11-08)

User native F5 feedback: Knight must not be the smallest member of the approved C3 three-hero cast; prioritize an imposing, broad armored silhouette over arbitrary uniform image scale. Correct the actual `BattleUnit` Knight-only visual factor (0.90 → 1.38), leaving Ranger (1.00), Mage (1.25), their approved art and all gameplay unchanged. Health bar must rise clear of the enlarged helmet, while ground contact remains fixed by sole-based Sprite2D origin calculation. Preserve source-painted Knight sword/shield/torn burgundy cape, accepted D404 WALK and D405 ATTACK and retain rollback. Native F5 final quality remains a separate user decision. [D410 QA](D410_KNIGHT_COMBAT_STATURE_QA.md).

## D408 — preserve authored C3 HIT silhouettes and props via isolated cel edits (2026-11-06)

Knight, Ranger and Mage HIT/DEATH must read as distinct painted 96px source poses rather than whole-unit scaling/recolor feedback. Preserve existing C3 576×480 lossy original atlases byte-for-byte and introduce isolated 96px lossless source cel overrides for true weapon/grip corrections (with image validation/fallback); never re-encode full source to fix a single missing prop. On lethal C3 hits, clear transient hit scale/color/offset before authored DEATH0. Freeze user-accepted D404 WALK and D405 ATTACK, preserve enemy/v2 behavior and actual combat hit timing. [D408 QA](D408_C3_HIT_DEATH_BATCH_QA.md).

## D404 — Actual hero C3 walk cadence may be displacement-driven, not new combat mechanics (2026-11-06)

The approved C3 six-pose WALK cycle should be sampled from **travelled distance** (nominal 12 pixels/source frame) in real `BattleUnit`, avoiding foot cycling when the unit is blocked or stopped during transition hysteresis. This is visual presentation only: no changes to party movement speed, tactical orders, collision, AI, combat timing, or source art; all original/v2 and enemy walk clocks must remain unchanged. Use native pixel alpha (not hidden RGB under zero-alpha) for sprite-matte QA. Do not call improved gait timing a substitute for the remaining 25 authored frame quality/polish per character.

## D401 — C3 weapon identity must stay continuous through animation (2026-11-06)

Player video exposed generated-source pose errors that previous alpha/uniqueness gates missed: the Knight's sword became a large halberd in mid-attack, and the Ranger's bow disappeared in final release. These are **not acceptable temporary costume changes**. The approved C3 Knight must retain **sword and shield** across all states, Ranger must retain **bow/quiver**, and male Mage **staff**; attack FX may separate, but character weapons do not arbitrarily mutate/vanish. D401 is a targeted artwork recovery and does not redefine combat mechanics or approve all animation frames. Keep earlier wardrobe lock: only Knight cape torn; Ranger/Mage clothes whole.

## D398 — new C3 artwork required in actual hero combat; source truth and rollback (2026-11-05)

After the player rejected D397 old-v2 recolor, they explicitly asked to deploy the **different approved C3 visual appearance**, not another hue/filter pass. We may run a **reversible image-derived C3 animation visual pilot** in combat with a strict handoff for native motion-art QA. The actual 25-pose graphics for each role must originate from the new richer character artwork, **never from recoloring the old blue Knight and old Ranger/Mage v2**. The first D398 source comes from an illustrated multi-pose board; background/labels are removed and individual RGBA 96px cels packed. This is not hand-pixel-authored source art and remains a pilot until native visual acceptance. Retain older v2 atlas files and a single rollback flag. Wardrobe rules UNCHANGED: ONLY Knight burgundy cape torn, Ranger olive cloak intact, male Mage violet robe/cape intact. No change to gameplay, DS3, waves or the 12+XIII Fate Spread.

## D392 — C3 approved character look and cape integrity rules (2026-11-04)

The player explicitly selected the **first richer D391 comparative concept**, with one targeted correction: **only Knight wears a visibly torn, battle-damaged burgundy cape**; the Ranger's olive cloak and male Mage's violet robe/cape should remain **intact with clean hems**, while still weathered and dark-fantasy. User approved the corrected comparison image («отлично подходит») and asked to continue. Preserve Knight heavy worn steel/burgundy shield+sword, Ranger human olive hunter+bow and quiver, male Mage layered violet robe/staff. Do not return to D390 crude polygon look or give all three ripped garments. The approval is for **visual character direction and wardrobe**, not automatic approval of an animation atlas or a cutout/downscale as final pixel art. Continue with comparative QA until in-arena 1× readability and genuine 25-pose motion are validated.

## D391 — Explicit player art rejection: discard D390 flat pixel miniatures (2026-11-04)

A real D390 F6 screenshot conclusively showed flat, primitive-looking source-pixel Knight/Ranger/male Mage **far worse** than existing and previous reference art. Player explicitly rejected D390 («это ужасно. Прошлые были лучше в 2 раза…»). **Reject and remove D390 trial assets and art method**, not the selected **C3 «Тёмный орден»** direction. GUT pixel coverage and 'original 96px polygons' are not sufficient art gates; do not build 25 original animations on a poor base and never silently replace production sprites. Future art must materially regain painterly texture, dimensional lighting, convincing human anatomy and readable weapons/boots at 1×, plus consistent original Misdeal atmosphere; show concepts and real arena comparison, and secure player's visual approval before integration. D389 earlier rendered sample is preferable aesthetically but **not final approved production art**. Preserve existing hero game assets and rollback path.

## HERO-C3 — Chosen art direction for hero miniatures (2026-11-04)

The player compared C1 (clearer conventional combat pixel art) against C3 (“Тёмный орден”) and explicitly chose **«давай попробуем с3»**. Lock **C3 as the candidate artistic direction** for all three player characters together: battle-readable scarred heavy Knight, frayed olive Ranger, worn violet-ash male Mage with restrained cool staff light. Keep common miniature material language and no baked base/podium on final runtime sprites. This is **not** approval of raw generated comparison boards as animation atlases and **not** a live production rollout. Current Knight static v4, Ranger/Mage animations, battle tuning, waves, DS3 and XIII remain untouched until valid transparent 25-frame per-character packs pass native visual review. See [Hero Miniatures Design System](HERO_MINIATURES_DESIGN_SYSTEM.md).

## D385 — DS3 wave break must respect screenshot-proven text capacity (2026-11-03)

Following user's actual D384 F6 screenshot, [PR #53](https://github.com/zampolit73/Misdeal/pull/53) fixes a visual regression: the approved lower Gothic DS3 plaque **fits only one readable text row** under tactics, so during the rare optional wave intermission show **either** the live nearest-first-target forecast **or** the hovered tactic explanation, never two rows stacked through the painted border. The chosen order is still visibly selected on its real button. Place the authored long left/right warning wholly in the upper-left arena sky during intermission, and keep surviving miniatures visibly separate within existing legal floor. Never fix it by adding fake/extra plates, route arrows, a new side UI, combat buffs, card art changes, or mandatory waves. [Godot CI 145/145](https://github.com/zampolit73/Misdeal/actions/runs/41693963970); real user F6 final signoff pending.

## D384 — Between-wave feedback uses existing order strip, not additional targeting overlays (2026-11-03)

The player asked to strengthen consequences of wave-time reposition and order decisions **without slowing normal combat**. [PR #51](https://github.com/zampolit73/Misdeal/pull/51) implemented one deliberately restrained **read-only nearest-enemy opening-target forecast** as the SECOND LINE of the existing DS3 `OrderDescription`, available only during a genuine wave break. It uses projected authored Wave II spawn locations + live surviving hero positions, reflecting the enemy `_find_nearest_enemy` algorithm without promising a fixed later focus; first line remains actual/hovered order. No arrows, grids, HUD additions, artificial buff/debuff, enemy changes or new waves. For drag UX, resolve **only overlapping** survivors after their mandatory intermission clamp to the real legal floor, preserving HP and death. Accepted optional wave resources stay `iron_wall` and `firing_square` only. [D384 QA](D384_WAVE_TACTICAL_BRIEFING_QA.md), [Godot CI 144/144](https://github.com/zampolit73/Misdeal/actions/runs/41684975966); human F6 readability approval pending.

## D383 — Approved second *selective* wave arena: Firing Square (2026-11-03)

User explicitly approved option A of [D383 left/right crossfire design](D383_FIRING_SQUARE_WAVE_DESIGN.md). [PR #50](https://github.com/zampolit73/Misdeal/pull/50), `721ff1f9`, merged after [Godot CI SUCCESS: 139/139 GUT](https://github.com/zampolit73/Misdeal/actions/runs/41680950521). **Lock:** keep Firing Square's five original enemies split 3+2, Wave II Bone Archers from opposite horizontal sides (left-rear and far-right) with clear pre-spawn warning; one optional redeployment, carried HP/death and one reward. D382 Iron Wall unchanged; all other battles, especially Bone Warden XIII, stay single-wave. Generic wave control must read encounter-authored status/Wizard lines from `EncounterData`, not reuse Iron Wall copy. No art replacement, arrow streak effects, compulsory waves, or global AI rewrite. Design approved and code native-tested, but human F6 pacing/fairness/visual acceptance remains OPEN.

## D382 — Experimental optional combat waves, not a global design change (2026-11-03)

Player instructed **«давай попробуем»** after discussing a small number of special arena encounters with tactical **reposition between waves**. The shipped **pilot** ([PR #49](https://github.com/zampolit73/Misdeal/pull/49), `6cf25e09`) is **only** existing `iron_wall`: two Crypt Sentinels first, then an authored ranged Archer + Skeleton from opposite flanks after the player manually confirms Wave II. **No more than two waves and one break in this test.** HP/injuries and death persist, no free healing or additional reward, one card completion, and rare one-use orders cannot be refreshed. Standard combat, solo/duo/trio scaling, all other arenas and Bone Warden XIII remain untouched.

**Architecture policy:** optional `EncounterData.second_wave_*.` Absence/mismatch means old single-wave behavior; do not enable by default. Reuse existing live hero drag and three basic tactics; do not introduce round-by-round turns or mandatory pauses across normal battles. **This is a reversible live gameplay experiment, not approval of a new global combat pillar**; final decision depends on user's F6 tempo, balance and visual impressions. Native CI [133/133 GUT PASS](https://github.com/zampolit73/Misdeal/actions/runs/41602412061); subjective F6 still unconfirmed. [Design/test](D382_IRON_WALL_WAVES_PILOT.md).

## D381 — Fate Spread is a live overlay on one frozen painted reference (2026-11-03)

Real user F5 screenshot after 4/12 revealed that the user-approved reference bitmap already contains example card portraits, ghost counters, printed Roman numbers (including erroneous **V at VI**) and the XII+XIII composition; live Godot UI must correct **only the painted stale elements**, not flatten a new static state. [PR #48](https://github.com/zampolit73/Misdeal/pull/48) merged after 128/128 native GUT and two real screenshots. **Lock:** keep original `assets/pixel/table/fate_spread/fate_spread_exact.webp` unchanged, one `fate_spread_geometry.gd` source for the I–XII slot centers/rotations/masks/ritual threads, 100% opaque example-header covering, future VI numeral correction until live card, V number outside IV card, mini card titles on one line within parchment with hover history for full names, XIII unaffected. Maintain 12 resolutions + XIII, no new gameplay or global DS3 skin replacement. QA snapshots at 4/8 are mandatory for subsequent Fate Spread UI revisions; user's subjective F5 approval still required. [Exact QA](D381_FATE_SPREAD_QA.md).

## Technical — Godot 4.7.x metadata must not be bulk-ignored (2026-11-03)

Following user's Windows Git logs and official Godot documentation, do **not** propose blanket `.gitignore` for `*.import`, `*.gd.uid` or `*.gdshader.uid`: import sidecars carry asset settings/UIDs, and UID files stabilize script/shader references across workstations. `.godot/` is the actual transient cache and is already ignored. For tracked GUT import local noise, use the backup-first opt-in `scripts/dev/local_git_hygiene.ps1 -RestoreGutImports` only after inspection, never `git clean -fd`, `git reset --hard` or blind restoration of `project.godot`. [Guide](LOCAL_GIT_HYGIENE.md); released in [PR #47](https://github.com/zampolit73/Misdeal/pull/47). No local modifications can be made by GitHub tools, and F5/Windows shell acceptance must be reported separately.

## A1M2 — Castle Memory extension shipped (2026-11-03)

User requested expansion after approved A1M1. [PR #46](https://github.com/zampolit73/Misdeal/pull/46) merged `2c12e5cb373f7d7126bad93da35e9c937c894efa` after [Godot native CI 124/124 GUT PASS](https://github.com/zampolit73/Misdeal/actions/runs/41518216229). Add run-local, deduplicated facts `rations_hidden`, `southern_march`, `silenced_witness` earned only by resolved events or victorious actual combats. Two limited mechanical consequences: Bone Tax gold 20 with ration proof (25 default), Last Camp healer 30 with route proof (35 default); central pricing getters agree with UI/affordability/payment. Preserve existing A1M1 Ledger 35/40, Moon Seal→Echo Crypt, Lost Purse→Shop, Debtor Bones→Tithe, party/scar/reward mechanics, 12+XIII, user-approved visual/audio systems. Never reveal Chancellor as the forger or Commandant's XIII identity in early lore, and do not canonize the undead curse cause. No new cards, forced deal, metaprogression or ending. [Exact gate](A1M2_CASTLE_MEMORY_EXPANSION.md); CI is not human F5 acceptance.

## A1M1 — Castle Memory approved scope shipped (2026-11-02)

Player selected C (story + mechanical replay diversity) and approved implementing the concrete pilot. [PR #45](https://github.com/zampolit73/Misdeal/pull/45) is **merged main**, `503f21f6609fd57878f8a87d50feead1ea1e3ae2`, [Godot native CI 103/103 GUT PASS](https://github.com/zampolit73/Misdeal/actions/runs/41512223357). `promise_heard`: resolved Moon Seal except leaving; `orders_conflict`: kept-seal relic or listening in Echo Crypt, or Court of the Mute **won**. Facts are run-local and recorded once, with source tracking; the same conflict from a second card cannot duplicate rewards/dialogue. Blood Ledger gold upgrade is **35** with proof, otherwise **40**; original gold/HP/artifact and other cross-card choice effects unchanged. Knight/Ranger/Mage share one canon but see different concise details. Wizard memory must yield to existing intervention, companion and Fate milestone lines. No forced deal, art/sound, stats, metaprogression, XIII changes or spoilers of Chancellor/Commandant. [Behavior and F5 QA](A1M1_CASTLE_MEMORY_IMPLEMENTATION_QA.md). CI passing does not imply player's subjective acceptance.

## D380 — parchment modifier is a two-line card-face summary (2026-10-31)

Player's real F5 screenshot shows that D379's free-form modifier wrapping cannot respect the narrow parchment strip, especially when three trade-offs appear. Preserve the full authored modifier string in the tooltip and all underlying upgrade mechanics; on the card face use a dedicated short, truthful maximum-two-line expression for each of the nine current upgrade IDs. Never compress away a negative cost or change numeric values to make it fit. Restrict Reward-only description copy to the central dark well, above the lower painted ornament, leaving the approved DS3 art/frame and table card surfaces untouched. Native mixed-party previews are required; an all-Knight-only QA screenshot was insufficient.

## D379 — Reward layout fixes may not alter the locked card art (2026-10-31)

The screenshot of Knight upgrades proves DS3 reward presentation can regress while the assets remain correct. Keep the exact painted 292×410 `front_frame.webp`, authentic Knight illustrations and card selection mechanics. Extend each live Reward Button downward solely for a real visible «ВЫБРАТЬ» affordance; reduce Reward-only chrome, render title in pale ivory on the dark painted strip and quick effect in dark ink on the pale inset, leave enough space for body copy. Reward, Table, gallery and Fate must not share arbitrary screen-space geometry. Require native 1280×720 triple-choice screenshot + layout assertions before release. This is a UI correction, not approval to change fundamental DS3 styling or game mechanics.

## D377 — verify real audible source before another sound replacement (2026-10-31)

User heard/perceived **no difference** from D374. GitHub shows ambience is genuinely disabled in the current `main`, but UI and Combat are independent sound sources, and local checkout state is not known. D377 [PR #40](https://github.com/zampolit73/Misdeal/pull/40) shipped a **debug-build-only**, hidden-on-start F5 diagnostic toggled with **Ctrl+Shift+M**: verifiable D377 build label, realtime playing voice counts, bus mute states and reversible isolation of UI, Combat, Ambience and quiet baseline. [Native Godot CI 86/86](https://github.com/zampolit73/Misdeal/actions/runs/41191238662) checks controls and bus restoration but not actual PC loudspeakers. Until this diagnosis, no arbitrary gain changes, further sampled backgrounds or music. Preserve D374 location ambience off, B Oak and D368 unchanged.

## D374 FINAL IMPLEMENTATION DECISION (2026-10-29)

[PR #39](https://github.com/zampolit73/Misdeal/pull/39) released after [Godot 4.7.2 CI 84/84](https://github.com/zampolit73/Misdeal/actions/runs/40854842019). Explicit user verdict after actual in-game listening overrides earlier partial F6 Courtyard preference: **NO automatic location ambience in production F5**. Retain old samples and attribution only for reference, use a default-off guard on SoundDirector, and allow F6 preview opt-in with state restoration. Preserve B Oak and D368. New atmosphere must be independently demonstrated within the real sound mix and approved before adding to production; clean silence is a valid design choice.

## D374 — silent-first default; rejected location audio must never auto-play (2026-10-29)

User played D373 live and unambiguously rejected the whole three-location ambience mix as **distracting and atmosphere-breaking**. Earlier relative approval of Courtyard in F6 was NOT approval for F5; **no location ambience passes the in-game quality gate**. Decision: all long location loops remain in the repo for archival comparison/licensing but have **production default disabled** through the centralized SoundDirector; F6 alone may explicitly enable audition, open in silence, and restore state on closing. Keep B Oak/table and D368 Combat independent. No more procedural hiss, synthetic place foley, obligatory 16-second loops, or automated location sound before an explicit playable demonstration and user approval. Dark-fantasy atmosphere starts with silence and meaningful existing interactions, not empty sonic decoration.

## D373 — source authentic recorded Foley, not synthetic roomtone after ear rejection (2026-10-29)

User says D372 only **Courtyard — Wind and Stone** was more or less suitable. [D373 PR #38](https://github.com/zampolit73/Misdeal/pull/38) merged following [81/81 native Godot PASS](https://github.com/zampolit73/Misdeal/actions/runs/40823152431); preserve that Courtyard WAV SHA unchanged and move Castle/Ossuary to actual recorded CC BY/CC0 material with formal license provenance and reproducible SHA-pinned importer. Do not describe AntumDeluge's spoke-scraping bone-like sample as an actual human bone recording. Real recorded cabinet door and water drops retain their physical sound identity; gameplay only gets edited 16s quiet spatial cues. Creative quality STILL awaits the player's real playback; CI cannot certify taste. Keep B Oak/D368 and game visuals/rules unchanged.

## D373 — retain partial player-approved Courtyard, use recordings for remaining locations (2026-10-29)

The player gave an explicit comparative listening verdict on D372: **Courtyard / Wind and Stone is the only more-or-less suitable option**. Castle/Ossuary synthetic sound objects did not sound like a physical place. **Courtyard WAV SHA is locked** `b88ee52f8673b43a20a15cfa88cfd77ac60ad4c49c7bcb87a0dc4c9e5a50c4e6`; don't retune it in this pass. D373 candidates for Castle and Ossuary are composites of real CC BY 3.0 and CC0 recordings sourced from OpenGameArt, with complete author/license/change credits [here](D373_RECORDED_FOLEY_CREDITS.md). No constant noise/music, no falsified sound realism, no approval until human listening. B Oak/D368/DS3/Fate unaffected.

## D372 — production rule: discrete environmental sounds over endless broadband noise (2026-10-29)

The user's "just white noise" report led to [PR #37](https://github.com/zampolit73/Misdeal/pull/37), [Godot 4.7.2 CI 79/79 PASS](https://github.com/zampolit73/Misdeal/actions/runs/40769450969). Ship **sparse 16s material events** (castle timber and stone/iron, courtyard intermittent wind+metal gate, ossuary separate dry bones and water drips), with verifiable near-silent gaps and limited delay tails. No generic hiss bed, no music. The current audio is **synthesized**, not recorded realism; quality approval is *not* implied by passing technical tests and may require later CC0/licensed authentic Foley. Preserve approved B Oak, restrained D368, D365 declutter and all game systems.

## D372 — reject constant noise as Misdeal environmental audio (2026-10-29)

Player directly rejected D371's clearly audible *white-noise* environment. Direction: low information density must mean **near-silent gaps plus diegetic audible material cues**, not constant broadband noise whose volume has been turned down. Initial 16s synth prototype makes wood, iron, stones, gusts and bones distinct via isolated events and timed preview; **real field recordings remain a possible future artistic quality pass if synthetic results are unsatisfactory**. Approval pending. Preserve user-approved B Oak, existing quiet D368 combat and D365 non-intrusive visuals; no soundtrack.

## D371 — visible audio verification required before another acoustic pass (2026-10-29)

[D371 PR #36](https://github.com/zampolit73/Misdeal/pull/36) ([Godot native CI 78/78 PASS](https://github.com/zampolit73/Misdeal/actions/runs/40767000965)) addresses the second report that *nothing seemed to change*: new stronger distinguishable synthetic roomtones (RMS ~0.078–0.100), explicit D371 diagnostic build header, independent Master/Ambience sine checks and live panner/voice/bus status. Do **not** treat a passing native Godot CI as proof of sound on the user's Windows output or infer that `git pull` succeeded. Determine installed build and whether Master, Ambience, or actual roomtones are audible. Keep production game UI and B Oak/D368 quiet sound and D365 VFX unchanged; no music.

## D370 — audible ambience is a functional requirement (2026-10-28)

User correctly flagged no discernible D369 sound: default -26dB gain stacking on low-level PCM was too quiet. [PR #35](https://github.com/zampolit73/Misdeal/pull/35), [native CI 75/75](https://github.com/zampolit73/Misdeal/actions/runs/40732846429), sets ambience voice -2dB and bus -3dB (still lower than most UI/Combat). **No change** to approved Oak B and restrained D368, no added score or visual clutter. For ambient sound changes, test both *waveform non-silence and mixer headroom*, and provide a same-bus F6 audible calibration signal; do not claim Godot headless tests certify speakers or subjective timbre. Human ear check remains necessary.

## D369 — low-roomtone production implementation, acoustic approval separate (2026-10-28)

[D369 PR #34](https://github.com/zampolit73/Misdeal/pull/34) merged `44f2e0b` after [Godot 4.7.2 CI 72/72 PASS](https://github.com/zampolit73/Misdeal/actions/runs/40711701797). Scoped constant **environmental air**, *not* music: three distinct authored synthetic `castle/courtyard/ossuary` 8-second loops, default ~-26dB combined voice/bus level, 1.6s persistent crossfades, real encounter arena IDs, silence for menus and end. Preserve D368 foley, B Oak tabletop and all approved DS3/Fate/D365 quiet visuals. A technically valid mix **does not mean the player has liked its sound**; human native F6/F5 quality acceptance remains an explicit gate. No new music direction approved.

## D369 — low-level location roomtone, not soundtrack (2026-10-28)

D369 pilot scope: three original **synthetic** short ambient loops, specific to interior castle, open courtyard and ossuary, default ~-26dB combined level via native Ambience bus, gentle 1.6-second fades in persistent SoundDirector, and explicit silence on menus/final screen. No compulsory score, hero/encounter gameplay changes, visual effects or alteration to D368 foley and approved B — Oak. Native technical CI and human subjective audio approval are separate gates. [Design/test contract](D369_AMBIENCE_PILOT.md).

## D368 — implementation verified, audio aesthetic still provisional (2026-10-28)

[D368 PR #33](https://github.com/zampolit73/Misdeal/pull/33) has landed on `main` (`20368dd`, [Godot 4.7.2 CI 65/65 PASS](https://github.com/zampolit73/Misdeal/actions/runs/40705404555)). The approved design constraint is **quiet/low-density combat sound**: sparse, short metal/bone/bow/bell/boss accents, six prioritized voices, family cooldown and no gameplay/VFX changes; Oak B preserved. The eight current samples are authored **synthetic Foley-style prototypes** that passed engineering checks **but are not yet ear-approved**. Local F6/F5 listening can trigger a focused retune without altering game rules.

## D368 — sparse combat audio, no new combat VFX (2026-10-28)

Implement a **candidate**, not yet an approved acoustic palette: 8 short original synthesized PCM foley-style cues, two alternating shared-family bow variants with 155ms cooldown, six capped voices, priority protection for real healing/boss/outcome events and per-event volume shaping. Keep existing `play_event` hooks, complete per-cue procedural fallback, independent Combat bus and user-approved **B — Oak** tabletop SFX. No hover effects, arrows, timing/AI changes, soundtrack or ambient bed. Subjective player F6/F5 review is a separate gate. [Detailed scope and checks](D368_COMBAT_FOLEY.md).

## D367B — approved Oak palette shipped (2026-10-27)

The user's **B — Oak** choice is production-locked. Live integration shipped through [PR #32](https://github.com/zampolit73/Misdeal/pull/32) squash `6d39c4e` after Godot 4.7.2 [CI 60/60 PASS](https://github.com/zampolit73/Misdeal/actions/runs/40532236638). Preserve original B deal sample, 4 short dry wooden/paper variants and procedural fallback; do not silently replace with A/C or add loud arcade cues. Subjective F5 mix check remains open; this does not approve combat foley or ambient music.

## D367B — user sound approval: Oak / дубовый стол (2026-10-27)

User explicitly selected **B** from the audible D367 A/B/C prototypes. Lock the worn oak tabletop / dry card friction timbre as the table sound identity, and play the **exact `d367_deal_b_oak.wav`** on normal live card deals. A parchment / C cursed remain archived comparisons, not production choices. Other table cues should be tactile, restrained and short. Keep a procedural fallback; avoid hover beeps, arcade chimes, constant music and noise accumulation. This auditory approval does not automatically approve new battle foley or ambient music. Implementation candidate and validation gates: [D367B_OAK_TABLE_RELEASE.md](D367B_OAK_TABLE_RELEASE.md).

## D366–D367 — verified mixer and audio sample approval boundary (2026-10-27)

**D366–D367 released to `main`** via [PR #31](https://github.com/zampolit73/Misdeal/pull/31), squash `cd487890d75fbf62336112a2cb254f8cffd3dc92`. [Godot 4.7.2 CI](https://github.com/zampolit73/Misdeal/actions/runs/40527079810) **SUCCESS**: **56/56 genuine GUT tests** including 5 new bus/WAV/volume/routing/audition cases; native table/battle DS3 smokes and real screenshot capture also passed. Existing live table/combat sounds remain procedural but now route to distinct `UI` and `Combat` buses. Silent persistent `Ambience` bus and SoundDirector available. Three playable original digitally synthesized card-deal prototypes A parchment/B oak/C cursed exist in the repository and F6 `scenes/dev/d367_audio_audition.tscn`, awaiting **user auditory approval**. Not new real-world foley recordings; no new live SFX, ambient loops, music, rewards or event sounds are shipped yet. No gameplay/DS3/Fate Spread changes. Full F5 12+XIII and independent RELEASE matrix still pending. Retain user approval as a separate auditory gate before changing live table sound palette. This is an explicit decision to keep the existing working soundbank as fallback until a timbre is approved.

## D366–D367 — Audio foundation without premature soundtrack (2026-10-27)

User accepted Dark Forge Audio 1 and prioritized sound/atmosphere after D365 eliminated visual battle clutter. Keep accepted DS3, Fate Spread, balance, combat VFX, card art and story untouched. Use native Godot audio buses for independent UI/Combat/Ambience mix and a persistent silent ambient crossfade helper; existing 22.05kHz monophonic procedural table/battle audio remains intact until sound samples pass *human auditory* review. Present three playable, transparently **synthesized prototype** card-deal sounds (A parchment, B oak, C occult), with a direct F6 audition scene. Do not mistake WAV import/GUT success for foley quality approval. No always-on score; a quiet soundscape should be optional and subdued.

## D365 — verified visual-noise rejection and preserved battle feedback (2026-10-27)

D365 user-requested declutter **VERIFIED and merged to `main`** via [PR #30](https://github.com/zampolit73/Misdeal/pull/30) as `67d5c852`. [Godot 4.7.2 native CI](https://github.com/zampolit73/Misdeal/actions/runs/40523091071) **SUCCESS**, 51/51 GUT (new D365 regression), GDScript import and D291 Battle native smoke PASS. Restored exact pre-D362 opt-in-only `ЦЕЛИ` preview; no automatic hover links/rings in combat. Removed Ranger/Bone Archer full-arena shot tracer/arrowhead while leaving actual shooting damage, animations, contact sparks, sound and HP unchanged. Preserved red/bronze damage numbers, green real support-heal connections, and prior magic line. **Player F5 check of this correction is still pending**; separate authored RELEASE matrix and human 12+XIII remain pending. Treat user feedback as final design preference until discussed; do not silently re-add hover arrows or long archer tracers.

## D365 — rejected live hover targets and archer traces (2026-10-27)

User explicitly reviewed D362–D364 in Godot and said **everything else is fine, but targeting on mouse hover and the shooting display are ugly and clutter combat**. Lock a *quiet battle* rule: only draw multi-target preview when the player explicitly selects `ЦЕЛИ: ВКЛ` during preparation, then hide it on Fight. No automatic cursor-triggered links/rings; do not draw arena-crossing arrows/laser trails for ranger/bone_archer shots. Use unit attack/hit animation, short local impact feedback, damage values/health and sound instead. Keep visually accepted green healing link and damage color distinction. This is visual-only; no new combat features or mechanics.

## D362–D364 — release verified, unchanged mechanical contract (2026-10-27)

D362–D364 released to `main` as [`00294879`](https://github.com/zampolit73/Misdeal/commit/002948799d4662053701c85b8e217f4e13924c79) via [PR #29](https://github.com/zampolit73/Misdeal/pull/29). Final [Godot 4.7.2 CI 40516027761](https://github.com/zampolit73/Misdeal/actions/runs/40516027761) **SUCCESS**: **51/51 GUT** including 2 added D362 target-focus tests, project import / GDScript and native smoke tests (D291 Battle UI included). Read-only hover intent, side-colored instant damage/straight-headed ranged feedback, real healing link and ring shipped. **Not changed:** damage/HP mechanics, AI, balance, sprite atlases, scenes/arena art, DS3, Fate Spread. **Still pending:** 3 human F5 combat clarity reviews and standalone authored RELEASE battle/animation matrix + full 12+XIII player run. Visual readability acceptance is not granted by CI; retain restrained DS3-era effects.

## D362–D364 — Combat clarity implementation policy (2026-10-27)

The user selected improving combat readability after the D361 QA audit. Keep approved DS3, arenas, hero/unit art, Fate Spread and gameplay mechanics intact. D362 adds a read-only hover focus (actual target, not an invented prediction once battle starts), without replacing the opt-in full precombat target preview. D363 uses honest instantaneous-attack feedback: target-specific red/bronze damage numbers and a straight short-lived headed line for ranged hits; no fake delayed projectile physics. D364 draws a soft source-recipient link only when a support ally actually receives >0 HP. Pilot fights: `iron_wall`, `last_bell`, `firing_square`. Human native quality approval remains open.

## D360 — release-verified final straight-arrow painting (2026-10-27)

D360 FINAL release verified: [PR #27](https://github.com/zampolit73/Misdeal/pull/27), squash main `6ee01f606d283e2f36823360ebc0178f134b4b34`, native [Godot 4.7.2 CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/40501281488) (import, GUT, D289/D315/D316, screenshots and evidence PASS; standalone RELEASE animation/battle matrix skipped). Exact approved final `firing_square_d360_approved_straight_arrows.webp` WebP 448×274 SHA256 `2d156da95541f8c31131581bb0a986384744c5b8fb1b49482aca745bd4cb6c72` / blob `0865337d3b76e8db5e744e4b4582b083d5eeeea3` present in main. User-approved third scene, revised to show bone archers shooting fallen skeletal bodies and straight shafts. D315 now guards 29 exact user-approved illustrations. No combat, DS3 or earlier art changed. Local gallery F6 + full A1P3 human F5 12 resolutions + XIII still pending. Planned art passes D356–D360 now complete.

## D360 — final Firing Square approved; PR CI pending (2026-10-27)

D360 user-selected third Firing Square scene has been revised TWICE after option selection: four skeleton archers fire at other fallen skeletons on the castle plaza, and the last correction straightens the arrow shafts. Exact approved final PNG `скелетный_рыцарь_в_огненном_дворе.png`: SHA256 `b32de7df8d9f9827221301ac977f5b900365e4551ba43490849f18c29d5908fc`. Only source for runtime `assets/pixel/card_unification_v1/run/firing_square_d360_approved_straight_arrows.webp` (448×274, SHA256 `2d156da95541f8c31131581bb0a986384744c5b8fb1b49482aca745bd4cb6c72`, Git blob `0865337d3b76e8db5e744e4b4582b083d5eeeea3`). D315 29 exact selected-image locks total. No gameplay, DS3, .tres fallback or earlier art changes. PR #27 currently undergoing Godot native CI; local F6 review and full A1P3 12+XIII F5 playtest are still pending. See `docs/D360_NEW_CHAT_HANDOFF.md`.

## D359 — VERIFIED: «Последний звон» released to main (2026-10-27)

User-approved FINAL third D359 Last Bell illustration (two skeletal bellkeepers, central bronze bell, two skeletal sword raiders) was released in [PR #26](https://github.com/zampolit73/Misdeal/pull/26), squash merged `ee0982a98d022779f233f8572ba7f2f875feeb1b` after [real Godot 4.7.2 Actions run 40455007006](https://github.com/zampolit73/Misdeal/actions/runs/40455007006) **SUCCESS** (project import/GDScript, GUT, D289/D315/D316, real scene screenshots and artifact upload). Runtime 448×274 WebP `assets/pixel/card_unification_v1/run/last_bell_d359_approved_option3.webp` verified present on `main`, Git blob `801c513160358a23e9ecce101eee41c8a387f281`, SHA256 `d8ceeaf98209dc097ee8f291b44c81702091f5fb0b2bd54d16291766ed254bc1`. Exact original SHA256 `584ada89fe9f9c280ed6dd1ba0bb921ecda4d04f1f2f002271bc8bef3ef0c9ea`. D315 protects 28 individually selected paintings. No gameplay / DS3 / preceding art changed. Full RELEASE battle-animation matrix NOT run; A1P3 F5 human 12+XIII playtest remains outstanding. User: `git pull`, F6 `scenes/dev/d315_card_ds3_gallery.tscn`, check «ПОСЛЕДНИЙ ЗВОН». Next D360 `firing_square` options-first.

## D359 — LOCK final third Last Bell painting (2026-10-27)

**D359 — «Последний звон» approved image release candidate (2026-10-27).** User selected the third composition and approved its full-res refinement: two hooded skeletal bellkeepers above the central large bell, two skeletal sword raiders defending stone stairs, cold blue moonlit gothic tower and restrained burgundy cloth. Exact source `колокольня_четырех_костяных_стражей.png` 1536×1024 SHA256 `584ada89fe9f9c280ed6dd1ba0bb921ecda4d04f1f2f002271bc8bef3ef0c9ea`; runtime WebP 448×274 Q86 center crop (0,42)-(1536,981), SHA256 `d8ceeaf98209dc097ee8f291b44c81702091f5fb0b2bd54d16291766ed254bc1`, Git blob `801c513160358a23e9ecce101eee41c8a387f281`, file `assets/pixel/card_unification_v1/run/last_bell_d359_approved_option3.webp`. Only `CardUnificationV1.RUN_CARDS.last_bell` changes; `.tres` fallback remains intact. D315 adds exact SHA, decode, dimensions, live-pixel verification: 27 native approved WebPs plus D350 Base64 = **28 guarded arts**. Encounter four enemies / healing and tactical placements, prior arts and DS3 remain unchanged. CI must pass before PR merge. Next D360 «Расстрельная площадь» three art choices; A1P3 full local F5 12+XIII playtest remains outstanding.

## D358 — release verification (2026-10-27)

PR [#25](https://github.com/zampolit73/Misdeal/pull/25) squash-merged to main at `ac0a52180ed98a068334b5f4940d126f6eaff1b2` after [real Godot 4.7.2 Actions PASS](https://github.com/zampolit73/Misdeal/actions/runs/40451151255) (project import/GDScript, GUT, native smoke D289/D315/D316, GPU screenshot capture and evidence upload successful). Full authored RELEASE battle/animation matrix skipped; human A1P3 F5 12+XIII run still pending. Exact selected third `iron_wall` scene `assets/pixel/card_unification_v1/run/iron_wall_d358_approved_option3.webp` verified present in main: binary Git blob `b621374d1523ab8cef9040b94ca0cebfb90c023e`, 448×274 WebP, SHA256 `2d5ece6be4f3c4e4e695ea91899ce92aa6fd83f9d5b5ecd2a749ead91f2e3d99`. TWO armored skeleton guards with iron shields, ONE rear archer. D315 safeguards **27 approved images** (26 native WebP files and D350 encoded). No game mechanics, prior arts, or DS3 changed. Player: `git pull`, F6 `scenes/dev/d315_card_ds3_gallery.tscn`, inspect «ЖЕЛЕЗНАЯ СТЕНА». Next D359 `last_bell` and D360 `firing_square` (two remaining card art passes).

## D358 — LOCK third Iron Wall standalone (2026-10-27)

User approved the standalone final third "ЖЕЛЕЗНАЯ СТЕНА" artwork `скелетные_рыцари_в_крипте.png` (1536×1024, SHA256 `c29623adbe26853c81bd59191cbda467e33e6ca809bb52e3b9eda39a3bf39a71`): TWO imposing armored skeletal shield guards and ONE hooded skeletal archer behind in a vaulted ossuary. Exact game WebP `assets/pixel/card_unification_v1/run/iron_wall_d358_approved_option3.webp` 448×274 Q86 center-cropped from (0,42)–(1536,981), SHA256 `2d5ece6be4f3c4e4e695ea91899ce92aa6fd83f9d5b5ecd2a749ead91f2e3d99`, Git blob `b621374d1523ab8cef9040b94ca0cebfb90c023e`. Only CardUnificationV1.RUN_CARDS["iron_wall"] changed; original card Resource art fallback stays. D315 exact-image checks: 26 native WebPs + separate D350 encoded WebP = 27 approved illustrations (hash, size, WebP decode, live pixel equality). Combat composition, rewards, Godot DS3 and other art untouched. Native Godot 4.7.x CI pending; PR merge only after green GUT/D289/D315/D316 and screenshots. Next D359 `last_bell`, D360 `firing_square`; full A1P3 F5 12+XIII manual run still pending.

Do NOT replace approved art with earlier small mockup or multi-panel concepts. No extra fighters in combat; keep two guards with shields and one archer.

## D357 — Release verification (2026-10-27)

D357 «ВРАТА ОССУАРИЯ» exact user-selected third standalone art shipped in [PR #24](https://github.com/zampolit73/Misdeal/pull/24), squash merge `578502b2a6a7d713de01837ca25c8ccae67b57a8`, after [native Godot 4.7.2 Actions CI SUCCESS](https://github.com/zampolit73/Misdeal/actions/runs/40398849776): project import/GDScript, GUT, native smoke (incl. D289/D315/D316), actual screenshot capture and evidence upload PASS. Binary `assets/pixel/card_unification_v1/run/ossuary_gate_d357_approved_option3.webp` verified on main (Git blob `eda1cda2b6a3309f2afe38071054ee736360c3ce`, 448×274 WebP SHA256 `24e7fec8df8ac4f4b4610eb4032b6066d1d50b1dcff89a17d10cb4959d339645`). Source approved `неживой_дозор_у_лунных_врат.png` SHA256 `f4442f0261219f832521fc1657305c4ac91884eed6d0febec8ecd36aae3c48e1`. Four defenders at gate: central skeletal guard, left bell keeper, right archer, right-side thrall. D315 protects 26 approved artworks; original .tres fallback, game mechanics, DS3 and prior arts unchanged. Local `git pull`, F6 `scenes/dev/d315_card_ds3_gallery.tscn` to inspect «ВРАТА ОССУАРИЯ». Next D358 «Железная стена», then «Последний звон», «Расстрельная площадь». Full manual A1P3 F5 I–XII + XIII remains pending.

## D357 — LOCK final Ossuary Gate illustration (2026-10-27)

Approved user-selected THIRD standalone D357 «ВРАТА ОССУАРИЯ» illustration `неживой_дозор_у_лунных_врат.png` (1536×1024 PNG SHA256 `f4442f0261219f832521fc1657305c4ac91884eed6d0febec8ecd36aae3c48e1`) shows four specific undead defenders: black-armored shield/sword guard center, bell keeper pulling rope at huge bronze bell left, bone archer on right and crouching bone thrall far right, at the same shut stone-and-iron ossuary gates; moonlit blue stone, burgundy banners, restrained warm torches. Runtime `assets/pixel/card_unification_v1/run/ossuary_gate_d357_approved_option3.webp`, crop (0,42)-(1536,981), WebP 448×274 Q86, SHA256 `24e7fec8df8ac4f4b4610eb4032b6066d1d50b1dcff89a17d10cb4959d339645`, real Git blob `eda1cda2b6a3309f2afe38071054ee736360c3ce`. `CardUnificationV1.RUN_CARDS["ossuary_gate"]` maps to exact art, legacy `.tres` fallback unchanged. D315 guards exact SHA256, WebP decode/dimensions, catalog pixels; 26 selected card arts (25 native WebPs + D350 decoded Base64). No changes to four-enemy fight, healing, formations, economy, DS3 or previously approved cards. Native Godot CI PENDING; no PASS claim until verified. Next three cards D358 «Железная стена», «Последний звон», «Расстрельная площадь», options-first. Full A1P3 local F5 I–XII+XIII playthrough pending.

## D356 — VERIFIED user-selected fifth round-table illustration (2026-10-26)

D356 artwork user-selected FIFTH round-table composition shipped with [PR #23](https://github.com/zampolit73/Misdeal/pull/23), squash d9727dcc6ecf5b360f25cd926f2e6ee921842c16 and [Godot 4.7.2 CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40338354135). The file assets/pixel/card_unification_v1/run/faceless_card_d356_approved_option5.webp is present in main, binary Git blob 9bf6b31e3cd315ad1d27e1001adbb4770ab9bf36, 448x274, SHA256 7f811babefa69692614db472be8233ec70112551324e7774600b74bdc47f925c. Godot import, GUT, D289/D315/D316 and real screenshot capture/evidence passed. D315 protects 25 selected card illustrations. Choices, prices, DS3, balance and previous art unchanged. User git pull, F6 scenes/dev/d315_card_ds3_gallery.tscn, inspect 'КАРТА БЕЗ ЛИЦА'. D357 next: guard + bell ringer + archer + thrall at actual Ossuary Gate (reject old empty-gate triptych). Full Act1 12+XIII F5 human playtest is not yet done.

## D356 — LOCK exact user-selected fifth round-table Faceless Card illustration (2026-10-26)

Approved D356 fifth option for «КАРТА БЕЗ ЛИЦА»: exact original 'готический_ритуал_с_чёрной_картой.png' (1536x1024, SHA256 94e3f8d6d6471fd3e232b94be5c55b735043670aac3832138b34d532a23b64bb). The picture shows an unmarked black card above the ROUND Misdeal Fate Spread table: red occult star chart, dark surface, bronze edge, burgundy cloth, candlelight, Gothic hall. Exported WebP 448x274 Q86 from crop (0,42)-(1536,981) at assets/pixel/card_unification_v1/run/faceless_card_d356_approved_option5.webp (SHA256 7f811babefa69692614db472be8233ec70112551324e7774600b74bdc47f925c, binary Git blob 9bf6b31e3cd315ad1d27e1001adbb4770ab9bf36). Runtime RUN_CARDS[faceless_card] overrides prior atlas art without altering original .tres fallback; D315 protects 24 native WebPs plus the separately decoded D350 = 25 exact user-approved illustrations (SHA, WebP decode, dimensions, live catalog pixels). No mechanics changed (reveal / bribe / burn), nor DS3, previous art, enemies or balance. CI and local F6 acceptance distinct. Next D357 «Врата оссуария»: show guard, bell-ringer, archer, bone thrall instead of empty gate art; 3 further visual passes then A1P3 F5 12+XIII local full run.

## D355 — VERIFIED release note (2026-10-26)

The user-selected THIRD standalone D355 Death Wager illustration is the locked final art. https://github.com/zampolit73/Misdeal/pull/22 merged as `0304f634`, [CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/40325370134); SHA256 `4ee5865a55d8dc0ebc35eb49b6572901dbeec24cf1878efbcf199a4add85ba7b`. Keep the five-enemy encounter, rewards and prior approvals unchanged.

## D355 — LOCK third Death Wager ossuary ambush painting (2026-10-26)

Final user-selected D355 standalone option #3 `стражи_проклятой_крипты.png`: five undead before sealed ossuary doors — an armored skeletal captain with heavy axe, two hooded skeletal archers on raised flanks, and two weaker skeletal fighters at front. Original 1604×981 PNG SHA256 `0e0283c8c94c6f9e708110b3968c7c8d341de3463d14b8122977488bc69a8472`. Exact resized 448×274 WebP quality 86 at `assets/pixel/card_unification_v1/run/death_wager_d355_approved_option3.webp`, SHA256 `4ee5865a55d8dc0ebc35eb49b6572901dbeec24cf1878efbcf199a4add85ba7b`. No crowns, bells, wizards or UI inside painting.

`CardUnificationV1.RUN_CARDS["death_wager"]` selects this approved art; prior Bone Patrol path in `.tres` stays as fallback. D315 native-file approved gallery list is extended to **24** entries and checks strict SHA256, WebP decoding, dimensions 448×274 and catalog pixel equality. No changes to the five-enemy encounter, elite rewards (gold/relic/extra upgrade), balance, DS3, or already approved art.

Approval: user chose **#3**, then requested «продолжай». Preserve the **final standalone**, not the earlier three-image collage and not the D353 Crypt Guard pose.

## D354 — LOCK second Grave Bell cracked-tower artwork (2026-10-26)

The user selected option #2 for D354 «МОГИЛЬНЫЙ ЗВОН» (overriding an earlier preference for #1), then explicitly approved the standalone `мрачный_звонарь_среди_руин_и_тумана.png` (1536×1024 PNG, SHA256 `0dfb72cdcc000e694e78d3d0f64ebbc7ee2dd4571466fc7c2e3de87f0275745d`). FINAL ART: burgundy hooded skeletal bell keeper pulling a rope beside a huge CRACKED bronze bell suspended from the shattered stone bell tower, fog and two lesser skeletons below. Preserve this exact standalone painting, NOT triptych, first option, or D353 Crypt Guard. Game export 448×274 WebP Q86 from original crop (0,42)–(1536,981) at `assets/pixel/card_unification_v1/run/grave_bell_d354_approved_tower.webp`, SHA256 `9eb40f8db8cb734a1283a90fc746d1b4d358f28ab27824394d803cb3a1c9cbef`. Only `CardUnificationV1.RUN_CARDS["grave_bell"]` changes. Original grave_bell.tres atlas fallback, actual Grave Bell combat encounter, healing values, DS3 and ALL previous approved art unchanged. Native D315 guards 23 approved images, checking the D354 exact SHA256, WebP decoding, size and CardArtCatalog pixels.

## D353 — LOCK approved second Crypt Guard composition (2026-10-26)

User selected **option #2** and approved separate final render. Preserve the **exact standalone** source `a_dramatic_cinematic_high_detail_dark_fantasy_sc.png`, original 1536×1024 SHA256 `18ea3a8c2625c0ce99eab6618306cef3cb98af440e498b49c56fbb47ff45e0f5`: heavy spiked-black-armored skull elite central with giant axe, **two** lesser skeleton thralls (one left, one right), ragged burgundy cloth, cold Gothic crypt, sparse warm candles. No wizard, no sacrifice table, no collage. Runtime `assets/pixel/card_unification_v1/run/crypt_guard_d353_approved_option2.webp`, 448×274 WebP Q86, SHA256 `134f34e9dc515e258e210b8bda04258ac3581da8933714b5e0a312ec24b02740`. Artwork only. Preserve existing `resources/encounters/crypt_guard.tres`, elite splash/HP/attack, two `bone_thrall` units, guaranteed relic reward, approved DS3 and all previous images.

## D352 — LOCK «Десятина волшебника», final NO-CROWN wizard altar (2026-10-26)

Approved **second composition** after iterative revision. The user specifically requested **remove the wizard crown**, then said «отлично, внедряй» upon seeing the revised, hooded version. Final original `мрачный_ритуал_под_готическими_сводами.png` 1536×1024 SHA256 `6f35ec7ccf215085d75aec08e5481e8a1ba7fe88df8ae3a2878797460c7adca6`. Hooded human-looking evil wizard with NO crown, raised hands, blood chalice in foreground, small coin stacks on left, one sealed parchment, dark red fabric and ruined gothic hall beyond. Do not use earlier crowned version or repeat D351 skeletal guard. Runtime `assets/pixel/card_unification_v1/run/wizard_tithe_d352_approved_hooded_ritual.webp` 448×274 WebP SHA256 `3a7e29e7c519f2b3411afa552b725f51731cd08909f83912172c718c6affa746`. This is art-only, leaving `wizard_tithe` payment options, event mechanics, DS3 and all prior approvals unchanged.

## D351 — LOCK Bone Tax first skeletal tollkeeper (2026-10-26)

User chose **option #1** among three independently rendered bone-toll compositions, then said «продолжай» after the standalone `скелет_страж_у_ворот_замка.png`. Source 1536×1024 PNG SHA256 `babeb15689f4b2a3c9d658f5eaec8440ac44e191b4f9c6e04878eb8b53ab65bf`. Exact painting: skeletal armored toll-guard wearing worn dark red cloak and metal helmet, bone palm extended at iron portcullis, poleaxe vertical at his side, shallow bowl with small number of bronze coins at lower left, two wall torches and cold misty castle interior. Keep **the last standalone** not initial option collage nor alternative close-up window/grille. Export 448×274 WebP SHA256 `d1ec73bfe982eaaac6abddf4b22c6bda3e778a09520df26dbc9235a08cbc8639` at `assets/pixel/card_unification_v1/run/bone_tax_d351_approved_gatekeeper.webp`. Artwork-only. Preserve event offers (gold/blood/fight), DS3 and all earlier user-approved images.

## D350 — LOCK three bone dice under skeleton hand (2026-10-26)

D350 user selected **option 3** in the four-option follow-up board («кости/три броска»), then explicitly approved its SINGLE standalone generated illustration `кости_судьбы_в_замке_мертвых.png` with «отлично внедряй». Exact source: 1536×1024 PNG SHA256 `abf7c86352afa5c294b573a171b34ca0b567518f5a8a0d1a23239fdadb1f5cd1`. Visual LOCK: an oversized skeletal hand reaching from a dark burgundy sleeve to three decorative bone dice on a worn oak tabletop; a few bronze coins left, simple candle and sealed book right, distant blue-gray castle through an arch. No legible UI text or card border. Preserve this final close-up, NOT the earlier person-at-ledger image nor any Broken Crown repeat.

448×274 game derivative: full width center crop (0,42)–(1536,981), WebP Q86 source bytes SHA256 `8b08781cb21c56bbef50b01b3fda0d0de02248f0ecd22256d5761a31c3be8113`, Git blob content available as UTF-8 Base64 at `assets/pixel/card_unification_v1/run/debtor_bones_d350_approved_bone_dice.webp.b64`. The decoded bytes are the *exact original exported WebP*, packaged this way because the GitHub contents uploader accepts UTF-8 files; no manual transfer needed. The image is decoded at runtime by `CardUnificationV1.get_run_texture("debtor_bones")`, and native D315 guards true decoded SHA256, WebP 448×274 and live CardArtCatalog exact pixel equality. Original `resources/cards/debtor_bones.tres`, chance/rewards/event consequences, DS3 layout and previously locked arts unchanged.

A1P3 full manually played F5 12+XIII first-act run remains pending. User after release: `git pull`, F6 `scenes/dev/d315_card_ds3_gallery.tscn`, inspect «КОСТИ ДОЛЖНИКА». Next D351: select another card with unapproved placeholder and show 2–3 new actual art options before implementation.

## D349 — LOCK third «Сломанная корона» (2026-10-25)

User chose **option 3 («Цена короны»)** and accepted the clean standalone render. Preserve that exact art, not the preliminary options collage: a broken gold crown with ruby gems on faded burgundy banner, fallen old helmet and upright sword, sparse candles, vaulted blue-gray abandoned throne hall, no persons or UI/text. Source `разбитая_корона_в_руинах_трона.png` SHA256 `8c02a841513c21637754fda0acdba2035602f8ad73b559c6fc81886fa1dee095`; runtime `assets/pixel/card_unification_v1/run/broken_crown_d349_approved_last_relic.webp` SHA256 `f6a7a41f5af91ea0fef62df4526dc64cfc457dd84cfc5d74beac30d378af164c` (448×274). Art-only: no change to the `broken_crown` bargain/effects, fate progression or DS3 frame; preserve rollback.

## D348 — LOCK original user-reposted human/skeleton smith (2026-10-25)

D348 user-approved the EXACT image they reposted ("вот этот вариант внедряй"), not the unsolicited subsequent assistant re-render. Source: conversation upload image.png, 1536×1024, SHA256 6a806375c96420519b161a331e5d91f88cd0d901e4b0e74294f8a3be7a3746b9. Living blacksmith with half human face and half exposed skull, one glowing eye, worn burgundy clothes, working a heated sword on the anvil. Orange furnace left, cold distant castle through the arch right, a small number of candles, chains, tools. Runtime assets/pixel/card_unification_v1/run/curse_forge_d348_approved_half_skeletal_smith.webp, 448×274 WebP Q86, full-width crop (0,42)-(1536,981), SHA256 e49331f0cd7ce658a4390c2f9c1c95e04717c0435b70d9160cb1662812b90b24. Original event mechanics, card data, legacy art fallback, prior accepted paintings, and DS3 skin unchanged. D315 strict SHA/WebP decode/size/catalog-pixel coverage expands to 17 user-approved scenes. Native CI and local visual player acceptance are separate, not assumed green. A1P3 full 12+XIII F5 playtest still pending. No further repaint unless explicitly requested.

## D347 — LOCK Last Camp veteran by the fire (2026-10-25)

The user selected third proposed «ПОСЛЕДНИЙ ПРИВАЛ» composition «Последний свидетель» and approved the subsequent standalone painting without text and UI: `одинокий_ветеран_у_костра_у_замка.png` 1608×978. Preserve a LIVING gray-haired veteran (not a skeleton), worn muted burgundy cloak and old banner, lonely small orange fire in ruined outpost, shields, two helmets, lantern, distant dark castle and cold steel-blue air. Final runtime `assets/pixel/card_unification_v1/run/last_camp_d347_approved_last_witness.webp`, 448×274 WebP SHA256 `8a0be7170685a0db870c8f6bbaaf64675efed21413e4e3ec3950eed0a8f16243`. Separate this narrative beat from D342 `ash_rest` sunset camping scene; never replace with unapproved triptych frames. Art-only decision; no new story exposition, event mechanics or DS3 layout change without discussion.

## D346 — Locked Rattling Bridge: continuous castle instead of distant bridge (2026-10-25)

User approved option #3 of `rattling_bridge` («ГРЕМУЧИЙ МОСТ»), after three geographically specific revisions to the upper-middle backdrop. **Final source** `a_dark_atmospheric_high_detail_gothic_fantasy_sc.png` 1608×978; **do not use** `проклятый_мост_к_крепости.png` nor `a_dark_atmospheric_fantasy_dark_medieval_scene_in.png` (older variants). Final layout: wide broken plank bridge above deep chasm to SINGLE barred castle gate at top-right; chains, skull posts and muted crimson hangings. Background center-left across to gate is **connected main castle curtain wall with battlements and towers, not a separate bridge or secondary exit**. Warm torches/cold blue fog preserved. Native `assets/pixel/card_unification_v1/run/rattling_bridge_d346_approved_continuous_castle.webp` 448×274 SHA256 `bbc2fe880a837f022ec01e1473380c2dae98e11de3a6062dfd205030d18e491c`. Lock painting without changing event choices, DS3 layout, or narrative rules. Additional visual changes require explicit user approval.

## A1P2 — Forced combat takes precedence over Fate-Held noncombat event (2026-10-23)

Preserve the established Act I **one mandatory fight per tier** and Fate Hold's usual two-deal return. If a held **noncombat** card comes due exactly on an authored mandatory combat window, *postpone its return to the next deal*, preserving its identity and single-use status; never allow it to replace mandatory combat with an optional event. Explain this rare exception in the Table Hold tooltip. Held combat can still return on combat turns; any other normal return is unchanged. This corrects an evidenced invariant violation rather than creating a new player penalty or reward. [Red proof 39960263665](https://github.com/zampolit73/Misdeal/actions/runs/39960263665); [43/43 GUT green 39960631781](https://github.com/zampolit73/Misdeal/actions/runs/39960631781) and [merged PR #12](https://github.com/zampolit73/Misdeal/pull/12). Keep art and balance immutable. The 36 state-fast-forward runs are not full combat playthroughs. [Audit](A1P2_ACT1_ROUTE_AUDIT.md).

## A1P1 — Rejected-card memory is voice-only and milestone-limited (2026-10-23)

Keep the Fate Spread 12+XIII, original deck/discard/hold probabilities and card consequences unchanged. Only at three existing act milestones (3, 7, 11 resolved cards) the Wizard may remark on the last genuinely rejected card title already recorded in Fate history; no extra scene, invented return, mechanical penalty, hidden choice or art edit. Wizard Mark danger and boss lines retain priority. [PR #11](https://github.com/zampolit73/Misdeal/pull/11), verified [40/40 native GUT pass](https://github.com/zampolit73/Misdeal/actions/runs/39957116934). More substantive story or pacing mechanics need separate discussion.

## GUT2 — Preserve custom editor settings, seed only a blank install (2026-10-23)

The editor's private GUT settings are distinct from project CLI `.gutconfig.json`. For a fresh GUT editor installation, initialize missing test directories from project's existing tracked test suite so **Run All** works without manual configuration. Do not overwrite any active or disabled custom test directories or touch the player's stash/project.godot. Keep the one-time integration patch in the upstream-vendored `addons/gut/gui/GutBottomPanel.gd` documented and test its project-owned implementation in native GUT. [PR #9](https://github.com/zampolit73/Misdeal/pull/9) and [Godot CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/39954278962) (16/16). No new dependency.

## GUT1 — Pin unit-testing dependency, no mechanics rewrite (2026-10-23)

User approved GUT pilot in addition to the existing Godot smoke+visual QA Hub. Ship exactly upstream MIT GUT **v9.7.1** for Godot **4.7.x**, pin commit `aeb5d4f3f7f0a6c9b5e178876d6c99b791fda605`. Commit the complete `addons/gut` to GitHub so Windows setup is **git pull only**; enable plugin under `[editor_plugins]` with no new user subscriptions. Unit tests exercise real shipping BattleUnit and RunState in isolated nodes; no mock balance, no C#/architecture migration. Integrate within existing smart CI, enforce actual nonempty test discovery and leave specialist native/visual QA unchanged. The one-time bootstrap workflow with write token was deleted from branch before opening [PR #8](https://github.com/zampolit73/Misdeal/pull/8). Original plugin credit/license: `addons/gut/LICENSE.md`; [GUT guide](GUT_TESTING.md). Artistic approval remains separate from passing tests.

## OPT1/OPT4 — Smart tests, one CI entrypoint, F6-only QA Hub (2026-10-23)

User approved item **1** (automatic impact-based tests) and item **4** (single internal QA Hub); did NOT approve other optimization suggestions. Preserve the same required GitHub PR workflow name, fail safe to all native checks on unknown/shared code, skip expensive Godot only on strictly documentation-only PRs. VISUAL attaches actually rendered Godot PNGs, not fake diagrams. Keep separate CI3–CI5 as **manual** specialist investigations and manual RELEASE for full integration. QA Hub is `scenes/dev/qa_hub.tscn` run through F6; it is deliberately not a runtime main-menu feature, and changes no locked DS3 artwork, 12+XIII Fate structure, approved units or party mechanics. [PR #7](https://github.com/zampolit73/Misdeal/pull/7), [verified 8 native + 5 actual UI frames](https://github.com/zampolit73/Misdeal/actions/runs/39944961444). Read [implementation/use guide](QA_HUB.md).

## D345 — LOCK visual Chained Prisoner «Старый знакомый» (#2) (2026-10-23)

The user's accepted `chained_prisoner` / «ЗАКОВАННЫЙ ПЛЕННИК» art is **the final refined option #2** `a_cinematic_dark_medieval_dungeon_interior_scene.png` (1608×978), following the explicit «2», «утверждаем и внедряем». Not the initial #2 raw frontal pleading pose, not #1 or #3, not wrongly repeated Candle Seller. LIVE shackled former castle soldier gazes knowingly at the hero from behind prison bars; lion crest on sleeve, faded burgundy lion banner at right, blue cold window and warm torch. It supports Act 1 memory-mystery without revealing which personal identity links them. The exact native WebP `assets/pixel/card_unification_v1/run/chained_prisoner_d345_approved_old_acquaintance.webp` is 448×274, 4px/5px horizontal crop, SHA256 `ae8141e234c7a791fd9f2eb5780198cdf33eda3977177a1d4c302dfb2c4ef64a`. This is art-only; no factual new story or gameplay mechanics were implemented, and approved D328 Card DS3 remains immutable.

## CI5 — QA multiple authentic encounters; enforce original 25-pose content (2026-10-23)

Browser-led visual QA must exercise **production Battle** with real encounter resources and party-size contracts. CI5 adds the original Court trio and Grave Bell duo, checks encounter-specific controllers/objectives, then captures true Godot 4.7.2 frames under Xvfb/Mesa. Court approved D267 original SpriteFrames remain the source of truth for Magistrate, Scrivener, Bailiff: validate 25 uniquely authored nonempty and unclipped 96px frames (4/6/6/3/6), five unused transparent cells, and export source atlas PNG plus pixel-foot/edge CSV without modifying the game loader or live art. Do **not** require this contract from intentionally fallback/static older roles. Actual [CI5 PASS](https://github.com/zampolit73/Misdeal/actions/runs/39939170351) + [7/7 native PR PASS](https://github.com/zampolit73/Misdeal/actions/runs/39939170283). Motion screenshots and edge metrics are **diagnostics**, not automatic artistic approval or proof of full-frame animation. Preserve all locked D328 DS3 art and D344R2 card selections.

## CI4 — Authentic Battle frames, movement metadata and honest motion QA (2026-10-23)

For web-based visual QA, capture *real production Battle* running via actual Fight-button signal, using official Godot 4.7.2 on the GitHub-hosted Xvfb software OpenGL renderer. Use existing Graveyard Ambush (1 Knight, 2 skeletons + 1 bone archer), do not spawn invented placeholder enemies, modify stats or replace user-approved art. Require genuine SpriteFrames and runtime unit displacement; save seven 1280×720 screen PNGs (preparation, intro, five live movement samples), structured motion CSV, and optionally/now expected low-framerate MP4 flipbook as traceable native frames. First [CI4 run 39937515858 PASS](https://github.com/zampolit73/Misdeal/actions/runs/39937515858) showed real 183.61px movement; visual sequence inspected. A **3fps flipbook is not real-time animation evidence**, nor does it automatically approve all 25 sprite poses. Keep CI3 for ClassSelect/Table/Wizard/Cards; approved game/art/layout decisions unchanged.

## CI3 — Save original GPU-rendered Godot frames, not assistant mockups (2026-10-23)

User approved continuing the free web ChatGPT + GitHub development pipeline. For visual diagnostics use the original Godot **4.7.2 renderer** under Xvfb/Mesa OpenGL; the SceneTree helper must wait until `RenderingServer.frame_post_draw` to read `root.get_texture().get_image()`, must validate nonblank 1280×720 pixels, and must never silently substitute generated illustration, fake panels or inferred screenshots. CI3 is opt-in (`workflow_dispatch`) and runs automatically only on changes to itself for a PR. Store images and logs together as time-limited 14-day GitHub artifacts, subject to user review. Linux software rendering is not a Windows GPU pixel-perfect oracle and still images do **not** approve animations. Actual [CI3 run 39934851995](https://github.com/zampolit73/Misdeal/actions/runs/39934851995) produced four verified native images; user-approved existing art and gameplay were not changed.

## CI2 — Assert actual label rectangles, not requested sizes (2026-10-23)

Godot 4.7.2's Label minimum dimensions override the D313 requested 34/16px heights: actual rules are 35px tall and dynamic reward 23px tall. Technical smoke identified real overlap of the approved D311 Wizard plaque gold lower ornament. Keep D311 original painting/typography and authentic reward value; production two-line body starts at **y38**, gold at **y73**, touching but never overlapping, ending at local y96. Tests D306/D308 require real non-intersecting `Rect2`s; both are included in the default read-only Godot PR gate (now seven smokes). [PR #3](https://github.com/zampolit73/Misdeal/pull/3) green [39933674652](https://github.com/zampolit73/Misdeal/actions/runs/39933674652), specialized [D291 PASS](https://github.com/zampolit73/Misdeal/actions/runs/39933807515). Any further artistic adjustment requires native F6 visual evidence, not passing CI alone.

## CI1 — Browser-led development with native pre-merge QA (2026-10-23)

Keep connected ChatGPT Web + GitHub as the default Misdeal implementation flow, without requiring an extra AI subscription or pretending a browser session can operate the user's local Godot Editor. **Merged [PR #2](https://github.com/zampolit73/Misdeal/pull/2)** adds read-only native Godot 4.7.2 PR validation; [observed 5/5 green](https://github.com/zampolit73/Misdeal/actions/runs/39932846031), with error logs and summary. Approved D311 Wizard plaque intentionally has `StyleBoxEmpty` instead of the old D295 border; smoke contract was repaired rather than reverting approved art. GitHub-hosted Actions avoid risky Windows self-hosted runners for a public repository. **Visual QA remains manual/evidence-led** via actual Godot capture/F6, stage-specific older CI retained. See [CI automation](CI_AUTOMATION.md); D328/D344R2 remain locked.

## D344R2 — User explicitly superseded D344 Candle Seller art (2026-10-23)

The latest approved `candle_seller` illustration is now **`оккультный_ритуал_при_свечах.png`** (1536×1024), generated after the user attached a hooded seller scene and asked to replace the published D344 painting. The user specifically approved this later near-identical iteration with «отлично - внедряй». **Latest explicit selection takes precedence** over earlier D344 thin-taper/cabinet approval. Preserve cloaked vendor at left with hand extended, three thicker wax candles (ivory/ruby/slate blue, amber flames) on red brocade, deep shadow, Gothic arched cabinet of books/relics and skull to right; no outside castle. Runtime `assets/pixel/card_unification_v1/run/candle_seller_d344_rev2_approved_occult_ritual.webp`, 448×274, WebP SHA256 `75ce3cef0f956666089ff9423c8b9ec16b7e6738e22f728a89f240de45a396ec`. Original D344 `candle_seller_d344_approved_slim_candles_new_cabinet.webp` stays tracked as a possible rollback but is not active. No game logic, rewards, or DS3 layout changes.

## D344 — Lock final Candle Seller: subdued thin candles and new cabinet (2026-10-23)

Approval: `candle_seller` «ТОРГОВЕЦ СВЕЧАМИ» art is **`тайный_ритуал_в_свете_свечей.png`** (1536×1024, file `file_000000005e748246bfbc4621fe0bc667`). It is the edited follow-up to the user's selected **third** subdued/thin candle image, with a NEW Gothic arched wooden cabinet to the right. Merchant stays mostly hidden under a hood at left, bandaged hand extends toward THREE long narrow ivory/red/slate-blue candles on small holders; red tablecloth, limited warm illumination, cabinet stocked with restrained candle groupings. This is *not* any initial thick bright neon candle variant, other cabinet variant, exterior road, or previous large sunset scene. Runtime `assets/pixel/card_unification_v1/run/candle_seller_d344_approved_slim_candles_new_cabinet.webp` 448×274 WebP cropped only vertically (0,42)-(1536,981), SHA256 `20f4c492dfb1068d2474741eabf790efda45347dc6d582c4954f0136fb3a630b`. Approved scene and palette frozen; no mechanical or DS3 change. Do not replace without user decision.

## D343 — Lock Lost Purse headless-dead-body close-up (2026-10-22)

Approved `lost_purse` / «КОШЕЛЬ МЕРТВЕЦА» final user-reposted painting **`закатная_добыча_на_кладбище.png`** (1536×1024, attachment `file_00000000aed08246a94af27a36d8b769`, later explicitly reposted at `file_00000000f2a08246ac84200514e0813a`). This is NOT any other generated variants. Close-up of leather purse with gold and **skeletal fingers reaching over spilled coins**; corpse lies across background RIGHT, its **head must not be visible**. Tombstones and warm rust-red sunset recede at right, subdued stone and mud; clear readable subject at small DS3 size. Native file `assets/pixel/card_unification_v1/run/lost_purse_d343_approved_headless_corpse.webp` 448×274 cropped only vertically (0,42)-(1536,981), WebP Q86, exact SHA `59337fc8570cbfdb34fd23f522b9714e7aa8d5f9cfdbbcf0123f4743e1dcbc97`. No new gameplay, event choice or visual DS3 rule. Repainting or changing composition requires an explicit user request.

## D342 — Ash Rest edited sky/valley approved and frozen (2026-10-22)

User's final choice for `ash_rest` / «Пепельный привал» is **the edited image without distant ruins in the marked right-side valley**, `wide_cinematic_fantasy_dark_medieval_landscape_sce.png`, 1536×1024, source file `file_0000000017d08246b3f51d01a0b20241`. The left foreground **old ruined stone wall** and original camping props must stay. Only distant tower/arches were removed, replaced by forest and water under the original rust-orange sunset. No combatants, text, card border or unnecessary repeated signs. Native `assets/pixel/card_unification_v1/run/ash_rest_d342_approved_clean_horizon.webp` 448×274, crop x0..1536 y35..974, SHA256 `d09b1dcaf027b9eb06f9d9affb8d5ec163340cb5c5fc89e3627d1ff4bd735f7b`. This is a locked visual approval. Do not substitute the unedited reference, restore castle ruins or repaint the scene without explicit user request. DS3 D328 frame and event behavior unchanged.

## D341 — Lock living elderly Gravedigger Shop and color-preserving cleanup (2026-10-22)

The user explicitly selected **the slightly cleaned last Gravedigger Shop image**, `мрачный_торговец_на_кладбищенской_заставе.png`, not its denser predecessor or first three skeletal-trader scenes. He must be a **living old gray-bearded man** wearing a tattered hood, not a skeleton. Preserve full palette: warm reddish sunset/aged crimson stall fabric contrasted with cold blue graveyard and warm lantern. Keep one readable medallion offered over the table, books/scrolls, skull prop, merchant stall, and distant cemetery road; minimize meaningless architectural ornaments. Source 1619×971, game `assets/pixel/card_unification_v1/run/gravedigger_shop_d341_approved_cleansed_scene.webp` 448×274 WebP from minimal sides-only crop, SHA256 `94350b57bb999906664680a3b7cc7709b91b58817e07107b0636952de68b66b0`. Card art only; shop services, heroes, economy and DS3 D328 frozen. Do not reopen art selection unless user requests it.

## D340 — Lock Whispering Well first ghost reflection (2026-10-22)

The user accepted FIRST of the final three standalone «Чужое отражение» painting variants, **`призрачное_лицо_в_старом_колодце.png`**, not any earlier conceptual sketches or subsequent pictures. Main story: one broad weathered circular stone well with faint human female face suspended in dark water, rope/bucket left, distant warm lantern and quiet ruin walls. No combatants. It deliberately introduces a still, unsettling psychological event card distinct from the undead battles. Native full-scene `assets/pixel/card_unification_v1/run/whispering_well_d340_approved_option1.webp` 448×274 WebP Q86, SHA256 `a6ee36b5c25c5fdc59937085921ed102cfcd8fa2d7be3e8e84b5ba36dfd64d8e`; no crop. Card DS3 D328 frame/colors/text and event mechanisms untouched. Only change its current painting if the user explicitly requests edits.

## D339 — Lock Grave Crossfire third art (2026-10-22)

User confirmed option **3 of the last three explicitly displayed paintings**: `перекрёсток_костяных_стрелков_в_тумане.png`, 1604×981, attachment `file_0000000016e08246bbd9378f0d47fd23`. Scene: blue-gray misty predawn crossroad between graves, central sword/shield skeleton, LEFT hooded bowman near tree and RIGHT hooded bowman beside stone chapel. The crossfire composition is the story, **not** four charging skeletons, not the two prior options. Original source maps to `assets/pixel/card_unification_v1/run/grave_crossfire_d339_approved_option3.webp` full-frame, 448×274 WebP Q86, SHA256 `d5c98787d6240aa84a0a6a19bcb18d34c0ab5f3a30ce7c7e3b94eb764fe2576b`. Existing `grave_crossfire` combat (1 defender + 2 archers) and Card DS3 D328 presentation remain unchanged. Do not redraw without explicit user request.

## D338 — Lock Bone Swarm swamp scene #2 from final two-image set (2026-10-22)

User approved **second** painting of the last shown two full images for `bone_swarm`/«Костяной рой» after requesting an actual swarm instead of another castle-card look. The selected source is `скелетный_рейд_в_туманном_болоте.png` (1536×1024; `file_000000001a848246bde220ade4d36923`): four fast **melee** skeleton raiders, splashing on swamp plank-water, ragged dark cloaks, rusty blades/mace/axe, hanging low lanterns, blue-grey fog with amber glints. NOT the FIRST neighboring `натиск_скелетов_в_лунном_погосте.png` nor any preceding numbered variants. Art only: gameplay, enemy data and DS3 unchanged. Runtime `assets/pixel/card_unification_v1/run/bone_swarm_d338_approved_option2.webp` 448×274 after top anchored crop x0..1536, y0..939, SHA-256 `6100162c8d1cab6e1a9d7131c0f856180fff3f36008e45c16755ab191eeb8592`. Do not regenerate or seek further approval absent user-requested edits.

## D337 — Lock Gallows Volley first artwork; crop-only adaptation (2026-10-22)

User explicitly approved **option 1** of «Залп с виселицы» and requested pushing it to GitHub. Original approved illustration is the *wide upper panel* of the three-option sheet, `gallows_volley_option_1.png` 1535×473: shield-bearing swordsman between **two skeletal bowmen**, wooden gallows with noose above center, ruined wall and cold blue/orange lighting. Game card requires 448×274 landscape; user did not approve changing subjects/scene, so the chosen focal crop `x=320..1093, y=0..473` is resize-only presentation adaptation retaining three combatants, bows, shield and gallows. Export SHA-256 `b273fce130e5ed7425bafff525972e1959f65387765f7fa26da4a6822b48550e`. Preserve already locked D319/D328/D331/D333/D335/D336 paintings and DS3 presentation. `gallows_volley` mechanics, balance and encounter content are not part of this approval.

## D336 — User-locked Graveyard Ambush option 1 (2026-10-22)

User confirmed `graveyard_ambush` **first** option from the originally rendered Graveyard Ambush trio and directly reattached exact PNG. Preserve its **two sword-and-shield skeletons and one raised bone archer** against a moonlit graveyard. Additional art generated after the user had already picked #1 is **not** approved and must not supplant it. The original user-supplied PNG is 1604×981; runtime `assets/pixel/card_unification_v1/run/graveyard_ambush_d336_approved_option1.webp` is full-frame 448×274 WebP, SHA-256 `834248781820752530662925c47569dd36ae67c0fdff115db0a9822f6b558ea3`. This approval concerns only card illustration. Card DS3 D328, encounter enemies and balance unchanged.

## D335 — Lock Bone Ritual composition #3 (2026-10-22)

User explicitly chose **third** of three newer, noticeably pixelated, horizontal Bone Ritual illustrations. Immutable image subject: skeletal priest at center holding staff/raising arm; three kneeling skeleton acolytes; one left fire source; ancient ruined courtyard, moonlit distant castle at right, limited red banners and decorations. Slightly pixelated art style, blue-gray nights and warm ember accents in harmony with D333 Bone Patrol, D331 Blood Ledger and Bone Crush. Source original `лунный_ритуал_некроманта_в_руинах.png` (1604×981), game WebP SHA-256 `2ba5743f2a49a961e6fa05e663fafe7359838c1c9b53e608fb63bf7eea04ac93`. No additional option approval needed for the same composition. DS3 D328 and combat/enemies remain locked.

## D334 — No new Bone Ritual art approved; preserve previous visual decisions (2026-10-21)

D333 approved final Bone Patrol #3 (edited simple valley), D331 Blood Ledger and Bone Crush #2, D319 Black Altar #3 and D328 Card DS3 remain **LOCKED**. The next card `bone_ritual` is NOT approved. Earlier D333 documentation refers to an alleged shown concept triptych, but that file cannot currently be verified; *do not treat it as a rendered, user-viewed design*. Render visibly accessible 2–3 real options, seek explicit selection, then publish that exact art. No fundamental gameplay/DS3 changes approved in D334. See `docs/D334_NEW_CHAT_HANDOFF.md`.

## D333 — Bone Patrol artwork approval (2026-10-21)

User explicitly approved the last **reduced-midground** revision of concept 3 “С дозорной башни” for `bone_patrol`: skeletal sentinel and torn banner in rough wooden tower at left, moon and distant castle at right, middle-distance excessive fortification mass removed leaving a blue misty valley. The accepted artwork is a **single full-bleed landscape scene without UI**, NOT the earlier triptych and NOT the earlier revision with cluttered bridges. Last image generated `file_0000000084148246b7d6f138f8600dee`. Published separate WebP `bone_patrol_d333_approved_tower.webp`; keep same composition on future quality refinements. D328 DS3 remains frozen. `bone_ritual` candidates (1 altar invocation / 2 bone relic sacrifice / 3 panoramic ritual circle) are **not approved** merely because they were displayed.

## D331 — Exact selected compositions now used by card IDs (2026-10-21)

The user approved `blood_ledger` skeletal scribe (last revised image) and `bone_crush` option 2 ("Прорыв ворот"), not variants 1 or 3. D331 binds these **same selected compositions** to their own real runtime files, not to arbitrary atlas cells. The original DS3 D328 visual layout and all combat/event rules stay locked. Current export used low-resolution Canva previews upscaled to the 448×274 game-contract; this is an acknowledged image-quality gap, not a design approval gap. Original authored high-res crops can replace files in a separate quality-only pass without new conceptual selection.

## D330 — Approved explicit card-art selections: `blood_ledger` and `bone_crush` (2026-10-21)

D168 option protocol completed: user explicitly selected `blood_ledger` final revised piece (red-robed skeleton writing in bloody open ledger; restrained candle clusters, hourglass), and `bone_crush` option **2 “Прорыв ворот”**, the middle illustration in a 3-scene triptych (skeletons smash a castle's wooden gate). Future sessions MUST use these exact user-approved visual compositions; no substitutions or fresh generated art without request. Export-only crops may adapt to required WebP 448×274 game asset ratio. The Card DS3 visual frame remains approved and unchanged. Selections recorded but exact images still need binary publication into GitHub.

## D328 — Approved card DS3 layout baseline (2026-10-21)

User explicitly approved D327 («утверждаю»). The approved card front is the single complete D320/D323 Gothic frame, D321 true artwork colors, D324 borderless art matte, D327 actual painted optical text axes (Table x147, category tab x150, Reward x158) and true Fate Roman slot. This approval locks the PRESENTATION, not individual replacement art for the full 55-image catalogue and not Godot CI results. Preserve this layout unless user reopens it.

## D327 — DS3 physical face is not mathematically centered inside its Button (2026-10-21)

Critical corrective decision after user's real D326 screenshot: `front_frame.webp` is not visually symmetrical about technical Button x=136 at Table size272. The painted parchment inscription and lower black text well share **optical x≈147**, and existing top centered inscription tab uses **x≈150**. Therefore center Type within actual black tab (not x174 right-hand filigree!), and all body/title/hint labels on x147, preserving their own paragraph centering and clipping. Keep true Fate Roman I–XIII visible but place just left of the top tab (x88–122) to prevent type overlap. Corresponding 292px Reward copy center x158. Text layout geometry is a design-system rule derived from observed in-game screenshot; no changes to card logic, event lore or visual artwork.

## D325 — Physical card copy has one common typographic centerline (2026-10-21)

On 272×338 DS3 Table/gallery face, Title, two-line Description and action hint must share visual center x=136; use x43, width186 for their boxes, and explicitly set both horizontal/vertical CENTER. Original Type is a **top-right category tab** and must be centered inside its own tab, never moved to global card center. Real 292×410 Reward role/heading/effect/body share x146 and current original functional label paths; Fate title center remains explicit. Retain original full-detail lore text as natural readable prose, do not force paragraph centering. No change to original art/frame/flow/gameplay.

## D324 — No second outlined rectangle around a fitted DS3 illustration (2026-10-21)

The DS3 card has ONE original ornate full-card front frame. Scene illustration is aspect-preserving in a uniform `FACE_STONE` matte. An inset may exist structurally for draw-order, but its `StyleBoxFlat` border widths must all be **zero** and background must exactly match `FACE_STONE`, otherwise the 1px border visibly detaches from a fitted landscape scene and looks like a crooked second frame. Preserve source artwork, D321 color and D323 original outer frame intact. Do not add new external framing/baked card UI to art.

## D323 — Set TextureRect minimum-size behavior BEFORE dimensions (2026-10-21)

DS3 approved frame is ONE complete Gothic `front_frame.webp` (native 375×509) rendered *scaled to the physical card* (272×338 Table, 292×410 Reward, relevant Fate/inspection sizes). When creating `TextureRect`, set `expand_mode = EXPAND_IGNORE_SIZE` before supplying source `texture`, and size it **after** adding as child. Otherwise native texture minimum clamps `size`, and a clipping physical card loses right and lower frame edges, as explicitly rejected in D322 user screenshot. For already populated painting TextureRects, set IGNORE_SIZE before calling `_at` to size into D322 art well. Keep D320 one frame and D321 restored colors.

## D322 — Original card painting belongs in a recessed art well, never atop the title / frame (2026-10-21)

A front-face card has ONE D320 approved exterior frame, with a subdued inset scene mount under the illustration. Do not overlay large COVERED artwork or allow it to spill onto real title/effect wells; `STRETCH_KEEP_ASPECT_CENTERED` shows the authored landscape uncropped. Keep `Art` and `Portrait` as direct children where production Table/Reward currently expect them. Ornament remains mouse-ignoring. The tiny inner bronze inset trim is distinct from (and must never duplicate) the full-card decorative border. Approved art files and original run mechanics stay authoritative.

## D321 — Preserve authored card colors and correct Godot CanvasItem fragment arithmetic (2026-10-21)

Card DS3 must never darken illustrations by multiplying a sampled `TEXTURE` by fragment built-in `COLOR`: Godot already multiplies TEXTURE into COLOR before `fragment()`. Retain vertex tint separately and apply to the graded source sample once. The user-approved scene palette includes legible moonlit blues and saturated crimson, not a globally dark-brown wash. Use restrained 10% shared warm grading and preserve source artwork as supplied; artistic redraw requires separate explicit selection. D320 single-front-frame contract remains unchanged.

## D320 — Never use an already framed card back as the front-card substrate (2026-10-21)

Locked rule: `front_frame.webp` provides the ONE complete handpainted golden outline for each physical front face. `ink_substrate.webp` already contains another complete border and compass; it must NOT be layered behind the front. For front cards, use a truly frame-free deep stone base under actual unique illustrations and live text. Preserve the original framed art for true backs and frozen DS2 checkpoint. This is a corrective implementation of the approved DS3 look and makes no gameplay changes.

## D319 — User selects third Black Altar illustration; keep labels separate (2026-10-21)

The user selected **3 (bottom)** of three distinctly rendered Black Altar scene candidates. The exact selected vignette is canon for `black_altar` CARD illustration only, exported as text-free 448×274 WebP and registered as a per-ID override. Do not replace the existing event's independently illustrated 1280×720 backdrop or alter event effects. Native D318 screenshot demonstrates tooltip obstruction and dark-on-dark card title: gallery buttons do **not** need native mouseover tooltip because the full text opens by click; physical Table DS3 title requires bright ivory against the actual black recess. Continue unchanged 12+XIII, two-offer and three-Reward mechanics. See `docs/D319_BLACK_ALTAR_OPTION3.md`.

## D318 — Gallery preview is not gameplay lore; Type lives in card's top tab (2026-10-21)

Implementation of the already-approved D317 readability rule: an illustrated DS3 card at 272×338 may show a **short clipped preview**, not entire raw event prose; its complete, unedited RunCardData text must remain accessible in a deliberate scrollable reader. Place short category in the original upper-right empty black frame tab (full authored combat subtype remains in RMB reader), not over unique art. Roman ordinals on the Fate Spread/live route are genuine, but the file-system card catalogue has **no true Fate ordinal** and must not imitate one. Revised shared art grade should brighten readable subjects in dark scenes while retaining near-black, strong crimson and aged bronze. This is a layout/QA implementation contract, not authorization to alter event lore, hero rewards or combat.

## D317 — Approved Card DS3 art direction is NOT a license for unreadable live cards (2026-10-21)

User's FIRST actual Godot D315 gallery screenshot proves physical frames can load for 40 + 15 art entries, but it **fails visual QA**: huge overlapping prose, low scene visibility and misleading ornamental Roman numbers. The first approved DS3 color sheet remains the locked direction; this screenshot is NOT approval. Preserve *canonical full text* separately from *short readable live preview text*, never place card-effect prose outside the card's physical text well, and reserve Roman I–XII/XIII for the real Fate position (not alphabetical gallery enumeration). The fix must preserve gameplay card IDs, choice actions, unknown future positions and all existing paints; shared runtime DS3 physical component changes require actual Table/Reward screenshot QA. See `docs/D317_CARD_DS3_GALLERY_SCREENSHOT_HANDOFF.md`.

## D316 — Locked DS3 Card Design System and migration scope (2026-10-21)

User **explicitly approved** the first, richer **black/scarlet/bronze/parchment** card sheet as the color/art standard for ALL Misdeal cards and authorized immediate direct GitHub implementation. It supersedes other exploratory blue/amber muted palettes **for card faces and backs**, but it **does not replace** the approved physical Fate Spread Variant C table background or accepted Battle DS3 HUD. Favor a real independent illustration per card inside one reusable text-free gothic front/back, with dynamic live Russian text and real stateful input. The already-completed D315 production code is genuine and must not be reimplemented. D316's additional physical inspector is a direct incremental gap closure; event action buttons not presenting cards remain controls, not fake cards. Do not imply a shared red/black shader is the same as manually repainting 40 scene paintings. Technical details and remaining QA in `docs/D315_CARD_DS3_AUDIT.md`.

## D314 — Battle DS3 accepted, future DS3 migrations must be opt-in (2026-10-21)

User explicitly said **«закончим. утверждаем»** regarding the finished D313 Battle interface. Mark the combined D303 command/fight painting, selected D311 third Wizard condition and D312–D313 text layout as **artistically accepted production baseline**, with exact rollback branch `checkpoint/battle-ds3-approved-2026-10-21` at `25878ca`. Do not keep opening cosmetic review rounds absent real defects. This is an artistic approval, not fabricated Godot CI certification.

Next proposed UI pass is Reward DS3. Current Reward DS2 is *functional* with real 3-choice cards and multiple different reward modes; a new illustrated screen must preserve the actual `Reward.gd` gameplay and approved Fate Spread table asset. Follow art-options-first for this new screen, then source-driven, text-free modular physical panel skins under real controls. Do not apply DS3 globally.

## D313 — Native label rectangles must respect illustrated inset walls (2026-10-21)

A concept image accepting separate reward typography does not imply the actual Godot Labels fit the physical carved skin. Real D312 screenshot proved the reward line collided with the lower filigree because the rule rect ended y93, reward began y91 and ended y109. On compact D311 Wizard panels reserve a **non-overlapping rule and bonus pair**; with this art the readable inner gold label must end at local y96 or earlier, not cross the ornament. Render authentic dynamic `+15 золота` from original objective text without baking numbers into graphics or changing payout code. Continue native screenshot and geometric smoke gates. Retain D309 fixed source-independent renderer and option-three medallion.

## D312 — Distinguish optional reward from Wizard objective without changing the game rule (2026-10-21)

Last user-approved D312 visual pass calls for *clearer information hierarchy* rather than new borders: title in narrow upper inset, live rule centered in body inset, `+15 золота` rendered in quieter ochre as a separate derived Label when currently present, and absent on victory/failure messages. The sole authoritative objective string remains `SideObjectivePanel/ObjectiveLabel.text`; the new `D312WizardReward` is presentation only. Keep D311 portrait/art, all real encounter payouts, D309 fixed-size renderer, upper-left combat placement, and F6 preview. A user approving a composited concept image does NOT automatically approve untested runtime typography.

## D311 — Selected option 3 for optional Wizard condition (2026-10-21)

Of three new illustrated candidates, user chose **third**: aged bronze around restrained flat dark insets, hooded-Wizard circular medallion on the left and narrow red cloth, as a smaller element of the D303 battle screen. The accepted **design concept** supersedes D307's highly vertical finials, but NOT the working D309 behavior or native 1280×720 visual acceptance gate. Use a real separate text-free alpha asset derived from the third reference, not a pasted flattened screenshot containing baked Russian wording or characters. Maintain native `ObjectiveLabel` authoritative source and separate dynamic title/body layers, compact exact-coordinate draw, preparation/combat transitions, +15 gold payout, and full Godot inspection in D308 F6 preview.

## D309 — Painted Wizard ornament must NEVER adopt its native imported texture size (2026-10-21)

D307 screen-sized images made an optional HUD decoration about three times the intended display size in *real* Godot, covering the heroes. This cannot be solved by more art polish or assuming `TextureRect.size` reliably controls native minimum geometry. Lock a visual constraint: **every painted Wizard plaque draws explicitly into a fixed pixel Rect2** (252×158 in a 1280×720 design viewport) through a minimum-free `Control._draw()`. Panel can protrude modestly beyond its functional 216×133 bounds, but may never overflow the viewport or cover combatants. Keep authentic two-label text, dynamic gameplay conditions, no fake text baked in, and accessible F6 preview. Require actual screenshot QA.

## D308 — Art/UX previews must be directly runnable without altering normal Misdeal progress (2026-10-20)

User wants to inspect the latest D307 Wizard UI in Godot without replaying 7+ Fate cards to encounter the condition. Deliver a tiny `scenes/dev/` **F6-only test scene** that calls the **same production D307 drawing/text layout helpers** as Battle, uses the approved arena image only for context and can locally simulate phase, reward-success and fail text. Keep the canonical ObjectiveLabel source of truth and provide a button to launch the real Grave Bell Battle in the isolated F6 process. Do not change `project.godot` main_scene or add test controls to normal gameplay. Preserve all actual combat and side-objective payouts.

## D307 — Painted Wizard module uses two live labels but one canonical game rule (2026-10-20)

The optional Wizard challenge needs to look like the approved D303 physical UI. A newly drawn art asset contains **two separate dark wells** and a medallion; baking fixed quest text would break dynamic rules and fail states. Use real, mouse-ignoring art as an optional panel skin; keep the old `ObjectiveLabel.text` as the sole authoritative condition string. Derive only display heading/body for the artwork and re-sync after source changes, including fast-crush countdown and failure. Do not move/gate payout logic or introduce new combat behavior. Fallback stays D306 if texture is missing. Artistically this is a **candidate**, not an explicit user-approved in-game result; verify fit in Godot before signoff.

## D306 — Real Wizard side conditions must render above Battle art and remain legible mid-combat (2026-10-20)

The first real D303/304 in-game `Могильный звон` screenshot shows the Wizard's optional rule almost black on black while all lower painted modules look substantially closer to the chosen style. Root cause is canvas draw order: scene child `SideObjectivePanel/ObjectiveLabel` was obscured by later-added semiopaque `DS3EngravedRelief`. **Keep game-text-on-top** via local `z_index` rather than faking it into art or changing the bonus. Retain its readable dark-wood/bronze plaque during prep at the left margin and move it above the combat field when preparation controls disappear. D303 approved art assets and combat logic are immutable in this scoped UX pass. Native screenshot signoff required.

## D304 — Use five approved illustrated source modules as a conditional real-control Battle skin (2026-10-20)

D303 art approval remains authoritative. D304 implementation uses the real 3–5 `Button`s, real Battle/RunState and text-free opaque/alpha full panel materials; hide competing legacy chrome *only when all five binary textures are present*. A code-only checkout must use safe D301 fallback, not invisible panels. The original 2172×724 and 1774×887 source art is retained intact in the conversation archive; the adapted per-control WebP derivatives are generated from those pixels, not replaced with guessed SVGs. Texture import and the GitHub one-time user-assisted binary transfer must be verified separately from source code commits. Live in-game screenshot/signoff remains required before closing Battle DS3.

## D303 — Five standalone painted Gothic Battle skins approved (2026-10-20)

After rejecting D301's flat-panel look, the user explicitly approved five separately drawn **high-resolution transparent art modules**: full ornate command cabinet (three wells and description), right-side Fight cabinet, inactive order token, active glowing order token, and red ceremonial Fight button. Use the exact visual language, not small SVG substitutions or sliced elements from the old flattened illustration. Keep dynamic Russian text, stateful 3/4/5 tactics, tooltips and Fight action as live Godot controls. Use these as **art foundations** only. Approval does not waive the native 1280×720 in-game visual review. D303 sources/manifest retained as a conversation ZIP; binary upload to GitHub and runtime are separate pending tasks. See `docs/D303_BATTLE_MODULES_APPROVED.md`.

## D302 — Battle DS3 has no art signoff; stop claiming reference match from micro-ornaments (2026-10-20)

User explicitly rejected the in-game D301 look as still unlike approved second Gothic reference, even though tooltip/click issues and asset sharpness had improved. **Do not approve Battle DS3 or advance UI rollout.** Source of discrepancy is NOT more bronze trim: the reference features a fully illustrated carved command chest and ritual Fight construction, rather than flat generic controls with attached small ornaments. The next candidate needs separately painted **full-size text-free material foundation skins** and actual stateful live buttons; no whole screenshot pasted (it includes fake/obsolete characters and values), no blurred inpainting of lettering, no gameplay change. This art gate requires actual side-by-side screenshot user signoff.

## D301 — The lower tactical description is the ONLY tooltip surface for Battle tactics (2026-10-20)

D300 user screenshot exposed **two simultaneously visible descriptions**: persistent selected order plus Godot's default floating tooltip, which clips the premium Gothic UI. Since the live `OrderDescription` always exists during tactical prep, do not use redundant `Button.tooltip_text` on five Battle tactic controls. Instead, on hover display `ПРОСМОТР: {real tactic description}` inside the same existing strip, with the selected order unchanged, and restore it on exit. Do not suppress informative tooltips for other controls such as RunState modifier details/target preview. Not a combat/balance or layout change; DS2 rollback remains.

## D300 — Native-resolution material fragments, not enlarging tiny art (2026-10-20)

Actual user Godot D299 Battle screenshots show good structure but degraded raster decoration on embroidered fabric/candles. **Keep the approved second Gothic reference and source-pixel ornaments**, but store art at **at least the intended on-screen pixel size**, with appropriate alpha matting and less destructive WebP compression. Never compensate for low-res source with extra decorative vector borders. D300 only swaps image bytes through the D299 loader; coordinates/real UI data, toggles, arena/floor/units unchanged. Keep D299 pack available for regression and DS2 frozen checkpoint unchanged. Runtime art quality is judged from next user screenshot, not static source checks.

## D299 — Selected second Battle reference: genuine image fragments, no flattened game screen (2026-10-20)

User explicitly requested continuing after a richer rendered `Могильный перекрёсток` Battle concept. For a credible material finish, replace D298 schematic overlapping SVG decorations with **real source-image pixels isolated into four small transparent WebP fragments**, cached from a single text-backed pack. Prioritize recognizable painterly red cloth, bronze seal and candlesticks/wax over extra procedural lines. Do **not** bake the mock's text, stats, enemies, painted tactics or decorative background into live gameplay; all five real tactic/unlock states, hero feet, HP and actions remain authoritative. Keep source SVGs and DS2 checkpoint for rollback. Real Godot screenshot still determines art acceptance. [D299 detail](D299_REFERENCE_ART_IMPLEMENTATION.md).

## D298 — Second Battle DS3 reference is an ART direction, not a flat screen to paste (2026-10-20)

User says the **second selected reference** is prettier than the real in-game Battle and asks to bring real UI to its level. Accept that D297 is **still not art-approved**. Preserve its light Gothic/cinematic battlefield composition and invest in carefully illustrated physical material, red torn banners, metal progress medallion, etched finials, textured red/black command and Fight foundations. All art must be **decoration-only transparent/empty assets**; never paste rendered mock's fake labels, troops, tactics or static values. Real Godot `Button`, `Label`, tooltip, RunState and combat spawn remain sole source for interaction and truth.

For D298, six original SVG artworks are separately imported and composited behind the existing UI. Avoid busy AI clutter and double heraldic emblems; keep long placement instructions out of the unit lane and optional objective. This is a fidelity-directed art pass, **not permission for arena/gameplay redesign**. Review true Godot screenshot before claiming aesthetic acceptance; DS2 checkpoint immutable.

## D297 — Dense Battle conditions must remain inspectable without crowding the scene (2026-10-20)

Real D296 Godot `ЗАСАДА НА КЛАДБИЩЕ` screenshot shows solo conditions crammed under `КАРТА 2/12`. Freeze arena geometry and 3–5 tactical mechanics. **Presentation rule:** in the slim DS3 run plate show a compact maximum-two-row summary with precise underlying values; when there are more rows, indicate `+N` and expose **all original RunState conditions unedited on hover**. Never silently erase debt, enemy buffs or unlock notifications from the inspectable content. Retain second, light Gothic design direction, no flat painted UI art. Tiny tactic engravings remain real button decoration and must not cover the labels or capture clicks. Real user aesthetic signoff remains open.

## D296 — Fix material authenticity of approved light Gothic Battle chrome (2026-10-20)

A screenshot of actual D295 `Костяной рой` proves reorganizing boxes does **not** yet reproduce selected second DS3 concept. User has **not** approved the screenshot. Keep compact arena-first composition, but use **subtly etched physical shapes and gothic/serif typography** rather than adding more flat borders or switching to the unselected busy first concept. Native-drawn `battle_engraved_frame.gd` is decorative only, no UI data, no input events; optional local OS serif can fall back for Cyrillic. Preserve core real `Button`s, source `RunState`, tactical toggles and arena. Official native/art tests still required.

## D295 — Battle DS3: user chose second, light Gothic command overlay (2026-10-20)

**Approved direction, not yet approved runtime result.** After a real D293 Grave Crossfire screenshot the user said UI still feels cheap. Of two genuinely rendered designs, the user chose the **second**: thin engraved top plates; center-bottom compact tactical board with its own light title, three-to-five actual selected commands and readable description; a separated crimson/bronze Fight; strong arena visibility. **Do not switch to the first, overloaded foreground arrangement with skulls, candles and large wood beams.**

Implementation uses live Godot Controls and D287 approved tiny ornaments; no flattened image with fake heroes/buttons/health. Move conditional side objective to left of the tactical board to avoid the new Fight action. Preserve all battle mechanics, existing arena/units/HP and Fate Spread, rollback D288 DS2 checkpoint. Runtime visual signoff requires screenshot.

# Misdeal — Active Design & Technical Decisions

## D293 — Battle DS3 must be a real designed physical UI, not simple dark rectangles (2026-10-20)

D292 Battle screenshot was **rejected by user**: thin frame and tint changes did not satisfy the expected DS3. Correct approach: physically modeled blackened-wood tactic holder with readable actual toggle tokens and copper hardware; rich but restrained engraved encounter/run ledger; distinct wax/crimson Fight action. Use **already-approved authentic D287 painted bronze and ruby ornaments** as tiny mouse-ignoring fragments, not another AI mock or flattened poster. Keep every actual tactical/unlock/auto-battle signal, code, original arena, hero/enemy positions and floor untouched. Real screenshot approval required before DS3 battle is considered finished; the DS2 checkpoint remains unchanged.


## D292 — DS3 tactical state must be visually obvious without clutter (2026-10-20)

The real D291 Battle screenshot proved correct arena/actor placement but the selected command could barely be distinguished from inactive options. DS3 combat buttons retain all five original real `tactical_order` / unlock / AI contracts, plus a single warm active style and a small bottom inlay `DS3SelectedInlay` tied to `_select_tactical_order()`. Never convey an unearned/unlocked tactic with an always-on marker. Combat panels must stay more translucent than dossier/table panels and use minimal one-line metallic detail; all decoration is mouse-ignoring. Local user D292 art screenshot remains pending; original D288 DS2 checkpoint immutable.


## D291 — DS3 battle remains compact tactical autobattler (2026-10-20)

Following successful D290 Table screenshot correction, D291 is intentionally **a scoped UI-material pass on existing Battle controls only**, not implementation of the illustrative turn-based DS3 mockup. Keep all five **actual** tactics, optional unlock states, real ability-less autobattler, unit HP bars, arena art/geometry and pre-fight deployment. DS3-selected tactical buttons must be updated after legacy `apply_battle_order_choice` on every `_select_tactical_order` call. Results require a real Godot screenshot; passing static/native checks alone is not aesthetic user approval. The DS2 snapshot branch `checkpoint/ds2-pre-ds3-2026-10-20` is immutable.


## D290 — One real counter, no doubled DS2/DS3 ornament (2026-10-20)

A screenshot of the actual Table showed the painterly backdrop already contains a fixed deck label and number "КОЛОДА 22". Mask ONLY the stale baked number (x148–218 in 1280×720 coordinates), keep the caption and the true RunState DeckCount. When an opt-in DS3 panel replaces older DS2 styling, suppress that specific panel's old _MisdealChrome corner overlay instead of stacking two sets. Applies to top HUD and Wizard speech only; does not authorize reskinning all other gameplay/screens. Native test passes; post-fix screenshot still pending.


## D289 — DS3 is a chrome migration, NOT Table redesign or three-card mechanic (2026-10-20)

The first visible DS3 trial targets the authentic **two-card** in-world Table. Its original D274/D278 illustrated parchment cards and D167 scene-based artwork remain frozen; no new cards, CTA behavior, timed choices, order systems, party mechanics or third center card from the DS3 concept imagery are introduced. DS3 operates as a last-applied **opt-in** peripheral styling layer `scripts/table/table_ds3_pass.gd` after DS2, including real Wager; mouse interactions remain on original Buttons, all ornament is noninteractive. Official headless Godot has passed, but actual screenshot approval is still pending. Keep `checkpoint/ds2-pre-ds3-2026-10-20` untouched.


## D288 — DS2 checkpoint and non-destructive DS3 migration policy (2026-10-20)

User requested a **full checkpoint before DS3 rollout**, so freeze the complete pre-DS3 project at [branch `checkpoint/ds2-pre-ds3-2026-10-20`](https://github.com/zampolit73/Misdeal/tree/checkpoint/ds2-pre-ds3-2026-10-20), commit `4cbd206cc3739355a9d375a0752a6a840e35caa2`. This includes more than UI: a true tracked full-repo Git snapshot. Never move the checkpoint. DS2 remains the supported visual baseline on unconverted scenes; DS3 is introduced as **opt-in per-screen** styling, not a global destructive palette/style rewrite. All concepts drawn in the DS3 exploration (3-card deal, manual combat abilities, invented rewards) are **mood/UX mockups**, not game-design approvals. Actual 2-card Table, existing tactical autobattler and data-bound interface semantics are fixed. For rollback prefer normal revert commits on `main`, never unconditional force-reset. See `docs/DS2_CHECKPOINT.md` and `docs/DS3_FOUNDATION.md`.


## D287 — Final richer Squad Dossier art accepted as direction (2026-10-20)

User explicitly liked the final high-detail gothic dossier painting after D285/D286 screenshot review. **Lock the selected third-layout silhouette** and approved DS2 copper/crimson/blue-gold palette: tall cropped protagonist painting, elegant ruby metal crest, corner filigree, genuine dark stone relief in development, three understated tracked advancement diamonds and three empty/occupied relic medallions. Implement those as independent layers **behind or around live Godot UI**, never the generated full mockup with printed stats and hero labels baked into bitmap. The three exact artwork excerpts are in `assets/pixel/ui/squad_dossier_d287/`. Text, upgrade completions, relic contents, companion availability and solo/duo/trio summary must keep reading real RunState. User approval is for visual concept; **new actual Godot screenshot acceptance remains pending**.


## D285 — Squad Dossier third visual option integrated (2026-10-20)

User selected **third** of three rendered dossier design concepts (hybrid: left portrait roster, tall central hero card, clear middle stats and role text, right progression/relic panels, segmented party footer). Implementation is in `scripts/ui/squad_dossier_v3.gd`, wired to actual `scenes/table/squad_status.tscn` and `scripts/table/squad_status.gd`; real RunState data/role switching, upgrade counts, relics, solo modifiers and close preserved. Native Godot 4.7.2 regression initially failed due inferred `selected` boolean type; fixed in commit `2b9e2c5`. Native D285 Actions **PASS**: https://github.com/zampolit73/Misdeal/actions/runs/39386342756. **User screenshot visual validation still OPEN**: ask for one 1280×720 screenshot of real dossier and address only observed differences. This is not a pixel-perfect reproduction claim. No combat/balance changes.


## D284 — Grave Crossfire: keep existing approved arena (2026-10-20)

After reviewing three proposed replacement concepts and a widened combat-floor variant, the user explicitly decided **«Могильный перекрёсток оставим таким как есть»**. Retain the **existing production** `grave_crossfire` art at `assets/pixel/battle/arenas/arena_redraw_v2/grave_crossfire.webp`. Do **not** integrate any of the newly generated replacement images or change placement, floor/navigation, actors, game logic, UI or combat parameters. Do not reopen this art pass unless the user explicitly requests it.

## D283 — Selected Bone Ritual and Firing Square visual canon (2026-10-20)

- User-approved `bone_ritual`: moonlit Gothic cathedral ruin with raised altar on the right, sparse ivory rib crescents, cold mountains/arches to the left, broad stone floor; source conversation `лунная_арена_разрушенного_собора.png`. Do not substitute later generated near-duplicates.
- User-approved `firing_square`: option **1** from the three execution-yard arts, with wall, hanging cages, execution platform and wide dark stone foreground; source conversation `готический_двор_под_кровавой_луной.png`.
- Export exact selections to 1280×720 WebP, preserving the pixel language. Use these only for the appropriate two arena IDs; game logic, unit positions and previously approved 14 arenas remain frozen. Old v1 files remain rollback.


## D282 — Final ClassSelect chrome polish (2026-10-20)

User reviewed real native D281 screenshot and found the **full-HD clean-table background / character illustrations good**, requested a small final UI-only polish. Runtime commit `8c66148f075da4fed0043c38228d25c5abe51deb` leaves the **1280×720 D281 source image, 272×338 D278 bronze hero cards, original three portraits, source UnitData HP/damage, solo hero and RunState, Battle/Table/Fate Spread untouched**. Visual changes: reduced the black top title slab to translucent narrow aged-bronze edging; moved Wizard dialogue from Y243–283 to a restrained, readable line in a separate thin band at Y98–136 (actual text Y103–131); added a mild bottom caption strip and larger readable 13pt explanatory text at Y688–711; improved crimson/bronze confirmation bevel; the selected hero now gets a **visible persistent 3px gilt rim OVER the illustrated card frame** (2px soft outline on hover; other hero cards modestly dim). Source-backed native Godot 4.7.2 import/scene/hover/selection/reselection/confirm/solo smoke PASS: https://github.com/zampolit73/Misdeal/actions/runs/39322918562. **User native 1280×720 D282 screenshot and final artistic acceptance remain OPEN**. Next: `git pull`, new ClassSelect screenshot idle and chosen, check header/line/readability and selected rim. No more speculative repaint without screenshot evidence.


## D281 — Fix D280 screenshot blur and logo rectangle (2026-10-20)

User's real 1280×720 Godot screenshot **REJECTED D280's art**: the 640×360 / 11,320-byte backdrop had been stretched 2×, destroying detail, with a hard dark rectangle in the PNG logo. D281 implementation commit `5b40b285` replaces it with **native 1280×720** WebP (`assets/pixel/class_select/d281_clean_table_hd.webp`, 168,948 bytes, SHA256 `7464edde5990b53a6d1ec8d1646e96080c9944be0a4a79e04bdba6689d5f28e1`) derived directly from the EXISTING 1672×941 clean wizard/table original at high quality, not upscaled from the bad D280 copy. Scene uses reusable `scripts/ui/runtime_webp_texture.gd` (no runtime resize), removes the 4 D280 Base64 chunks and obsolete loader, and keys out the original logo's dark matte with `shaders/class_select_logo_key.gdshader` on ClassSelect ONLY. Existing painted portraits/272×338 cards, source stats on hover, selection and confirmation, Table, Fate Spread and RunState unchanged. Official Godot 4.7.2 asset hash/scene/interactions PASS: https://github.com/zampolit73/Misdeal/actions/runs/39320810866. **Native user aesthetic re-check of D281 still OPEN.** Next: git pull, screenshot ClassSelect at 1280×720; check wizard and candles are sharp and logo's dark square is gone. More detail: docs/D280_CLASS_SELECT_CLEAN_TABLE.md.


## D280 — Clean three-fates class selection (2026-10-20)

User approved a final pure ritual-table ClassSelect: no baked HUD, no old offers or masked background UI, restrained heading, three existing hero cards, authentic hover HP/damage and separate crimson confirmation. Code commits a9b3cbeb, 52571357, 33f53350 now replace D279R screenshot with a NEW clean wizard/table painting (no old cards, buttons or counters). A single 640×360 UI-free WebP (11,320 bytes, SHA256 8005eca284768611b923cdf8b87f9a8f4db0554dd4a7e4d6277925c27a6d93fe) is reconstructed from four exact Base64 fragments by scripts/class_select/class_select_clean_backdrop.gd. D279R OldOfferObscurer and all fake cover plaques/FateTitle are removed. Real Misdeal logo returns; softer title at Y42-85, dynamic Wizard commentary at Y243-283, existing three 272×338 D278 framed cards at Y292-630 and confirm at Y640-682. Original Knight/Ranger/Mage portraits and .tres stats and solo RunState routing unchanged. Production Table and Fate Spread untouched. Official native Godot 4.7.2 asset-integrity, import and interaction smoke PASS: https://github.com/zampolit73/Misdeal/actions/runs/39318175090. THIS IS NOT THE USER'S 1280×720 ARTISTIC APPROVAL. Background source integrated at 640×360 for reasonable runtime footprint; review whether higher-res is necessary based on actual Godot screenshot. See docs/D280_CLASS_SELECT_CLEAN_TABLE.md.


## D279R — Screenshot FAIL: baked Table UI beneath ClassSelect; first-pass scoped concealment (2026-10-19)

Actual user Godot screenshots of D279 (idle and selected Knight) showed SEVERE art layering defect: background `assets/pixel/table/approved_variant_c/table_exact.webp` is a **FULL painted mock with baked HUD, WizardLine, FateSpread action, two old encounter cards, Hold controls, Deck/Discard counters**, NOT a UI-free photographic background. D279 wrongly used that image under three new live hero Buttons, so ghost card names, hold buttons and table UI remained visible. D279 native CI PASS was ONLY functional and did not imply visual approval. Mark D279 original layout **visual FAIL**.

Repair commits `419e0af`, `87e058c` and diagnostic cleanup `f7faba0`: **ClassSelect-only** occlusion layers `TopHeaderPlate`, `TopRightCover`, `FateSpreadCover` and shader-backed `OldOfferObscurer` conceal the known baked old UI; relocate ClassSelect Title + Wizard reaction into a small top bronze banner, not across the wizard face. Original hero portraits, D278 card trim, true UnitData HP/damage on hover, selection/confirm logic and three classes untouched; **production Table background is not edited**. Native Godot 4.7.2 load/role/confirm test PASS at https://github.com/zampolit73/Misdeal/actions/runs/39315102093 and https://github.com/zampolit73/Misdeal/actions/runs/39315252479. These are structural checks, **USER VISUAL RE-REVIEW STILL OPEN**. Note: old deck/discard art outside the occluded central play area is still baked into the source; an actual independently approved clean tabletop background remains the long-term proper replacement for this stopgap. Never mistake legacy baked `table_exact.webp` or `table_wizard_layer.png` for clean background. See `docs/D279_CLASS_SELECT_TABLE_UI.md`.


## D279 — Class choice screen on actual approved cursed table (2026-10-19)

User chose the understated three-card concept matching existing D278 tabletop colors and requested implementation, with clean idle state, real HP/damage shown on hover, Wizard commentary, persistent click selection and separate `ПРИНЯТЬ ЭТУ СУДЬБУ` confirmation. Implementation code commit `3d6476b`: `scenes/class_select/class_select.tscn` replaces giant opaque 1140×622 menu with the **existing approved Variant C `table_exact.webp` backdrop** and three 272×338 independently painted v7 portraits on warm parchment with the existing D278 transparent bronze frame. On hover, show HP/damage sourced from actual `resources/units/{knight,ranger,mage}.tres`, while normal card state retains class title/role/description; Wizard line reacts without changing narrative canon. Clicking a card only sets the highlight, dims others and activates separate confirm; **only confirmation calls `RunState.choose_protagonist(role)` then original Table routing**. Keyboard arrows cycle roles; Enter confirms only a selected role. No stat rebalance, starter party additions, new game narrative choices or Fate Spread changes. Official Godot 4.7.2 native import and interactive D279 smoke workflow tracked at `.github/workflows/d279-class-select.yml`; user 1280×720 artistic acceptance **OPEN**. See `docs/D279_CLASS_SELECT_TABLE_UI.md`.


## Act I «Обещанный рассвет» — Канцлер + Комендант approved (2026-10-19)

User explicitly approved replacing the earlier friend-forgery proposal with **the Chancellor forging the protagonist's truthful non-relief order** and **the castle Commandant later discovering the truth but continuing to promise imminent rescue**. The Commandant is **Bone Warden XIII** and their recognition/confrontation forms Act I's proposed finale. The protagonist consciously sacrificed the castle to save the country and is still morally responsible for that military choice. Strongest throughline: «Герой пожертвовал замком. Канцлер украл правду. Комендант украл выбор». The Wizard's responsibility for the original war remains **unresolved**. User authorized detailed story development: 20-day chronology, 12 draft letters, hook for **each of 39 current Act I cards**, tactile comparison of forged/original orders and branching XIII epilogue are documented in [ACT1_PROMISED_DAWN_STORY_BIBLE.md](ACT1_PROMISED_DAWN_STORY_BIBLE.md). **Only the central character/culprit structure is locked; calendar dates, specific lines, source of undead magic, exact endings and balance are story proposals, NOT runtime or approved production assets.**

## Story direction — Act I honest order was forged (approved 2026-10-19)

The user selected the **second** reveal: the celebrated protagonist made a painful military decision to leave a besieged castle holding the invaders in order to save the country, but **sent an honest order explicitly stating that reinforcements would not come**. **Someone else forged/replaced the message** with assurances that help was coming. The lie and its perpetrator are a mystery; the protagonist's moral responsibility for sacrificing the castle remains. This locks the twist, **not** the forger, their motive, the exact undead cause, the identity of the Bone Warden before death, or any specific ending outcome. Keep Knight/Ranger/Mage protagonist flexibility, 39/45 cards, 12 resolutions + XIII and randomized deals. New investigation, physical table clues and rewritten endings are DESIGN ONLY until separately approved and implemented. See [Act I siege mystery direction](ACT1_SIEGE_MYSTERY_DIRECTION.md).

## D278 — Actual transparent painted metal frame on tabletop offers (2026-10-19)

User authorized replacing the previously procedural D277 decorative fittings with a true stand-alone graphic frame. Runtime committed in `6fcdf100`: an artistically sourced, cropped and alpha-isolated 272×338 WebP frame (`SHA256 94c1991dd4ea421b566bf5e6782fba9c04387cb6b4da97b31f0091754128f6b9`, 5088 bytes). Binary-safe GitHub storage uses four precisely verified 1696-character UTF-8 Base64 fragments `assets/pixel/table/offer_frame_d278_{1..4}.webp.b64` rather than baking a full reference screenshot. `scripts/table/table_offer_frame_asset.gd` concatenates, verifies dimensions/transparent center and provides ONE cached `Texture2D` to both `scripts/table/table_offer_skin.gd` live cards. Only graphic ornamentation changes: original dynamic illustration, original parchment, titles, event text, crimson Choose, Hold and RMB examination all remain Godot controls. Old D277 corner engravings hidden for visual cleanliness; kept intact for rollback. Official Godot 4.7.2 D278 import/asset hash/transparency/component QA pending at time of documentation commit; user's native 1280×720 artistic review remains OPEN. No changes to Fate Spread Variant C, Wizard, party/battle, card pool 39/45, Court/D264, KARAMBA73. See `docs/D278_PAINTED_FRAME_INTEGRATION.md`.


## D277 — Production antique parchment and engraved cards (2026-10-19)

User requested immediate implementation after visually verifying D276 two-card + RMB lore UI. D277 code commit 0d3a1b9 modifies ONLY presentation: more nuanced deterministic aged-paper shader, engraved corner fittings and wax/bronze rivets, warm bronze offer borders, hover-dependent crimson/gleam on the existing Choose plate, and restrained ornamental trim around the compact RMB lore dialog. Existing painted encounter art remains independent; RunState, LMB Choose, RMB lore, hold, mark, dealing, Fate Spread I–XIII, wizard and 39/45 Act1 remain unchanged. Native CI D277 verification in progress when this section authored; **DO NOT assert user visual sign-off before new native 1280×720 screenshots**. Details: docs/D277_TABLE_ART_PASS.md.


## D275 — Native screenshot: hover popup still obscured choice; inspect on RMB instead

2026-10-19: User's follow-up 1280x720 Godot screenshot proves D274R wrapped 318px tooltip is technically legible but **still covers card names, descriptions and red choose buttons**. Reject hover tooltip behavior as UI/UX failure, despite technical D274 green smoke. D275 now has **no automatic offer-card tooltip**: pointer hover only lifts card and previews Wizard line; **RMB on card** opens a dedicated framed inspect window with original art, FULL original Russian description and scrollbar; close by ESC, close button or outside click. A visible bottom-table hint advertises RMB; LMB retains original card selection, hold controls and all RunState logic stay unchanged. Implemented in commit 23adc330, Godot native parser/smoke pending (workflow D274 Table parchment UI). This is presentation-only, no card art/Fate Spread/combat rewrite. Accept artistic quality only after native screenshot review, not solely CI. Read docs/D274_TABLE_PARCHMENT_UI.md. Act1 39/45, Court/D264, KARAMBA73 unchanged.


## D274R — Native screenshot visual FAIL repaired; re-review pending

2026-10-19: Real user 1280x720 Table screenshot revealed an unwrapped native Godot stock tooltip displaying long Russian card lore across BOTH parchment cards; earlier D274 technical CI did not guarantee visual acceptance. The problem was tooltip popup width, NOT duplicated card node labels. Commit 16107bb switches both live offers to a bounded 318px wrapped bronze/dark tooltip, darkens parchment title/type ink, and keeps hold tabs above hover-raised cards. The Godot 4.7.2 D274 component/long-Cyrillic-tooltip regression workflow PASSED: https://github.com/zampolit73/Misdeal/actions/runs/39289351602. Artistic verdict after user git pull remains OPEN. Do not change approved Wizard/table/Fate Spread, artwork, Act1 39/45, D264/D271, or KARAMBA73. Full handoff: docs/D274_TABLE_PARCHMENT_UI.md.


## D274 — User-approved parchment Table offer-card UI in main; native review open

2026-10-19: Implemented the selected TWO-card hybrid at 1280×720: 272×338 parchment cards, original large CardArtCatalog illustrations, ink Cyrillic copy, crimson inline ВЫБРАТЬ face, bronze УДЕРЖАТЬ tabs, full description via tooltip. Only normal-deal Table card presentation changes; all original RunState choice/hold/mark/meddling/wager transitions, Wizard, approved Variant C Fate Spread, and art assets remain unchanged. Act1 stays 39/45 (#39 released), D271/D264/KARAMBA73 intact. Main code e1b32fd; optional Godot 4.7.2 D274 native component smoke CI added. **User native visual acceptance is still pending**: test hover, held, marked, boss/single, long Cyrillic and real choice transitions. See docs/D274_TABLE_PARCHMENT_UI.md.


## D273 — Release Court #39 with verified ordinary deal and approved painted arena

After user native acceptance of D271 painted, actor-free battlefield and original D267 approved character identities, approve **separate release** of Court of the Mute as **regular Act1 Tier1 #39**. Its 4-actor original enemy roster, two formations and D262 red-target verdict remain scoped; D268 mild local encounter tuning retained, no global modifiers. D272 separate output audit establishes 75/75 distinct rich frames with ≥3px alpha gutters and 15 clear spare cells; 27 D267 **source** warnings remain as *visual follow-up pointers*, not invented verified artistic repair. Godot [real ordinary deal→Battle→Reward→Table CI PASS](https://github.com/zampolit73/Misdeal/actions/runs/39264156351), plus [D267 original art source rebuild PASS](https://github.com/zampolit73/Misdeal/actions/runs/39264427458). Act1 now **39/45** without altering Fate Spread I–XII and sealed XIII. Explicit decision: historical "QA-only #39" notes are superseded; continue #40 via truly new enemies and options-first illustration. Original D261 selected second card art, user-chosen D264 x40–1268/y532–710 floor, approved D271 arena, released D260 #38 and frozen KARAMBA73 stay unchanged. [Release details](D273_COURT_CARD39_RELEASE.md).


## D270 — Stage editable empty Court art with instant D265 comparison, not release

An **actor-free** source-authored `court_of_the_mute_d270_empty_qa.svg` (native logical 640×360/actual 1280×720 nearest) may be previewed in the *unreleased* #39 real Battle, but it is **not yet a final approved painterly illustration**. Architecture only, including central **empty** throne and judgement scales: no baked Judge/Scribe/Bailiffs or UI; dynamic D267 original SpriteFrames remain the only actors. The original D265 `.webp.b64` is retained and **B** in F6 toggles old/new for legitimate ×1 quality review. The D264 bottom floor and encounter combat bounds are unchanged; **L/G** remain QA-only. [Official Godot 4.7.2 D270 native PASS](https://github.com/zampolit73/Misdeal/actions/runs/39255650012) certifies decoding and mechanics, not aesthetics. Don't release #39 until art/motion assessment and normal deal/reward QA; live 38/45, D261 selected art, D260 #38 and KARAMBA73 frozen. [D270 report](D270_COURT_EMPTY_ARENA_NATIVE_QA.md).


## D269 — Keep atmosphere local, no baked figures and no provisional-art relabeling

The Court may use an **opt-in encounter-scoped upper-architecture-only** atmospheric layer in `battle_visual.gd`; all primitives remain at least 100px before the first legal foot pixel and do not affect the combat floor or other encounters. QA-only real F6 `L` and `G` toggles compare light / exact floor bounds; no production menu changes. [Official Godot 4.7.2 D269 native PASS](https://github.com/zampolit73/Misdeal/actions/runs/39252464563) covers these and the prior 54-case + QA Reward route. D265 original character-free Court plate remains provisional, still not rich production art. Generated battle compositions with **baked heroes/enemies/judges/UI are not usable as the dynamic battlefield backdrop** and must not be committed as such. User's exact D264 lower floor, selected D261 second card, D267 approved actual sprite identities and untouched #38 remain locked. No #39 release until finished true **empty arena**, authentic x1 motion/27 source pose review, native battle route and normal deal tests; 38/45 live. [D269 record](D269_COURT_UPPER_TRIBUNAL_ATMOSPHERE_QA.md).


## D268 — Court QA and local difficulty validated; final-art-first release gate remains

Official Godot 4.7.2 [D268 successful native pipeline](https://github.com/zampolit73/Misdeal/actions/runs/39249979969) confirms 54 Court BattleUnit functional cases and direct (not naturally dealt) real Battle→Reward→Table. Authored **Court-only** pressure increased gently: Magistrate damage 9.0/speed55, Scrivener damage5.5, two Bailiffs damage7.8/speed68, without global AI or HP changes. Outcome: 54/54 wins, no timeouts, average hero HP solo/duo/trio 83.84/75.54/80.16%, two individual trio casualties; **still QA, not final game balance acceptance**. Distinguish actual focused-target *hold* from forced *retarget*: 7,694/7,694 live active Bailiff ticks on the marked hero; natural fights required zero redirects, and separate D262 forced-target contract covers changes. Court's own D265 plate is rendered in actual Battle rather than Crypt, **but it is schematic QA art, not accepted final battlefield**. Rich originals x1 review of 27 source warnings and final actor-free tribunal must precede separate #39 release. Original D261 second card art, D264 bottom stone combat floor and 38/45 live state remain locked. [Detailed verified results](D268_NATIVE_COURT_BALANCE_AND_ROUTE_PASS.md).

## D267 — Three original-rich approved Court sprites are staged; clipping flags remain art QA gate

Approved user-original PNGs and derived 25×3 rich atlases **actually committed** to main, three roles staged in standard animation library, official Godot parser+preview CI PASS. Do not mistake **27 source row-edge warnings** or headless test for full ×1 visual acceptance. Preserve no-release gate for #39 until genuine F6, rich empty arena and real Fight→Reward→Table. [Current import report](D267_ACTUAL_RICH_ATLAS_IMPORT_QA.md). D261 chosen card, D264 floor, KARAMBA73 frozen.

## D267 — User approved rich Court trio; never substitute D266 procedural QA art as final

2026-10-19: User accepted three new actual illustrated transparent pose sheets, individually character-true Magistrate scales-staff, Scrivener book/quill, Bailiff shield/halberd. **Approval covers visual identity**, not completed runtime cels: sources are 1374×1145, need 6×5×96 clean-alpha seam-aware repack, genuine separate 25 poses, F6 x1 motion checks, no false final runtime PASS. Preserve original images and this artistic direction, D261 exact selected card art and D264 lower-floor decision. See [D267](D267_APPROVED_COURT_CHARACTER_ART.md). No #39 release yet, 38/45 live.

## D266 — Original procedural keyframed art may pass structural QA, not final visual acceptance

2026-10-19: Three distinct 25-pose original Court motion sheets were procedurally authored as transparent QA candidates, all 75 independently valid. Godot F6 scene shows authentic ×1 alongside ×2; **do not equate technical distinctness and alpha correctness with rich final quality** under D168/D229 art standards. Keep these in QA, outside strict production animation library and card #39 deck, until complete visual approval. [D266 report](D266_COURT_ALL_THREE_ANIMATION_QA.md). D264 bottom floor and KARAMBA73 preserved.

## D265 — Do not mark source/QA motion readiness from composited sprite-reference images

2026-10-19: Court's role-unique 25-pose production art must come from 3 real independent full-body 96px clean-alpha atlases, not cropped label-containing montage, per-frame duplicate/mirror padding or palette-shifted placeholder. D265 introduced a strict all-three structure/source audit, currently **0/75 source frames present**; green CI only confirms the audit ran. Richer empty architectural plate is separate QA-only variant and **not approved** as selected D261-quality battle art. Keep D264 lower-floor bounds and original selected card picture. [D265 QA](D265_COURT_RICH_ARENA_AND_ART_AUDIT.md); live 38/45, immutable KARAMBA73.

## D264 — Court battle takes place only on bottom flat stone; stairs are architecture

2026-10-19: User explicitly chose lower red-marked rectangle in their D263 F6 screenshot and requested immediate direct implementation without separate approval. **Lock:** for `court_of_the_mute` alone use screen combat bounds x40–1268 / y532–710, independent of generic courtyard/stair bounds. Before Fight use shallow lower-floor entry/deployment y~557–567 to prevent overlapping the shared y574–710 tactics HUD, then allow actual BattleUnit movement anywhere inside the full lower-floor rectangle once combat HUD hides. A common `court_of_the_mute_floor.gd` drives both actual Battle AI limits and QA floor overlay; don't move stairs or paint characters in the arena. Other arenas, global BattleUnit target logic and chosen D261 second card bitmap unaffected. [D264 native checks and coordinates](D264_COURT_LOWER_FLOOR_FIX.md). Card #39 ART HOLD (38/45 live), frozen KARAMBA73.

## D263 — Character-free Court arena mandatory; reject opaque/incomplete sprite montage as release art

2026-10-19: D261 exact second card art is locked; D262 Court red-verdict scoped mechanic is already functional. D263 original **empty** architectural tribunal and separate Godot F6 viewer are staged as QA **only**; this reproducible pixel geometry may support floor/contact tests but does NOT meet selected card art's painterly visual quality and is NOT registered as a finished battle plate. Exploratory generated composite sheets lack a clean 25-pose alpha contract for all three roles; never fabricate the missing Magistrate/Bailiff poses by repeats or generic flips or copy earlier D229-quality sprites into final build. Next produce all three original complete 25-frame packs as a batch and a rich real empty tribunal arena; preserve user-picked D261 image and 38/45 live state. [D263 art truth](D263_COURT_EMPTY_ARENA_QA.md).

## D262 — Court verdict is encounter-scoped, warned and counterable; no global target AI changes

2026-10-19: Implement the user-selected `Суд безмолвных` fight as **one Judge, one Scribe and two Bailiffs** (3 genuinely new original role identities), with 2 authored deployments. The Scribe visibly marks nearest living hero for 1.4s before Bailiffs have a 2.5s **target preference**; mark expires, or Scribe death immediately cancels; 3.6s between phases. Do not lock a hero with stun, auto-damage an unreachable target, modify common `BattleUnit` AI/target formula, or borrow old UnitData/visuals. Test controller and hookup in real Battle headless but **withhold release and production visuals** until 3 complete 25-pose sprites and a separate empty (no painted actors) walkable tribunal arena are ready. Godot 4.7.2 6 real Battle configurations and D260 54-case regression PASS. [D262 record](D262_COURT_VERDICT_QA.md). ACT1 remains 38/45, accepted D261 card art frozen.

## D261 — Lock exact second «Суд безмолвных» illustration; #39 remains QA-only

2026-10-19: user chose D261 battle concept **A `Суд безмолвных`** (one unique skeletal Magistrate, Scrivener, and Bailiff role repeated twice) and **SECOND** of three actually generated portrait image options with `«второй мне подходит арт»`. Do **not** remake or swap image #1/#3. The source-approved 1086×1448 portrait `мрачный_трибунал_у_трона_смерти.png` is transferred to GitHub by an uncluttered center cast/scale crop x0–1086/y222–886 and lossless aspect-ratio downsampling to 448×274 WebP; lossy WebP Q82 is required for runtime packaging, not redrawing. Exact export SHA256 `704eef553a1ef528d2793b692462315048b06cf23ddaf17dff0c1fba0ed69d5c`. The card is **QA addressable** only; it shall not appear in normal Act1 deals before three entirely new 25-pose enemy animations, arena, scoped readable marked-target priority and actual Godot Battle→Reward→Table/solo balance acceptance. D168 illustration-selection gate is complete; **do not ask user to choose the artwork again**. [D261 selected art/native CI](D261_COURT_SELECTED_ART_QA.md). Live **38/45**, KARAMBA73 unchanged.

## D260 — Release Black Lantern #38 with measured baseline difficulty, no gratuitous buffs

2026-10-19: user accepted D259 progress (`«Все ок»`). In official Godot 4.7.2 54-scenario real BattleUnit matrix, solo/duo/trio mean surviving hero HP ~79.7/69.2/74.6%, minima 53.0/29.8/44.1%, fight duration 13–15s, individual fallen heroes 0/2/4, 0 total-party defeats. Prior D153 accepted test was ~74/67/74%. Preserve the five authored enemy stats and telegraphed D206/D253 enemy lantern speed multiplier **1.16×**; escalating numbers just to force test deaths is not desirable. Explicitly release `black_lantern_road` to `RunState.ACT1_CARD_IDS` as #38 (**38/45 live**) only after original five 25-frame roles, D200 selected card, D209 arena, full normal deal→Battle→Reward→Table and native 54-case QA passed. Smoke restricts Tier1 eligible candidate subset to guarantee #38 through actual `RunState.get_offer_cards()/choose_card()`, NOT a probability test of unmodified random draws. Headless-only observer provides frame signals; normal `SceneTransition` unchanged. D258/D259 37-card guards archived. No claim that all art frames were visually captured. [D260 release details](D260_BLACK_LANTERN_CARD38_RELEASE.md).

## D259 — Stage all five original 25-pose roles through strict runtime loader before activating card #38

2026-10-19: user responded `«все ок»` to D258 F6. Stage Guide/Oil Acolyte/Archer by preserving D257 raw sources and importing canonical RIGHT-source runtime sheets (two mirrored per 96px cel, one byte-exact) alongside original D244 Sentinel/D224 Bearer. The real Battle automatically reads five roles from `MisdealUnitAnimationLibrary` with **no post-ready QA sprite injection**. A card resource's `target_path` may be wired before release for verification, but `RunState.ACT1_CARD_IDS` activation to 38/45 requires a separate full-route/balance gate. 54 wins in 54 functional simulations are not by themselves a tuned-difficulty approval. D259 headless real Battle→Reward→Table subsequently **PASS** with an observer-only synthetic frame signal; no production SceneTransition code was modified. Live pool remains 37 until explicit balance/release decision. [D259 detail](D259_CANONICAL_FIVE_ROLE_RELEASE_PREP.md).

## D258 — Test the complete original cast in isolated real Battle, never release from headless frame counts

2026-10-19: User `«все ок. продолжай»` after D257 permits staging the three new 25-pose Style B assets alongside the existing two original enemies in complete real combat QA. Guide and Archer illustrated source sheets face LEFT; normalize their frame pixels to RIGHT in an **instance-only QA loader**, not by changing shared `BattleUnit` or registering unfinished roles. Godot 4.7.2 Battle preflight + 54/54 functional matrix do **not** imply user-native full route, art approval, difficulty acceptance or release of card #38. [D258 evidence](D258_FIVE_ROLE_GODOT_QA.md).

This file is an **active index**, not a replacement for the full decision history. The complete D001–D178 records (including intermediate and superseded numeric versions) are preserved unchanged at [DECISIONS archive](archive/2026-10-15-pre-cleanup/docs/DECISIONS.md). **Older accepted rules remain binding unless a newer decision supersedes them.** Never treat outdated "pending" text as latest project status; `docs/PROJECT_STATE.md` and code win.

## D255 — Approved original character visual direction ≠ release-ready frame extraction

2026-10-19: the user responded «отлично» to three separately generated **complete character sheets** for the last three #38 original enemies. Preserve these as accepted visual directions and original illustrated source art; batch all 25 poses per role rather than seeking approval state-by-state. Although uniform 96px unpacking yields 75 distinct padded frames, crossing source-sheet columns clips some props in 12/13/9 cels. These are known ART HOLD defects, **not** production-ready just because offline checks pass. Never hide this clipping by repeating frames or shrinking the whole actor during attacks. New three-character F6 gallery stays QA only and shared library unchanged until correct. `docs/D255_THREE_RICH_CHARACTER_ATLASES.md`.

## D254 — QA-only card lookup and actual Battle route without deck release

2026-10-19: To test full native `Battle→Reward→Table` for unreleased #38, register it in addressable `RunState.CARD_PATHS` but **not ACT1_CARD_IDS**; a new F6-only launcher sets its active card and encounter in a throwaway run, instantiates the real Battle, and injects the three still-unfinished original 25-pose tech atlases only into its three corresponding QA actor instances. No global unfinished role registration, no change to normal deal probabilities, stats, or fundamental design. Real route remains unverified until Godot F6. `docs/D254_REAL_BATTLE_ROUTE_QA.md`.

## D253 — Scope a native-proven encounter mechanic in real Battle before card release

2026-10-19: existing D206 light passed two D252 isolated 3v5 native formations; integrate that same controller behind exact `black_lantern_road` encounter and original five-role validation in regular Battle without inserting #38 in live deck. Lifecycle: setup after UnitData + difficulty modifiers, start after Fight intro, stop/restore on victory or defeat. This is safe dormant vertical-slice plumbing, NOT evidence that real Battle→Reward→Table or final art gates passed. D251 edge-pass did not solve actual animation errors; do not force through. `docs/D253_BLACK_LANTERN_BATTLE_LIGHT_HOOK.md`.

## D251 — Do not promote a successful atlas export when action art loses physical consistency

2026-10-19: The D251 rich Guide illustration finally honors the iron yoke + three chained lanterns. Its complete 25-cel 576×480 alpha atlas nonetheless fails internal artistic motion review (seam/halo from opaque source, compressed swing, variable body scale on death). **Static structural QA cannot become production art approval.** Archive reproducible source and derived QA-only sheet; keep D218 as technical Guide in isolated 3v5 until genuinely consistent rich B-style 25-pose final pack passes. The isolated D249 readability patch may hide enemy names by default but must retain HP bars and actual units and support toggling original labels and authored formations; no production gameplay/presentation rewriting. `docs/D251_GUIDE_RICH_ART_INTERNAL_FAIL.md`.

## D249 — QA-only five original roles before final artwork, no release

2026-10-19: positive user D248 Guide 1v1 feedback authorizes moving to a fully isolated 3-hero vs 5-enemy REAL BattleUnit preview with 2 authored formations and encounter-local D206 lanternlight, not automatic rollout to normal Battle. Staged D244/D224 visuals are preserved. D218 Guide, D217 Acolyte and D219 Archer are distinctly their own original TECHNICAL artwork and may ONLY be injected into the QA scene. Do not register unfinished roles or draw misleading generic proxy silhouettes, do not mutate RunState or actual card/balance. New concept attempts that lacked Guide's rigid overhead three-lantern yoke were rejected and NEVER imported. The next Guide still requires rich original whole-body 25-cel hand-posed Style B imagery as one batch under D238. See docs/D249_BLACK_LANTERN_FIVE_ROLE_REAL_COMBAT_QA.md.

## D248 — Per-character real combat acceptance does not release unfinished #38

2026-10-19: User `«все ок»` on actual D247 Lantern Bearer 1v1 permits staging the user-approved rich D224 25 poses in shared runtime library alongside D244 Sentinel, preserving correct facing and original sources. This is not a five-role/card-release PASS. D218 triple-lantern Guide is a simplified yet 25-pose technical reference permitted **only in isolated real 1v1 QA**, never as final original B-style art. Full illustrated original 25 poses required in one batch before Guide registration. D238 one-batch no micro-approvals; D143 unique enemy identity; see `docs/D248_BEARER_ACCEPTED_GUIDE_PROBE.md`.

## D247 — Provisional Sentinel combat acceptance and careful next-character staging

2026-10-19: User replied `«так вродвсе ок. продолжай»` after playing D246 real 1v1. Treat as approval **to proceed** with technical D244 staging, not blanket full #38 art/balance/release approval. Safe to stage D244 in existing canonical `road_sentinel_frames.webp.b64` because #38 is still outside normal cards; preserve D229 archival source and update archive comparison. For the next role, keep previously user-approved D224 Bearer illustration, test its repacked original 25 animation cels in another **isolated** real Knight duel before any shared library activation; do not replace its unique shield/lamp with generic art. Real full #38 release still requires five original roles and all encounter QA. `docs/D247_SENTINEL_STAGING_AND_BEARER_COMBAT_QA.md`.

## D246 — One-character QA battle before entire #38 character cast is finished

2026-10-19: User requested testing exactly **one D244 Road Sentinel** in actual active combat to judge walking before final aesthetic approval. Permit an isolated F6 real `BattleUnit` vs Knight fight on approved D209 with source-rendered D244 frames substituted **only for the preview's Road Sentinel instance**. No global animation-library/cache change, no `RunState` registration, no encounter/balance/reward changes. Local HP-only QA extension is labeled non-production. Requires one user-native run before any claim of native combat PASS. This testing exception does NOT supersede D238 one complete art batch per character or D143 original five enemies before #38 release. See `docs/D246_SENTINEL_SINGLE_REAL_COMBAT_QA.md`.

## D242 — Video-native QA rejects D241; require real full-body acting poses

2026-10-18: After D239 was rejected for foreign-looking legs, user provided **Godot Loom 16.6s + actual MP4 of D241**. Visual frames confirm new illustrated greaves stylistically match the armor but **not natural full-body motion**: stiff walking, near-upright spear through attack, and death achieved by rotating/compressing whole art into ground smear. **Reject D241 artistic acceptance; scene load is not animation PASS.** Do not ask for another D241 retest; no FPS/transformation cosmetic patch. Full 25 distinct **original whole-figure action poses** are now the binding next step, matching already published D153/D183 quality, preserving D234 real held lantern and D235 approved B-style spear silhouette. One completed 25-cel native F6 review ONLY, then original 5-role #38 gates; until then Act1 37/45. Evidence: `docs/D242_SENTINEL_NATIVE_VIDEO_ART_FAIL.md`.

## D240/D241 — Whole-body artwork quality outranks technical frame counts

2026-10-18: User's D239 native screenshot displayed the scene successfully but he explicitly **rejected** the animation, saying legs look like they belong to another character. Comparison with shipped `threadbare_puppeteer`, `bone_marionette`, `drowned_ferryman` confirms 25 hashes/edge margins alone cannot validate anatomical continuity, body weight and coherent armor. **No geometric greave/boot overlays under high-detail original torso**, and no rotating/scaling one poster as purported final death frames. Preserve D234 true hand-held lantern, D235 richly illustrated armored long-spear full figure and accepted D236R *gait rhythm* but not D236R's simplified boot shapes. D241 replaces those foreign shapes with extracted original painted full-body poses, as a QA full 25-frame candidate only. One complete x1/x3 F6 verdict; real game remains 37/45, #38 QA-only. Full details `docs/D240_SENTINEL_ANIMATION_ART_REJECTION.md`, `docs/D241_SENTINEL_WHOLEBODY_FULL25_QA.md`.

## D239 — A full technical art pack is not automatic final aesthetic approval

2026-10-18: Applied D238 batch-first rule to generate Road Sentinel's actual **25 unique cels with five blank slots** and a single five-state F6 gallery, from D234's wrist-held illustrated body and D236R's user-accepted six-phase walk. D239's spear/hit/death are source-composited stage motion, so static alpha/hash PASS and reproducible GitHub Actions generation **do not imply** full independent frame painting, convincing long-spear contact, pleasing death choreography, or native Godot PASS. **One consolidated character-wide native evaluation**, then full-pack correction if needed; no return to frame-by-frame approvals. Keep D229 technical library staging / all 37 released cards as-is. `docs/D239_SENTINEL_FULL25_QA.md`.

## D238 — Restore ONE-DELIVERY 25-frame animation workflow; no per-state user approvals

2026-10-18: User explicitly requested **«а можешь делать как раньше ты отрисовывал сразу всю анимацию для игры все 25 кадров и не просил меня постоянно каждый пук согласовывать»**. This overrides the D232–D237 repeated user F6 checks for every few poses. **NEW ACTIVE RULE:** once a character's artistic direction is already approved, independently author **all 25 real cels** (idle4/walk6/attack6/hit3/death6) as one complete cohesive pack, perform all intermediate animation/art/alpha/Godot static QA *internally*, register only in isolated QA until production acceptance, and show the user **one finished animation gallery + one native F6 check per character**, not every small stage. Address defects found in the full-pack review directly, without turning each correction into another approval ballot. Require explicit choice only for true new visual direction, key technical format/game-design change, or fundamental blocker; user-selected D234 proper wrist lantern, D235 rich armor/look, D236R usable walk remain the exact Sentinel constraints. **Do not silently switch back to simple D229 visuals or fake 25 poses from imagegen posters.** D168 2–3 artwork options still applies to choosing NEW CARD illustrations, not already-approved unit animations. This is a persistent workflow rule in `AGENTS.md`. **Canonical next-chat resume note:** [`docs/D238_BATCH_ANIMATION_NEXT_CHAT.md`](D238_BATCH_ANIMATION_NEXT_CHAT.md). D238 is a workflow decision; it is NOT proof that a finished full 25-cel actor has already been committed.

## D237 — Proceed with spear-thrust attack after user accepts repaired walk

2026-10-18: User responded **«пойдет»** after D236R repaired six-phase gait QA. Treat as explicit **acceptability for continuing development** of WALK row1, rather than a blanket approval of final illustrated quality, entire combat role, or the normal #38 card. D236 remains rejected. Preserve D236R gait motion design, approved D234 wrist-held lantern and D235 rich B-style appearance. Next author six real long **spear-thrust** attack poses before registering the final 25-cel actor; no axe/slash, no detached lantern, no change to live 37-card pool. 

## D236R — User visual FAIL outranks animation hash count; weight-transfer gait required

2026-10-18: User said **«не естествено»** about the D236 six-WALK pilot. Six technically distinct sprites and zero edge problems DID NOT imply convincing movement: wide x27..72 boot separation, abrupt swaps between frame2 and frame3 and still torso. D236 is rejected visually. New D236R six support/swing phases alternate 3+3 planted foot cycles, modest 1px body motion, reduced stride and checked circular foot continuity; preserves D234 illustrated hand/lantern/spear/armor, not yet final art. Side-by-side x1/x3 native F6 on D209 with optional slow playback; no user PASS yet, no real battle art replacement. If unsuccessful, prefer separately authored full-body animation poses to more small procedural patches. `docs/D236R_SENTINEL_GAIT_REPAIR_QA.md`.

## D236 — Distinct six-phase articulated WALK proof is separate from rich D235 final-art acceptance

2026-10-18: User ordered implementation after D235 six illustrated walking-like figure look approved. Direct 3×2 poster background removal **failed** with brown gradient remnants/cropped spear and was rejected. Built reproducible Godot-compatible limited 576×480 alpha WALK-only pilot: six hand-positioned realistic grounded knee/shin/boot poses with illustrated D234 torso, true free-hand attached lantern and proper spear. Six real distinct WALK cells row1/24 empty/2px inset. This is **limited cutout/leg-rig work**, not 6 independently fully repainted ornate character frames, so does not fully satisfy D235 artistic quality. Native F6/user QA still pending; production BattleUnit/RunState not touched. `docs/D236_SENTINEL_WALK6_MOTION_PILOT.md`.

## D235 — Detailed six-walk Sentinel artistic look is approved, not Godot sprites

2026-10-18: User wrote **«принято»** immediately after assistant generated a 1536×1024 3×2 illustration of Road Sentinel's six walking-like poses in rich Style B: heavy plated iron, torn oxblood cloak, long pointed spear and bright amber lantern visibly held by the hand. This art/character direction is LOCKED as final desired quality for walk; high-quality full-resolution reference now archived in GitHub. **Approval of illustrated visual poses does NOT verify original 96px alpha cels, actual six different stride mechanics, x1 animation, or native F6.** Do not release a poster as game sprites, abandon correct wrist/lantern linkage approved D234, or revert to D229 art fidelity. Native frame painting/QA remains. `docs/D235_SENTINEL_WALK_ART_APPROVAL.md`.

## D234 — Lantern has to be visibly HELD; unrelated cutout movement is a fail

2026-10-18: User judged D233 free-floating lantern («тут как будто бы он не держит фонарь»). The right/free hand and hanging lantern were far apart in D232 source; idle lantern was moved without a continuous grip. D233 acceptance now explicitly **FAILED**. D234 shifts the actual illustrated lantern below the right gauntlet, adds forged handle/short ring with hand drawn OVER it, anchors its tiny movement to one wrist pivot and fills old location with matching illustrated cloak texture. Only 4 distinct idle cells + 26 clear, NOT final 25 frames. Compare original D233 LEFT and fixed D234 RIGHT in dedicated x1/x3 Godot F6 scene; no user native PASS yet. Real battle library and release stay staged at 37/45. `docs/D234_SENTINEL_HAND_LANTERN_ATTACHMENT_QA.md`.

## D233 — Cutout motion proof may animate ambient detail but is NOT source-painted 25-pose character art

2026-10-18: After user's «прододалжай» without D232 native approval, staged a **limited four-idle-frame** test based on the rich original D232 isolated portrait. Separate alpha-masked amber lantern and torn cape tail with small frame-specific offsets/glass light pulses. Reproducible source consumes GitHub D232 high-detail cutout; outputs four nonduplicate 96px frames **plus 26 alpha-empty cells**, deliberately incompatible with production 25-cel atlas check. Preserve silhouette and original spear/armor fidelity but do not claim walk/hit/death are implemented or user-approved. Dedicated x1/x3 F6 comparison with one still; next decide whether method reads well at x1. **Do not promote to live Battle or use this limited cutout rig as excuse to fake missing 21 hand-drawn poses.** `docs/D233_SENTINEL_IDLE_CUTOUT_PROOF.md`.

## D232 — One authentic visible pose must pass real x1 before claiming a 25-frame premium sprite

2026-10-18: User asked to continue after D231 art-quality mismatch. Generated conceptual artwork consistently contained decorative grids with *fake* 25-frame text; do **not** promote those as sprite sheets. Instead staged one actual alpha-cleared, nearest-downscaled 96×96 idle figure with correct long spear/iron armor/lantern (source isolated from illustration, not pixel-painted at native size) and a real Godot D209 forest x1/x3 split viewer against D229. Only after user's artistic endorsement can 25 independently authored animation frames begin. Do not touch actual D230 D229 production-stage library, #38 card activation, or old asset choice yet. `docs/D232_SENTINEL_SINGLE_FRAME_ART_REVIEW.md`.

## D231 — User clarified second-option technical pick was NOT consent to downgrade rich art

2026-10-18: User questioned why the sprite had become drastically less beautiful than the original detailed atlas, immediately after D230 declared D229 final. This supersedes the assistant's artistic-finality interpretation: **D229 beat D228 as a technical comparison**, not a waiver of Style-B high fidelity. The old richly detailed `пиксельный_атлас_скелета_стража.png` is 1254×1254 generated image with large nuanced armor, cloak and lantern, BUT AXE rather than D211-approved long SPEAR; cannot be connected unchanged. Accepted `лунный_страж_проклятой_дороги.png` D221 has true spear but is presentation composite. The registered D229 is an unrelated low-res procedural art. No transparent painted final 25-cel spear sheet has yet been produced; **DO NOT release #38 with simplified art**. Keep D230 code/selected technical comparison as staging only; improve the actual art faithfully, show x1 prior to 25 cells and get unambiguous user approval. `docs/D231_SENTINEL_ART_FIDELITY_CORRECTION.md`.

## D230 — HISTORICAL technical selection (art finality superseded) — supersedes provisional D229 concern

2026-10-18: User unambiguously directed **«давай примем 2 вариант и уже закончим с этим»** after side-by-side where **D228 was LEFT (first)** and **D229 was RIGHT (second)**. **Lock RIGHT D229 as accepted final Road Sentinel visual artwork**, no more Sentinel repaint/review rounds; existing D229 25-cel technical source is the exact approved artifact. Older descriptions that D229 does not yet match D221 illustration are now **superseded as reasons for further Sentinel art rework**, not an unfulfilled promise. Moved exact WebP/B64 to permanent `assets/pixel/units/deck_expansion_v1/road_sentinel_frames.webp.b64` (GitHub equality verified); added a strictly validated `road_sentinel` role branch in `MisdealUnitAnimationLibrary`, proper authored-left flip behavior in BattleUnit, and one F6 smoke comparing selected vs real library-loaded frames. **Only aesthetic selection and static integration completed; user-native F6 and actual #38 battle route still pending**, no pool update (37/45). Finish other four character arts, not endless re-polish of Sentinel. `docs/D230_ROAD_SENTINEL_FINAL_APPROVAL.md`.

## D229 — Visual acceptance must be assessed side by side at actual 1× battle scale

2026-10-18: User requested to continue after D228 without explicitly confirming Godot F6/native art or production readiness. Do not falsely record D228 as approved. D229 repaints actual native 96px chest/outer shoulder and spear/hood shapes across 25 authored poses; offline 25 nonempty unique +5 empty +0 edge; however enlarged x3 art gain remains subtle at x1. To prevent endless pseudo-final incremental passes, added synchronized D228 LEFT / D229 RIGHT dual-scale x3+x1, five-anim/two-facing F6 comparison. **Neither D228 nor D229 is accepted as final Style B production art** and accepted D221 character reference remains hard gate. No live game integration or architectural changes. `docs/D229_SENTINEL_NATIVE_SCALE_AB_REVIEW.md`.

## D228 — Art detail improvement is limited to explicit QA candidate until native comparison

2026-10-17: User asked to follow original staged polish sequence and proceed D228 on Road Sentinel, maintaining **approved D211 armored spear + D220 group style B + D221 rich illustration**. D228 uses native 96px-per-frame freshly constructed forged plates, flowing jagged cloth, genuine pointed long spear with tiny pennant, and metal-caged suspended amber lantern across retained genuine 25 idle/walk/thrust/hit/death poses. No secret changes to mechanics or other skeleton roles. Static QA **25 distinct/5 transparent/0 edge violations**, new independent x1/x3 left/right Godot gallery; **native F6 and aesthetic approval remain pending** and D228 should not be represented as equivalent to the large finished D221 illustration. `docs/D228_SENTINEL_ORNAMENTAL_PIXEL_ART_QA.md`.

## D227 — native pixel detail improvement is a QA candidate, not final illustration approval

2026-10-17: User agreed «хорошо» to continuing D227 after D226 native screenshot; existing D211 armored spear A + D220 group B + D221 approved high-detail Sentinel drawing remain canon. Generated original native-96px new geometry for 25 true sprite frames: better asymmetric armor, cheekbone/skull, torn red cloth, pointed blade, chain lantern and greaves, strict no-border/empty-cell checks. Source + separate original WebP/B64 QA art + standalone 3x/1x two-facing Godot F6 committed. At 96px this is modest art-quality gain, **not** equivalence to original D221 illustration, and **not** a reason to switch production sprites or release #38. User native/art QA is pending. Details: `docs/D227_SENTINEL_PIXEL_FIDELITY_QA.md`.

## D226 visual gate — native screenshot is NOT final art approval

2026-10-17: User screenshot of D226 spear Sentinel F6 gallery showed x3/x1 views and left-facing WALK with no visible error, confirming load/display only. It does NOT approve five complete states, both orientations, or replace the previously approved detailed D221 B-style appearance. Current simplified bones/flat armor/square lamp still require true pixel-level detail improvement across actual 25 frames; keep provisional D226 sprite isolated. See `docs/D226_SENTINEL_STYLE_B_ART_QA.md`.

## D226 — Maintain actual original pixel framing and honest final-art gate

2026-10-17: D225 user reported both-facing Bearer gallery OK. D226 began original **Road Sentinel** art fidelity improvements, preserving user-approved armored SPEAR A silhouette and common B palette with new **native 96px** oxblood mantle and armor details across 25 individual poses. Static QA 25 unique/5 clear/zero alpha-edge warnings; dedicated F6 scene with left/right, real x1 and large x3. This is **NOT accepted as equivalent to D221 ornate high-detail illustration**, and no production animation library switch is allowed yet. Do not use unrelated generated Oil Acolyte panels or pretend aesthetic approval. F6 user check/character polish gate: `docs/D226_SENTINEL_STYLE_B_ART_QA.md`.

## D225 — Enemy facing in gallery must match real battle; don't falsely "fix" baked softness

2026-10-17: Following D224 native shield-attack gallery screenshot, user asked whether the animation worked in both directions. Existing combat `BattleUnit` already uses `art_sprite.flip_h` toward targets; isolated D224 gallery had shown only one orientation at two sizes. Added two real gallery buttons to mirror **both** views for user-native F6 QA, default enemy-left, without changing real battle or art files. Godot nearest-neighbor filtering was already explicitly enabled; source pixel softness is a 1374×1145→96px repack artifact and must be corrected later at art-source/cel level, not by silently altering approved artwork, sharpening or turning off validator. Await D225 native F6. Details: `docs/D225_BEARER_FACING_PIXEL_CLARITY_QA.md`.

## D224 — Approved rich Lantern Bearer art source, per-cel Godot QA still required

2026-10-17: User first approved D223 shield + **separate handheld amber lantern** visual («да все ок») and then approved newly generated detailed transparent 25-pose source sheet («подходит»). This locks **art direction and selected source**, not guarantees of correct 96px frame extraction or real Godot five-state motion. Commit the exact selected visible artwork source losslessly into `assets/pixel/units/black_lantern_road_qa/lantern_bearer_d224_approved_original_lossless.webp.b64` and separately stage a native 576×480 repack for F6. Original artwork has variable overrun into adjacent drawn cells, so 25 distinct images / zero final-cel border violations must NOT be described as a final native art PASS before F6 movement scrutiny. Maintain all 5 distinct art replacements as a pre-release requirement, D209 exact approved forest and 37/45 baseline. Details: `docs/D224_LANTERN_BEARER_APPROVED_ART_QA.md`.

## D221 — D220 style B + detailed Road Sentinel character appearance approved

2026-10-17: User explicitly selected collective dark-fantasy enemy **style B** then said **«отлично»** to the isolated detail illustration of a plated hooded Road Sentinel with a genuine long pointed spear and small suspended lantern (conversation reference `лунный_страж_проклятой_дороги.png`). This LOCKS approved final-art **direction**, compatible with D211 armored Sentinel A. The image is a decorative multi-scale composite with background/headings, **NOT a transparent 25-pose final atlas**, so no premature gameplay sprite switch or live card release. Continue with separate Lantern Bearer appearance in consistent style B. Full design record: `docs/D221_SENTINEL_FINAL_STYLE_APPROVAL.md`.

## D220 — Replace all 5 simplified QA sprites with final authored original art BEFORE #38 release

2026-10-17: After D219 isolated F6 test request, user responded «все ок» and explicitly asked whether the character sprites would later be replaced. **ASSISTANT CONFIRMED YES.** D215–D219 hand-authored simplified 25-cel animation artworks are **temporary technical QA media**, NOT the final on-screen combat art. New original polished dark-fantasy Misdeal-style **25-frame atlases for ALL five** enemies must replace them, retaining locked D199/D211 silhouettes and mechanics, viewed together at true size on D209 accepted forest, and accepted by user before adding to production `MisdealUnitAnimationLibrary` or #38 active deck. Don't satisfy this gate with upscaling/recolor/old sprites or count a QA F6 viewer PASS as final art acceptance. Record D219 user's «все ок» as **isolated gallery positive report only**. Source/QA requirements: `docs/D220_BLACK_LANTERN_FINAL_SPRITE_REPLACEMENT_GATE.md`. Act1 37/45, frozen `КАРАМБА73`.

## D219 — Original archer art / ranged mechanic scope

2026-10-17: Stage a distinct last `lantern_archer` for black_lantern_road: curved wooden bow, visible quiver and small amber lamp, left-facing visible six-stage nock/draw/loose/recovery, plus grounded death with quiver fallen. Native-size **576×480 / 6×5 / 25 painted cels + five empty** strictly QA-checked. **Drawing arrow release does not create a new projectile/status mechanic**; preserve existing `UnitData` ranged attack and `BattleUnit` logic unless separately approved. D219 isolated preview must pass before production registry and real #38 battle. User gave positive D218 feedback «отлично», not a complete new battle approval. `docs/D219_LANTERN_ARCHER_ANIMATION_QA.md`.

## D217/D218 — Guide visual height without collider scaling; strict artifact QA

2026-10-17: User confirmed native D217 art-border hotfix retest with «все ок». Continue to original `extinguished_guide` leader art: preserve D199 **roughly twice-height** silhouette and three moving hanging lanterns, via genuinely authored tall art with current scoped `UnitData.visual_scale=1.8`; **do NOT increase body radius, collision bounds, melee reach or global enemy multipliers** merely to make the drawing tall. The D218 viewer compares 1.8× Guide beside 1× Bearer at the SAME floor depth on accepted D209 forest. Keep five state rows (idle4/walk6/attack6/hit3/death6), 25 distinct cels/5 transparent, and strict 2px borders; native and user art review REQUIRED before production library registration. See `docs/D218_EXTINGUISHED_GUIDE_ANIMATION_QA.md`.

## D215/D216 — First two #38 skeleton art candidates, isolated QA-only

2026-10-17: User replied **«все ок продолжай дальше»** after the D215 Road Sentinel isolated five-state gallery test; record a **user-reported standalone animated sprite QA acceptance**, not permission to register card #38, claim native production battle tests, or alter existing releases. D216 independently stages a true 25-frame **Lantern Bearer** with rough wooden protective plank and held lantern, visually distinct from spear guard; 6×5 alpha-safe art and F6 isolated scene. Its BOARD shield/guard identity is **purely visual** until a gameplay decision is separately approved; no passive damage blocking/taunt has been added. D216 native F6 still pending. Full doc: `docs/D216_LANTERN_BEARER_ANIMATION_QA.md`.

## D213/D214 — Accepted spear Sentinel A; correct original atlas packing

2026-10-17: User explicitly chose **Road Sentinel D211 option A**, an armored guard with real long spear and hanging lamp. This selection is final only for silhouette/concept, not production 25-cel sprite. Lantern Bearer remains the distinctive broad **wooden board/barrier + heavy free-hand lantern** defensive escort; shield mechanics are NOT approved by art brief.

**Critical code-derived correction:** Earlier chat D212/D213 put frame states in a single sequential (row-major) flow; this is NOT compatible with GitHub `scripts/battle/unit_animation_library.gd::_create_frames`, which reads one animation state per row: **row0 idle4+2empty; row1 walk6; row2 attack6; row3 hit3+3empty; row4 death6**. Canonical production requirement is **576×480, 6×5, 96px, 25 original meaningful poses and 5 clear cells**. This overrides contradictory chat art instructions. Exact master: `docs/D213_BLACK_LANTERN_MASTER_ANIMATION_BRIEF.md`; 25-frame Bearer art contract: `docs/D214_LANTERN_BEARER_PRODUCTION_SPEC.md`. No changes to gameplay/runtime art from this decision.

## D208 — No blind global difficulty increases from isolated matrix metrics

2026-10-17: User's native 54-case D208 benchmark at +22% lit-enemy attack speed yielded the same displayed battle survival and duration as the D207 +16% run; only **59 of 635** actual attacks occurred under the bonus. Reverted controller to **+16%** and preserved attack diagnostics. Investigate moving-light paths and actual scene readability after the exact approved arena and five original art atlases are integrated, before setting final timings/bonuses. This is a scoped balancing decision, not a redesign of tactics or core combat. See `docs/D208_BLACK_LANTERN_BALANCE_PASS.md`.

## D205 — Third forest arena option chosen; original skeletal roles remain binding

Date: 2026-10-16. After selecting D204 environment **A — black forest bend**, user selected the **third** of three finished moonlit forest backgrounds. Exact source: conversation image `лунная_дорога_через_туманный_лес.png` (1672×941). Preserve this *arena selection* separately from the D200 third **card art**. Background has no built-in enemies/UI. User selection is authoritative, but GitHub import and native Godot preview still pending.

The five D199 roles retain their agreed silhouettes and weapons (**Road Sentinel must have a spear**, not the axe visible in the newer unapproved concept sheet). Remapping 5×5 raw concept images into 6×5 format is **QA staging only**, never acceptance of clipped/repeated or wrongly designed art. New 1.4/3.1/1.8s travelling-light timing is an **unapproved isolated visual prototype**, not final combat balance. See `docs/D205_BLACK_LANTERN_ASSET_AND_LIGHT_STAGING.md`.

## D202 — Fixed disaster-recovery bookmark КАРАМБА73

Date: 2026-10-16. The user explicitly requested a **full-project/context backup** and a recovery trigger **КАРАМБА73**. Capture the GitHub-tracked `main` snapshot after adding a short manifest at `docs/checkpoints/KARAMBA73_2026-10-16.md`; keep its backup branch `backups/KARAMBA73-2026-10-16` unchanged. A later user message containing the exact recovery key explicitly instructs the assistant to **restore the saved tree as the current game version**, while preserving newer history via a fresh `backups/pre-KARAMBA73-restore-...` branch and using a new non-force forward Git commit. Do not use `git reset --hard` or force-update `main`. Uncommitted local files and unselected D201 concept WebPs are outside the tracked-project snapshot. Card #38 remains QA-only, Act1 37/45. Full manifest controls the procedure.

## D201 — Native D200 card art approved; arena selection requires separate render

Date: 2026-10-16. In response to the Godot F6 QA request for the exact user-selected THIRD 448×274 `black_lantern_road` card illustration, user replied **«вск ок»**. Record **user-reported native card-art approval**; do not relabel a code-only check as an independently captured Godot run. D201 must design a **separate, actor-free, full-width 1280×720 battle arena** with unobstructed road combat surface, 2–3 actual visual options before importing one. Existing D200 card artwork and five original skeleton enemy design are locked. Card #38 is still QA-only and Act1 live is 37/45.

## D200 — Lock THIRD standalone production illustration, stage only QA card

Date: 2026-10-16. After the D199 approval of the Lantern Road concept and five-role sheet, the user was shown **three NEW scene-first card illustrations**, and selected **the THIRD** («третий арт лучше всего подходит»). This later explicit selection supersedes the earlier FIRST background concept moodboard for final production-card artwork. Exact chosen image: `лунный_марш_скелетного_легиона.png`, generated ID `f1821747-a46a-4e58-9fd9-9fd2b0f0a214`, five original skeleton silhouettes with ~2× tall Guide. D200 converts that chosen composition to **448×274 WebP/Base64** with no new generation, attaches it to existing unified card loader and a dedicated QA-only F6 scene. Keep the five-role concept, dark road, no embedded UI. **The staged card has no playable encounter yet**; `ACT1_CARD_IDS` stays 37 and `CARD_PATHS` remains unchanged. User must still judge the 448×274 native Godot crop before releasing the visual. Details `docs/DECK_EXPANSION_D199_BLACK_LANTERN_ROAD.md`.

## D199 — Approved card #38: Road of Black Lanterns, five original skeletal enemies

Date: 2026-10-16. User explicitly selected the **third gameplay concept** for #38 (**«Дорога чёрных фонарей»**), then the **first moonlit forest-road visual** from 3 images; rejected AI-looking noise, insisted that Act 1 remain skeleton-driven and the encounter contain **more than 3 opponents**. User asked for an imposing **approximately 2×-height lead Lantern Guide**, distinctly designed (not just a scaled-up skeleton). The final five-role character/encounter concept sheet was then explicitly approved with «последняя концепция подходит». Lock the visual direction and five unique skeletal identities **Погасший проводник**, **Носильщик фонаря**, **Страж дороги**, **Масляный служка**, **Стрелок фонарей**. Draft gameplay: two telegraphed moving pools of lantern light grant localized temporary advantage to illuminated enemies; numbers, balance and sprites are still pending. Final concept sheet is a **reference image with text**, not a production card, scene, nor animation atlases. Keep card #38 **concept-only / not live** until separate text-free art, unique atlases, localized Godot implementation, native battle matrix, reward route and random-pool release QA pass. Details and image reference: `docs/DECK_EXPANSION_D199_BLACK_LANTERN_ROAD.md`. Live pool unchanged at **37/45**.

## D198 — Release Black Crossing as Act1 card #37, preserve release QA

Date: 2026-10-16. User confirmed D197 real preflight and battle→reward→table with **«Все ок»**. The user earlier elected to leave D196 as the current wave visual. Enable `black_crossing` as the 37th normal Tier1 combat card in `RunState.ACT1_CARD_IDS`, without changing its user-approved art, enemy roster, wave mechanics or 54-case battle benchmark. Update preexisting diagnostic 36-card guards to expect **37**, preserving their encounter-specific behavior. Add a separate native **full-pool** ordinary Tier1 deal release smoke, not merely the D197 controlled two-card fixture. **Code release is distinct from native release-smoke PASS.** Completion status (2026-10-16): after the D198 full-pool F6 smoke request, user replied **«все ок»**; native QA was user-reported PASS and card #37 is closed. Card #38 is next. D196 waves and core game rules remain unchanged.

## D197 — Freeze D196 visually; verify native reward route before release #37

Date: 2026-10-16. User said **«давай пока оставим этот. продолжай»** after D196 visual work. Keep D196 as provisional accepted rendering for forward progress; do not continue polishing it unless a real regression is seen or user requests. D191's 54/54 combat matrix is confirmed, but the **real Black Crossing victory → Reward UI → Fate Spread/Table** has not yet been explicitly witnessed or reported. Preserve the release gate: create a D197 pre-release scene using production RunState card registration/offer/selection/completion APIs and a button that opens the **real** Battle UI and Reward path. The preflight only establishes technical route readiness; it cannot substitute for a native playthrough. Stay **36/45 QA-only** until the user confirms actual reward→table; then activate #37 and update legacy 36-card smoke tests in GitHub. No gameplay/visual changes during D197.

## D196 — Breakers must travel onto the deck, not merely swell in place

Date: 2026-10-16. User's native D195 screenshot still reads as small stationary water pools although D195 softened the foam. A convincing storm-surge hazard requires **visible seaward→landward movement** across the actual intact wooden planks: warning gradually approaches, impact starts at the warning's exact final waterline, water travels substantially farther, and ebbing foam spreads after the crest falls. D196 only updates local rendering coordinates/shape in `BlackCrossingSurgeController`: visual travel **94px during impact, instead of 37px**, an aligned -91→-62px warning approach and a shallow runoff zone clipped at the safe foreground deck edge. Keep existing hit lane, physics push of 43px left, 30% temporary movement slow, all durations, foot placement bounds, artwork and 36-card live deck unchanged. **Native D196 visual approval and real reward→table check are still required before release #37.**

## D195 — Foam motion must be organic, not repeating triangles

Date: 2026-10-16. User's native D194 screenshot confirms the larger rolling storm wave is **closer to the desired scale** but still has an unmistakable artificial sawtooth row of pale blue triangles across the crest. Remove repeated high-contrast polygonal 'teeth' and use **smooth wave envelope, non-uniform rounded whitewater clusters, uneven swell motion, breakup/receding foam, and a restrained storm-blue palette**. The underlying 3-breaker structure, legal deck/soles alignment and accepted background stay. This is an **encounter-local render-only** change, with no modifications to timing, push, slow, geometry, party balance or approved source art. Await native D195 visual acceptance and real reward→table confirmation before releasing #37.

## D194 — Storm breaker must be a rising, curling mass, not scraps or a box

Date: 2026-10-16. User explicitly rejected D193 Godot F6: barely visible scratches on the pier cannot compete with the background storm; also rejected D192's 1000px-wide floating cyan ribbon. Replace **both** failed approaches with three overlapping, asymmetrically staggered large storm swells that rise, curl, break, and wash shoreward across the intact plank surface. Tall curved water silhouettes, a dark body and recognizable foamy breaking lips are necessary; edges must taper naturally so water never becomes a flat rectangle. Anchor at visible soles (UnitsLayer origin + 36 px), under sprites. Keep warning readable but quieter than the crashing impact. D194 VFX is **drawing-only**, no changes to live combat, card art, accepted backdrop, balance scaling, hit lanes, push/slow, or D191 matrix results. Native F6 visual approval is still a release gate.

## D193 — Surf must meet the pier deck and remain visually fragmented

Date: 2026-10-16. The user's native D192 screenshot **does not approve the effect**. The full-width cyan breaker hovers above the actual floor, obscures the distant coastline and reads as a floating rectangular banner, despite more elaborate line work. **Unit positions in UnitsLayer are body origins, whereas their visible soles touch y+36.** Keep gameplay hit lane and walkable combat bounds unchanged, but render shallow surge wash at the boot-contact depth instead: staggered, nonuniform semi-transparent slate-blue pools with interrupted gray-white crests, curling tongues and restrained spray. Never bring back an all-screen opaque cyan strip. This drawing-only D193 iteration requires a new Godot screenshot/visual approval; it is **not** permission to release #37.

## D192 — Breaking sea wave must read as moving volume, not HUD lines

Date: 2026-10-16. User's **D191 post-floor-fix native functional matrix PASSED 54/54**, but the actual combat screenshot shows the D189 surf was still visually a thin, lifeless line. For the approved stormy Last Pier, a readable ocean breaker requires **a moving shaded mass of water, a curling uneven foam lip, wave-height variation, trailing turbulence and spray**. Implement in the isolated `BlackCrossingSurgeController` drawing code, using procedural polygons and deterministic phase animation (not new/unauthorized art replacements). The telegraph must stay clear, miniatures remain legible and the foot-floor lock stays unchanged. **Gameplay timings/lanes, knockback and slow, art assets, solo/duo/trio balance and 36-card pool remain unchanged.** D192 code in GitHub; **native visual acceptance is still required before card #37 releases**.

## D189 — Replace rectangular surf and lock D188 fighters to the intact pier

Date: 2026-10-16. User screenshot confirms D188 native **54/54 FUNCTIONAL PASS** with 54 victories, 0 entire-party defeats, 85/78/84% solo/duo/trio mean HP and 81 warned/58 active waves/71 pushes/71 slowdown resets. The **real battle screenshot also demonstrates two unacceptable presentation bugs**: orange `draw_rect()` warning is not a sea wave, and sprites stand on the foreground broken beams rather than whole central planks. Functional PASS does not override visual/geometry defects.

**D189 specific fix in source:** introduce shared `BlackCrossingFloor` with UnitsLayer-local legal `Rect2(110,240,1060,128)`, player placement `Rect2(145,250,390,112)` and two tide lanes at y284/330, 25px half width. Feet visibly land on the central intact deck (UnitsLayer y offset 96 + animated sole/rim y offset 36); AI, drag placement, seed-based smoke and wave impulse use the same legal bounds. Replace both debug filled/stroked rectangles with moving, irregular water polygons, foam crests and sprays, with a subtle **advance warning** still visually distinct. Keep previous 3.2s delay, 1.4s warning, 43px left push, 30% temporary slow for 1.6s, both factions, no direct damage. Keep art bytes untouched; no new global mechanics. After this change previous 54/54 is **historical only** and does not validate the D189 coordinate revision; native F6 retest and visual feedback remain necessary. `black_crossing` stays QA-only and Act1 36/45.

## D188 — Storm surge is a neutral, telegraphed encounter-local repositioning hazard

Date: 2026-10-16. Status: **source-integrated in main, untested in native Godot**.

After the user approved the final storm arena and confirmed its F6 preview, implement Black Crossing with one **original Drowned Ferryman + two Drowned**, two formations and original user-approved combat sprites. Wave controller is encounter-local: alternate two visible horizontal bands, wait **3.2s**, warn **1.4s**, push caught fighters **43px left** (bounds-clamped) then slow movement **30% for 1.6s**, rest **4.5s**. Both sides are affected, with no poison/damage/stun. Preserve other enemy mechanics, global party scaling and approved art. `BattleUnit.wave_move_speed_multiplier` defaults to 1 and is reset upon stop. Register `black_crossing` **only** in `CARD_PATHS` to allow a QA-only real Reward→Table route; keep it out of `ACT1_CARD_IDS` (36/45). F6 matrix (54 actual unit combats) and live playtest have been committed but not executed in Godot. Do not claim combat balance or release approval until user checks. See `docs/D188_BLACK_CROSSING_ENCOUNTER.md`.

## D187 — Stormy Last Pier final arena accepted and integrated for isolated preview

Date: 2026-10-16. User explicitly approved the **final** clean "Последний причал" storm artwork, after iterative removals of repetitive left-background stone structures and the right-background wooden frame. The accepted 1672×941 source image is `a_wide_cinematic_highly_detailed_pixel_art_digit.png`; its full composition is exported to 1280×720 WebP and bound to new `arena_id = "black_crossing"` as a unique battle-only backdrop, not a repainted card image. **Do not restore removed ruins, replace with prior drafts or overlay decorative UI.** The normal/crypt fallback atmosphere is not painted over this backdrop. The scripted wave telegraph will be a distinct, restrained effect added only when the new D187/D188 encounter exists. User has *not* yet run native Godot F6 on this integrated background; no battle or deck release approval is implied. Act1 stays 36/45.

## D186 — D183 original animation gallery accepted; original arena next

Date: 2026-10-15. The user confirmed **«все ок»** after being asked to run `res://scenes/dev/black_crossing_animation_preview.tscn` and check the two 25-frame original sprites. Record **user-reported native visual QA acceptance** of Ferryman B and Drowned C animations, not independently produced engine logs. Do not redo sprite art or demand the same F6 unless a concrete regression appears.

For D187, present **three genuinely different 1280×720 combat arena backdrop concepts** *before* committing any bitmap. The previously approved third `black_crossing` card image is not a battle arena and must remain untouched. Arena requirements: level and readable central combat floor for small hero/enemy groups, plausible broken wooden pier over black water, cold steel-blue moonlight, restrained lantern accent, **asymmetric** architecture without repeated towers/castles or clutter, one clean recognizable strip where the wave warning/knockback will be drawn by Godot. The chosen backdrop is environment art **without combat characters, wave UI, card labels or baked HUD**; only on user selection integrate it and then create a separate scoped surge controller. `ACT1_CARD_IDS` remains 36/45 until #37 encounter and reward tests.

## D185 — Black Crossing animation bitmap transfer complete, native QA pending

Date: 2026-10-15. Ferryman B and Drowned C remain the user-approved original characters. Their new actual 576×480 WebP/Base64 assets are now in GitHub and bound to the D183 no-fallback 25-frame loader, with a separate Godot preview gallery. Local decoded structural QA passed (25 distinct/padded frames, five empty), and exact UTF-8 Git blob SHA checks match. Drowned atlas minor disconnected visual fragments were cleaned; Ferryman attack required a sixth distinct source-derived transition (original art only supplied 24 frames). This **does not** constitute native F6 visual approval or battle QA. Preserve existing D151–D153 and keep #37 outside live Act1 36/45 until battle, reward, and deal gates pass.

## D184 — Black Crossing original combat appearances approved, production byte transfer still pending

Date: 2026-10-15. User explicitly approved Ferryman B / Drowned C, then accepted both original generated motion sheets. Existing approved card art remains unchanged. Animation production must use the 96px/25-pose contract with fully visible feet and hooked pole. The Ferryman image actually contains 24 source poses (5 attack); one distinct additional transition pose must be documented, never presented as pre-existing artwork. Local image conversion/cell QA is NOT a committed GitHub bitmap or Godot run. A strict loader and F6 gallery have been added but must fail clearly until actual new `.webp.b64` files are uploaded and remotely verified. D153 and live 36/45 remain unaffected. See `docs/D184_BLACK_CROSSING_ATLASES.md`.

## D183 — D182 selected card art accepted in native Godot

Date: 2026-10-15. Status: **native visual F6 approved; original enemy art pending**.

User supplied a screenshot from `black_crossing_card_preview.tscn` and wrote **«утверждено»**. This confirms the already selected **third** diagonal pier scene at the intended 448×274 display. Preserve this exact image. Do not conflate this with approving original combat sprites; next produce distinct Ferryman and Drowned silhouette options consistent with 96px Misdeal pixel-art units. After user chooses, package authentic 25-pose transparent atlases per role with padded frames before native gallery QA. Original arena, scoped water-wave battle and reward tests still pending. Live pool **36/45**.

## D182 — Black Crossing (#37) art option 3 and encounter direction selected

Date: 2026-10-15. **User chose the encounter and third rendered card illustration. Implementation staged, not live.**

The 37th Act1 candidate is `black_crossing` / `ЧЁРНАЯ ПЕРЕПРАВА` (Tier1): one new drowned skeletal ferryman with long boat pole plus two original drowned corpse enemies. The encounter-only mechanic is a visible timed wave surge across the broken pier lane with wind-up and modest movement push/slow (not poison, revive or puppet strings). Two authored placements, original scene art and independent 1280×720 combat arena are required. The user selected **the third of three actually rendered artwork options**: diagonal pier, master at top right, two drowned low left. Assistant incorrectly returned the first image filename on the next turn; D182 canonically binds to the **third generated variant** `лунная_переправа_мертвецов.png`. Candidate `.tres`, exact approved 448×274 option-3 WebP/base64, strict image loader and isolated F6 preview are now in GitHub; native art QA is pending and card #37 remains unregistered. Keep D143/D167/D168 visual gates and 36-card live pool. See `docs/DECK_EXPANSION_D182_BLACK_CROSSING.md`.

## D181 — D153 release smoke passed in native Godot

Date: 2026-10-15. **Confirmed by user's Godot screenshot; no further code changes needed for this gate.**

The D180 `threadbare_theatre_release_smoke.tscn` shows **`D153 / ACT 1 RELEASE — PASS`** with 36 distinct registered cards, D153 in a controlled Tier1 offer, its choice routing to the correct encounter, Fate Spread completion record and sealed boss XIII alone after 12 resolutions. D153 is released as #36/45. This deterministic fixture is not a measurement of random offer frequency nor a fresh battle simulation; D178 separately provided a 54/54 functional combat PASS. The next card (#37) has **not** been designed/approved yet. Continue to honor D143/D167/D168, showing the user gameplay concepts first and three genuinely distinct rendered image options before approving card art.

## D180 — Release Threadbare Theatre as Act 1 card 36/45
Date: 2026-10-15. **Source released; native release smoke subsequently passed (D181).**

After the user accepted the D176/D177 revised D153 encounter in principle (`пока все ок`) and asked to continue development, D153 becomes the 36th live nonboss Act1 card. Add only `threadbare_theatre` to `ACT1_CARD_IDS`; its `CARD_PATHS`, original scene art, genuinely new skeletal enemies, arena and local 32%/285px tether mechanic were already complete. Preserve existing D176 stats, the 12 + XIII run structure, approved DS2 visuals and all other encounters. Remove obsolete 35-card QA guards; introduce an F6 release smoke through the actual `RunState.get_offer_cards` / `choose_card` / `complete_active_card` path.

The native 54/54 combat matrix PASS remains valid for unchanged mechanics; it is **not** proof that the newly live card has completed post-release normal-deal QA. Never invent a Godot PASS until user checks the new `threadbare_theatre_release_smoke.tscn`.

## Foundation

- **D001–D006:** Name Misdeal; Godot 4.7.x with GDScript; card-driven cursed tabletop + compact tactical autobattler; evil wizard as host; playable vertical slice first; GitHub is technical source of truth.
- **Fate Spread:** exactly 12 resolved cards (I–XII) and a sealed XIII boss. A run can reach the boss with solo/duo/trio; current compensation parameters reside in `scripts/core/run_state.gd` (superseding old numeric balancing discussions).
- **Data/architecture:** scene/resource-driven `.gd/.tscn/.tres`; avoid speculative over-engineering and changes to unrelated encounter behavior.

## Content and visual rules

- **D143:** any added card involving combat requires genuinely new original opponents, their art and identity/mechanic; reuse of old skeletons renamed or merely recolored is not enough.
- **D167:** card illustration depicts a believable scene inside Misdeal's world, not detached unit cutouts against a blurred background.
- **D168:** show 2–3 meaningful actually rendered **art variants** (prefer 3) *before* choosing a new/replacement card illustration. Integrate only the user-approved exact image. No fake/noisy repeating AI architectural detail; Godot UI/text stays outside the bitmap.
- **D169/D172/D173:** D153 specifically uses **skeletal** marionettes, a crowned skeletal puppeteer and the user-approved crimson/moonlit ruined puppet theatre. Accepted combat sprites and arena are not to be redesigned casually. `ThreadTether` is encounter-local: 32% minion mitigation within 285px, breaks on distance or master death; no changes to global enemy damage handling.

## Current D153 gating decisions

- **D174/D175:** scripted matrix alone is functional QA, not a balance/fun or complete navigation certificate. The real D153 Reward→Table route was user-confirmed prior to D176 tuning.
- **D176:** only D153 `UnitData` received targeted stronger stats. Puppeteer 142 HP / 7.5 damage / 1.65s attack, Marionette 88 HP / 10.5 damage / 1.22s attack.
- **D177:** resource-format regression diagnosed and loadable `.tres` restored; matrix now reports exact missing resources.
- **D178:** **post-tune** native matrix 54/54 functional PASS; surviving HP mean 74/67/74%, worst 39/15/37%. No blind global buffs and no automatic D153 card #36 release from a matrix result.
- **D179 (documentation hygiene, 2026-10-15):** keep working docs concise with a single canonical handoff, archive snapshots of full prior files, avoid repeatedly prepending entire session reports. Do not delete historical decisions, approved art or potentially referenced runtime files as part of documentation cleanup.

**Release state:** 36/45 in main; D180 native release-routing smoke PASS, normal randomized-run frequency untested. See `docs/HANDOFF.md`.
