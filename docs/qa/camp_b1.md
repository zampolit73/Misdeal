# Привал B1 на игровом столе

1 января 2027 года владелец выбрал B1 из [сравнения на 3D-столе](https://github.com/zampolit73/Misdeal/tree/481225ecda0283cfd852de0efd3d6754c65cfcc6). [Видео](https://drive.google.com/file/d/19zjiaaG6_L4lioLGb-ELpktnq5RbMgEw/view?usp=drivesdk) показывает выбранную постановку с 00:04. Маркер B1 и демонстрационный курсор остались в ролике.

## В игре

После IV и XII разрешённых карт в I акте стандартный экран `Table` открывает `CampStop`. При активном 3D-виде и готовом зале на нём появляется миниатюра. Слева находится костёр, по центру мишень, справа алтарь. Фигурки указывают на действия и остаются одинаковыми при любом размере отряда. Точные значения HP, рост характеристик и условия обряда зависят от текущего забега.

- Щелчок по части рельефа или подписи сразу применяет действие. Для клавиатуры ← и → меняют действие, ↑ и ↓ выбирают героя при тренировке, Enter подтверждает выбор.
- `CampStopPanel` вызывает прежние правила `RunCampStops`, записывает результат через `RunSaveService` и при ошибке восстанавливает данные. Подтверждение появляется после записи. Повторное нажатие может сократить показ результата.
- На время привала скрыты обычные элементы стола и приостановлен круг карт. После возврата управление получает обычная раздача, включая «Расклад судьбы» и подготовку к XIII. Игра не создаёт второй зал.
- При выборе 2D или отсутствии зала работает существующий печатный экран. Торговец после VIII сохраняет свой интерфейс. Правила, генератор предложений и формат сохранения не менялись.

## Проверка

`Camp B1 live checks` подключает `scripts/qa/camp_b1_smoke.gd` только в одноразовой рабочей копии CI. Запуск использует обычный цикл Godot 4.7.2, изолированный профиль, сохранение на привале и его загрузку. Кадры и логи сохраняются в артефакте `camp-b1`.

[Предварительный прогон на 8c8b6318](https://github.com/zampolit73/Misdeal/actions/runs/53115934555) проверил IV с тремя героями и XII с одним на 960×540 и 1280×720. На меньшем размере также проверены тренировка в паре, VIII и 2D. Обряд проверен с отказом записи, повторной попыткой и защитой от двойного списания. В первом прогоне на 960×540 после быстрой смены сцен осталось предупреждение о двух объектах. В основной проверке добавлены завершение раздачи, закрытие автоматического «Расклада судьбы», выгрузка последней сцены и подробный журнал.

## Provenance

The B1 texture is the unmodified B artwork from the project preview. OpenAI ImageGen produced the original using a Misdeal gameplay frame as reference. Source PNG SHA-256 `eb6b9440683e4a126164016b12bca5992287ca3c2e3b92b9688ae23dacb21e27`. The mesh samples the miniature and brass edge only. The dealer, hall, tabletop and camera belong to the running game. The mesh and spatial shader are original project code.

- `assets/pixel/ui/camp_abc/b.webp` SHA-256 `0cd0490a047cedc13d22eef8692d6c6f1857cafe0134fde4ad8aec7f3f7023c2`
- `scripts/table/camp_relief.gdshader` SHA-256 `d5cab0af969f650f62a85751c1f2f1f06d74a44472d709d08a1e5396dcab7b78`

Both files are unchanged from 481225ec. See `THIRD_PARTY_ASSETS.json` for inventory entries. Distribution requires a separate release review.
