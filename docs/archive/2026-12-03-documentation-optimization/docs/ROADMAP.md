## Relic Build Audit 1.1 · follow-up

- [x] 45 actual Battle fixture cases, six Oath economy comparisons, three rest comparisons; identified distinct builds and merchant key break-even problem.
- [x] Expire key for normal card IX acquisition; preserve VIII stock, saved/owned relics and existing price/effect contract; 450/450 full and 30/30 focused GUT.
- [ ] Player review of completed reward UX and actual route build diversity; discuss key sale (found-only vs priced collectible) before changing merchant rules. No global buffs or rarity until evidence.

## Relic Reward UX

- [x] Приняты арт C и расширение каталога 13→25; улучшение выдачи и предпросмотра без изменения баланса.
- [x] Реальный предпросмотр статов/условий и релевантных связок/компромиссов; выдача с крупным артом, single-shot Продолжить и честным сохранением; F6 fixtures.
- [x] Первый matched audit: 48/48 боёв, 42 кандидата, без изменения значений; [данные](../../../qa/relic_build_2026-12-03/README.md).
- [ ] Ручная проверка обоих сценариев, удобства чтения, темпа анимации, малых разрешений; человеческий плейтест, вариативность построений, Чаша пепла в kill-rich Mage build.

## Relic System 2.0

- [x] C approved; redraw all 13 canonical relics at higher detail, shared art catalog and source provenance.
- [x] Import, full GUT 434/434, targeted 33/33, alpha QA sheet.
- [ ] Native visual/user acceptance in F6, CI (display unavailable locally).
- [x] Implement 12 distinct relics (13→25); preserve original effects/IDs and acquisition constraints. 6 class-specific + 6 universal, C art.
- [x] Relic archive 13+12, stable save, merchant/rest, combat effects, Act II handoff, F6 full collection fixture.
- [ ] Native visual acceptance and playtest of new values. No rarity system or dedicated new Act II relic drops until separately discussed.

## Hero Development Art V2 · A

- [x] Согласовать канонические герои, боевой приём и нейтральный фон I/II (A).
- [x] 9 уникальных art IDs, сохранить 3 выбранных A и дорисовать 6, подключить в общий каталог с безопасным fallback.
- [x] 34/34 targeted GUT, D315/D379/D380, provenance / DEV inventory, native verification.
- [ ] F6 визуальная приёмка всех девяти в реальной игре, новые CI. Корректировать только конкретные замечания.

## Physical Cards C · rollout 1.7

- [x] Игрок принял 1.6 и разрешил общий rollout.
- [x] Унифицировать projective lift, независимые тень/lean, контакт и reset для всех открытых карт I/II; отдельные компактные профили, безопасный selector и read-only Fate/reader.
- [x] Целевые проверки 42/42, D274/D289/D315/D316, II choices 1859/1859, II Fate 57/57; native GL evidence.
- [ ] Ручная F5/F6 оценка общего движения, звукового микса и клавиатуры; новый CI и точечные поправки только по конкретной обратной связи.

## Physical Cards C · Table lift pilot 1.6

- [x] 1.5 material depth принят игроком; targeted native CI green.
- [x] Пилот глубины на основном столе: проекция обеих осей, 24 px подъём, отдельная тень, контакт, тихие lift/lay, неизменный native Button и rest material.
- [x] 47/47 GUT, D274/D289/D315/D316, II 1859/1859. Расширить native matrix на три состояния.
- [x] Native GL 4/4, устранить clip_text clipping при проекции и Hold overlap; [кадры](../../../qa/physical_cards_c16/README.md).
- [x] Игрок принял 1.6 и разрешил внедрение на все карты (см. 1.7).

## Physical Cards C · material depth 1.5

- [x] Проверить фактические native кадры 1.4; сохранить утверждённый рисунок, сделать видимый срез по alpha-контуру и синхронизировать его с тенью/контактом без второй рамки.
- [x] 47/47 card GUT, D274/D289/D315/D316, II choices 1859/1859; реальный Table hover/press и скрытые лица защищены проверками.
- [ ] Новый native CI и F5/F6 визуальная оценка кромки, света, ощущения материала. Корректировать по конкретным замечаниям, затем demo-readiness.

## Physical Cards C · user bronze face 1.4

- [x] Поставить именно присланную игроком основу на shared open cards I/II; архив точных RGBA пикселей, C2 rollback, исходные закрытые/unknown backs и motion 1.3.
- [x] 46/46 card GUT, D274/D289/D315/D316, II choices 1859/1859; license DEV inventory 652/652, 0 ошибок.
- [ ] Новый GitHub Actions, native F5/F6 visual acceptance; устранить реальные дефекты перед демонстрацией (включая отдельно legacy Travel Batch03 capture gate), без дальнейшего редизайна карт без причины.

## Physical Cards C · contact polish 1.3

- [x] Сохранить текущий C2 без новых форм/иллюстраций; развести lean и подъём на общем helper и столе, плавная тень покой/подъём/контакт.
- [x] 46/46 card GUT, D274/D285/D289/D315/D316, II choices 1859/1859. Предыдущий CI GUT 427/427; исправить обнаруженный legacy smoke Codex.
- [ ] Новый GitHub Actions, F5/F6 ручной просмотр динамики и звук. Затем demo-readiness / конкретные дефекты; не менять материал карт без обратной связи.

## Physical Cards C · stabilization 1.2.1

- [x] Исправить конфликт слоёв карточек выбора героя и перебивание press движением курсора.
- [x] Актуализировать D274/D289 и GUT к C2/Result V2/Codex; проверить настоящий совет Warden, оставить покрытие всех 25 встреч Living Arenas с корректным разграничением I/II.
- [x] Полный checkout Godot 4.7.2: 45/45 card GUT; D274/D289/D315/D316, 22 planner, II 1859/1859; полный GUT 424/427, три оставшиеся старые ошибки исправлены и соответствующие группы отдельно зелёные.
- [ ] Итоговый полный GitHub Actions и native visual/audio review. C2 material provisional, no new art. Не менять внешний вид отдельных карт до оценки общего.

