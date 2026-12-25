# 2D & pixel art production pipeline

## Исходные данные

Задай: камера (`top_down`, `side`, `iso_3_4`), base character height/tile size, raw resolution, PPU / world scale, palette, layers, background transparency, directions (1/4/8), original art ID, origin point. Зафиксируй тип `pixel-perfect` vs `painted/skeletal2d`. Не смешивай режимы ресайза.

## Цепочка

1. **Source:** прозрачные исходники, сохранённые слои (если available), единая сетка пикселей и reference pose.
2. **Animation draft:** test with silhouettes; каждый кадр действительно изображает иную фазу, если есть движение.
3. **Canvas & pivot:** сохраняй общую logical box и одинаковый pivot; если cropping — передавай offsets и full original dimensions.
4. **QA:** отсутствие halos, нежелательного antialias, несвязных пикселей, скачущей высоты стопы, направления света.
5. **Pack:** RGBA PNG; одинаковые клетки; metadata с clip, rect, pivot, fps, event map и frame order. Sprite packing не создаёт недостающие кадры.
6. **Import:** nearest filter для жёсткой пиксельной графики, disable/restrict mipmaps по сценарию, texture compression не должна менять alpha edges, pixel snap/render target тестируй в целевом движке.
7. **Playback:** loop seam, direction mirroring (проверить hand/weapon asymmetry), sorting/occlusion, effects overlay.

## Pixel art constraints

- Пиксельный объект должен иметь стабильный размер относительно персонажа и мира.
- Масштаб для pixel-perfect обычно целочисленный на этапе показа; fractional scaling может нарушить острые границы.
- Правило anti-jitter: exact pivot in source pixels + identical logical canvas + stable character position.
- Не ресайзь pixel art bilinear/interpolation при упаковке.
- Для directional sprites старайся не зеркалить текст/щиты/асимметричное оружие без одобрения.
- Для тайлсетов сверяй edge pixels, seams, collision tile IDs и ambient occlusion по соседям.

## Рекомендованный тест

Возьми кадры idle/run/hit, отрисуй поверх общий pivot crosshair и baseline под ногами; покадрово проверь, что ноги не «телепортируются» из-за canvas-offset. Затем проверь actual spritesheet rectangles against pixel dimensions (командой `scripts/validate_atlas.py`).

## Пример файлов

```text
assets/processed/enemies/ash_warden/
  idle_000.png
  idle_001.png
  attack_heavy_000.png
  attack_heavy_001.png
  ash_warden_atlas.png
  ash_warden_atlas.json
```

## Atlas contract

Каждая `frames[]` запись имеет неизменяемые `name`, `x`, `y`, `width`, `height`, `duration_ms`, `pivot{x,y}`. База `pivot` в нормализованном [0,1] пространстве клетки и должна быть одинаковой, если игра этого ожидает; при нестандартной точке опоры сообщи Developer. Список `frames` — в порядке проигрывания. `sheet.width/height` должны совпадать с реальным PNG. Структура создаётся утилитой пакета; для движка она может потребовать адаптер, а не импортируется магически.

## Утилиты упаковки 1.2

`scripts/pack_sprites.py` сортирует PNG естественно (`1, 2, 10`), проверяет настоящий формат, одинаковый canvas и уникальные имена кадров. Выходные PNG/JSON должны лежать рядом, вне дерева входных кадров; существующие экспорты заменяются только с `--overwrite`. Исходники защищены также при symlink/hardlink. Атомарна замена каждого файла, не всей пары: импортируй после завершения команды.

Две схемы сохранены для совместимости: `dark-forge.sprite-atlas.v1` (Artist: padding между клетками, rect/canvas_size) и `dark-forge-sprite-atlas-1` (Technical Artist: padding вокруг каждой клетки, sheet/frames, fps авторитетен, duration_ms округлён). Одинаковое число padding не означает одинаковую геометрию. Флаг `--schema` выбирает формат; имена флагов `--input/--output/--meta` и `--input-dir/--output-png/--output-json` — эквивалентные пары. DARK FORGE 2.0 использует общий стандарт для новых атласов dark-forge-sprite-atlas-1, 4 столбца, 12 FPS, padding 1, pivot (0.5, 1). Старый профиль художника воспроизводи явно через --schema dark-forge.sprite-atlas.v1 --columns 8 --fps 8 --padding 0. Для принятых атласов всегда указывай исходные значения.

Валидатор `scripts/validate_atlas.py` из навыка `dark-forge-technical-artist-animator` понимает обе схемы, проверяет фактический PNG, типы, сетку, padding, pivot, FPS и прямоугольники. Если этот навык недоступен, не выдумывай путь к его скрипту: выполни доступную структурную проверку и укажи её границы. Успешная упаковка/валидация не доказывает плавность движения или импорт в движке. Прозрачный padding не является extrusion и не гарантирует отсутствие bleed при mipmaps.
