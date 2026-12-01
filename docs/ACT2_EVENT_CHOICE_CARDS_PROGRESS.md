# Акт II · карточки выбора 1.0

Источник числа решений — `resources/act2/southern_road_deck.json`. События содержат 24 группы и 63 варианта. Бои, финал XIII и эпилог в этом реестре не учитываются.

F5: победа в I акте → «На Южную дорогу» → раздача II. F6: `scenes/dev/act2_southern_road_deck.tscn`.
Игровые проверки: `godot --headless --path . --script scripts/dev/act2_event_choice_cards_smoke.gd`,
`godot --headless --path . --script scripts/dev/act2_campaign_save_smoke.gd`. Использовать отдельный профиль QA.

## Реестр

| № | Событие | Варианты в порядке экрана | Готовность |
| ---: | --- | --- | --- |
| 1 | Колеи на юг | [guide](../assets/pixel/events/act2/choices/act2_southern_ruts/guide.webp) — Помочь дезертиру / [wheel](../assets/pixel/events/act2/choices/act2_southern_ruts/wheel.webp) — Снять целое колесо | В игре |
| 5 | Ставка на колесо | [wager](../assets/pixel/events/act2/choices/act2_wheel_wager/wager.webp) — Взять 6 золота на колесо / [refuse](../assets/pixel/events/act2/choices/act2_wheel_wager/refuse.webp) — Отказаться | В игре |
| 6 | Хлеб с короной | [take_ration](../assets/pixel/events/act2/choices/act2_bread_with_crown/take_ration.webp) — Взять паёк / [pay_for_family](../assets/pixel/events/act2/choices/act2_bread_with_crown/pay_for_family.webp) — Оплатить хлеб семье / [leave](../assets/pixel/events/act2/choices/act2_bread_with_crown/leave.webp) — Продолжить путь | В игре |
| 7 | Посевной мешок | [save_seed](../assets/pixel/events/act2/choices/act2_seed_sack/save_seed.webp) — Выкупить зерно для посева / [rations](../assets/pixel/events/act2/choices/act2_seed_sack/rations.webp) — Взять немного провизии | В игре |
| 9 | Подкова на двери | [repair](../assets/pixel/events/act2/choices/act2_horseshoe_on_door/repair.webp) — Починить снаряжение / [iron](../assets/pixel/events/act2/choices/act2_horseshoe_on_door/iron.webp) — Оставить железо дорожным мастерам | В игре |
| 10 | Чужая койка | [rest](../assets/pixel/events/act2/choices/act2_borrowed_bed/rest.webp) — Заплатить за лечение / [help](../assets/pixel/events/act2/choices/act2_borrowed_bed/help.webp) — Помочь с перевозкой раненого | В игре |
| 11 | Жернов в тишине | [restore](../assets/pixel/events/act2/choices/act2_silent_millstone/restore.webp) — Помочь запустить жернов / [restore_iron](../assets/pixel/events/act2/choices/act2_silent_millstone/restore_iron.webp) — Пустить в дело железо кузнеца / [buy](../assets/pixel/events/act2/choices/act2_silent_millstone/buy.webp) — Купить паёк и продолжить / [pass](../assets/pixel/events/act2/choices/act2_silent_millstone/pass.webp) — Пройти дальше | В игре |
| 14 | Рыбачья коптильня | [meal](../assets/pixel/events/act2/choices/act2_fisher_smokehouse/meal.webp) — Купить припасы / [boat](../assets/pixel/events/act2/choices/act2_fisher_smokehouse/boat.webp) — Нанять лодку / [pass](../assets/pixel/events/act2/choices/act2_fisher_smokehouse/pass.webp) — Пройти мимо | В игре |
| 16 | Лесная доля | [share](../assets/pixel/events/act2/choices/act2_forest_share/share.webp) — Помочь раздать мешки / [reserve](../assets/pixel/events/act2/choices/act2_forest_share/reserve.webp) — Выкупить долю для возчиков | В игре |
| 20 | Охотничий навес | [rest](../assets/pixel/events/act2/choices/act2_hunter_shelter/rest.webp) — Отдохнуть под навесом / [shelter](../assets/pixel/events/act2/choices/act2_hunter_shelter/shelter.webp) — Оставить укрытие семье | В игре |
| 21 | Костёр без знамён | [escort](../assets/pixel/events/act2/choices/act2_no_banners_fire/escort.webp) — Дать припасы беглецам / [hire](../assets/pixel/events/act2/choices/act2_no_banners_fire/hire.webp) — Нанять проводников / [pass](../assets/pixel/events/act2/choices/act2_no_banners_fire/pass.webp) — Оставить их у костра | В игре |
| 23 | Долговая доска | [list](../assets/pixel/events/act2/choices/act2_debt_board/list.webp) — Переписать список поборов / [redeem](../assets/pixel/events/act2/choices/act2_debt_board/redeem.webp) — Выкупить долг семьи | В игре |
| 25 | Подрядчик с клеймом | [tools](../assets/pixel/events/act2/choices/act2_marked_contractor/tools.webp) — Выкупить инструменты / [supplies](../assets/pixel/events/act2/choices/act2_marked_contractor/supplies.webp) — Отдать железо кузнеца / [pass](../assets/pixel/events/act2/choices/act2_marked_contractor/pass.webp) — Пройти мимо | В игре |
| 26 | Соль за муку | [food](../assets/pixel/events/act2/choices/act2_salt_for_flour/food.webp) — Купить провизию / [gear](../assets/pixel/events/act2/choices/act2_salt_for_flour/gear.webp) — Купить защитный талисман / [pass](../assets/pixel/events/act2/choices/act2_salt_for_flour/pass.webp) — Оставить золото | В игре |
| 27 | Хлебная ведомость | [check](../assets/pixel/events/act2/choices/act2_grain_ledger/check.webp) — Сверить ведомость / [wagons](../assets/pixel/events/act2/choices/act2_grain_ledger/wagons.webp) — Нанять подводы / [leave](../assets/pixel/events/act2/choices/act2_grain_ledger/leave.webp) — Пройти мимо | В игре |
| 28 | Приём у лекаря | [treat](../assets/pixel/events/act2/choices/act2_river_healer/treat.webp) — Получить лечение / [fund](../assets/pixel/events/act2/choices/act2_river_healer/fund.webp) — Помочь лазарету / [leave](../assets/pixel/events/act2/choices/act2_river_healer/leave.webp) — Пройти мимо | В игре |
| 32 | Возчики у канавы | [fix](../assets/pixel/events/act2/choices/act2_carters_in_ditch/fix.webp) — Поставить колесо со старого тракта / [hire](../assets/pixel/events/act2/choices/act2_carters_in_ditch/hire.webp) — Нанять другую подводу / [pass](../assets/pixel/events/act2/choices/act2_carters_in_ditch/pass.webp) — Пройти мимо | В игре |
| 34 | Белый флажок | [escort](../assets/pixel/events/act2/choices/act2_white_flag/escort.webp) — Сопроводить раненых / [rent](../assets/pixel/events/act2/choices/act2_white_flag/rent.webp) — Нанять подводы отряду | В игре |
| 36 | Двор задержанных | [ransom](../assets/pixel/events/act2/choices/act2_detainee_yard/ransom.webp) — Выкупить задержанных / [back_way](../assets/pixel/events/act2/choices/act2_detainee_yard/back_way.webp) — Провести их дорогой беглецов / [pass](../assets/pixel/events/act2/choices/act2_detainee_yard/pass.webp) — Оставить двор | В игре |
| 37 | Плата за защиту | [book](../assets/pixel/events/act2/choices/act2_price_of_protection/book.webp) — Показать запись о поборах / [list](../assets/pixel/events/act2/choices/act2_price_of_protection/list.webp) — Показать список должников / [pay](../assets/pixel/events/act2/choices/act2_price_of_protection/pay.webp) — Заплатить за проводника / [pass](../assets/pixel/events/act2/choices/act2_price_of_protection/pass.webp) — Отказаться | В игре |
| 40 | Два места в телеге | [carters](../assets/pixel/events/act2/choices/act2_two_wagon_seats/carters.webp) — Вывезти раненых возчиков / [witnesses](../assets/pixel/events/act2/choices/act2_two_wagon_seats/witnesses.webp) — Вывезти свидетелей поборов | В игре |
| 41 | Последняя ночлежка | [rest](../assets/pixel/events/act2/choices/act2_last_lodging/rest.webp) — Снять койки отряду / [help](../assets/pixel/events/act2/choices/act2_last_lodging/help.webp) — Оплатить ночлег семьям / [pass](../assets/pixel/events/act2/choices/act2_last_lodging/pass.webp) — Продолжить путь | В игре |
| 42 | Канат под мостом | [repair](../assets/pixel/events/act2/choices/act2_rope_under_bridge/repair.webp) — Оплатить недостающий настил / [crew](../assets/pixel/events/act2/choices/act2_rope_under_bridge/crew.webp) — Позвать дорожную бригаду / [path](../assets/pixel/events/act2/choices/act2_rope_under_bridge/path.webp) — Спросить о сухом проходе | В игре |
| 45 | Последнее предложение Гарта | [evacuate](../assets/pixel/events/act2/choices/act2_gart_last_offer/evacuate.webp) — Нанять подводы для раненых / [stay](../assets/pixel/events/act2/choices/act2_gart_last_offer/stay.webp) — Остаться с людьми | В игре |