## Physical Cards 1.1 (player feedback before demo)

## Physical Cards C · tactile pass 1.2

- [x] Продолжить общий C physical-card direction: видимый правый/нижний слой картона, согласованная тень и единая система подъёма/наклона/сжатия.
- [x] Объединить motion событийных карт с общим helper; Table сохраняет собственную сдачу/расклад и получает pointer tilt + press feedback.
- [x] Добавить GUT-регрессии стабильного hitbox и D289 native smoke для стола.
- [ ] Проверить Godot 4.7.2 Actions и реальные скриншоты карточных экранов.
- [ ] Игроку проверить F5/F6: край/толщину, наклон, читаемость и ощущение выбора. C2 материал пока временный; после просмотра корректировать только общий face, не рисовать карты по одной.


- [x] Пилот C2 «Таро» в «Кошеле мертвеца».
- [x] По разрешению игрока — временный C2 rollout на общий слой лицевых игровых карт, события I/II, раздачу, чтение, открытый Расклад, героя, развитие, награды/реликвии, Ставку смерти, привал. Раздельные live цена/последствия, безопасные числовые цвета и эффект карты. Не менять утверждённые арты, скрытое состояние, правила или экономику.
- [ ] C2 не финальный: пользователь не вполне доволен материалом. После цельного F5/F6 просмотра определить точечную следующую арт-итерацию общего материала. Торговый шкаф, Архив и достижения сохраняют самостоятельные поверхности.
- [ ] Native UI/audio и human demo playtest; release licensing gate до распространения.

## Combat Gameplay Audit 1.0 / Counterplay 1.1

- [x] 75 реальных изолированных боёв на a435e37 с контрольными составами, планами и обеими формациями Оссуария; повтор полного scripted Ranger I→II (126/126).
- [x] Last Bell: 186/186 реальных боёв, исходы/атаки/лечение/смерти, все протагонисты и обе формации. Реализована минимальная подсказка в принятом UI; правила и баланс сохранены. [Контрмера](../../../qa/combat_counterplay_2026-12-02/README.md).
- [x] Recruitment Incentive 1.0: 165 контрольных боёв, 9 checkpoint-сборок, два кандидата; A (+50/+45% дуо, +20/+20% трио), соло и enemy pressure неизменны. [Доказательства](../../../qa/recruitment_incentive_2026-12-02/README.md).
- [x] Act II Tactical Pressure 1.0: 3 локальные встречи (scc/smc/scb, гарнизон только две поздние), 60 matched fights, 4 реальные кампании I→II. Гарт, глобальные характеристики и лечение неизменны. [Доказательства](../../../qa/act2_pressure_2026-12-02/README.md).
- [x] Bone Warden Counterplay 1.0: 64 валидных isolated cases, 9 фактических I routes/replays; rage ×1.25, дуо с рыцарем по роли, контекстная подсказка. Knight default и Mage staged прошли XIII без Last Deal; Mage default всё ещё проигрывает. [Доказательства](../../../qa/warden_balance_2026-12-02/README.md).
- [ ] Проверить человеческое восприятие контрмер и трёх боёв II, ценность спутников; не расширять сложность/контент без конкретного сигнала плейтеста.
- [ ] Ручной плейтест, полная нативная приёмка UI/звук перед демонстрацией.

[Измерения и ограничения](../../../qa/combat_gameplay_audit_2026-12-02/README.md).

## Боевой план · Command Ribbon A

- [x] Единая нативная стилистика нижней панели и редактора для I/II, без изменений механики.
- [ ] Нативная приёмка F6 обоих актов, в том числе светлая арена и между волнами; оценка соответствия выбранному A.

## QA Hub 2.0

- [x] Единый каталог I/II/Общее/Архив, поиск и прямые тестовые маршруты, точный выбор исхода Travel, соседний сценарий и повтор, сохранение выбора.
- [x] Изоляция сохранения, памяти и архива, production fixture v3→v4, тесты прямых маршрутов.
- [ ] Нативная визуальная/звуковая ручная приёмка I/II в F6 и реального F5 Continue.

## Акты I и II · единый интерфейс

- [x] Общая сцена стола, HUD, размеры/позиции карт, меню отряда/архива/памяти и расклад; реальные данные каждого акта.
- [x] Общие материалы и компоновка событий, travel, подготовки и итогов; регрессии кампании и сохранений headless.
- [ ] Нативная визуальная и звуковая приёмка F5 и Continue; только точечные воспроизведённые дефекты.

## Акт II · карточки выбора 1.0

Пакет 6: 24/24 событий, 63/63 карточек в кампании и F6. [Реестр, иллюстрации и проверки](../../../ACT2_EVENT_CHOICE_CARDS_PROGRESS.md).

## Акт II · Cinematic Travel II

- [x] Предварительная общая визуальная приёмка игроком: «пока более менее ок»; оставшиеся точечные замечания — по фактическому отзыву. Индивидуальный visual PASS всех 63 исходов не подтверждён; не блокирует подготовку следующего этапа.