## Визуальная правка персонажей

Визуальная правка: из 22 иллюстраций выбора в 14 событиях удалены полускелет из «Неверной гири» и его узнаваемые детали. Сверены все 63 изображения и версии до/после; Godot 4.7.2 headless — 1581/1581. [Список замен и происхождение](provenance/act2-event-choice-human-continuity.json).

## Проверки пакетов

- Пакет 1. Godot 4.7.2 headless: 242/242 (варианты, арт, тексты, доступность, фокус, Enter, мышь и однократное применение); интеграция кампании и слота — 351/351. Композиции WebP проверены при размере окна иллюстрации. Нативный скриншот в этой среде недоступен. [Референсы и запросы](provenance/act2-event-choice-b1.json).

- Пакет 2. Godot 4.7.2 headless: 408/408 по всем опубликованным вариантам. Проверены обрезка иллюстраций, читаемость, цена лечения и найма лодки, фокус и недоступность платных вариантов. [Референсы и запросы](provenance/act2-event-choice-b2.json).

- Пакет 3. Godot 4.7.2 headless: 717/717 по всем опубликованным вариантам. Проверены раскладка четырёх карт, текст в узкой рамке и оба состояния решения с кузнечным железом. [Референсы и запросы](provenance/act2-event-choice-b3.json).

- Пакет 4. Godot 4.7.2 headless: 1002/1002 по всем опубликованным вариантам. Проверены скидка у ведомости (14 → 5 при подсказке мельника), цена, описание реликвии и условия недоступности. [Референсы и запросы](provenance/act2-event-choice-b4.json).

- Пакет 5. Godot 4.7.2 headless: 1294/1294 по всем опубликованным вариантам. Проверены две, три и четыре карты, доступность колеса, проводника и двух документов. Переработаны две композиции отказа, чтобы было видно, что путник уходит один. [Референсы и запросы](provenance/act2-event-choice-b5.json).

- Пакет 6. Итог: Godot 4.7.2 headless — 1581/1581 для экрана выбора, 351/351 для основной кампании с сохранением (контролируемые исходы боёв), 3156/3156 для полного естественного пути F6 до победы над Гартом (у следопыта 20.125 HP). Регрессии общего интерфейса Акта I и единой рамки — 15/15 GUT. Подтверждены 63 разных WebP 576×256 и совпадение всех 45 игровых определений с исходной версией после снятия двух полей оформления. Основной арт события отображается фоном под решениями. Нативные скриншоты недоступны в этой среде; headless-раннеры выводят предупреждения очистки при завершении. [Референсы и запросы](provenance/act2-event-choice-b6.json).

## Продолжение

В игре **24/24 событий, 63/63 карточек**. Выполнен полный реестр.