- [x] Первый пакет №1/7/9: три чистые локации, оригинальные NPC/props, шесть исходов, реальный состав; отдельный F6 и адаптер полной тестовой колоды.
- [x] Исправить направление и перекрытие действия по отзыву игрока; проверить силуэты и 42 сочетания.
- [ ] Повторная нативная визуальная приёмка первого пакета: направление, свободная зона действия, масштабы, точки контакта, смены поз и предметов.
- [x] Раскадровка №10/11/14: 9 реальных исходов, 27 плановых кадров; отдельный camera-only F6, без изменения колоды.
- [x] Технический кандидат: manifest и треки 9 исходов, отдельный F6 с блокировкой при отсутствии слоёв; smoke написан, не запущен.
- [x] Создать и зарегистрировать чистые plate/NPC/props, калибровка всех девяти исходов; headless 7588/7588 (63 сочетания), проверка статических композиций.
- [x] Подключить точные фильмы №10/11/14 к полной F6-колоде по команде продолжать; 434/434 целевых и 3157/3157 полного маршрута.
- [ ] Нативная визуальная приёмка №10/11/14 через motion F6 и полную колоду.
- [x] Независимый лесной Travel-пакет №16/20/21, семь реальных исходов по точным принятым лицам (8206/8206, регрессия Batch 2 7588/7588).
- [x] Подключить семь лесных исходов в полную F6-колоду (349/349, Batch 2 434/434, полный маршрут 3157/3157).
- [ ] Нативная визуальная проверка лесных сцен в полной колоде.
- [x] Независимый пакет №23/25/26: восемь исходов по точным утверждённым лицам, реальные gates железа/shieldbond (12350/12350).
- [x] По нативному отзыву игрока исправить карликовый масштаб Batch 4 с привязкой к столу, колесу и прилавку, глубиной и передним планом; 16597/16597.
- [x] Подключить исправленные восемь торговых исходов в полную F6 по команде игрока (504/504, 3157/3157 полного маршрута).
- [ ] Повторная нативная F6-приёмка исправленных торговых сцен.
- [x] Отдельный F6 кандидата №27/28/32: девять настоящих исходов, реальные outcome ID, динамическая цена ведомости, предметы окружения как эталоны масштаба. 18617/18617, 63 сочетания и 7 witness cases.
- [x] Подключить девять речных исходов в полную F6 (765/765, фактический свидетель #6, колесо #1, legacy RED_TRAVEL fallback; полный маршрут **3157/3157**, XIII — прежние 20.125 HP следопыта).
- [ ] Нативная визуальная оценка №27/28/32.
- [x] Отдельный F6 №34/36/37: девять действительных исходов, измеримый масштаб, глубина раненых/семей, настоящие prerequisites (18466/18466).
- [x] Подключить точные девять исходов №34/36/37 в полную F6 (804/804; #1 guide, #23 list, контролируемый #29 recovered/lost, gold gates; полный маршрут 3157/3157).
- [ ] Нативная визуальная приёмка Batch 6.
- [x] Самостоятельный F6 №40/41/42/45: четыре оригинальных plate, 10 исходов, реальные tools #25, масштаб, посадка, living отдых, stay. 17485/17485, 70 сочетаний.
- [x] Подключить точные десять исходов Batch 7 в полную F6 (843/843; реальные #25 tools и #9 iron → #25 supplies; 3157/3157 полного маршрута).
- [ ] Нативная визуальная приёмка Batch 7.
- [x] Последний ранний пакет №5/6: пять действительных исходов, независимый F6 с калибровкой, exact Gart pose/witness/debt (8317/8317).
- [x] Подключить точные пять исходов Batch 8 в полную F6 (466/466; реальные связи №5→32, №6→27, долг и capped HP; 3157/3157 полного маршрута). Техническая интеграция 24/24 локаций / 63/63 исходов завершена.
- [ ] Нативная визуальная приёмка Batch 8 и контрольная оценка всего Travel II по [единому маршруту Travel I/II](../../../qa/TRAVEL_I_II_NATIVE_REVIEW.md). Арт не менять без замечаний; campaign integration ведётся отдельно.

## Кампания I → II

- [x] Проверить актуальную границу: read-only handoff победного checkpoint и комикс готовы; изолированная II F6 ещё использует reset_run и 40 gold; schema 3 — Act I.
- [x] Игрок одобрил точный перенос фактического отряда, HP, золота, реликвий, улучшений и решений без heal. Сформирован изолированный контракт F6 (run-wide penalty/used flags/next-battle orders и UID сохранены, локальные поля I отдельно).
- [x] Изолированный F6 переход из реального победного checkpoint в II без записи настоящего сейва; 709/709, 7 составов, 193/193 gateway, 3157/3157 обычного маршрута. [Запуск и QA](../../../qa/act2_gateway_handoff/CAMPAIGN_ENTRY.md).
- [ ] Нативный F6 review перехода и контроль унаследованного маршрута; правила Last Deal/клятв на содержании II, когда включается production.
- [x] Версионированный save/resume кампании, атомарная граница, legacy I reader и настоящий RunEnd/Continue → II; 351/351 + 12/12 GUT save. [QA](../../../qa/act2_gateway_handoff/CAMPAIGN_SAVE_V4.md).
- [x] Полный автоматизированный унаследованный маршрут I→II в production-сценах: сохранение реальной победы I, Continue, II и Гарт, 126/126. [QA](../../../qa/act2_gateway_handoff/CAMPAIGN_SAVE_V4.md).
- [ ] Нативный F5: визуал и звук перехода, одного события и боя II, выход и Continue; точечный Jack Travel/архивный UI polish по наблюдениям.

## Акт II · арены — визуальный пилот

- [x] Подготовить самостоятельные F6-арены 3/4/8 по утверждённым лицам.
- [x] Нативно принять 3/4/8; подключить в полную колоду без изменений правил.
- [x] Подготовить пилот №12/13/15, мельничные арены.
- [x] Перерисовать №12/13/15 под реальные пропорции бойцов и нативную линию стоп.
- [x] Принять исправленные №12/13/15 через F6 и подключить к полной колоде.
- [x] Подготовить лесной пилот №17/18/19 с проверенным масштабом.
- [x] Принять №17/18/19 и подключить к полной колоде.
- [x] Подготовить №22/24/31 (известняк, каменоломня, обоз).
- [x] Принять №22/24/31 и подключить к полной колоде.
- [x] Подготовить отдельный пилот №33/35/38, ярмарочные арены.
- [x] Принять №33/35/38 и подключить к полной колоде.
- [x] Подготовить отдельный пилот №39/43/44, финальные обычные городские арены.
- [x] Принять №39/43/44 и подключить точные профили к полной колоде.
- [x] Подготовить отдельный пилот арены XIII (Гарт) с обеими исходными ветками резерва.
- [x] Подключить точный профиль XIII после команды продолжать (22/22).
- [x] Подготовить полный боевой образ и оружие Гарта: 25 кадров, изолированный F6 и обе ветки XIII.
- [x] Подключить полный боевой образ Гарта в штатную колоду и усилить XIII по отзыву игрока.
- [ ] Приёмка скорректированной сложности XIII в нативном F6.
- [x] Подготовить две полные живые роли: дозорного (№17/39), полевого лекаря (№24), отдельный F6.
- [x] Подключить точные ресурсы дозорного/лекаря в штатную F6-колоду (№17/39/24).
- [ ] Отдельная нативная оценка визуала и сложности этих ролей игроком.
- [x] Четыре новые живые роли (ловчий/рубака/поджигатель/знаменосец), 100 кадров и четыре изолированных F6 боя.
- [x] Перенос четырёх точных новых ролей в полную F6-колоду после команды продолжать.
- [ ] Нативный плейтест второй партии и окончательная настройка сложности по отзыву.
- [x] Расширить живой состав до 11 боевых типов (копейщик и головорез), разнообразить 7 дополнительных боёв (14/21).
- [ ] Нативная приёмка новых составов и ролей (F6 enemy diversity), баланс по плейтесту.
- [x] Travel II: инвентаризация и техническое подключение всех восьми пакетов сцен (24/63) в изолированной F6; нативная приёмка остаётся открытой, см. раздел выше.

## Акт II · «Золотая жатва», карты 12–15

- [x] Подготовить пары A/B для последних четырёх карт этого отрезка.
- [x] Подключить утверждённые 12B / 13A / 14B / 15B.
- [x] Принять у пользователя оформление 15 карт I–IV.

[Пакет A/B](../../../qa/act2_southern_road_deck/golden_harvest_batch_4/README.md).

## Акт II · «Золотая жатва», третий набор

- [x] Подготовить пары A/B для карт 9, 10 и 11.
- [x] Привязать B/B/B к раздаче, чтению и экрану действия.

[Пакет A/B](../../../qa/act2_southern_road_deck/golden_harvest_batch_3/README.md).

## Акт II · «Золотая жатва», второй набор

- [x] Показать иллюстрацию карты и на экране действия.
- [x] Подготовить пары A/B для карт 5, 7 и 8.
- [x] Подключить утверждённые B/B/B из нижних половин листов.

[Второй набор](../../../qa/act2_southern_road_deck/golden_harvest_batch_2/README.md).

## Акт II · первая визуальная доводка

- [x] Оформить стол раздачи, показать ход I–XIII и подключить штатный просмотр полного текста.
- [x] Подготовить варианты A/B для «Колей на юг», «Мешка под брезентом» и «Сломанного указателя».
- [x] Привязать утверждённые иллюстрации A/B/A.
- [x] Принять оформление лиц I–IV в рамках общего пакета «Золотой жатвы».

[Пакет иллюстраций](../../../qa/act2_southern_road_deck/first_cards/README.md).

## Акт II · полная колода перед визуальной доводкой

- [x] Сделать все 45 карт играбельными в пробном забеге с раздачей двух карт, 12 позициями и отдельной XIII.
- [ ] Пройти маршрут вручную, проверить сложность и отдельные боевые постановки.
- [ ] Визуально доработать карты, бои и Travel. После отдельной приёмки решить подключение к кампании и сохранениям.

[Рабочий маршрут](../../../qa/act2_southern_road_deck/README.md).

## Акт II · Red Sails 1.0

- [x] Связать четыре речные карты с Golden Harvest в отдельной сцене F6.
- [x] Утвердить 27A / 28B / 29B / 30A.
- [ ] Проверить обе F6-сцены в нативном окне.
- [x] Назначить точные выбранные иллюстрации в отрезке Red Sails и полном пробном забеге.
- [x] Подключить утверждённые лица 16A / 17B / 18A / 19B в полной колоде.
- [x] Подключить утверждённые лица 20A / 21B / 22A / 23B в полной колоде.
- [x] Подключить утверждённые лица 24B / 25B / 26A; все 15/15 лиц V–VIII приняты.
- [x] Подключить утверждённые лица 31A / 32A / 33B / 34B в полной колоде.
- [x] Подключить утверждённые лица 35A / 36B / 37A / 38B в полной колоде.
- [x] Подготовить варианты A/B для 39–42.
- [x] Подключить утверждённые лица 39A / 40B / 41B / 42B в полной колоде.
- [x] Подготовить заключительные варианты A/B для 43–45 и XIII.
- [x] Утвердить и подключить 43A / 44B / 45B / XIIIB. Все 45/45 обычных лиц и XIII приняты.
- [ ] Арены: source-first пилот 3, 4, 8; затем остальные 16 из 19 временных боёв (18 обычных + XIII), нативные 2, 29, 30 сохранить.
- [ ] После арен сверить крепление полотнища, линии рынка и постановку ног в Travel.
- [ ] Обсудить новые роли живых противников и выбрать 1–2 для проверки в автобое.

[Пакет вариантов и маршрут](../../../qa/act2_red_sails/README.md).

## Акт II «Южная дорога»

- [x] Согласовать маршрут, направление истории Гарта, визуальный концепт и переход между актами.
- [x] Подготовить source-first QA-раскадровку перехода (5 кадров, 3 тестовых исхода, F6).
- [x] Подготовить три визуальных направления окружения стола — [лист](../../../act2_southern_road/TABLE_VARIANTS.md).
- [x] Выбрать направление: пейзаж 1 + бордовый верх 3; подготовить объединённый полноэкранный эскиз.
- [x] Игрок подтвердил последний гибрид, staged source-first F6 стол с отдельными слоями, QA 61/61.
- [x] Игрок принял приглушённый цвет стола; staged локальное окно Расклада II с настоящим overlay, QA 171/171.
- [x] Полноэкранный source-first комикс: 5 кадров, 22 с, четыре QA-исхода, два новых кадра и принятый стол, 206/206 isolated. [Gateway 1.5](../../../qa/act2_gateway_comic/README.md).
- [x] Gateway 1.6: read-only победный checkpoint I → реальный комикс/стол (193/193 + 206/206). [QA](../../../qa/act2_gateway_handoff/README.md).
- [ ] Native F6 приёмка комикса и Расклада; согласовать active Act II checkpoint/resume, карту/предложения и перенос одноразовых ресурсов с рабочим срезом, затем одобренный live transition.
- [x] Golden Harvest 1.0: первый F6 бой «Два мундира» (новая арена + два полных живых атласа, native Battle и 2 формирования). [QA](../../../qa/act2_golden_harvest/README.md).
- [x] Игрок принял бой 1.0, арену и противников; три D168 варианта иллюстрации «Два мундира» показаны.
- [x] «Хлеб с короной»: F6 событие Гарта, две взаимоисключающие ветки и настоящие HP/золото/свидетель, QA 69/69.
- [x] D168: игрок выбрал точный вариант 3 «Два мундира», интегрирован в существующий каталог и F6 карту; 184/184.
- [x] Golden Harvest 1.3: связанный F6 стол → Два мундира → Гарт → итоги; реальные HP/золото и две ветки, без live прогресса.
- [ ] Native приёмка связанного отрезка, последующая речная связь.
- [ ] Собрать сквозной пример поля, переправы, ярмарки и двух фаз XIII.
- [ ] Разложить пул по трём отрезкам, проработать связи боёв, Travel и карты восстановления и уточнить правила перехода между актами.

[Дизайн и порядок работ](../../../ACT2_SOUTHERN_ROAD.md#7-как-продолжить-работу-из-нового-чата).

## Living Arenas V5 · next motion pass

- [x] Stage three representative source-preserving animation profiles with same-scene A/B toggle.
- [ ] Player review in native F6, then opt-in only accepted profiles.
- [ ] Extend physical movement selectively to remaining arenas after the pilot is accepted.

## Commercial distribution readiness · License Compliance 1.0

- [x] Project-wide policy, historical evidence index, notice file, local preflight and seven isolated fixture tests.
- [ ] Complete legacy assets/code/font/dependency/reference/AI rights audit; resolve or replace unresolved material only with review.
- [ ] Review actual export file inventory, include required Godot/third-party license bundle, run strict preflight. This is a publication gate, not a blocker for F5/F6 development.

## Travel actor source-detail rollout

- [x] Shared HD detail for Knight/Ranger/Mage/Jack across 24 V4 renderers and all existing V5 movies; 98 cels, unchanged logical geometry and gameplay. All 24 locations and targeted cinematic QA PASS.
- [ ] Native integrated F5 check of actor detail and consistent Jack (all Travel, not Battle); all V5 rescue previews accepted and live.

## Cinematic Travel V5 — approved forge, incremental rollout

- [x] Player authorized Curse Forge pilot using coherent human-scale characters and scene props.
- [x] Separate QA preview with six smith poses, actual hero atlases, shared projection, authored choreography and four outcomes; 19 contexts headless PASS.
- [x] Restore painted source detail for the smith only, preserving original staging and the existing hero sprites; 19 contexts / 4,471 checks PASS.
- [x] Player approved the HD forge pilot on 2026-11-27.
- [x] Initial production router selected approved forge only; 19 contexts / 229 checks + 2 fallback checks PASS.
- [ ] Verify integrated F5 Event→Travel→Table and skip in normal play.
- [x] Stage Candle Seller, Blood Ledger and Gravedigger Shop in separate F6 review; 66 contexts PASS. [QA](../../../qa/travel_merchant_v5/README.md).
- [x] Player accepted proportions/routes; repaint all 17 props after visual feedback, no hands/old surface fragments; 66 contexts PASS.
- [x] Player approved polished merchant props on 2026-11-27; production routing enabled for three resolved IDs, using committed outcomes, V4 fallback. 69 contexts / 1,596 checks + 9 fallback checks, Forge regression 19 / 229 + 2 fallback checks PASS.
- [ ] Native integrated F5 playback review for the three merchant cards.
- [x] Stage Bridge, Well, Purse in F6: route-relative scale, rescue and action insert, 109 contexts / 9,525 checks PASS. [QA](../../../qa/travel_road_v5/README.md).
- [x] Player accepted the Road and Danger batch on 2026-11-27; enabled the three IDs in production with V4 fallback; 112 contexts / 2,077 checks + 9 fallback checks PASS; previous Forge and Merchant regression PASS.
- [ ] Native integrated F5 playback for Bridge, Well and Purse.
- [x] Stage Black Altar, Chained Prisoner and Jack in isolated F6: 128 contexts / 15,723 checks PASS. [QA](../../../qa/travel_rescue_v5/README.md).
- [x] Replace rejected defeat-frame crouches/recovery with original living cels; correct Jack standing-scale projection. 128 contexts / 20,861 checks PASS.
- [ ] Player visual acceptance of revised ritual/prisoner/companion preview; only then enable the three exact resolved IDs with V4 fallback.
- [x] Stage Last Camp, Ash Rest and Borrowed Boots in isolated F6: 122 contexts / 18,418 checks PASS. [QA](../../../qa/travel_camp_v5/README.md).
- [x] Player accepted Last Camp and Ash Rest; production opt-in with V4 fallback, 58 contexts / 1,284 checks + six fallback checks PASS.
- [x] Correct Borrowed Boots perspective and excessive magnification reported in native screenshot; 122 contexts / 19,138 checks PASS.
- [x] Add four source-registered, original-detail cobbler work cels and action-specific timeline; 122 contexts / 19,975 checks, 12 missing-cel fallback checks PASS.
- [x] Replace rejected giant foreground composition with human-scale wide worksite, source-registered animation and calibrated gate/road paths; 122 contexts / 20,151 checks PASS.
- [x] Player approved human-scale animated Borrowed Boots on 2026-11-28; opted into production with committed outcome and V4 fallback. 91 contexts / 2,107 checks, 9 missing-plate and 9 missing-profile checks PASS.
- [ ] Native integrated F5 playback review for Last Camp, Ash Rest and Borrowed Boots.
- [x] Stage Debtor Bones, Wizard Tithe and Broken Crown (12 outcomes) with human-scale wide compositions and separate original-art transaction inserts; 132 contexts / 26,531 checks PASS. [QA](../../../qa/travel_relic_v5/README.md).
- [x] Supersede rejected relic inserts with integrated continuous compositions, standing hero/NPC gestures, independent animated local props, light and sound; 132 contexts / 26,215 checks PASS. [Polish QA](../../../qa/travel_relic_v5/polish.md).
- [x] Player accepted corrected relic transactions; production opt-in for three IDs with V4 fallback, 39 contexts / 1,020 checks + 9 fallback checks PASS.
- [x] Stage Bone Tax, Moon Seal and Echo Crypt as continuous scene-first V5 movies (17 outcomes); 51 contexts / 3,967 checks PASS. [QA](../../../qa/travel_ritual_v5/README.md).
- [x] Player approved ritual/crypt batch; production opt-in for three IDs with V4 fallback; 54 contexts / 1,410 checks + 9 fallback, relic regression 39 / 1,020 PASS.
- [ ] Native integrated F5 playback review for Bone Tax, Moon Seal and Echo Crypt; prior rescue batch remains staged.
- [x] Stage remaining five scene-first V5 movies (27 outcomes); 79 contexts / 6,825 checks PASS. [QA](../../../qa/travel_final_v5/README.md).
- [x] Replace rejected generated final-five plates with original art, exact state layers and close watchman; 79 / 6,539 PASS. [QA](../../../qa/travel_final_v5/source_revision.md).
- [x] Reframe close-source revision into cleaned continuous V5 staging with registered original NPC/outcome pixels; 79 / 6,530 PASS. [QA](../../../qa/travel_final_v5/polish_revision.md).
- [x] Player approved the final five after the granary grain/hinged-door polish; production opt-in with V4 fallback. 84 contexts / 2,196 checks, 24 fallback checks, ritual regression 54 / 1,410 PASS. [QA](../../../qa/travel_final_v5/live.md).
- [ ] Native integrated F5 visual/audio playback review for the approved final five.
- [x] Finish the final three staged rescue movies using source ironwork hinge animation, joined Mage exit and preserved adult Jack; 128 contexts / 21,189 checks PASS. [QA](../../../qa/travel_rescue_v5/polish.md).
- [x] Correct the rejected Black Altar Mage with canonical same-character recovery cels and grounded descent; 128 contexts / 21,419 checks PASS. [QA](../../../qa/travel_rescue_v5/altar_recovery.md).
- [x] Player accepted Black Altar, Chained Prisoner and Jack; 24/24 Travel V5 production live, 86 / 1,331 checks + 15 fallback checks PASS.
- [x] Stage the canonical Mage climbing out of Whispering Well; 109 / 9,721 checks PASS. [QA](../../../qa/travel_road_v5/well_mage.md).
- [x] Black Altar identity follow-up accepted; stage the same Well Mage for leave_lost with physical stone-rim occlusion, 109 / 9,846 checks PASS.
- [x] Player accepted revised Well Mage; enable all three trapped-Mage outcomes in production, 112 / 2,207 checks + 9 missing-atlas fallback checks PASS. Exact 24/24 approved V5 locations live.
- [ ] Native integrated F5 control run through I-XII and boss XIII (see Act 1 gameplay audit below).

## Travel Staging V4

- [x] Player accepted full Travel V3 and requested unit route/scale polish.
- [x] Review all 24 scenes, calibrate perspective per location, preserve actual walk packs, outcomes and recruitment.
- [x] Godot 4.7.2 targeted regression 39/39; [staging audit](../../../qa/travel_staging_v4/README.md).
- [ ] Native player review of V4 in QA Hub (solo/duo/trio, routes, proportions, recruit handoffs). Then continue Act I control run.

## Cinematic Travel V3

- [x] Three-location pilot: Blood Ledger, Whispering Well and Rattling Bridge; 19 outcomes, motion and local effects.
- [x] Player confirmed pilot OK on 2026-11-27; authorized full rollout.
- [x] Roll out distance-driven walking, action cues, existing companion continuity and location-specific presentation to remaining 21; 24 locations / 126 outcomes. [Contract](../../../CINEMATIC_TRAVEL_V3_PILOT.md).
- [x] Player accepted full rollout on 2026-11-27. Follow-up unit staging requested (V4).

## Interface Polish 2.0

- [x] Achievement System V2 - 24 permanent achievements, persisted unlocks, toast and RunEnd summary; targeted tests PASS. [QA](../../../qa/achievement_system_v2/README.md).
- [ ] Achievement System V2 - native toast and RunEnd feedback acceptance.
- [x] Archive — Achievements UI V3 - two-mode overview and 12-seal collection, targeted tests PASS.
- [ ] Archive — Achievements UI V3 - native player acceptance of both pages and Escape navigation.
- [x] Wizard Archive Visual V3 - player-approved visual family integrated across all four tabs; eight targeted tests passed. [QA](../../../qa/wizard_archive_v3/README.md).
- [ ] Wizard Archive Visual V3 - native player visual acceptance (four tabs).
- [x] Pause Menu V1 — merged [#159](https://github.com/zampolit73/Misdeal/pull/159).
- [x] Card Inspection V1 — merged [#160](https://github.com/zampolit73/Misdeal/pull/160).
- [x] Combat HUD V1 — merged [#161](https://github.com/zampolit73/Misdeal/pull/161).
- [x] Combined Godot 4.7.2 regression, 32/32 tests (483 assertions), D274/D316 smoke.
- [x] Player native visual acceptance of all three on 2026-11-26; [regression route](HANDOFF.md).
- [x] Combat Report Visual V1 — player approved concept; production read-only report implemented; 19/19 targeted tests, 208 assertions.
- [ ] Combat Report V1 native visual acceptance (existing CI native capture + player F5 checkpoint).
- [x] Unified Card System V1 — concept approved; migrated runtime cards, 24/24 targeted tests and D315/D316/D274 headless smoke. [Implementation](../../../UNIFIED_CARD_SYSTEM_V1.md).
- [x] Cursed Deck V2 — player approved new physical-paper direction to supersede V1 appearance; runtime migration and 25/25 targeted tests PASS.
- [x] V2 native readability feedback received; front superseded by player-approved Black & Gold.
- [x] Cursed Deck V3 — shared production dark front and readable copy; 26/26 targeted tests, D315/D316/D274 smoke.
- [ ] Cursed Deck V3 native framebuffer and integrated player visual acceptance. [QA](../../../qa/cursed_deck_v3/README.md).
- [x] System Dialog V1: approved Main Menu V2 confirmations and deferred-layout fix, 17/17 targeted tests.
- [ ] System Dialog V1 native/player visual acceptance. [QA](../../../qa/system_dialog_v1/README.md).
- [x] Battle Result Visual V2 — all three concepts approved by player; native result controls migrated, 25/25 targeted tests (469 assertions). [QA](../../../qa/battle_result_v2/README.md).
- [x] Battle Result Visual V2 — player accepted the integrated production result on 2026-11-27. Native CI capture is separate from player acceptance.

- [x] Combat Intro Visual V1 — extend approved menu/result material to the actual battle start and wave II caption; 9/9 targeted tests, 244 assertions.
- [ ] Combat Intro V1 native visual acceptance. [QA](../../../qa/combat_hud_v1/README.md#combat-intro-visual-v1).

- [x] HUD Visual V2 - Table stats/Wizard and Battle header/modifiers: player-approved concept integrated; targeted tests and headless smoke passed. [Implementation and QA](../../../qa/hud_visual_v2/README.md).
- [ ] HUD Visual V2 - player native visual acceptance of both screens.

## Wizard Wager Visual V1

- [x] Implement approved isolated offer modal with existing mechanics.
- [x] Merge PR #158; player accepted the production presentation on 2026-11-26.
- [ ] Include both wager outcomes in the remaining Act I gameplay/control-run coverage.

## Final Visual Audit 1.0

- [x] Пакет реализации четырёх P1 + P2-06/07, решения по всем P2 и целевые headless проверки.
- [ ] Нативная приёмка затронутых экранов, решение о необходимости дополнительного grade Last Camp (P2-05), контрольный непрерывный F5-забег первого акта. [План](../../../FINAL_VISUAL_AUDIT_1_0_FIXES.md).
- [ ] После визуальной приёмки — плейтест первого акта: темп, разнообразие боёв, ощущение прогресса.

## Gameplay 2.0

- A · Wounds, rest stops and one reliable merchant checkpoint. [Rules and QA](../../../GAMEPLAY_2_0.md)
- Camp Rest: IV/XII cards now use Cursed Deck V3; V2 environment/art preserved. 29/29 targeted tests; native acceptance pending. [QA](../../../qa/camp_rest_v2/README.md#black--gold-v3)
- Merchant Visual V2: approved presentation for the stop after VIII. [Native QA](../../../qa/merchant_v2/README.md)
- B · 13 relics, build synergies and live stat changes in rewards, the merchant and events.
- C · Wizard Archive, three unlockable starting styles and five difficulty oaths.
- Table presentation · V5/V5.1 approved in main (PRs #143–144). V5.1 polishes the status plates, Fate Spread and Hold around the interactive journal, window and grimoire. [Native evidence](../../../qa/table_interface_v51/README.md)
- Archive presentation · All four tabs (Reliquary V2.1, Bestiary V2, Chronicle V2 and Challenges V2) are approved and merged into main. [Godot evidence](../../../qa/challenges_visual_v2/README.md)
- Event presentation · Event Choice V3.2 approved in main (PR #146), covering all 24 Act I events.
- Run End Visual V2: production victory and defeat screens approved in main (PR #147). [Native QA](../../../qa/run_end_visual_v2/README.md)
- Reward Cinematics 1.0: Normal Loot, Guardian Trophy and both Hero Development modes approved in main (PRs #148–150). Death Wager Visual V1.2 completes the reward presentation milestone. [Native QA](../../../qa/reward_death_wager_v12/README.md)
- Gameplay audit (deferred) · Human campaign runs across party sizes and builds, with focused Last Bell and XIII comparisons.

## D420 V2

- [x] Rebase the enemy art candidate against the current battle runtime and deliver the 24-role comparison.
- [x] User artistic approval and production merge through PR #126. [Review packet](../../../ENEMY_VISUAL_POLISH_V2_REVIEW.md)

## Living Arenas V3

- [x] Author the remaining 11 profiles for 10 paintings and the Death Wager variant. [Coverage and QA](../../../LIVING_ARENAS_V3.md)

## Living Arenas V2

- [x] Add three focused environment profiles and a backdrop reaction to the Warden's second phase. [V2 contract](../../../LIVING_ARENAS_V2.md)
- [ ] Review motion on the three new arenas in Godot before expanding further.

## Act 1 gameplay audit — execution plan ready (2026-11-19)

- [x] Inspect current `main`, real RunState/Battle/planning, historical diagnostics and boss phase variants; record known-versus-untested boundaries.
- [x] Publish [auditable F5/F6 playtest matrix](../../../ACT1_GAMEPLAY_AUDIT_2026-11-19.md) with recording fields, QA cases, triage and safeguards.
- [x] Automated first-pass production-scene control routes for Knight/Ranger/Mage; two reached XIII, Ranger won; all reached real RunEnd. [Evidence](../../../qa/act1_control_2026_11_29/README.md).
- [x] Correct effective HP price clarity identified by Well gift and analogous fixed-party HP prices, preserving rules; 21/21 targeted GUT tests PASS.
- [x] Recruitment-first automated campaign evidence (three natural routes reaching XIII) and 27 matched boss fixtures; P1 recruitment inversion signal.
- [ ] Isolate tactical deployment/targeting and test fixture-only duo/trio compensation alternative, also ordinary tier-II; review player evidence before tuning.
- [ ] Execute at least three **real** human F5 runs (Knight/Ranger/Mage), save/resume and larger independent campaign sampling before balance changes.
- [ ] Review evidence, prioritize reproducible P0/P1/P2 observations and agree on smallest corrections before touching gameplay.

## Next focus — full Act 1 playability audit (2026-11-19)

- [x] Player accepted **all 24 Act 1 Cinematic Travel event scenes** after the full coverage check; seven earlier, seven Batch 02 and ten Batch 03 are finished.
- [x] Approved Combat Planning 1.0 / Visual V4 is already in `main` via PR #117, with 22 authored combat encounters.
- [ ] **Next proposed milestone:** run a genuine full-playthrough gameplay/balance/UX audit: new game → 12 Fate Spread resolutions → Bone Warden XIII. Test solo/duo/trio, plan usefulness, wave breaks, recovery/saves, rewards, Last Deal, and pacing. Do not count prior automation as a full human playthrough or change balance without evidence.
- [Next-chat handoff](../../../NEXT_CHAT_HANDOFF_2026-11-19.md).


## Combat Planning 1.0 — released (2026-11-18)

- [x] Player approved the isolated UX V4 pilot and requested campaign-wide deployment.
- [x] Shared Battle now attaches the real per-hero planning UI and executors across all authored encounters; QA pilot retains an explicit opt-out.
- [x] Legacy-command path remains available for Sacrifice/Defiance and old order behavior.
- [x] Native campaign smoke covers all 22 encounters, solo Knight/Ranger/Mage, duo, trio and Iron Wall replanning.
- [x] Verified prior-save Continue, victory/reward/table, both Last Deal choices and full RELEASE CI. Merged PR #117 into `main`.
- [Rollout contract](../../../COMBAT_PLANNING_ROLLOUT.md).

## Combat Planning pilot milestones

- [x] Independent per-hero plans, real engine execution, editable preparation and journal.
- [x] Solo/duo/trio old/new controlled comparison and native wave intermission replanning.
- [x] UX V2 squad overview, direct order editing, scoped target replay and readable battle summary.
- [x] UX V3 single lower panel for overview, order editing and the transient target prompt.
- [x] User approved the V4 interface and the campaign release.
- [Contract and launch](../../../COMBAT_PLANNING_PILOT.md).

# Misdeal — current roadmap

## Released checkpoint

- [x] Existing vertical slice, solo/duo/trio and twelve resolutions plus Bone Warden XIII.
- [x] Save/load and Memory Glass viewer; approved visual program and D412 hero packs.
- [x] Existing Travel V2 / Pilot Batch01 and preserved original unique scenes.
- [x] Batch02 V2: seven new locations,31 actual outcome presentations.
- [x] Approved smaller crown/equipment, all four crown aftermaths and marked garden route.
- [x] Unified QA Hub, direct F6 regression, search, live cards and isolated QA progress.
- [x] Final artistic approval, green full RELEASE CI, production merge of PR #114/#115.

## Next work

- [x] Release all ten Batch 03 locations after the scale corrections, native playback checks and the user's approval. [Merged PR #119](https://github.com/zampolit73/Misdeal/pull/119) [Review contract](../../../TRAVEL_BATCH03_REVIEW.md)

- Handle concrete player feedback or separately agreed content tasks.
- Preserve approved art/staging, current mechanics, balance, saves and existing architecture.
- Keep known type/shutdown diagnostics visible; a broader technical cleanup is a separate task.
- Reconcile any historical content backlog against live GitHub before implementation; do not treat archived candidates or old PRs as current release approval.

[Current state](PROJECT_STATE.md) · [Handoff](HANDOFF.md) · [QA Hub](../../../QA_HUB.md) · [Travel contract](../../../TRAVEL_BATCH02_V2.md). Superseded milestone/session entries are preserved in [the release archive](../../2026-11-17-production-release/ROADMAP.md).
